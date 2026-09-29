"""Tests du Module 10 — notifications : appareils, boite de reception, transactionnel,
modeles, campagnes, segmentation, integrations FCM / SMS."""
import json
from datetime import timedelta
from io import StringIO
from urllib import error

import pytest
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric import rsa
from django.core.management import call_command
from django.utils import timezone
from rest_framework.test import APIClient
from rest_framework_simplejwt.tokens import RefreshToken

from apps.accounts.models import User, UserPreferences
from apps.backoffice.models import AuditLog
from apps.favorites.models import Favorite
from apps.notifications import fcm, services, sms
from apps.notifications.models import (
    DeviceToken,
    Notification,
    NotificationTemplate,
    PushCampaign,
)
from apps.orders.models import Order, PaymentReceipt
from apps.shipping.models import IntegrationSettings
from tests.test_catalog import make_category, make_product
from tests.test_orders import (  # noqa: F401  (fixtures reutilisees)
    _media_tmp,
    add_to_cart,
    make_address,
    place,
    upload,
)

DEVICES = "/api/devices"
INBOX = "/api/notifications"
TPL = "/api/admin/notification-templates"
CAMP = "/api/admin/campaigns"
FCM_URL = "/api/admin/settings/integrations/fcm"
SMS_URL = "/api/admin/settings/integrations/sms"


# --- Helpers -----------------------------------------------------------------------


def service_account(project="p"):
    key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
    pem = key.private_bytes(
        serialization.Encoding.PEM,
        serialization.PrivateFormat.PKCS8,
        serialization.NoEncryption(),
    ).decode()
    return {
        "type": "service_account",
        "project_id": project,
        "private_key": pem,
        "client_email": "a@p.iam",
    }


class FakeFcmTransport:
    def __init__(self):
        self.calls = []
        self.stale = set()
        self.unreachable = False
        self.oauth_status = 200

    def __call__(self, method, url, headers, body, timeout):
        self.calls.append((method, url, headers, body))
        if self.unreachable:
            raise error.URLError("down")
        if "messages:send" in url:
            payload = json.loads(body)["message"]
            if payload["token"] in self.stale:
                return 404, json.dumps(
                    {"error": {"status": "NOT_FOUND",
                               "details": [{"errorCode": "UNREGISTERED"}]}}
                ).encode()
            return 200, json.dumps({"name": "m1"}).encode()
        if self.oauth_status >= 400:
            return self.oauth_status, json.dumps({"error": "invalid_grant"}).encode()
        return 200, json.dumps({"access_token": "at", "expires_in": 3600}).encode()

    def sent(self):
        return [json.loads(c[3])["message"] for c in self.calls if "messages:send" in c[1]]


class FakeSmsTransport:
    def __init__(self):
        self.calls = []
        self.status = 200
        self.unreachable = False

    def __call__(self, method, url, headers, body, timeout):
        self.calls.append((method, url, headers, body))
        if self.unreachable:
            raise error.URLError("down")
        if self.status >= 400:
            return self.status, json.dumps({"message": "bad"}).encode()
        return self.status, json.dumps({"sid": "SM1"}).encode()


@pytest.fixture
def fcm_transport(monkeypatch):
    fake = FakeFcmTransport()
    monkeypatch.setattr(fcm, "_urllib_transport", fake)
    return fake


@pytest.fixture
def sms_transport(monkeypatch):
    fake = FakeSmsTransport()
    monkeypatch.setattr(sms, "_urllib_transport", fake)
    return fake


@pytest.fixture
def fcm_connected(admin_client, fcm_transport):
    r = admin_client.patch(FCM_URL, {"service_account": json.dumps(service_account())},
                           format="json")
    assert r.status_code == 200, r.content
    return fcm_transport


@pytest.fixture
def sms_connected(admin_client, sms_transport):
    r = admin_client.patch(SMS_URL, {"provider": "twilio", "account_sid": "AC1",
                                     "auth_token": "TOK-SECRET", "sender": "Lajouzi"},
                           format="json")
    assert r.status_code == 200, r.content
    return sms_transport


def client_for(user):
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {RefreshToken.for_user(user).access_token}")
    client.user = user
    return client


def make_customer(email, **kw):
    return User.objects.create_user(email=email, password="motdepasse123", is_verified=True, **kw)


@pytest.fixture
def other(db):
    return client_for(make_customer("other@example.com"))


def make_order(client, *, method="cod", wilaya=16, name="P", price="1000.00"):
    address = make_address(client.user, wilaya=wilaya)
    add_to_cart(client, make_product(name, price=price, stock=20))
    r = place(client, address, payment_method=method)
    assert r.status_code == 201, r.content
    return Order.objects.get(pk=r.json()["id"])


def err(response):
    return response.json()["error"]


# --- Appareils -----------------------------------------------------------------------


@pytest.mark.django_db
@pytest.mark.parametrize(
    "method,url",
    [("post", DEVICES), ("delete", DEVICES + "/abc"), ("get", INBOX),
     ("post", INBOX + "/1/read"), ("post", INBOX + "/read-all"),
     ("get", INBOX + "/unread-count")],
)
def test_client_endpoints_require_auth(api_client, method, url):
    assert getattr(api_client, method)(url, {}, format="json").status_code == 401


@pytest.mark.django_db
def test_register_device_created_and_updated(auth_client):
    r = auth_client.post(DEVICES, {"token": "tok1", "platform": "android"}, format="json")
    assert r.status_code == 201 and r.json() == {"token": "tok1", "platform": "android"}
    r = auth_client.post(DEVICES, {"token": "tok1", "platform": "ios"}, format="json")
    assert r.status_code == 201
    assert DeviceToken.objects.count() == 1
    assert DeviceToken.objects.get().platform == "ios"


@pytest.mark.django_db
def test_register_device_reassigns_token_to_current_user(auth_client, other):
    auth_client.post(DEVICES, {"token": "shared", "platform": "android"}, format="json")
    other.post(DEVICES, {"token": "shared", "platform": "android"}, format="json")
    assert DeviceToken.objects.get(token="shared").user == other.user


