"""Tests du Module 8 — file d'appels de confirmation telephonique (API admin + services)."""
import uuid
from datetime import timedelta

import pytest
from django.utils import timezone
from rest_framework.test import APIClient
from rest_framework_simplejwt.tokens import RefreshToken

from apps.backoffice.models import AdminNotification, AuditLog
from apps.catalog.models import Product
from apps.orders import services
from apps.orders.models import (
    ConfirmationAttempt,
    Order,
    OrderStatus,
    WorkflowSettings,
)
from apps.shipping.models import Commune, DeliverySettings, Wilaya
from tests.test_catalog import make_product
from tests.test_orders import (  # noqa: F401  (fixtures reutilisees)
    _media_tmp,
    add_to_cart,
    make_address,
    place,
)
from tests.test_orders_admin import make_order, shop  # noqa: F401

CONF = "/api/admin/confirmations"


@pytest.fixture
def admin2(db, django_user_model):
    user = django_user_model.objects.create_user(
        email="admin2@example.com", password="motdepasse123", is_verified=True, is_staff=True
    )
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {RefreshToken.for_user(user).access_token}")
    client.user = user
    return client


def result(client, order, payload):
    return client.post(f"{CONF}/{order.pk}/result", payload, format="json")


def age(order, **delta):
    Order.objects.filter(pk=order.pk).update(created_at=timezone.now() - timedelta(**delta))


def other_commune(wilaya_code, exclude=None):
    qs = Commune.objects.filter(wilaya_id=wilaya_code)
    if exclude:
        qs = qs.exclude(pk=exclude)
    return qs.order_by("id").first()


# --- Permissions ------------------------------------------------------------------


@pytest.mark.django_db
@pytest.mark.parametrize(
    "method,path",
    [
        ("get", CONF),
        ("get", f"{CONF}/next"),
        ("get", f"{CONF}/{uuid.uuid4()}"),
        ("delete", f"{CONF}/{uuid.uuid4()}"),
        ("post", f"{CONF}/{uuid.uuid4()}/result"),
        ("get", "/api/admin/settings/workflow"),
        ("patch", "/api/admin/settings/workflow"),
        ("get", "/api/admin/stock-alerts"),
        ("get", "/api/admin/geo/communes"),
    ],
)
def test_module8_admin_routes_permissions(api_client, auth_client, method, path):
    assert getattr(auth_client, method)(path, {}, format="json").status_code == 403
    assert getattr(api_client, method)(path, {}, format="json").status_code == 401


# --- Liste -------------------------------------------------------------------------


@pytest.mark.django_db
def test_list_tabs_counts_and_row_shape(shop, admin_client):
    waiting = make_order(shop, name="W")
    reminder = make_order(shop, name="R")
    confirmed = make_order(shop, name="C")
    cancelled = make_order(shop, name="X")
    Order.objects.filter(pk=reminder.pk).update(
        next_callback_at=timezone.now() + timedelta(hours=1)
    )
    Order.objects.filter(pk=confirmed.pk).update(status="shipped")
    Order.objects.filter(pk=cancelled.pk).update(status="cancelled")
    body = admin_client.get(CONF).json()
    assert body["meta"]["counts"] == {
        "all": 4, "waiting": 1, "reminders": 1, "confirmed": 1, "cancelled": 1
    }
    for tab, expected, st in [
        ("waiting", waiting, "waiting"), ("reminders", reminder, "reminder"),
        ("confirmed", confirmed, "confirmed"), ("cancelled", cancelled, "cancelled"),
    ]:
        data = admin_client.get(CONF, {"tab": tab}).json()["data"]
        assert [r["id"] for r in data] == [str(expected.pk)]
        assert data[0]["confirmation_status"] == st
    row = admin_client.get(CONF, {"tab": "waiting"}).json()["data"][0]
    assert row["confirmation_attempts"] == 0 and row["next_callback_at"] is None
    assert row["last_result"] is None and row["locked_by"] is None


