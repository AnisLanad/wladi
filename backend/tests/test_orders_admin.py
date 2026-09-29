"""Tests du Module 7 — API admin : commandes, validations de recus, Settings > Payment."""
import uuid
from datetime import timedelta

import pytest
from django.core.files.uploadedfile import SimpleUploadedFile
from django.utils import timezone

from apps.backoffice.models import AuditLog
from apps.orders.models import Order, PaymentReceipt, PaymentSettings
from apps.shipping import services as shipping_services
from apps.shipping.models import Wilaya
from tests.test_catalog import make_product
from tests.test_orders import (  # noqa: F401  (fixtures reutilisees)
    JPEG,
    PDF,
    PNG,
    _media_tmp,
    add_to_cart,
    err,
    make_address,
    other_client,
    place,
    upload,
)

ORDERS = "/api/admin/orders"


def make_order(client, *, method="cod", wilaya=16, name="P", price="1000.00", qty=1):
    address = make_address(client.user, wilaya=wilaya)
    add_to_cart(client, make_product(name, price=price, stock=20), quantity=qty)
    r = place(client, address, payment_method=method)
    assert r.status_code == 201, r.content
    return Order.objects.get(pk=r.json()["id"])


@pytest.fixture
def shop(auth_client):
    return auth_client


class FakeYalidine:
    def __init__(self, tracking="yal-123456"):
        self.tracking = tracking
        self.payloads = []

    def create_parcel(self, payload):
        self.payloads.append(payload)
        return {"tracking": self.tracking}


# --- Permissions ------------------------------------------------------------------


@pytest.mark.django_db
@pytest.mark.parametrize(
    "method,path",
    [
        ("get", ORDERS),
        ("get", f"{ORDERS}/{uuid.uuid4()}"),
        ("post", f"{ORDERS}/{uuid.uuid4()}/confirm"),
        ("post", f"{ORDERS}/{uuid.uuid4()}/cancel"),
        ("post", f"{ORDERS}/{uuid.uuid4()}/status"),
        ("post", f"{ORDERS}/{uuid.uuid4()}/ship"),
        ("get", f"{ORDERS}/{uuid.uuid4()}/receipt.pdf"),
        ("get", "/api/admin/receipts"),
        ("post", "/api/admin/receipts/1/approve"),
        ("post", "/api/admin/receipts/1/reject"),
        ("get", "/api/admin/receipts/1/file"),
        ("get", "/api/admin/settings/payment"),
        ("patch", "/api/admin/settings/payment"),
    ],
)
def test_admin_routes_forbidden_for_non_admin_unauthorized_for_anon(
    api_client, auth_client, method, path
):
    assert getattr(auth_client, method)(path, {}, format="json").status_code == 403
    assert getattr(api_client, method)(path, {}, format="json").status_code == 401


# --- Liste ------------------------------------------------------------------------


@pytest.mark.django_db
def test_list_tabs_and_counts(shop, admin_client):
    o1 = make_order(shop, name="A")
    o2 = make_order(shop, name="B")
    o3 = make_order(shop, name="C")
    o4 = make_order(shop, name="D")
    Order.objects.filter(pk=o2.pk).update(status="confirmed")
    Order.objects.filter(pk=o3.pk).update(status="delivered")
    Order.objects.filter(pk=o4.pk).update(status="cancelled")
    body = admin_client.get(ORDERS).json()
    assert body["meta"]["total"] == 4
    assert body["meta"]["counts"] == {
        "all": 4, "to_confirm": 1, "confirmed": 1, "delivered": 1, "cancelled": 1
    }
    for tab, expected in [("to_confirm", o1), ("confirmed", o2), ("delivered", o3),
                          ("cancelled", o4)]:
        data = admin_client.get(ORDERS, {"tab": tab}).json()["data"]
        assert [r["id"] for r in data] == [str(expected.pk)]
    # « confirmed » regroupe preparing / shipped / out_for_delivery
    Order.objects.filter(pk=o1.pk).update(status="shipped")
    assert admin_client.get(ORDERS, {"tab": "confirmed"}).json()["meta"]["total"] == 2
    assert admin_client.get(ORDERS, {"tab": "all"}).json()["meta"]["total"] == 4