@pytest.mark.django_db
@pytest.mark.parametrize(
    "body",
    [{}, {"token": "x"}, {"platform": "android"}, {"token": "x", "platform": "symbian"},
     {"token": "", "platform": "ios"}, {"token": "t" * 513, "platform": "ios"}],
)
def test_register_device_validation(auth_client, body):
    r = auth_client.post(DEVICES, body, format="json")
    assert r.status_code == 400 and err(r)["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
def test_unregister_device_only_own_and_idempotent(auth_client, other):
    other.post(DEVICES, {"token": "proj:APA91b-xyz", "platform": "android"}, format="json")
    auth_client.post(DEVICES, {"token": "proj:mine", "platform": "android"}, format="json")
    # jeton d'un autre : 204 mais rien de supprime
    assert auth_client.delete(f"{DEVICES}/proj:APA91b-xyz").status_code == 204
    assert DeviceToken.objects.filter(token="proj:APA91b-xyz").exists()
    # le sien, contenant « : »
    assert auth_client.delete(f"{DEVICES}/proj:mine").status_code == 204
    assert not DeviceToken.objects.filter(token="proj:mine").exists()
    # idempotent
    assert auth_client.delete(f"{DEVICES}/proj:mine").status_code == 204


# --- Boite de reception --------------------------------------------------------------


def notif(user, title="T", **kw):
    kw.setdefault("type", "order")
    return Notification.objects.create(user=user, title=title, **kw)


@pytest.mark.django_db
def test_inbox_list_only_own_ordered_with_meta(auth_client, other):
    old = notif(auth_client.user, "old")
    new = notif(auth_client.user, "new")
    Notification.objects.filter(pk=old.pk).update(created_at=timezone.now() - timedelta(days=1))
    read = notif(auth_client.user, "read", read_at=timezone.now())
    Notification.objects.filter(pk=read.pk).update(created_at=timezone.now() - timedelta(days=2))
    notif(other.user, "not mine")
    body = auth_client.get(INBOX).json()
    assert [n["title"] for n in body["data"]] == ["new", "old", "read"]
    assert body["meta"]["total"] == 3 and body["meta"]["unread"] == 2
    assert {"page", "limit"} <= set(body["meta"])
    row = body["data"][0]
    assert row["id"] == new.pk and row["is_read"] is False and row["type"] == "order"
    assert body["data"][2]["is_read"] is True


@pytest.mark.django_db
def test_inbox_unread_filter(auth_client):
    notif(auth_client.user, "a")
    notif(auth_client.user, "b", read_at=timezone.now())
    body = auth_client.get(INBOX, {"unread": "true"}).json()
    assert [n["title"] for n in body["data"]] == ["a"]
    assert body["meta"]["unread"] == 1


@pytest.mark.django_db
def test_inbox_pagination(auth_client):
    for i in range(5):
        notif(auth_client.user, f"n{i}")
    body = auth_client.get(INBOX, {"limit": 2, "page": 3}).json()
    assert len(body["data"]) == 1 and body["meta"]["total"] == 5


@pytest.mark.django_db
def test_mark_read_and_404_for_other_user(auth_client, other):
    mine = notif(auth_client.user)
    theirs = notif(other.user)
    r = auth_client.post(f"{INBOX}/{mine.pk}/read")
    assert r.status_code == 200 and r.json()["is_read"] is True
    first = Notification.objects.get(pk=mine.pk).read_at
    auth_client.post(f"{INBOX}/{mine.pk}/read")  # idempotent
    assert Notification.objects.get(pk=mine.pk).read_at == first
    assert auth_client.post(f"{INBOX}/{theirs.pk}/read").status_code == 404
    assert Notification.objects.get(pk=theirs.pk).read_at is None
    assert auth_client.post(f"{INBOX}/99999/read").status_code == 404


@pytest.mark.django_db
def test_read_all_and_unread_count(auth_client, other):
    notif(auth_client.user)
    notif(auth_client.user)
    notif(auth_client.user, read_at=timezone.now())
    notif(other.user)
    assert auth_client.get(INBOX + "/unread-count").json() == {"unread": 2}
    assert auth_client.post(INBOX + "/read-all").json() == {"updated": 2}
    assert auth_client.get(INBOX + "/unread-count").json() == {"unread": 0}
    assert auth_client.post(INBOX + "/read-all").json() == {"updated": 0}
    assert Notification.objects.filter(user=other.user, read_at__isnull=True).count() == 1


# --- push_to_devices -----------------------------------------------------------------


@pytest.mark.django_db
def test_push_to_devices_removes_stale_and_counts(auth_client, fcm_connected):
    for t in ("good", "dead", "good2"):
        DeviceToken.objects.create(user=auth_client.user, token=t, platform="android")
    fcm_connected.stale.add("dead")
    sent = services.push_to_devices(["good", "dead", "good2"], title="T", body="B",
                                    data={"a": 1})
    assert sent == 2
    assert set(DeviceToken.objects.values_list("token", flat=True)) == {"good", "good2"}
    assert fcm_connected.sent()[0]["data"] == {"a": "1"}


@pytest.mark.django_db
def test_push_to_devices_without_fcm_returns_zero(auth_client):
    assert services.push_to_devices(["x"], title="T", body="B") == 0


@pytest.mark.django_db
def test_push_to_devices_unreachable_stops_and_keeps_tokens(auth_client, fcm_connected):
    DeviceToken.objects.create(user=auth_client.user, token="t1", platform="android")
    DeviceToken.objects.create(user=auth_client.user, token="t2", platform="android")
    fcm_connected.unreachable = True
    n_calls = len(fcm_connected.calls)
    assert services.push_to_devices(["t1", "t2"], title="T", body="B") == 0
    assert DeviceToken.objects.count() == 2
    assert len(fcm_connected.calls) - n_calls == 1  # arret au premier echec


# --- Transactionnel (unitaire) -------------------------------------------------------


@pytest.mark.django_db
def test_default_templates_seeded():
    push = NotificationTemplate.objects.filter(channel="push", is_active=True)
    assert push.count() == 9


@pytest.mark.django_db
def test_render_unknown_variable_left_untouched():
    assert services.render("Hi {client_name} {nope}", {"client_name": "Sara"}) == "Hi Sara {nope}"
    assert services.unknown_variables("{order_id} {x} {y}") == ["x", "y"]


def _set_template(trigger, channel="push", **kw):
    defaults = dict(title_fr="T {order_id}", message_fr="Bonjour {client_name}, {order_id}")
    defaults.update(kw)
    NotificationTemplate.objects.update_or_create(
        trigger=trigger, channel=channel, defaults=defaults
    )


@pytest.mark.django_db
def test_notify_order_event_renders_fr_and_creates_inbox(auth_client, fcm_connected,
                                                         django_capture_on_commit_callbacks):
    with django_capture_on_commit_callbacks(execute=True):
        order = make_order(auth_client)
    Notification.objects.all().delete()
    _set_template("confirmed", title_fr="Confirmée {order_id}",
                  message_fr="Merci {client_name} — {total} {inconnue}")
    DeviceToken.objects.create(user=auth_client.user, token="d1", platform="android")
    assert services.notify_order_event(order.pk, "confirmed") == 1
    n = Notification.objects.get()
    assert n.type == "order" and n.title == f"Confirmée {order.number}"
    assert n.body.startswith("Merci Amine") and "{inconnue}" in n.body and "DZD" in n.body
    assert n.data == {"type": "order", "order_id": str(order.pk)}
    sent = fcm_connected.sent()
    assert len(sent) == 1 and sent[0]["token"] == "d1"
    assert sent[0]["notification"]["title"] == n.title


@pytest.mark.django_db
def test_notify_order_event_english_and_fallback(auth_client):
    order = make_order(auth_client)
    Notification.objects.all().delete()
    UserPreferences.objects.update_or_create(user=auth_client.user, defaults={"language": "en"})
    _set_template("confirmed", title_fr="FR", message_fr="msg fr", title_en="EN",
                  message_en="msg en")
    services.notify_order_event(order.pk, "confirmed")
    n = Notification.objects.get()
    assert (n.title, n.body) == ("EN", "msg en")
    Notification.objects.all().delete()
    _set_template("confirmed", title_fr="FR", message_fr="msg fr", title_en="EN",
                  message_en="")
    services.notify_order_event(order.pk, "confirmed")
    n = Notification.objects.get()
    assert (n.title, n.body) == ("FR", "msg fr")


@pytest.mark.django_db
def test_notify_order_event_push_preference_and_no_fcm(auth_client, fcm_connected):
    order = make_order(auth_client)
    Notification.objects.all().delete()
    DeviceToken.objects.create(user=auth_client.user, token="d1", platform="android")
    UserPreferences.objects.update_or_create(user=auth_client.user,
                                             defaults={"notify_push": False})
    services.notify_order_event(order.pk, "confirmed")
    assert Notification.objects.count() == 1  # toujours dans l'historique
    assert fcm_connected.sent() == []


@pytest.mark.django_db
def test_notify_order_event_without_fcm_still_creates_inbox(auth_client):
    order = make_order(auth_client)
    Notification.objects.all().delete()
    assert services.notify_order_event(order.pk, "shipped") == 1
    assert Notification.objects.count() == 1


@pytest.mark.django_db
def test_notify_order_event_inactive_template_does_nothing(auth_client):
    order = make_order(auth_client)
    Notification.objects.all().delete()
    NotificationTemplate.objects.filter(trigger="confirmed").update(is_active=False)
    assert services.notify_order_event(order.pk, "confirmed") == 0
    assert Notification.objects.count() == 0


@pytest.mark.django_db
def test_notify_order_event_disabled_or_deleted_user(auth_client):
    order = make_order(auth_client)
    Notification.objects.all().delete()
    User.objects.filter(pk=auth_client.user.pk).update(is_active=False)
    assert services.notify_order_event(order.pk, "confirmed") == 0
    User.objects.filter(pk=auth_client.user.pk).update(is_active=True,
                                                       deleted_at=timezone.now())
    assert services.notify_order_event(order.pk, "confirmed") == 0
    assert Notification.objects.count() == 0


@pytest.mark.django_db
def test_notify_order_event_swallows_fcm_errors(auth_client, fcm_connected):
    order = make_order(auth_client)
    Notification.objects.all().delete()
    DeviceToken.objects.create(user=auth_client.user, token="d1", platform="android")
    fcm_connected.unreachable = True
    assert services.notify_order_event(order.pk, "confirmed") == 1
    assert Notification.objects.count() == 1


@pytest.mark.django_db
def test_notify_order_event_unknown_order_does_not_raise(db):
    import uuid

    assert services.notify_order_event(uuid.uuid4(), "confirmed") == 0


@pytest.mark.django_db
def test_sms_channel_conditions(auth_client, sms_connected):
    order = make_order(auth_client)
    Notification.objects.all().delete()
    NotificationTemplate.objects.filter(channel="push").update(is_active=False)
    _set_template("confirmed", channel="sms", title_fr="", message_fr="SMS {order_id}")
    n_calls = len(sms_connected.calls)
    # notify_sms False par defaut
    assert services.notify_order_event(order.pk, "confirmed") == 0
    assert len(sms_connected.calls) == n_calls
    UserPreferences.objects.update_or_create(user=auth_client.user,
                                             defaults={"notify_sms": True})
    assert services.notify_order_event(order.pk, "confirmed") == 1
    call = sms_connected.calls[-1]
    assert call[0] == "POST" and b"SMS+CMD-" in call[3]
    # pas de SMS ni d'inbox pour un SMS seul
    assert Notification.objects.count() == 0
    # modele SMS inactif
    NotificationTemplate.objects.filter(channel="sms").update(is_active=False)
    assert services.notify_order_event(order.pk, "confirmed") == 0


@pytest.mark.django_db
def test_sms_not_sent_without_provider(auth_client):
    order = make_order(auth_client)
    NotificationTemplate.objects.filter(channel="push").update(is_active=False)
    _set_template("confirmed", channel="sms", message_fr="SMS")
    UserPreferences.objects.update_or_create(user=auth_client.user,
                                             defaults={"notify_sms": True})
    assert services.notify_order_event(order.pk, "confirmed") == 0


# --- Integration reelle avec les commandes -------------------------------------------


@pytest.mark.django_db
def test_place_order_creates_received_notification(auth_client, django_capture_on_commit_callbacks):
    with django_capture_on_commit_callbacks(execute=True):
        order = make_order(auth_client)
    n = Notification.objects.get(user=auth_client.user)
    assert n.type == "order" and order.number in (n.title + n.body)
    assert n.data == {"type": "order", "order_id": str(order.pk)}


@pytest.mark.django_db
def test_no_notification_before_commit(auth_client):
    # sans capture des callbacks on_commit, rien ne part (pytest-django ne commit pas)
    make_order(auth_client)
    assert Notification.objects.count() == 0


@pytest.mark.django_db
def test_admin_confirm_creates_confirmed_notification(auth_client, admin_client,
                                                      django_capture_on_commit_callbacks):
    with django_capture_on_commit_callbacks(execute=True):
        order = make_order(auth_client)
    Notification.objects.all().delete()
    with django_capture_on_commit_callbacks(execute=True):
        r = admin_client.post(f"/api/admin/orders/{order.pk}/confirm")
    assert r.status_code == 200
    n = Notification.objects.get()
    expected = NotificationTemplate.objects.get(trigger="confirmed", channel="push")
    assert n.title == services.render(expected.title_fr, {"order_id": order.number})
    assert n.body == services.render(expected.message_fr, services.order_context(order))
    assert n.data["order_id"] == str(order.pk)


@pytest.mark.django_db
def test_status_change_and_cancel_notify(auth_client, admin_client,
                                         django_capture_on_commit_callbacks):
    with django_capture_on_commit_callbacks(execute=True):
        order = make_order(auth_client)
    _set_template("cancelled", title_fr="Annulée", message_fr="Motif : {reason}")
    Notification.objects.all().delete()
    with django_capture_on_commit_callbacks(execute=True):
        r = admin_client.post(f"/api/admin/orders/{order.pk}/cancel",
                              {"reason": "Rupture de stock"}, format="json")
    assert r.status_code == 200, r.content
    n = Notification.objects.get()
    assert n.title == "Annulée" and n.body == "Motif : Rupture de stock"
    # annulation par le client : libelle du motif + note
    with django_capture_on_commit_callbacks(execute=True):
        order2 = make_order(auth_client, name="Q")
    Notification.objects.all().delete()
    with django_capture_on_commit_callbacks(execute=True):
        r = auth_client.post(f"/api/orders/{order2.pk}/cancel",
                             {"reason": "changed_mind", "note": "Trop cher"}, format="json")
    assert r.status_code == 200, r.content
    assert Notification.objects.get().body == "Motif : J'ai changé d'avis — Trop cher"


@pytest.mark.django_db
def test_receipt_reject_and_approve_notify(auth_client, admin_client, _media_tmp,
                                           django_capture_on_commit_callbacks):
    with django_capture_on_commit_callbacks(execute=True):
        order = make_order(auth_client, method="bank_transfer")
    upload(auth_client, order)
    receipt = PaymentReceipt.objects.get()
    Notification.objects.all().delete()
    _set_template("receipt_rejected", title_fr="Reçu refusé", message_fr="Raison : {reason}")
    with django_capture_on_commit_callbacks(execute=True):
        r = admin_client.post(f"/api/admin/receipts/{receipt.pk}/reject",
                              {"reason": "Illisible"}, format="json")
    assert r.status_code == 200
    n = Notification.objects.get()
    assert n.title == "Reçu refusé" and n.body == "Raison : Illisible"


@pytest.mark.django_db
def test_receipt_approve_notifies(auth_client, admin_client, _media_tmp,
                                  django_capture_on_commit_callbacks):
    with django_capture_on_commit_callbacks(execute=True):
        order = make_order(auth_client, method="bank_transfer")
    upload(auth_client, order)
    receipt = PaymentReceipt.objects.get()
    Notification.objects.all().delete()
    _set_template("receipt_approved", title_fr="Reçu OK", message_fr="ok")
    with django_capture_on_commit_callbacks(execute=True):
        admin_client.post(f"/api/admin/receipts/{receipt.pk}/approve")
    assert Notification.objects.get().title == "Reçu OK"


@pytest.mark.django_db
def test_failed_status_change_sends_nothing(auth_client, admin_client,
                                            django_capture_on_commit_callbacks):
    with django_capture_on_commit_callbacks(execute=True):
        order = make_order(auth_client)
    Notification.objects.all().delete()
    with django_capture_on_commit_callbacks(execute=True):
        r = admin_client.post(f"/api/admin/orders/{order.pk}/status", {"status": "delivered"},
                              format="json")
    assert r.status_code >= 400
    assert Notification.objects.count() == 0


# --- Admin : acces -------------------------------------------------------------------


@pytest.mark.django_db
@pytest.mark.parametrize(
    "method,url",
    [("get", TPL), ("post", TPL), ("patch", TPL + "/1"), ("delete", TPL + "/1"),
     ("get", CAMP), ("post", CAMP), ("get", CAMP + "/1"), ("patch", CAMP + "/1"),
     ("delete", CAMP + "/1"), ("post", CAMP + "/1/send"), ("post", CAMP + "/1/cancel"),
     ("get", CAMP + "/1/preview-count"), ("get", CAMP + "/audience-count"),
     ("get", FCM_URL), ("patch", FCM_URL), ("delete", FCM_URL), ("post", FCM_URL + "/test"),
     ("get", SMS_URL), ("patch", SMS_URL), ("delete", SMS_URL), ("post", SMS_URL + "/test")],
)
def test_admin_endpoints_reject_anonymous_and_clients(api_client, auth_client, method, url):
    assert getattr(api_client, method)(url, {}, format="json").status_code == 401
    assert getattr(auth_client, method)(url, {}, format="json").status_code == 403


# --- Admin : modeles -----------------------------------------------------------------


@pytest.mark.django_db
def test_template_list_meta_and_filters(admin_client):
    body = admin_client.get(TPL).json()
    assert body["meta"]["total"] == 9
    assert body["meta"]["variables"] == ["order_id", "client_name", "tracking_number",
                                         "total", "reason"]
    assert {t["value"] for t in body["meta"]["triggers"]} >= {"received", "receipt_rejected"}
    assert admin_client.get(TPL, {"trigger": "shipped"}).json()["meta"]["total"] == 1
    assert admin_client.get(TPL, {"channel": "sms"}).json()["meta"]["total"] == 0
    NotificationTemplate.objects.filter(trigger="shipped").update(is_active=False)
    assert admin_client.get(TPL, {"is_active": "false"}).json()["meta"]["total"] == 1


@pytest.mark.django_db
def test_template_create_ok_audit_and_conflicts(admin_client):
    r = admin_client.post(TPL, {"trigger": "confirmed", "channel": "sms",
                                "message_fr": "Cmd {order_id} confirmée"}, format="json")
    assert r.status_code == 201, r.content
    body = r.json()
    assert body["channel"] == "sms" and body["updated_by"] == admin_client.user.email
    assert AuditLog.objects.filter(action="notification_template.create").count() == 1
    r = admin_client.post(TPL, {"trigger": "confirmed", "channel": "sms", "message_fr": "x"},
                          format="json")
    assert r.status_code == 409 and err(r)["code"] == "TEMPLATE_EXISTS"
    # doublon avec un modele push par defaut (canal par defaut = push)
    r = admin_client.post(TPL, {"trigger": "shipped", "message_fr": "x"}, format="json")
    assert r.status_code == 409 and err(r)["code"] == "TEMPLATE_EXISTS"


@pytest.mark.django_db
def test_template_create_validation(admin_client):
    base = {"trigger": "confirmed", "channel": "sms"}
    r = admin_client.post(TPL, {**base, "message_fr": "Bonjour {inconnue}"}, format="json")
    assert r.status_code == 400 and err(r)["code"] == "VALIDATION_ERROR"
    assert "message_fr" in err(r)["details"]
    r = admin_client.post(TPL, {**base, "message_fr": "ok", "title_en": "{zzz}"}, format="json")
    assert r.status_code == 400 and "title_en" in err(r)["details"]
    for msg in ("", "   "):
        r = admin_client.post(TPL, {**base, "message_fr": msg}, format="json")
        assert r.status_code == 400
    r = admin_client.post(TPL, {**base}, format="json")
    assert r.status_code == 400
    r = admin_client.post(TPL, {"trigger": "nope", "message_fr": "x"}, format="json")
    assert r.status_code == 400


@pytest.mark.django_db
def test_template_detail_patch_delete(admin_client):
    tpl = NotificationTemplate.objects.get(trigger="shipped")
    url = f"{TPL}/{tpl.pk}"
    assert admin_client.get(url).json()["trigger"] == "shipped"
    r = admin_client.patch(url, {"is_active": False, "trigger": "delivered",
                                 "channel": "sms", "message_fr": " Nouveau "}, format="json")
    assert r.status_code == 200
    tpl.refresh_from_db()
    assert (tpl.trigger, tpl.channel) == ("shipped", "push")  # inchange
    assert tpl.is_active is False and tpl.message_fr == "Nouveau"
    log = AuditLog.objects.get(action="notification_template.update")
    assert "is_active" in log.changes
    assert admin_client.patch(url, {"message_fr": "{bad}"}, format="json").status_code == 400
    assert admin_client.patch(url, {"message_fr": ""}, format="json").status_code == 400
    assert admin_client.delete(url).status_code == 204
    assert AuditLog.objects.filter(action="notification_template.delete").count() == 1
    assert admin_client.get(url).status_code == 404
    assert admin_client.delete(url).status_code == 404


@pytest.mark.django_db
def test_template_patch_no_change_no_audit(admin_client):
    tpl = NotificationTemplate.objects.get(trigger="shipped")
    admin_client.patch(f"{TPL}/{tpl.pk}", {"is_active": True}, format="json")
    assert not AuditLog.objects.filter(action="notification_template.update").exists()


# --- Admin : campagnes ---------------------------------------------------------------


def campaign_body(**kw):
    body = {"title": "Soldes", "body": "Jusqu'à -50 %", "audience": "all"}
    body.update(kw)
    return body


def future(days=1):
    return (timezone.now() + timedelta(days=days)).isoformat()


@pytest.mark.django_db
def test_campaign_create_draft_and_scheduled(admin_client):
    r = admin_client.post(CAMP, campaign_body(), format="json")
    assert r.status_code == 201, r.content
    assert r.json()["status"] == "draft" and r.json()["created_by"] == admin_client.user.email
    r = admin_client.post(CAMP, campaign_body(scheduled_at=future()), format="json")
    assert r.status_code == 201 and r.json()["status"] == "scheduled"
    assert AuditLog.objects.filter(action="campaign.create").count() == 2
    meta = admin_client.get(CAMP).json()["meta"]
    assert meta["total"] == 2
    assert meta["counts"] == {"draft": 1, "scheduled": 1, "sent": 0, "cancelled": 0}


@pytest.mark.django_db
def test_campaign_validation(admin_client):
    def post(**kw):
        return admin_client.post(CAMP, campaign_body(**kw), format="json")

    assert post(title="x" * 65).status_code == 201
    assert post(title="x" * 66).status_code == 400
    assert post(body="y" * 178).status_code == 201
    assert post(body="y" * 179).status_code == 400
    assert post(title="   ").status_code == 400
    assert post(body="").status_code == 400
    assert admin_client.post(CAMP, {}, format="json").status_code == 400
    r = post(scheduled_at=(timezone.now() - timedelta(minutes=1)).isoformat())
    assert r.status_code == 400 and "scheduled_at" in err(r)["details"]
    r = post(audience="by_wilaya")
    assert r.status_code == 400 and "wilayas" in err(r)["details"]
    r = post(audience="by_wilaya", wilayas=[])
    assert r.status_code == 400
    r = post(audience="by_category_interest")
    assert r.status_code == 400 and "categories" in err(r)["details"]
    assert post(audience="nope").status_code == 400
    r = post(audience="by_wilaya", wilayas=[31, 16, 16])
    assert r.status_code == 201 and r.json()["audience_params"] == {"wilayas": [16, 31]}
    r = post(audience="by_category_interest", categories=[3])
    assert r.json()["audience_params"] == {"categories": [3]}


@pytest.mark.django_db
def test_campaign_patch_delete_and_state_rules(admin_client):
    cid = admin_client.post(CAMP, campaign_body(), format="json").json()["id"]
    url = f"{CAMP}/{cid}"
    r = admin_client.patch(url, {"title": "Autre", "scheduled_at": future()}, format="json")
    assert r.status_code == 200 and r.json()["status"] == "scheduled"
    r = admin_client.patch(url, {"scheduled_at": None}, format="json")
    assert r.json()["status"] == "draft"
    assert AuditLog.objects.filter(action="campaign.update").count() == 2
    assert admin_client.get(url).json()["title"] == "Autre"
    assert admin_client.delete(url).status_code == 204
    assert admin_client.get(url).status_code == 404
    assert admin_client.patch(url, {"title": "x"}, format="json").status_code == 404
    assert admin_client.post(url + "/send").status_code == 404


@pytest.mark.django_db
def test_campaign_sent_and_cancelled_are_locked(admin_client):
    sent = PushCampaign.objects.create(title="s", body="b", status="sent")
    cancelled = PushCampaign.objects.create(title="c", body="b", status="cancelled")
    for c in (sent, cancelled):
        r = admin_client.patch(f"{CAMP}/{c.pk}", {"title": "x"}, format="json")
        assert r.status_code == 409 and err(r)["code"] == "CAMPAIGN_NOT_EDITABLE"
        r = admin_client.post(f"{CAMP}/{c.pk}/cancel")
        assert r.status_code == 409 and err(r)["code"] == "CAMPAIGN_NOT_EDITABLE"
        r = admin_client.post(f"{CAMP}/{c.pk}/send")
        assert r.status_code == 409
    assert admin_client.delete(f"{CAMP}/{sent.pk}").status_code == 409
    assert admin_client.delete(f"{CAMP}/{cancelled.pk}").status_code == 204


@pytest.mark.django_db
def test_campaign_cancel_scheduled(admin_client):
    cid = admin_client.post(CAMP, campaign_body(scheduled_at=future()), format="json").json()["id"]
    r = admin_client.post(f"{CAMP}/{cid}/cancel")
    assert r.status_code == 200 and r.json()["status"] == "cancelled"
    assert AuditLog.objects.filter(action="campaign.cancel").count() == 1


def customer_with_device(email, token=None, **kw):
    user = make_customer(email, **kw)
    if token:
        DeviceToken.objects.create(user=user, token=token, platform="android")
    return user


@pytest.mark.django_db
def test_campaign_send_creates_promo_notifications_and_pushes(admin_client, fcm_connected):
    a = customer_with_device("a@x.com", "ta")
    customer_with_device("b@x.com", "tb")
    customer_with_device("nodevice@x.com")
    fcm_connected.stale.add("tb")
    cid = admin_client.post(CAMP, campaign_body(), format="json").json()["id"]
    r = admin_client.post(f"{CAMP}/{cid}/send")
    assert r.status_code == 200, r.content
    body = r.json()
    assert body["status"] == "sent" and body["sent_at"]
    assert body["recipients_count"] == 3 and body["pushed_count"] == 1
    promos = Notification.objects.filter(type="promo")
    assert promos.count() == 3 and promos.filter(user=a, campaign_id=cid).exists()
    assert promos.first().data["campaign_id"] == cid
    assert not DeviceToken.objects.filter(token="tb").exists()
    assert AuditLog.objects.filter(action="campaign.send").count() == 1
    r = admin_client.post(f"{CAMP}/{cid}/send")
    assert r.status_code == 409 and err(r)["code"] == "CAMPAIGN_NOT_EDITABLE"
    assert Notification.objects.filter(type="promo").count() == 3


@pytest.mark.django_db
def test_campaign_send_without_fcm_pushed_zero(admin_client):
    customer_with_device("a@x.com", "ta")
    cid = admin_client.post(CAMP, campaign_body(), format="json").json()["id"]
    body = admin_client.post(f"{CAMP}/{cid}/send").json()
    assert body["recipients_count"] == 1 and body["pushed_count"] == 0
    assert Notification.objects.filter(type="promo").count() == 1


@pytest.mark.django_db
def test_campaign_preview_count(admin_client, fcm_connected):
    customer_with_device("a@x.com", "ta")
    customer_with_device("b@x.com")
    cid = admin_client.post(CAMP, campaign_body(), format="json").json()["id"]
    assert admin_client.get(f"{CAMP}/{cid}/preview-count").json() == {
        "recipients": 2, "devices": 1, "push_enabled": True}


@pytest.mark.django_db
def test_audience_count_endpoint(admin_client):
    customer_with_device("a@x.com", "ta")
    r = admin_client.get(CAMP + "/audience-count", {"audience": "all"})
    assert r.json() == {"recipients": 1, "devices": 1, "push_enabled": False}
    assert admin_client.get(CAMP + "/audience-count").status_code == 400
    assert admin_client.get(CAMP + "/audience-count", {"audience": "by_wilaya"}).status_code == 400
    r = admin_client.get(CAMP + "/audience-count",
                         {"audience": "by_wilaya", "wilayas": "16,31"})
    assert r.status_code == 200 and r.json()["recipients"] == 0
    r = admin_client.get(CAMP + "/audience-count",
                         {"audience": "all", "language": "en"})
    assert r.json()["recipients"] == 0
    assert admin_client.get(CAMP + "/audience-count",
                            {"audience": "by_category_interest"}).status_code == 400


# --- Segmentation --------------------------------------------------------------------


def emails(audience, params=None, language="all", **kw):
    return set(services.audience_users(audience, params, language, **kw)
               .values_list("email", flat=True))


@pytest.mark.django_db
def test_audience_all_excludes_staff_inactive_deleted_and_optout(admin_client):
    make_customer("ok@x.com")
    make_customer("inactive@x.com", is_active=False)
    make_customer("deleted@x.com", deleted_at=timezone.now())
    optout = make_customer("optout@x.com")
    UserPreferences.objects.create(user=optout, notify_push=False)
    optin = make_customer("optin@x.com")
    UserPreferences.objects.create(user=optin, notify_push=True)
    assert emails("all") == {"ok@x.com", "optin@x.com"}  # admin_client (staff) exclu


@pytest.mark.django_db
def test_audience_language():
    make_customer("nopref@x.com")
    fr = make_customer("fr@x.com")
    UserPreferences.objects.create(user=fr, language="fr")
    en = make_customer("en@x.com")
    UserPreferences.objects.create(user=en, language="en")
    assert emails("all", language="fr") == {"nopref@x.com", "fr@x.com"}
    assert emails("all", language="en") == {"en@x.com"}
    assert emails("all", language="all") == {"nopref@x.com", "fr@x.com", "en@x.com"}


@pytest.mark.django_db
def test_audience_by_wilaya_address_or_order(auth_client):
    via_addr = make_customer("addr@x.com")
    make_address(via_addr, wilaya=31)
    make_customer("none@x.com")
    order = make_order(auth_client, wilaya=16)  # commande wilaya 16 (adresse aussi)
    assert emails("by_wilaya", {"wilayas": [31]}) == {"addr@x.com"}
    assert emails("by_wilaya", {"wilayas": [16]}) == {auth_client.user.email}
    # via la commande seule : on retire l'adresse
    from apps.addresses.models import Address

    Address.objects.filter(user=auth_client.user).delete()
    Order.objects.filter(pk=order.pk).update(wilaya_code=16)
    assert emails("by_wilaya", {"wilayas": [16]}) == {auth_client.user.email}
    assert emails("by_wilaya", {"wilayas": [16, 31]}) == {auth_client.user.email, "addr@x.com"}
    assert emails("by_wilaya", {"wilayas": ["abc"]}) == set()


@pytest.mark.django_db
def test_audience_by_category_favorite_order_and_subcategories(auth_client):
    root = make_category("Homme")
    child = make_category("Chaussures", parent=root)
    other_cat = make_category("Femme")
    fav = make_customer("fav@x.com")
    Favorite.objects.create(user=fav, product=make_product("F", category=child))
    make_customer("nothing@x.com")
    stranger = make_customer("stranger@x.com")
    Favorite.objects.create(user=stranger, product=make_product("O", category=other_cat))
    # commande d'un produit de la sous-categorie
    address = make_address(auth_client.user)
    add_to_cart(auth_client, make_product("C", category=child, stock=9))
    assert place(auth_client, address).status_code == 201
    # sous-categories incluses quand on cible la racine
    assert emails("by_category_interest", {"categories": [root.pk]}) == {
        "fav@x.com", auth_client.user.email}
    assert emails("by_category_interest", {"categories": [child.pk]}) == {
        "fav@x.com", auth_client.user.email}
    assert emails("by_category_interest", {"categories": [other_cat.pk]}) == {"stranger@x.com"}


@pytest.mark.django_db
def test_audience_activity_and_new_segments():
    now = timezone.now()
    login_recent = make_customer("login@x.com", last_login=now - timedelta(days=5))
    login_old = make_customer("old@x.com", last_login=now - timedelta(days=90))
    session = make_customer("session@x.com", last_login=now - timedelta(days=90))
    never = make_customer("never@x.com")
    from apps.accounts.models import DeviceSession

    DeviceSession.objects.create(user=session, current_jti="j", expires_at=now + timedelta(days=1),
                                 last_seen_at=now - timedelta(days=2))
    User.objects.filter(pk=login_old.pk).update(created_at=now - timedelta(days=200))
    User.objects.filter(pk=session.pk).update(created_at=now - timedelta(days=200))
    User.objects.filter(pk=login_recent.pk).update(created_at=now - timedelta(days=200))
    User.objects.filter(pk=never.pk).update(created_at=now - timedelta(days=200))
    assert emails("active_30d") == {"login@x.com", "session@x.com"}
    assert emails("inactive_30d") == {"old@x.com", "never@x.com"}
    assert emails("new_30d") == set()
    User.objects.filter(pk=never.pk).update(created_at=now - timedelta(days=3))
    assert emails("new_30d") == {"never@x.com"}


# --- Campagnes programmees -----------------------------------------------------------


@pytest.mark.django_db
def test_send_due_campaigns_only_due_scheduled():
    make_customer("a@x.com")
    now = timezone.now()
    due = PushCampaign.objects.create(title="due", body="b", status="scheduled",
                                      scheduled_at=now - timedelta(minutes=1))
    later = PushCampaign.objects.create(title="later", body="b", status="scheduled",
                                        scheduled_at=now + timedelta(hours=1))
    draft = PushCampaign.objects.create(title="draft", body="b", status="draft")
    cancelled = PushCampaign.objects.create(title="c", body="b", status="cancelled",
                                            scheduled_at=now - timedelta(hours=1))
    assert services.send_due_campaigns() == 1
    for c, status in ((due, "sent"), (later, "scheduled"), (draft, "draft"),
                      (cancelled, "cancelled")):
        c.refresh_from_db()
        assert c.status == status
    assert due.recipients_count == 1
    assert services.send_due_campaigns() == 0


@pytest.mark.django_db
def test_send_scheduled_campaigns_command():
    make_customer("a@x.com")
    PushCampaign.objects.create(title="due", body="b", status="scheduled",
                                scheduled_at=timezone.now() - timedelta(minutes=1))
    out = StringIO()
    call_command("send_scheduled_campaigns", stdout=out)
    assert "1 campagne" in out.getvalue()
    assert PushCampaign.objects.get().status == "sent"
    out = StringIO()
    call_command("send_scheduled_campaigns", stdout=out)
    assert out.getvalue() == ""


# --- Integration FCM -----------------------------------------------------------------


@pytest.mark.django_db
def test_fcm_status_disconnected(admin_client):
    body = admin_client.get(FCM_URL).json()
    assert body["provider"] == "fcm" and body["is_connected"] is False
    assert body["project_id"] == "" and "private_key" not in json.dumps(body)


@pytest.mark.django_db
def test_fcm_connect_never_leaks_private_key_and_encrypts(admin_client, fcm_transport):
    account = service_account("proj-1")
    r = admin_client.patch(FCM_URL, {"service_account": json.dumps(account)}, format="json")
    assert r.status_code == 200, r.content
    body = r.json()
    assert body["is_connected"] is True and body["project_id"] == "proj-1"
    assert body["client_email"] == "a@p.iam"
    assert "private_key" not in r.content.decode() and "BEGIN PRIVATE" not in r.content.decode()
    row = IntegrationSettings.objects.get(provider="fcm")
    assert "BEGIN PRIVATE" not in row.encrypted_credentials
    assert "proj-1" not in row.encrypted_credentials
    log = AuditLog.objects.get(action="integration.connect")
    assert "BEGIN PRIVATE" not in json.dumps(log.changes)
    assert "BEGIN PRIVATE" not in admin_client.get(FCM_URL).content.decode()
    # la requete OAuth est bien signee et envoyee a Google
    method, url, _, sent_body = fcm_transport.calls[0]
    assert url == fcm.DEFAULT_TOKEN_URI and b"assertion=" in sent_body


@pytest.mark.django_db
@pytest.mark.parametrize(
    "raw",
    ["not json", "[]", json.dumps({"type": "service_account", "project_id": "p"}),
     json.dumps({"type": "other", "project_id": "p", "private_key": "x", "client_email": "e"}),
     json.dumps({"type": "service_account", "project_id": "p", "private_key": "garbage",
                 "client_email": "e"})],
)
def test_fcm_connect_invalid_json_400(admin_client, fcm_transport, raw):
    r = admin_client.patch(FCM_URL, {"service_account": raw}, format="json")
    assert r.status_code == 400 and err(r)["code"] == "VALIDATION_ERROR"
    assert "service_account" in err(r)["details"]
    assert fcm_transport.calls == []
    assert not IntegrationSettings.objects.filter(provider="fcm", is_connected=True).exists()


@pytest.mark.django_db
def test_fcm_connect_missing_field_400(admin_client):
    assert admin_client.patch(FCM_URL, {}, format="json").status_code == 400


@pytest.mark.django_db
@pytest.mark.parametrize("status_code", [400, 401])
def test_fcm_connect_rejected_credentials_422(admin_client, fcm_transport, status_code):
    fcm_transport.oauth_status = status_code
    r = admin_client.patch(FCM_URL, {"service_account": json.dumps(service_account())},
                           format="json")
    assert r.status_code == 422 and err(r)["code"] == "INVALID_CREDENTIALS"
    assert not IntegrationSettings.objects.filter(provider="fcm", is_connected=True).exists()


@pytest.mark.django_db
def test_fcm_connect_network_502(admin_client, fcm_transport):
    fcm_transport.unreachable = True
    r = admin_client.patch(FCM_URL, {"service_account": json.dumps(service_account())},
                           format="json")
    assert r.status_code == 502 and err(r)["code"] == "INTEGRATION_UNAVAILABLE"


@pytest.mark.django_db
def test_fcm_test_and_disconnect(admin_client, fcm_connected):
    r = admin_client.post(FCM_URL + "/test")
    assert r.status_code == 200 and r.json()["ok"] is True
    assert IntegrationSettings.objects.get(provider="fcm").last_error == ""
    fcm_connected.oauth_status = 401
    r = admin_client.post(FCM_URL + "/test")
    assert r.status_code == 422 and err(r)["code"] == "INVALID_CREDENTIALS"
    assert IntegrationSettings.objects.get(provider="fcm").last_error
    r = admin_client.delete(FCM_URL)
    assert r.status_code == 200 and r.json()["is_connected"] is False
    row = IntegrationSettings.objects.get(provider="fcm")
    assert row.encrypted_credentials == ""
    assert AuditLog.objects.filter(action="integration.disconnect").count() == 1
    assert services.fcm_client() is None


@pytest.mark.django_db
def test_fcm_test_not_configured_422(admin_client):
    r = admin_client.post(FCM_URL + "/test")
    assert r.status_code == 422 and err(r)["code"] == "INTEGRATION_NOT_CONFIGURED"


@pytest.mark.django_db
def test_fcm_send_payload_shape(fcm_connected):
    client = services.fcm_client()
    assert client.send("tok", title="T", body="B", data={"n": 1}) == "m1"
    call = fcm_connected.calls[-1]
    assert call[1] == "https://fcm.googleapis.com/v1/projects/p/messages:send"
    assert call[2]["Authorization"] == "Bearer at"


# --- Integration SMS -----------------------------------------------------------------


@pytest.mark.django_db
def test_sms_status_disconnected_lists_providers(admin_client):
    body = admin_client.get(SMS_URL).json()
    assert body["is_connected"] is False
    assert [p["code"] for p in body["providers"]] == ["twilio"]
    assert body["providers"][0]["fields"] == ["account_sid", "auth_token", "sender"]


@pytest.mark.django_db
def test_sms_connect_masks_token(admin_client, sms_transport):
    r = admin_client.patch(SMS_URL, {"provider": "twilio", "account_sid": "AC1",
                                     "auth_token": "TOK-SECRET-1234", "sender": "Lajouzi"},
                           format="json")
    assert r.status_code == 200, r.content
    body = r.json()
    assert body["is_connected"] is True and body["sms_provider"] == "twilio"
    assert body["credentials"]["account_sid"] == "AC1"
    assert body["credentials"]["auth_token"] != "TOK-SECRET-1234"
    assert "TOK-SECRET-1234" not in r.content.decode()
    row = IntegrationSettings.objects.get(provider="sms")
    assert "TOK-SECRET" not in row.encrypted_credentials
    assert "TOK-SECRET" not in json.dumps(AuditLog.objects.get(action="integration.connect").changes)


@pytest.mark.django_db
@pytest.mark.parametrize(
    "body",
    [{}, {"provider": "mobilis", "account_sid": "a", "auth_token": "b", "sender": "c"},
     {"provider": "twilio", "auth_token": "b", "sender": "c"},
     {"provider": "twilio", "account_sid": "a", "auth_token": "  ", "sender": "c"},
     {"provider": "twilio", "account_sid": "a", "auth_token": "b"}],
)
def test_sms_connect_validation(admin_client, sms_transport, body):
    r = admin_client.patch(SMS_URL, body, format="json")
    assert r.status_code == 400 and err(r)["code"] == "VALIDATION_ERROR"
    assert sms_transport.calls == []


@pytest.mark.django_db
def test_sms_connect_errors_and_test(admin_client, sms_transport):
    body = {"provider": "twilio", "account_sid": "AC1", "auth_token": "t", "sender": "L"}
    sms_transport.status = 401
    r = admin_client.patch(SMS_URL, body, format="json")
    assert r.status_code == 422 and err(r)["code"] == "INVALID_CREDENTIALS"
    sms_transport.status = 200
    sms_transport.unreachable = True
    r = admin_client.patch(SMS_URL, body, format="json")
    assert r.status_code == 502 and err(r)["code"] == "INTEGRATION_UNAVAILABLE"
    sms_transport.unreachable = False
    assert admin_client.patch(SMS_URL, body, format="json").status_code == 200
    assert admin_client.post(SMS_URL + "/test").json()["ok"] is True
    assert admin_client.delete(SMS_URL).json()["is_connected"] is False
    r = admin_client.post(SMS_URL + "/test")
    assert r.status_code == 422 and err(r)["code"] == "INTEGRATION_NOT_CONFIGURED"


@pytest.mark.django_db
def test_build_provider_incomplete_returns_none():
    assert sms.build_provider({}) is None
    assert sms.build_provider({"provider": "twilio", "account_sid": "a"}) is None
    assert sms.build_provider({"provider": "twilio", "account_sid": "a", "auth_token": "b",
                               "sender": "c"}).code == "twilio"


# --- Suppression de compte -----------------------------------------------------------


@pytest.mark.django_db
def test_delete_account_removes_devices_and_notifications():
    user = make_customer("bye@x.com")
    keep = make_customer("stay@x.com")
    DeviceToken.objects.create(user=user, token="t1", platform="android")
    DeviceToken.objects.create(user=keep, token="t2", platform="android")
    notif(user)
    notif(keep)
    client = client_for(user)
    r = client.delete("/api/users/me", {"password": "motdepasse123"}, format="json")
    assert r.status_code == 204, r.content
    assert not DeviceToken.objects.filter(user=user).exists()
    assert not Notification.objects.filter(user=user).exists()
    assert DeviceToken.objects.filter(user=keep).count() == 1
    assert Notification.objects.filter(user=keep).count() == 1