@pytest.mark.django_db
def test_list_default_sort_oldest_first_and_reminders_by_due_date(shop, admin_client):
    a, b, c = make_order(shop, name="A"), make_order(shop, name="B"), make_order(shop, name="C")
    age(a, hours=1), age(b, hours=5), age(c, hours=3)
    ids = [r["id"] for r in admin_client.get(CONF).json()["data"]]
    assert ids == [str(b.pk), str(c.pk), str(a.pk)]
    now = timezone.now()
    Order.objects.filter(pk=a.pk).update(next_callback_at=now + timedelta(hours=3))
    Order.objects.filter(pk=b.pk).update(next_callback_at=now + timedelta(hours=1))
    Order.objects.filter(pk=c.pk).update(next_callback_at=now + timedelta(hours=2))
    ids = [r["id"] for r in admin_client.get(CONF, {"tab": "reminders"}).json()["data"]]
    assert ids == [str(b.pk), str(c.pk), str(a.pk)]


@pytest.mark.django_db
def test_list_search_sort_and_csv(shop, admin_client):
    a = make_order(shop, name="A", price="500.00")
    b = make_order(shop, name="B", price="3000.00")
    assert [r["id"] for r in admin_client.get(CONF, {"q": a.number}).json()["data"]] == [
        str(a.pk)
    ]
    ids = [r["id"] for r in admin_client.get(CONF, {"sort": "-total"}).json()["data"]]
    assert ids == [str(b.pk), str(a.pk)]
    r = admin_client.get(CONF, {"export": "csv"})
    assert r.status_code == 200 and "text/csv" in r["Content-Type"]
    text = b"".join(r.streaming_content).decode("utf-8-sig")
    assert a.number in text and b.number in text


@pytest.mark.django_db
def test_list_meta_reminders_due_and_treated_session(shop, admin_client):
    due = make_order(shop, name="D")
    future = make_order(shop, name="F")
    make_order(shop, name="N")
    now = timezone.now()
    Order.objects.filter(pk=due.pk).update(next_callback_at=now - timedelta(minutes=1))
    Order.objects.filter(pk=future.pk).update(next_callback_at=now + timedelta(hours=1))
    meta = admin_client.get(CONF).json()["meta"]
    assert meta["reminders_due"] == 1 and meta["treated_session"] == 0
    r = result(admin_client, make_order(shop, name="T"), {"result": "confirmed"})
    assert r.status_code == 200
    assert admin_client.get(CONF).json()["meta"]["treated_session"] == 1


# --- File : next -------------------------------------------------------------------


@pytest.mark.django_db
def test_next_due_reminders_first_then_oldest_new(shop, admin_client):
    new_old, new_recent, due = (make_order(shop, name=n) for n in "ABC")
    future = make_order(shop, name="F")
    age(new_old, hours=10), age(new_recent, hours=2), age(due, hours=1)
    now = timezone.now()
    Order.objects.filter(pk=due.pk).update(next_callback_at=now - timedelta(minutes=5))
    Order.objects.filter(pk=future.pk).update(next_callback_at=now + timedelta(hours=1))
    body = admin_client.get(f"{CONF}/next").json()
    assert body["order"]["id"] == str(due.pk)
    assert body["remaining"] == 3
    due.refresh_from_db()
    assert due.confirmation_locked_by == admin_client.user
    # les rappels futurs ne sortent pas
    served = [body["order"]["id"]]
    for _ in range(2):
        q = ",".join(served)
        served.append(admin_client.get(f"{CONF}/next", {"exclude": q}).json()["order"]["id"])
    assert served == [str(due.pk), str(new_old.pk), str(new_recent.pk)]
    end = admin_client.get(f"{CONF}/next", {"exclude": ",".join(served)}).json()
    assert end == {"order": None, "remaining": 0}


@pytest.mark.django_db
def test_next_empty_queue(admin_client):
    assert admin_client.get(f"{CONF}/next").json() == {"order": None, "remaining": 0}