@pytest.mark.django_db
def test_list_row_shape(shop, admin_client):
    order = make_order(shop)
    row = admin_client.get(ORDERS).json()["data"][0]
    assert row["number"] == order.number and row["customer_name"] == "Amine Benali"
    assert row["wilaya"] and row["wilaya_code"] == 16
    assert row["total"] == "1600.00" and row["customer_email"] == shop.user.email


@pytest.mark.django_db
def test_list_search_and_filters(shop, admin_client):
    a = make_order(shop, name="A", wilaya=16)
    b = make_order(shop, name="B", method="bank_transfer", wilaya=31)
    ids = lambda **p: {r["id"] for r in admin_client.get(ORDERS, p).json()["data"]}  # noqa: E731
    assert ids(q=a.number) == {str(a.pk)}
    assert ids(q="benali") == {str(a.pk), str(b.pk)}
    assert ids(q="0550 12 34 56") == {str(a.pk), str(b.pk)}
    assert ids(q="zzzz") == set()
    assert ids(wilaya="31") == {str(b.pk)}
    assert ids(payment_method="cod") == {str(a.pk)}
    assert ids(payment_method="bank_transfer") == {str(b.pk)}
    assert ids(payment_status="pending") == {str(a.pk), str(b.pk)}
    today = timezone.localdate().isoformat()
    assert ids(date_from=today, date_to=today) == {str(a.pk), str(b.pk)}
    tomorrow = (timezone.localdate() + timedelta(days=1)).isoformat()
    assert ids(date_from=tomorrow) == set()
    Order.objects.filter(pk=a.pk).update(status="confirmed")
    assert ids(status="confirmed") == {str(a.pk)}


@pytest.mark.django_db
def test_list_sort(shop, admin_client):
    a = make_order(shop, name="A", price="1000.00")
    b = make_order(shop, name="B", price="3000.00")
    c = make_order(shop, name="C", price="2000.00")
    order = lambda s: [r["id"] for r in admin_client.get(ORDERS, {"sort": s}).json()["data"]]  # noqa: E731
    assert order("total") == [str(a.pk), str(c.pk), str(b.pk)]
    assert order("-total") == [str(b.pk), str(c.pk), str(a.pk)]
    # tri inconnu : retombe sur -created_at sans erreur
    assert order("bogus")[0] == str(c.pk)


@pytest.mark.django_db
def test_list_export_csv(shop, admin_client):
    order = make_order(shop)
    r = admin_client.get(ORDERS, {"export": "csv"})
    assert r.status_code == 200
    assert r["Content-Type"].startswith("text/csv")
    text = b"".join(r.streaming_content).decode("utf-8-sig")
    assert "N° commande" in text.splitlines()[0]
    assert order.number in text and "1600.00" in text


# --- Detail -----------------------------------------------------------------------


@pytest.mark.django_db
def test_detail_content(shop, admin_client):
    order = make_order(shop, method="bank_transfer")
    r = admin_client.get(f"{ORDERS}/{order.pk}")
    assert r.status_code == 200
    d = r.json()
    assert d["customer"]["email"] == shop.user.email
    assert d["customer"]["orders"] == 1 and d["customer"]["delivered"] == 0
    assert d["history"][0]["status"] == "received"
    assert d["actions"]["confirm"] is True and d["actions"]["cancel"] is True
    assert d["items"][0]["name"] == "P"
    assert len(d["timeline"]) == 6
    assert d["receipt"] is None and d["receipts"] == []
    assert admin_client.get(f"{ORDERS}/{uuid.uuid4()}").status_code == 404


# --- Confirm / status / cancel ----------------------------------------------------


@pytest.mark.django_db
def test_confirm_then_confirm_again(shop, admin_client):
    order = make_order(shop)
    r = admin_client.post(f"{ORDERS}/{order.pk}/confirm")
    assert r.status_code == 200 and r.json()["status"] == "confirmed"
    order.refresh_from_db()
    assert order.confirmed_at is not None
    h = order.history.last()
    assert h.status == "confirmed" and h.changed_by == admin_client.user
    r = admin_client.post(f"{ORDERS}/{order.pk}/confirm")
    assert r.status_code == 409 and err(r)["code"] == "INVALID_TRANSITION"
    assert AuditLog.objects.filter(action="order.status.confirmed").count() == 1
    assert admin_client.post(f"{ORDERS}/{uuid.uuid4()}/confirm").status_code == 404


@pytest.mark.django_db
def test_status_endpoint_transitions(shop, admin_client):
    order = make_order(shop)
    url = f"{ORDERS}/{order.pk}/status"
    r = admin_client.post(url, {"status": "preparing"}, format="json")
    assert r.status_code == 422 and err(r)["code"] == "INVALID_TRANSITION"
    assert admin_client.post(url, {"status": "cancelled"}, format="json").status_code == 400
    assert admin_client.post(url, {}, format="json").status_code == 400
    assert admin_client.post(url, {"status": "nope"}, format="json").status_code == 400
    r = admin_client.post(url, {"status": "confirmed", "note": "Appel OK"}, format="json")
    assert r.status_code == 200
    assert r.json()["history"][-1]["note"] == "Appel OK"
    for target in ("preparing", "shipped", "out_for_delivery", "delivered"):
        r = admin_client.post(url, {"status": target}, format="json")
        assert r.status_code == 200, r.content
    body = r.json()
    assert body["payment_status"] == "paid" and body["status"] == "delivered"
    assert body["actions"]["next_statuses"] == [] and body["actions"]["cancel"] is False


@pytest.mark.django_db
def test_status_preparing_blocked_for_unapproved_bank_transfer(shop, admin_client):
    order = make_order(shop, method="bank_transfer")
    url = f"{ORDERS}/{order.pk}/status"
    admin_client.post(f"{ORDERS}/{order.pk}/confirm")
    r = admin_client.post(url, {"status": "preparing"}, format="json")
    assert r.status_code == 422 and err(r)["code"] == "PAYMENT_NOT_VALIDATED"
    detail = admin_client.get(f"{ORDERS}/{order.pk}").json()
    assert detail["actions"]["payment_blocked"] is True
    upload(shop, order)
    receipt = PaymentReceipt.objects.get()
    admin_client.post(f"/api/admin/receipts/{receipt.pk}/approve")
    assert admin_client.post(url, {"status": "preparing"}, format="json").status_code == 200


@pytest.mark.django_db
def test_admin_cancel_requires_reason_and_restores_stock(shop, admin_client):
    order = make_order(shop, qty=3)
    product = order.items.get().product
    product.refresh_from_db()
    assert product.stock == 17
    url = f"{ORDERS}/{order.pk}/cancel"
    assert admin_client.post(url, {}, format="json").status_code == 400
    assert admin_client.post(url, {"reason": "  "}, format="json").status_code == 400
    r = admin_client.post(url, {"reason": "Client injoignable"}, format="json")
    assert r.status_code == 200
    b = r.json()
    assert b["status"] == "cancelled" and b["cancelled_by"] == "admin"
    assert b["cancel_note"] == "Client injoignable"
    product.refresh_from_db()
    assert product.stock == 20
    assert AuditLog.objects.filter(action="order.cancel").exists()
    assert admin_client.post(url, {"reason": "x"}, format="json").status_code == 409


@pytest.mark.django_db
def test_admin_cancel_allowed_until_preparing_only(shop, admin_client):
    order = make_order(shop)
    Order.objects.filter(pk=order.pk).update(status="preparing")
    r = admin_client.post(f"{ORDERS}/{order.pk}/cancel", {"reason": "rupture"}, format="json")
    assert r.status_code == 200
    order2 = make_order(shop, name="Z")
    Order.objects.filter(pk=order2.pk).update(status="shipped")
    r = admin_client.post(f"{ORDERS}/{order2.pk}/cancel", {"reason": "x"}, format="json")
    assert r.status_code == 422 and err(r)["code"] == "ORDER_NOT_CANCELLABLE"


@pytest.mark.django_db
def test_admin_cancel_rejects_pending_receipt(shop, admin_client):
    order = make_order(shop, method="bank_transfer")
    upload(shop, order)
    r = admin_client.post(f"{ORDERS}/{order.pk}/cancel", {"reason": "doublon"}, format="json")
    assert r.status_code == 200
    receipt = PaymentReceipt.objects.get()
    assert receipt.status == "rejected" and receipt.rejection_reason == "Commande annulée."
    assert admin_client.get("/api/admin/receipts", {"tab": "to_confirm"}).json()["data"] == []
    # Le reçu ne peut plus etre traite
    r = admin_client.post(f"/api/admin/receipts/{receipt.pk}/approve")
    assert r.status_code == 409 and err(r)["code"] == "RECEIPT_ALREADY_PROCESSED"