@pytest.mark.django_db
def test_next_invalid_exclude_400(admin_client):
    r = admin_client.get(f"{CONF}/next", {"exclude": "not-a-uuid"})
    assert r.status_code == 400
    assert r.json()["error"]["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
def test_next_skips_orders_locked_by_other_admin_until_expiry(shop, admin_client, admin2):
    first = make_order(shop, name="A")
    second = make_order(shop, name="B")
    age(first, hours=5), age(second, hours=1)
    assert admin2.get(f"{CONF}/next").json()["order"]["id"] == str(first.pk)
    # admin_client saute la commande verrouillee par admin2
    assert admin_client.get(f"{CONF}/next").json()["order"]["id"] == str(second.pk)
    # verrou expire (> 10 min) : reprise possible
    Order.objects.filter(pk=first.pk).update(
        confirmation_locked_at=timezone.now() - timedelta(minutes=11)
    )
    Order.objects.filter(pk=second.pk).update(confirmation_locked_by=None,
                                              confirmation_locked_at=None)
    assert admin_client.get(f"{CONF}/next").json()["order"]["id"] == str(first.pk)


@pytest.mark.django_db
def test_next_same_admin_gets_own_locked_order_again(shop, admin_client):
    order = make_order(shop)
    assert admin_client.get(f"{CONF}/next").json()["order"]["id"] == str(order.pk)
    assert admin_client.get(f"{CONF}/next").json()["order"]["id"] == str(order.pk)


# --- Fiche -------------------------------------------------------------------------


@pytest.mark.django_db
def test_detail_locks_and_shape(shop, admin_client):
    order = make_order(shop)
    r = admin_client.get(f"{CONF}/{order.pk}")
    assert r.status_code == 200
    body = r.json()
    assert body["id"] == str(order.pk) and body["attempts"] == []
    assert body["version"] and body["locked_by"] is None
    assert body["workflow"]["max_attempts_before_cancellation"] == 3
    assert body["customer"]["orders"] == 1
    assert body["customer"]["delivered"] == 0 and body["customer"]["cancelled"] == 0
    order.refresh_from_db()
    assert order.confirmation_locked_by == admin_client.user


@pytest.mark.django_db
def test_detail_shows_other_admin_lock_and_does_not_steal(shop, admin_client, admin2):
    order = make_order(shop)
    admin2.get(f"{CONF}/{order.pk}")
    body = admin_client.get(f"{CONF}/{order.pk}").json()
    assert body["locked_by"] == admin2.user.email
    order.refresh_from_db()
    assert order.confirmation_locked_by == admin2.user


@pytest.mark.django_db
def test_detail_404_and_delete_releases_lock(shop, admin_client, admin2):
    assert admin_client.get(f"{CONF}/{uuid.uuid4()}").status_code == 404
    order = make_order(shop)
    admin_client.get(f"{CONF}/{order.pk}")
    # un autre admin ne peut pas liberer le verrou
    assert admin2.delete(f"{CONF}/{order.pk}").status_code == 204
    order.refresh_from_db()
    assert order.confirmation_locked_by == admin_client.user
    assert admin_client.delete(f"{CONF}/{order.pk}").status_code == 204
    order.refresh_from_db()
    assert order.confirmation_locked_by is None and order.confirmation_locked_at is None


# --- Resultats d'appel -------------------------------------------------------------


@pytest.mark.django_db
def test_result_confirmed(shop, admin_client):
    order = make_order(shop)
    admin_client.get(f"{CONF}/{order.pk}")
    r = result(admin_client, order, {"result": "confirmed", "notes": "OK client"})
    assert r.status_code == 200
    order.refresh_from_db()
    assert order.status == OrderStatus.CONFIRMED
    assert order.confirmation_locked_by is None
    assert order.history.filter(status="confirmed").exists()
    attempt = ConfirmationAttempt.objects.get(order=order)
    assert attempt.result == "confirmed" and attempt.admin == admin_client.user
    assert attempt.notes == "OK client"
    assert AuditLog.objects.filter(action="confirmation.confirmed").exists()
    assert services.call_queue().count() == 0


@pytest.mark.django_db
def test_result_cancelled_by_client_restores_stock(shop, admin_client):
    order = make_order(shop, qty=3)
    product = order.items.first().product
    product.refresh_from_db()
    assert product.stock == 17
    r = result(admin_client, order, {"result": "cancelled_by_client"})
    assert r.status_code == 200
    order.refresh_from_db()
    product.refresh_from_db()
    assert order.status == OrderStatus.CANCELLED and order.cancel_reason == "client_phone"
    assert product.stock == 20
    assert AuditLog.objects.filter(action="confirmation.cancelled_by_client").exists()


@pytest.mark.django_db
@pytest.mark.parametrize("res", ["unreachable", "wrong_number"])
def test_result_failed_schedules_callback(shop, admin_client, res):
    order = make_order(shop)
    before = timezone.now()
    r = result(admin_client, order, {"result": res})
    assert r.status_code == 200
    order.refresh_from_db()
    assert order.status == OrderStatus.RECEIVED and order.confirmation_attempts == 1
    delay = timedelta(minutes=WorkflowSettings.load().callback_delay_minutes)
    assert before + delay <= order.next_callback_at <= timezone.now() + delay
    row = admin_client.get(CONF, {"tab": "reminders"}).json()["data"][0]
    assert row["confirmation_status"] == "reminder" and row["last_result"] == res


@pytest.mark.django_db
def test_result_auto_cancel_at_max_attempts(shop, admin_client):
    WorkflowSettings.load()
    WorkflowSettings.objects.update(max_attempts_before_cancellation=2)
    order = make_order(shop)
    result(admin_client, order, {"result": "unreachable"})
    order.refresh_from_db()
    assert order.status == OrderStatus.RECEIVED
    result(admin_client, order, {"result": "wrong_number"})
    order.refresh_from_db()
    assert order.status == OrderStatus.CANCELLED and order.cancel_reason == "unreachable"
    assert order.confirmation_attempts == 2 and order.next_callback_at is None
    product = order.items.first().product
    product.refresh_from_db()
    assert product.stock == 20


@pytest.mark.django_db
def test_result_callback_requested(shop, admin_client):
    order = make_order(shop)
    when = timezone.now() + timedelta(days=1)
    r = result(admin_client, order, {"result": "callback_requested",
                                     "callback_at": when.isoformat()})
    assert r.status_code == 200
    order.refresh_from_db()
    assert order.confirmation_attempts == 0
    assert abs(order.next_callback_at - when) < timedelta(seconds=1)
    assert ConfirmationAttempt.objects.get(order=order).callback_at is not None
    # cote client
    detail = shop.get(f"/api/orders/{order.pk}").json()
    assert detail["callback_at"] is not None and detail["awaiting_call"] is True


@pytest.mark.django_db
def test_client_detail_callback_none_after_failed_call(shop, admin_client):
    order = make_order(shop)
    result(admin_client, order, {"result": "unreachable"})
    detail = shop.get(f"/api/orders/{order.pk}").json()
    assert detail["callback_at"] is None and detail["awaiting_call"] is True


@pytest.mark.django_db
@pytest.mark.parametrize("payload", [
    {"result": "callback_requested"},
    {"result": "callback_requested", "callback_at": None},
    {"result": "callback_requested",
     "callback_at": (timezone.now() - timedelta(hours=1)).isoformat()},
])
def test_result_callback_requires_future_date(shop, admin_client, payload):
    order = make_order(shop)
    r = result(admin_client, order, payload)
    assert r.status_code == 400
    assert "callback_at" in r.json()["error"]["details"]
    assert not ConfirmationAttempt.objects.filter(order=order).exists()


@pytest.mark.django_db
def test_result_invalid_result_400(shop, admin_client):
    order = make_order(shop)
    assert result(admin_client, order, {"result": "nope"}).status_code == 400
    assert result(admin_client, order, {}).status_code == 400
    assert result(admin_client, order, {"result": "confirmed", "notes": "x" * 501}
                  ).status_code == 400


@pytest.mark.django_db
def test_result_404(admin_client):
    assert result(admin_client, type("O", (), {"pk": uuid.uuid4()}),
                  {"result": "confirmed"}).status_code == 404


def address_payload(order, wilaya=16, commune=None, **kw):
    commune = commune or other_commune(wilaya)
    data = {
        "first_name": "Nadia", "last_name": "Haddad", "phone": "0661 22 33 44",
        "wilaya_code": wilaya, "commune_id": commune.pk, "street": "5 rue Neuve",
    }
    data.update(kw)
    return data


@pytest.mark.django_db
def test_result_address_change_requires_address(shop, admin_client):
    order = make_order(shop)
    r = result(admin_client, order, {"result": "address_change_requested"})
    assert r.status_code == 400 and "address" in r.json()["error"]["details"]


@pytest.mark.django_db
def test_result_address_change_invalid_commune(shop, admin_client):
    order = make_order(shop, wilaya=16)
    foreign = Commune.objects.exclude(wilaya_id=16).first()
    r = result(admin_client, order, {
        "result": "address_change_requested",
        "address": address_payload(order, wilaya=16, commune=foreign),
    })
    assert r.status_code == 400 and r.json()["error"]["code"] == "INVALID_COMMUNE"
    order.refresh_from_db()
    assert order.status == OrderStatus.RECEIVED
    assert not ConfirmationAttempt.objects.filter(order=order).exists()  # rollback


@pytest.mark.django_db
def test_result_address_change_wilaya_not_delivered(shop, admin_client):
    order = make_order(shop, wilaya=16)
    DeliverySettings.load().excluded_wilayas.add(Wilaya.objects.get(code=31))
    r = result(admin_client, order, {
        "result": "address_change_requested", "address": address_payload(order, wilaya=31),
    })
    assert r.status_code == 422 and r.json()["error"]["code"] == "WILAYA_NOT_DELIVERED"
    order.refresh_from_db()
    assert order.wilaya_code == 16 and order.status == OrderStatus.RECEIVED
    assert not ConfirmationAttempt.objects.filter(order=order).exists()


@pytest.mark.django_db
def test_result_address_change_updates_snapshot_and_confirms(shop, admin_client):
    order = make_order(shop, wilaya=16)
    r = result(admin_client, order, {
        "result": "address_change_requested", "address": address_payload(order, wilaya=31),
    })
    assert r.status_code == 200, r.content
    order.refresh_from_db()
    assert order.status == OrderStatus.CONFIRMED
    assert order.wilaya_code == 31 and order.shipping["wilaya"]["code"] == 31
    assert order.shipping["street"] == "5 rue Neuve"
    assert order.customer_name == "Nadia Haddad"
    assert order.customer_phone == "+213661223344"
    assert order.total == order.subtotal - order.discount + order.shipping_fee + order.tax
    assert AuditLog.objects.filter(action="confirmation.address_change_requested").exists()


@pytest.mark.django_db
def test_result_address_change_without_confirmation_stays_received(shop, admin_client):
    order = make_order(shop, wilaya=16)
    r = result(admin_client, order, {
        "result": "address_change_requested", "confirm_after_update": False,
        "address": address_payload(order, wilaya=16, street="9 avenue X"),
    })
    assert r.status_code == 200
    order.refresh_from_db()
    assert order.status == OrderStatus.RECEIVED and order.shipping["street"] == "9 avenue X"
    assert order.confirmation_locked_by is None


@pytest.mark.django_db
def test_result_address_change_stopdesk_falls_back_to_home(shop, admin_client):
    order = make_order(shop, wilaya=16)
    ship = dict(order.shipping)
    ship["stopdesk"] = {"id": 1, "name": "Bureau"}
    Order.objects.filter(pk=order.pk).update(delivery_mode="stopdesk", shipping=ship)
    result(admin_client, order, {
        "result": "address_change_requested", "confirm_after_update": False,
        "address": address_payload(order, wilaya=31),
    })
    order.refresh_from_db()
    assert order.delivery_mode == "home" and order.shipping["stopdesk"] is None


# --- Conflits ----------------------------------------------------------------------


@pytest.mark.django_db
def test_result_not_pending_409(shop, admin_client):
    order = make_order(shop)
    Order.objects.filter(pk=order.pk).update(status="confirmed")
    r = result(admin_client, order, {"result": "confirmed"})
    assert r.status_code == 409 and r.json()["error"]["code"] == "ORDER_NOT_PENDING"
    assert not ConfirmationAttempt.objects.filter(order=order).exists()


@pytest.mark.django_db
def test_result_locked_by_other_409_and_expired_lock_ok(shop, admin_client, admin2):
    order = make_order(shop)
    admin2.get(f"{CONF}/{order.pk}")
    r = result(admin_client, order, {"result": "confirmed"})
    assert r.status_code == 409 and r.json()["error"]["code"] == "CONFIRMATION_LOCKED"
    order.refresh_from_db()
    assert order.status == OrderStatus.RECEIVED
    assert not ConfirmationAttempt.objects.filter(order=order).exists()
    Order.objects.filter(pk=order.pk).update(
        confirmation_locked_at=timezone.now() - timedelta(minutes=15)
    )
    assert result(admin_client, order, {"result": "confirmed"}).status_code == 200


@pytest.mark.django_db
def test_result_version_conflict_409(shop, admin_client):
    order = make_order(shop)
    version = admin_client.get(f"{CONF}/{order.pk}").json()["version"]
    Order.objects.filter(pk=order.pk).update(updated_at=timezone.now() + timedelta(seconds=5))
    r = result(admin_client, order, {"result": "confirmed", "version": version})
    assert r.status_code == 409 and r.json()["error"]["code"] == "CONFIRMATION_CONFLICT"
    order.refresh_from_db()
    assert order.status == OrderStatus.RECEIVED


@pytest.mark.django_db
def test_result_with_current_version_ok(shop, admin_client):
    order = make_order(shop)
    version = admin_client.get(f"{CONF}/{order.pk}").json()["version"]
    r = result(admin_client, order, {"result": "confirmed", "version": version})
    assert r.status_code == 200


# --- Settings > Workflow -----------------------------------------------------------


WF = "/api/admin/settings/workflow"


@pytest.mark.django_db
def test_workflow_get_defaults(admin_client):
    body = admin_client.get(WF).json()
    assert body["auto_confirmation"] is False
    assert body["callback_delay_minutes"] == 30
    assert body["max_attempts_before_cancellation"] == 3
    assert body["confirmation_deadline_hours"] == 24
    assert body["auto_cancel_hours_without_restock"] == 48
    assert body["critical_stock_threshold"] == 5
    assert body["auto_unpublish_out_of_stock"] is False
    assert body["updated_by"] is None


@pytest.mark.django_db
def test_workflow_patch_partial_and_audit(admin_client):
    r = admin_client.patch(WF, {"callback_delay_minutes": 45, "critical_stock_threshold": 9,
                                "auto_unpublish_out_of_stock": True}, format="json")
    assert r.status_code == 200
    body = r.json()
    assert body["callback_delay_minutes"] == 45 and body["critical_stock_threshold"] == 9
    assert body["auto_unpublish_out_of_stock"] is True
    assert body["max_attempts_before_cancellation"] == 3
    assert body["updated_by"] == admin_client.user.email
    assert AuditLog.objects.filter(action="settings.workflow.update").count() == 1
    from apps.backoffice.models import StoreSettings
    assert StoreSettings.load().critical_stock_threshold == 9


@pytest.mark.django_db
def test_workflow_patch_no_change_no_audit(admin_client):
    r = admin_client.patch(WF, {"callback_delay_minutes": 30}, format="json")
    assert r.status_code == 200
    assert not AuditLog.objects.filter(action="settings.workflow.update").exists()


@pytest.mark.django_db
@pytest.mark.parametrize("payload", [
    {"callback_delay_minutes": 0}, {"callback_delay_minutes": 1441},
    {"max_attempts_before_cancellation": 0}, {"max_attempts_before_cancellation": 21},
    {"confirmation_deadline_hours": 0}, {"confirmation_deadline_hours": 721},
    {"auto_cancel_hours_without_restock": -1}, {"auto_cancel_hours_without_restock": 721},
    {"critical_stock_threshold": -1}, {"critical_stock_threshold": 100001},
])
def test_workflow_patch_bounds_400(admin_client, payload):
    r = admin_client.patch(WF, payload, format="json")
    assert r.status_code == 400 and r.json()["error"]["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
@pytest.mark.parametrize("payload", [
    {"callback_delay_minutes": 1}, {"callback_delay_minutes": 1440},
    {"max_attempts_before_cancellation": 20}, {"confirmation_deadline_hours": 720},
    {"auto_cancel_hours_without_restock": 0}, {"critical_stock_threshold": 100000},
])
def test_workflow_patch_limits_ok(admin_client, payload):
    assert admin_client.patch(WF, payload, format="json").status_code == 200


# --- Auto-confirmation -------------------------------------------------------------


@pytest.mark.django_db
def test_auto_confirmation_places_confirmed_order(shop, admin_client):
    admin_client.patch(WF, {"auto_confirmation": True}, format="json")
    order = make_order(shop)
    assert order.status == OrderStatus.CONFIRMED
    assert list(order.history.values_list("status", flat=True).order_by("id")) == [
        "received", "confirmed"
    ]
    assert services.call_queue().count() == 0


@pytest.mark.django_db
def test_no_auto_confirmation_by_default(shop):
    assert make_order(shop).status == OrderStatus.RECEIVED


# --- Taches periodiques ------------------------------------------------------------


@pytest.mark.django_db
def test_notify_confirmation_deadline_once(shop, admin_client):
    late = make_order(shop, name="L")
    fresh = make_order(shop, name="F")
    age(late, hours=30)
    assert services.notify_confirmation_deadline() == 1
    late.refresh_from_db(), fresh.refresh_from_db()
    assert late.confirmation_alerted_at is not None and fresh.confirmation_alerted_at is None
    assert AdminNotification.objects.filter(kind="confirmation").count() == 1
    assert services.notify_confirmation_deadline() == 0
    assert AdminNotification.objects.filter(kind="confirmation").count() == 1


@pytest.mark.django_db
def test_notify_confirmation_deadline_ignores_non_received(shop):
    order = make_order(shop)
    age(order, hours=30)
    Order.objects.filter(pk=order.pk).update(status="confirmed")
    assert services.notify_confirmation_deadline() == 0


@pytest.mark.django_db
def test_cancel_unreachable_orders(shop):
    WorkflowSettings.load()
    WorkflowSettings.objects.update(max_attempts_before_cancellation=2)
    hit = make_order(shop, name="H")
    below = make_order(shop, name="B")
    Order.objects.filter(pk=hit.pk).update(confirmation_attempts=2)
    Order.objects.filter(pk=below.pk).update(confirmation_attempts=1)
    assert services.cancel_unreachable_orders() == 1
    hit.refresh_from_db(), below.refresh_from_db()
    assert hit.status == "cancelled" and hit.cancel_reason == "unreachable"
    assert below.status == "received"


def make_backorder(shop, *, hours_old, stock_after=0):
    address = make_address(shop.user)
    product = make_product("BO", price="1000.00", stock=1, allow_backorder=True)
    add_to_cart(shop, product, quantity=3)
    r = place(shop, address)
    assert r.status_code == 201, r.content
    order = Order.objects.get(pk=r.json()["id"])
    assert order.items.first().is_backorder
    age(order, hours=hours_old)
    Product.objects.filter(pk=product.pk).update(stock=stock_after)
    return order


@pytest.mark.django_db
def test_cancel_stalled_backorders(shop, admin_client):
    order = make_backorder(shop, hours_old=72)
    assert services.cancel_stalled_backorders() == 1
    order.refresh_from_db()
    assert order.status == "cancelled" and order.cancel_reason == "out_of_stock"
    assert AdminNotification.objects.filter(kind="stock_alert").exists()


@pytest.mark.django_db
def test_cancel_stalled_backorders_skips_recent_restocked_and_disabled(shop):
    recent = make_backorder(shop, hours_old=10)
    assert services.cancel_stalled_backorders() == 0
    recent.refresh_from_db()
    assert recent.status == "received"
    age(recent, hours=100)
    WorkflowSettings.load()
    WorkflowSettings.objects.update(auto_cancel_hours_without_restock=0)
    assert services.cancel_stalled_backorders() == 0
    WorkflowSettings.objects.update(auto_cancel_hours_without_restock=48)
    # stock suffisant pour couvrir le manquant (3 commandes, 1 deduit -> il en manque 2)
    Product.objects.filter(pk=recent.items.first().product_id).update(stock=5)
    assert services.cancel_stalled_backorders() == 0
    recent.refresh_from_db()
    assert recent.status == "received"


@pytest.mark.django_db
def test_management_commands_run(shop):
    from django.core.management import call_command

    order = make_order(shop)
    age(order, hours=40)
    call_command("check_confirmations")
    call_command("sync_yalidine")
    order.refresh_from_db()
    assert order.confirmation_alerted_at is not None