# --- Ship -------------------------------------------------------------------------


def to_preparing(order):
    Order.objects.filter(pk=order.pk).update(status="preparing")


@pytest.mark.django_db
def test_ship_with_manual_tracking(shop, admin_client):
    order = make_order(shop)
    to_preparing(order)
    r = admin_client.post(f"{ORDERS}/{order.pk}/ship", {"tracking_number": "  MAN-1 "},
                          format="json")
    assert r.status_code == 200, r.content
    assert r.json()["status"] == "shipped" and r.json()["tracking_number"] == "MAN-1"
    order.refresh_from_db()
    assert order.shipped_at is not None
    assert order.history.last().note == "Suivi MAN-1"


@pytest.mark.django_db
def test_ship_without_tracking_and_yalidine_disconnected(shop, admin_client):
    order = make_order(shop)
    to_preparing(order)
    r = admin_client.post(f"{ORDERS}/{order.pk}/ship", {}, format="json")
    assert r.status_code == 422 and err(r)["code"] == "INTEGRATION_NOT_CONFIGURED"
    order.refresh_from_db()
    assert order.status == "preparing" and order.tracking_number == ""


@pytest.mark.django_db
def test_ship_with_fake_yalidine_client(shop, admin_client, monkeypatch):
    fake = FakeYalidine("yal-777")
    monkeypatch.setattr(shipping_services, "yalidine_client", lambda *a, **k: fake)
    order = make_order(shop, price="2000.00")
    to_preparing(order)
    r = admin_client.post(f"{ORDERS}/{order.pk}/ship", {}, format="json")
    assert r.status_code == 200, r.content
    assert r.json()["tracking_number"] == "yal-777" and r.json()["status"] == "shipped"
    payload = fake.payloads[0]
    assert payload["order_id"] == order.number
    assert payload["price"] == 2600  # COD : total a encaisser
    assert payload["firstname"] == "Amine" and payload["is_stopdesk"] is False
    assert payload["contact_phone"] == "0550123456"


@pytest.mark.django_db
def test_ship_yalidine_bank_transfer_collects_zero(shop, admin_client, monkeypatch):
    fake = FakeYalidine()
    monkeypatch.setattr(shipping_services, "yalidine_client", lambda *a, **k: fake)
    order = make_order(shop, method="bank_transfer")
    to_preparing(order)
    admin_client.post(f"{ORDERS}/{order.pk}/ship", {}, format="json")
    assert fake.payloads[0]["price"] == 0


@pytest.mark.django_db
def test_ship_yalidine_error_leaves_order_untouched(shop, admin_client, monkeypatch):
    from apps.shipping.yalidine import YalidineError

    class Failing:
        def create_parcel(self, payload):
            raise YalidineError("adresse invalide", status=400)

    monkeypatch.setattr(shipping_services, "yalidine_client", lambda *a, **k: Failing())
    order = make_order(shop)
    to_preparing(order)
    r = admin_client.post(f"{ORDERS}/{order.pk}/ship", {}, format="json")
    assert r.status_code == 422 and err(r)["code"] == "PARCEL_REJECTED"
    order.refresh_from_db()
    assert order.status == "preparing" and order.tracking_number == ""


@pytest.mark.django_db
def test_ship_invalid_states(shop, admin_client):
    order = make_order(shop)  # received
    r = admin_client.post(f"{ORDERS}/{order.pk}/ship", {"tracking_number": "X"}, format="json")
    assert r.status_code == 422 and err(r)["code"] == "INVALID_TRANSITION"
    order.refresh_from_db()
    assert order.tracking_number == ""
    long = admin_client.post(f"{ORDERS}/{order.pk}/ship", {"tracking_number": "x" * 65},
                             format="json")
    assert long.status_code == 400


# --- PDF --------------------------------------------------------------------------


@pytest.mark.django_db
def test_order_pdf(shop, admin_client):
    order = make_order(shop)
    r = admin_client.get(f"{ORDERS}/{order.pk}/receipt.pdf")
    assert r.status_code == 200
    assert r["Content-Type"] == "application/pdf"
    assert r.content.startswith(b"%PDF")
    assert order.number in r["Content-Disposition"]
    assert admin_client.get(f"{ORDERS}/{uuid.uuid4()}/receipt.pdf").status_code == 404


# --- Recus (admin) ---------------------------------------------------------------


@pytest.mark.django_db
def test_receipts_list_tabs_counts(shop, admin_client):
    o1 = make_order(shop, method="bank_transfer", name="A")
    o2 = make_order(shop, method="bank_transfer", name="B")
    o3 = make_order(shop, method="bank_transfer", name="C")
    for o in (o1, o2, o3):
        upload(shop, o)
    r_by_order = {r.order_id: r for r in PaymentReceipt.objects.all()}
    admin_client.post(f"/api/admin/receipts/{r_by_order[o2.pk].pk}/approve")
    admin_client.post(f"/api/admin/receipts/{r_by_order[o3.pk].pk}/reject",
                      {"reason": "flou"}, format="json")
    body = admin_client.get("/api/admin/receipts").json()
    assert body["meta"]["counts"] == {"all": 3, "to_confirm": 1, "confirmed": 1, "rejected": 1}
    tab = lambda t: admin_client.get("/api/admin/receipts", {"tab": t}).json()["data"]  # noqa: E731
    assert [r["order"]["id"] for r in tab("to_confirm")] == [str(o1.pk)]
    assert [r["order"]["id"] for r in tab("confirmed")] == [str(o2.pk)]
    assert tab("rejected")[0]["rejection_reason"] == "flou"
    row = tab("to_confirm")[0]
    assert row["status"] == "pending" and row["order"]["number"] == o1.number
    assert row["file_url"].endswith(f"/api/admin/receipts/{row['id']}/file")
    q = admin_client.get("/api/admin/receipts", {"q": o2.number}).json()["data"]
    assert [r["order"]["id"] for r in q] == [str(o2.pk)]


@pytest.mark.django_db
def test_receipts_export_csv(shop, admin_client):
    order = make_order(shop, method="bank_transfer")
    upload(shop, order)
    r = admin_client.get("/api/admin/receipts", {"export": "csv"})
    assert r.status_code == 200 and order.number in b"".join(r.streaming_content).decode("utf-8-sig")


@pytest.mark.django_db
def test_approve_reject_rules(shop, admin_client):
    order = make_order(shop, method="bank_transfer")
    upload(shop, order)
    receipt = PaymentReceipt.objects.get()
    rejected = f"/api/admin/receipts/{receipt.pk}/reject"
    assert admin_client.post(rejected, {}, format="json").status_code == 400
    assert admin_client.post(rejected, {"reason": "   "}, format="json").status_code == 400
    assert admin_client.post(rejected, {"reason": "x" * 301}, format="json").status_code == 400
    receipt.refresh_from_db()
    assert receipt.status == "pending"
    r = admin_client.post(f"/api/admin/receipts/{receipt.pk}/approve")
    assert r.status_code == 200 and r.json()["validated_by"] == admin_client.user.email
    assert AuditLog.objects.filter(action="receipt.approve").count() == 1
    r = admin_client.post(f"/api/admin/receipts/{receipt.pk}/approve")
    assert r.status_code == 409 and err(r)["code"] == "RECEIPT_ALREADY_PROCESSED"
    r = admin_client.post(rejected, {"reason": "trop tard"}, format="json")
    assert r.status_code == 409
    assert admin_client.post("/api/admin/receipts/99999/approve").status_code == 404
    assert admin_client.post("/api/admin/receipts/99999/reject", {"reason": "x"},
                             format="json").status_code == 404


@pytest.mark.django_db
def test_reject_records_reason_and_audit(shop, admin_client):
    order = make_order(shop, method="bank_transfer")
    upload(shop, order)
    receipt = PaymentReceipt.objects.get()
    r = admin_client.post(f"/api/admin/receipts/{receipt.pk}/reject", {"reason": "Illisible"},
                          format="json")
    assert r.status_code == 200 and r.json()["status"] == "rejected"
    order.refresh_from_db()
    assert order.payment_status == "rejected"
    log = AuditLog.objects.get(action="receipt.reject")
    assert log.changes == {"reason": "Illisible"}


@pytest.mark.django_db
def test_admin_receipt_file(shop, admin_client):
    order = make_order(shop, method="bank_transfer")
    assert admin_client.get("/api/admin/receipts/1/file").status_code == 404
    r = shop.post(
        f"/api/orders/{order.pk}/receipt",
        {"file": SimpleUploadedFile("a.pdf", PDF, content_type="application/pdf")},
        format="multipart",
    )
    assert r.status_code == 201
    receipt = PaymentReceipt.objects.get()
    r = admin_client.get(f"/api/admin/receipts/{receipt.pk}/file")
    assert r.status_code == 200 and r["Content-Type"] == "application/pdf"
    assert b"".join(r.streaming_content).startswith(b"%PDF")
    assert r["Cache-Control"] == "private, no-store"
    assert receipt.file.name.startswith("receipts/")


# --- Settings > Payment -----------------------------------------------------------

PAY = "/api/admin/settings/payment"


@pytest.mark.django_db
def test_payment_settings_get_defaults(admin_client):
    r = admin_client.get(PAY)
    assert r.status_code == 200
    body = r.json()
    assert body["cod_enabled"] is True and body["bank_transfer_enabled"] is True
    assert body["receipt_validation_hours"] == 24 and body["updated_by"] is None


@pytest.mark.django_db
def test_payment_settings_patch_and_audit(admin_client, api_client):
    r = admin_client.patch(
        PAY,
        {"bank_name": "CPA", "ccp_account": "0012", "rib": "00799", "account_holder": "SARL",
         "receipt_validation_hours": 48},
        format="json",
    )
    assert r.status_code == 200
    assert r.json()["bank_name"] == "CPA" and r.json()["updated_by"] == admin_client.user.email
    log = AuditLog.objects.get(action="settings.payment.update")
    assert log.changes["receipt_validation_hours"] == [24, 48]
    assert api_client.get("/api/payment-methods").json()["bank_details"]["bank_name"] == "CPA"
    # PATCH sans changement : pas de nouvelle trace
    admin_client.patch(PAY, {"bank_name": "CPA"}, format="json")
    assert AuditLog.objects.filter(action="settings.payment.update").count() == 1


@pytest.mark.django_db
def test_payment_settings_both_disabled_422_and_nothing_saved(admin_client):
    r = admin_client.patch(PAY, {"cod_enabled": False, "bank_transfer_enabled": False},
                           format="json")
    assert r.status_code == 422 and err(r)["code"] == "NO_PAYMENT_METHOD"
    p = PaymentSettings.load()
    assert p.cod_enabled and p.bank_transfer_enabled
    assert not AuditLog.objects.filter(action="settings.payment.update").exists()
    # Un seul desactive : ok ; puis desactiver l'autre : refuse
    assert admin_client.patch(PAY, {"cod_enabled": False}, format="json").status_code == 200
    r = admin_client.patch(PAY, {"bank_transfer_enabled": False}, format="json")
    assert r.status_code == 422


@pytest.mark.django_db
@pytest.mark.parametrize("hours,expected", [(0, 400), (1, 200), (720, 200), (721, 400),
                                            (-5, 400), ("abc", 400)])
def test_payment_settings_hours_bounds(admin_client, hours, expected):
    r = admin_client.patch(PAY, {"receipt_validation_hours": hours}, format="json")
    assert r.status_code == expected
    if expected == 400:
        assert err(r)["code"] == "VALIDATION_ERROR"
        assert "receipt_validation_hours" in err(r)["details"]


@pytest.mark.django_db
def test_disabled_methods_reflected_in_checkout(shop, admin_client):
    admin_client.patch(PAY, {"cod_enabled": False}, format="json")
    address = make_address(shop.user)
    add_to_cart(shop, make_product("Q", stock=3))
    r = place(shop, address, payment_method="cod")
    assert r.status_code == 422 and err(r)["code"] == "PAYMENT_METHOD_DISABLED"
    assert place(shop, address, payment_method="bank_transfer").status_code == 201


@pytest.mark.django_db
def test_excluded_wilaya_order_listing_still_works(shop, admin_client):
    """Une commande passee avant l'exclusion reste lisible en admin."""
    order = make_order(shop, wilaya=16)
    from apps.shipping.models import DeliverySettings

    DeliverySettings.load().excluded_wilayas.add(Wilaya.objects.get(code=16))
    assert admin_client.get(f"{ORDERS}/{order.pk}").status_code == 200
