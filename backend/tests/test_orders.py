"""Tests du Module 7 — commande, paiement, recus (cote client + services)."""
import uuid
from datetime import timedelta
from decimal import Decimal

import pytest
from django.core import mail
from django.utils import timezone
from rest_framework.test import APIClient
from rest_framework_simplejwt.tokens import RefreshToken

from apps.addresses.models import Address
from apps.backoffice.models import AdminNotification
from apps.cart.models import CartItem
from apps.catalog.models import Product, ProductVariant
from apps.orders import services
from apps.orders.models import (
    Order,
    OrderSequence,
    OrderStatus,
    OrderStatusHistory,
    PaymentReceipt,
    PaymentSettings,
)
from apps.shipping.models import Commune, DeliverySettings, Wilaya
from tests.test_catalog import make_product, make_variant

PNG = b"\x89PNG\r\n\x1a\n" + b"0" * 64
JPEG = b"\xff\xd8\xff\xe0" + b"0" * 64
PDF = b"%PDF-1.4\n" + b"0" * 64


@pytest.fixture(autouse=True)
def _media_tmp(settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path


@pytest.fixture
def other_client(db, django_user_model):
    user = django_user_model.objects.create_user(
        email="other@example.com", password="motdepasse123", is_verified=True
    )
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {RefreshToken.for_user(user).access_token}")
    client.user = user
    return client


def make_address(user, wilaya=16, **kw):
    commune = Commune.objects.filter(wilaya_id=wilaya).order_by("id").first()
    data = dict(
        user=user, first_name="Amine", last_name="Benali", phone="+213550123456",
        wilaya_id=wilaya, commune=commune, postcode="16000", street="12 rue Didouche",
    )
    data.update(kw)
    return Address.objects.create(**data)


def add_to_cart(client, product, **body):
    body.setdefault("product_id", str(product.pk))
    r = client.post("/api/cart/items", body, format="json")
    assert r.status_code == 201, r.content
    wanted = body["product_id"]
    return next(i["id"] for i in r.json()["items"] if i["product"]["id"] == wanted)


def body_for(address, **kw):
    data = {"address_id": str(address.pk), "payment_method": "cod"}
    data.update(kw)
    return data


def err(response):
    return response.json()["error"]


def place(client, address, **kw):
    return client.post("/api/orders", body_for(address, **kw), format="json")


@pytest.fixture
def setup(auth_client):
    """Client, adresse (Alger), un produit a 1000 DZD (stock 5) dans le panier."""
    address = make_address(auth_client.user)
    product = make_product("Tee", price="1000.00", stock=5)
    item_id = add_to_cart(auth_client, product, quantity=2)
    return auth_client, address, product, item_id


def order_of(response):
    return Order.objects.get(pk=response.json()["id"])


# --- payment-methods -------------------------------------------------------------


@pytest.mark.django_db
def test_payment_methods_public_and_reflects_settings(api_client):
    r = api_client.get("/api/payment-methods")
    assert r.status_code == 200
    body = r.json()
    assert {m["code"]: m["enabled"] for m in body["methods"]} == {
        "cod": True, "bank_transfer": True
    }
    assert body["receipt_validation_hours"] == 24
    PaymentSettings.load()
    PaymentSettings.objects.update(
        cod_enabled=False, ccp_account="0012345", receipt_validation_hours=48
    )
    body = api_client.get("/api/payment-methods").json()
    assert {m["code"]: m["enabled"] for m in body["methods"]}["cod"] is False
    assert body["bank_details"]["ccp_account"] == "0012345"
    assert body["receipt_validation_hours"] == 48


# --- Auth ------------------------------------------------------------------------


@pytest.mark.django_db
@pytest.mark.parametrize(
    "method,path",
    [
        ("post", "/api/orders/preview"),
        ("post", "/api/orders"),
        ("get", f"/api/orders/{uuid.uuid4()}"),
        ("post", f"/api/orders/{uuid.uuid4()}/cancel"),
        ("post", f"/api/orders/{uuid.uuid4()}/receipt"),
        ("get", f"/api/orders/{uuid.uuid4()}/receipt/file"),
    ],
)
def test_order_routes_require_auth(api_client, method, path):
    assert getattr(api_client, method)(path).status_code == 401


# --- Preview -----------------------------------------------------------------------


@pytest.mark.django_db
def test_preview_recomputes_totals(setup):
    client, address, product, _ = setup
    r = client.post("/api/orders/preview", {"address_id": str(address.pk)}, format="json")
    assert r.status_code == 200
    s = r.json()["summary"]
    assert s["subtotal"] == "2000.00"
    assert s["shipping_fee"] == "600.00"
    assert s["tax"] == "0.00" and s["discount"] == "0.00"
    assert s["total"] == "2600.00"
    assert s["item_count"] == 2
    assert r.json()["delivery"]["mode"] == "home"
    assert Order.objects.count() == 0


@pytest.mark.django_db
def test_preview_stopdesk_and_franco(setup):
    client, address, *_ = setup
    r = client.post(
        "/api/orders/preview",
        {"address_id": str(address.pk), "delivery_mode": "stopdesk",
         "stopdesk": {"id": "16001", "name": "Alger centre"}},
        format="json",
    )
    assert r.json()["summary"]["shipping_fee"] == "400.00"
    assert r.json()["delivery"]["stopdesk"]["id"] == "16001"
    DeliverySettings.load()
    DeliverySettings.objects.update(free_delivery_from=Decimal("1500"))
    r = client.post("/api/orders/preview", {"address_id": str(address.pk)}, format="json")
    s = r.json()["summary"]
    assert s["shipping_fee"] == "0.00" and s["total"] == "2000.00"
    assert r.json()["delivery"]["is_free"] is True


@pytest.mark.django_db
def test_preview_stopdesk_ignored_in_home_mode(setup):
    client, address, *_ = setup
    r = client.post(
        "/api/orders/preview",
        {"address_id": str(address.pk), "delivery_mode": "home",
         "stopdesk": {"id": "16001"}},
        format="json",
    )
    assert r.json()["delivery"]["stopdesk"] is None


@pytest.mark.django_db
def test_preview_validation_and_errors(setup, other_client):
    client, address, *_ = setup
    assert client.post("/api/orders/preview", {}, format="json").status_code == 400
    r = client.post(
        "/api/orders/preview",
        {"address_id": str(address.pk), "delivery_mode": "teleport"}, format="json",
    )
    assert r.status_code == 400 and err(r)["code"] == "VALIDATION_ERROR"
    foreign = make_address(other_client.user)
    r = client.post("/api/orders/preview", {"address_id": str(foreign.pk)}, format="json")
    assert r.status_code == 404
    r = client.post(
        "/api/orders/preview",
        {"address_id": str(address.pk), "coupon_code": "PROMO10"}, format="json",
    )
    assert r.status_code == 422 and err(r)["code"] == "INVALID_COUPON"


@pytest.mark.django_db
def test_preview_disabled_payment_method_422(setup):
    client, address, *_ = setup
    PaymentSettings.load()
    PaymentSettings.objects.update(bank_transfer_enabled=False)
    r = client.post(
        "/api/orders/preview",
        {"address_id": str(address.pk), "payment_method": "bank_transfer"}, format="json",
    )
    assert r.status_code == 422 and err(r)["code"] == "PAYMENT_METHOD_DISABLED"


# --- Creation ----------------------------------------------------------------------


@pytest.mark.django_db
def test_place_order_nominal(setup, django_capture_on_commit_callbacks):
    client, address, product, item_id = setup
    with django_capture_on_commit_callbacks(execute=True):
        r = place(client, address, notes="Sonner deux fois")
    assert r.status_code == 201, r.content
    body = r.json()
    year = timezone.now().year
    assert body["number"] == f"CMD-{year}-000001"
    assert body["status"] == "received" and body["payment_status"] == "pending"
    assert body["subtotal"] == "2000.00" and body["shipping_fee"] == "600.00"
    assert body["total"] == "2600.00" and body["tax"] == "0.00"
    assert body["can_cancel"] is True
    assert body["bank_details"] is None
    assert body["shipping"]["wilaya"]["code"] == 16
    assert body["items"][0]["quantity"] == 2
    assert body["items"][0]["unit_price"] == "1000.00"
    assert body["timeline"][0]["status"] == "received" and body["timeline"][0]["done"] is True
    order = order_of(r)
    assert order.items.count() == 1
    assert order.notes == "Sonner deux fois"
    assert order.history.count() == 1
    assert order.wilaya_code == 16 and order.customer_name == "Amine Benali"
    product.refresh_from_db()
    assert product.stock == 3 and product.sold_count == 2
    assert not CartItem.objects.filter(pk=item_id).exists()
    # Email + alerte admin
    assert len(mail.outbox) == 1 and order.number in mail.outbox[0].subject
    assert mail.outbox[0].to == [client.user.email]


@pytest.mark.django_db
def test_place_order_notifies_admins(setup, admin_client, django_capture_on_commit_callbacks):
    client, address, *_ = setup
    with django_capture_on_commit_callbacks(execute=True):
        place(client, address)
    n = AdminNotification.objects.get(recipient=admin_client.user, kind="new_order")
    assert "CMD-" in n.title and n.link.startswith("/orders/")


@pytest.mark.django_db
def test_order_numbers_are_sequential(auth_client):
    address = make_address(auth_client.user)
    numbers = []
    for i in range(3):
        p = make_product(f"P{i}", stock=5)
        add_to_cart(auth_client, p)
        numbers.append(place(auth_client, address).json()["number"])
    year = timezone.now().year
    assert numbers == [f"CMD-{year}-00000{i}" for i in (1, 2, 3)]
    assert OrderSequence.objects.get(year=year).last_value == 3


@pytest.mark.django_db
def test_only_selected_lines_are_ordered(auth_client):
    address = make_address(auth_client.user)
    a, b = make_product("A", stock=5), make_product("B", stock=5)
    ia = add_to_cart(auth_client, a)
    ib = add_to_cart(auth_client, b)
    auth_client.patch(f"/api/cart/items/{ib}", {"selected": False}, format="json")
    r = place(auth_client, address)
    assert r.status_code == 201
    assert [i["name"] for i in r.json()["items"]] == ["A"]
    assert not CartItem.objects.filter(pk=ia).exists()
    assert CartItem.objects.filter(pk=ib).exists()
    b.refresh_from_db()
    assert b.stock == 5


@pytest.mark.django_db
def test_item_ids_overrides_selection(auth_client):
    address = make_address(auth_client.user)
    a, b = make_product("A", stock=5), make_product("B", stock=5)
    add_to_cart(auth_client, a)
    ib = add_to_cart(auth_client, b)
    r = place(auth_client, address, item_ids=[ib])
    assert r.status_code == 201
    assert [i["name"] for i in r.json()["items"]] == ["B"]
    assert CartItem.objects.count() == 1


@pytest.mark.django_db
def test_item_ids_unknown_cart_changed(setup):
    client, address, *_ = setup
    r = place(client, address, item_ids=[str(uuid.uuid4())])
    assert r.status_code == 422 and err(r)["code"] == "CART_CHANGED"
    assert Order.objects.count() == 0


@pytest.mark.django_db
def test_empty_cart_422(auth_client):
    address = make_address(auth_client.user)
    r = place(auth_client, address)
    assert r.status_code == 422 and err(r)["code"] == "EMPTY_CART"


@pytest.mark.django_db
def test_nothing_selected_is_empty_cart(setup):
    client, address, *_ = setup
    client.patch("/api/cart", {"selected": False}, format="json")
    assert err(place(client, address))["code"] == "EMPTY_CART"


@pytest.mark.django_db
def test_place_validation_errors(setup):
    client, address, *_ = setup
    r = client.post("/api/orders", {"address_id": str(address.pk)}, format="json")
    assert r.status_code == 400 and err(r)["code"] == "VALIDATION_ERROR"
    assert "payment_method" in err(r)["details"]
    r = place(client, address, payment_method="bitcoin")
    assert r.status_code == 400
    r = client.post("/api/orders", {"payment_method": "cod"}, format="json")
    assert r.status_code == 400


@pytest.mark.django_db
def test_address_of_other_user_404(setup, other_client):
    client, *_ = setup
    foreign = make_address(other_client.user)
    r = place(client, foreign)
    assert r.status_code == 404
    assert Order.objects.count() == 0


@pytest.mark.django_db
def test_wilaya_excluded_422(setup):
    client, address, *_ = setup
    DeliverySettings.load().excluded_wilayas.add(Wilaya.objects.get(code=16))
    r = place(client, address)
    assert r.status_code == 422 and err(r)["code"] == "WILAYA_NOT_DELIVERED"
    assert Order.objects.count() == 0


@pytest.mark.django_db
def test_payment_method_disabled_422(setup):
    client, address, product, _ = setup
    PaymentSettings.load()
    PaymentSettings.objects.update(cod_enabled=False)
    r = place(client, address, payment_method="cod")
    assert r.status_code == 422 and err(r)["code"] == "PAYMENT_METHOD_DISABLED"
    assert place(client, address, payment_method="bank_transfer").status_code == 201


@pytest.mark.django_db
def test_coupon_always_invalid(setup):
    client, address, product, _ = setup
    r = place(client, address, coupon_code="WELCOME")
    assert r.status_code == 422 and err(r)["code"] == "INVALID_COUPON"
    assert Order.objects.count() == 0
    product.refresh_from_db()
    assert product.stock == 5
    # code vide : accepte
    assert place(client, address, coupon_code="").status_code == 201


@pytest.mark.django_db
def test_insufficient_stock_not_orderable(setup):
    client, address, product, _ = setup
    Product.objects.filter(pk=product.pk).update(stock=1)
    r = place(client, address)
    assert r.status_code == 422 and err(r)["code"] == "CART_NOT_ORDERABLE"
    assert err(r)["details"]["items"][0]["product"] == "Tee"
    assert Order.objects.count() == 0


@pytest.mark.django_db
def test_unpublished_product_not_orderable(setup):
    client, address, product, _ = setup
    Product.objects.filter(pk=product.pk).update(status=Product.Status.DRAFT)
    r = place(client, address)
    assert r.status_code == 422 and err(r)["code"] == "CART_NOT_ORDERABLE"


@pytest.mark.django_db
def test_insufficient_stock_at_reservation_rolls_back(auth_client, monkeypatch):
    """Stock qui bouge entre la lecture du panier et le verrou : tout est annule."""
    address = make_address(auth_client.user)
    a, b = make_product("A", stock=5), make_product("B", stock=5)
    add_to_cart(auth_client, a, quantity=2)
    add_to_cart(auth_client, b, quantity=2)
    real = services._reserve_stock
    calls = {"n": 0}

    def flaky(line):
        calls["n"] += 1
        if calls["n"] == 2:
            raise services.business_error("Stock insuffisant.", "INSUFFICIENT_STOCK")
        return real(line)

    monkeypatch.setattr(services, "_reserve_stock", flaky)
    r = place(auth_client, address)
    assert r.status_code == 422 and err(r)["code"] == "INSUFFICIENT_STOCK"
    assert Order.objects.count() == 0 and OrderStatusHistory.objects.count() == 0
    assert CartItem.objects.count() == 2
    a.refresh_from_db()
    b.refresh_from_db()
    assert (a.stock, a.sold_count, b.stock) == (5, 0, 5)
    assert not OrderSequence.objects.filter(last_value__gt=0).exists()
    assert len(mail.outbox) == 0


@pytest.mark.django_db
def test_reserve_stock_real_insufficient_codes(auth_client):
    """`_reserve_stock` refuse : INSUFFICIENT_STOCK (partiel) et OUT_OF_STOCK (0)."""
    from types import SimpleNamespace

    p = make_product("A", stock=1)
    line = SimpleNamespace(product=p, variant=None, quantity=3)
    with pytest.raises(Exception) as exc:
        services._reserve_stock(line)
    assert exc.value.error_code == "INSUFFICIENT_STOCK"
    Product.objects.filter(pk=p.pk).update(stock=0)
    with pytest.raises(Exception) as exc:
        services._reserve_stock(line)
    assert exc.value.error_code == "OUT_OF_STOCK"


@pytest.mark.django_db
def test_variant_stock_decremented(auth_client):
    address = make_address(auth_client.user)
    p = make_product("Shirt", stock=0)
    v = make_variant(p, options={"size": "M", "color": "Noir"}, stock=4, price=Decimal("1200.00"))
    make_variant(p, options={"size": "L"}, stock=6)
    ProductVariant.objects.filter(pk=v.pk).update(stock=4)
    add_to_cart(auth_client, p, variant_id=v.pk, quantity=3)
    r = place(auth_client, address)
    assert r.status_code == 201, r.content
    item = r.json()["items"][0]
    assert item["unit_price"] == "1200.00"
    assert item["size"] == "M" and item["color"] == "Noir"
    v.refresh_from_db()
    p.refresh_from_db()
    assert v.stock == 1 and v.sold_count == 3
    assert p.stock == 7 and p.sold_count == 3


@pytest.mark.django_db
def test_backorder_never_negative_and_restored(auth_client):
    address = make_address(auth_client.user)
    p = make_product("Pre", stock=1, allow_backorder=True)
    add_to_cart(auth_client, p, quantity=3)
    r = place(auth_client, address)
    assert r.status_code == 201, r.content
    order = order_of(r)
    item = order.items.get()
    assert item.is_backorder is True and item.stock_deducted == 1 and item.quantity == 3
    p.refresh_from_db()
    assert p.stock == 0
    r = auth_client.post(
        f"/api/orders/{order.pk}/cancel", {"reason": "changed_mind"}, format="json"
    )
    assert r.status_code == 200
    p.refresh_from_db()
    assert p.stock == 1 and p.sold_count == 0


@pytest.mark.django_db
def test_price_snapshot_survives_price_change(setup):
    client, address, product, _ = setup
    order = order_of(place(client, address))
    Product.objects.filter(pk=product.pk).update(price=Decimal("9999.00"), name="Renamed")
    body = client.get(f"/api/orders/{order.pk}").json()
    assert body["items"][0]["unit_price"] == "1000.00"
    assert body["items"][0]["name"] == "Tee"
    assert body["total"] == "2600.00"


@pytest.mark.django_db
def test_bank_transfer_order_exposes_bank_details(setup):
    client, address, *_ = setup
    PaymentSettings.load()
    PaymentSettings.objects.update(ccp_account="0099", rib="00799999")
    r = place(client, address, payment_method="bank_transfer")
    body = r.json()
    assert body["payment_method"] == "bank_transfer"
    assert body["bank_details"]["ccp_account"] == "0099"
    assert body["can_submit_receipt"] is True and body["receipt"] is None


@pytest.mark.django_db
def test_bank_transfer_email_mentions_receipt(setup, django_capture_on_commit_callbacks):
    client, address, *_ = setup
    with django_capture_on_commit_callbacks(execute=True):
        place(client, address, payment_method="bank_transfer")
    assert "reçu" in mail.outbox[0].body


# --- Detail / autorisations -------------------------------------------------------


@pytest.mark.django_db
def test_order_detail_owner_only(setup, other_client):
    client, address, *_ = setup
    order = order_of(place(client, address))
    assert client.get(f"/api/orders/{order.pk}").status_code == 200
    assert other_client.get(f"/api/orders/{order.pk}").status_code == 404
    assert client.get(f"/api/orders/{uuid.uuid4()}").status_code == 404
    assert other_client.post(
        f"/api/orders/{order.pk}/cancel", {"reason": "changed_mind"}, format="json"
    ).status_code == 404
    assert other_client.post(f"/api/orders/{order.pk}/receipt").status_code == 404


# --- Annulation client ------------------------------------------------------------


@pytest.mark.django_db
def test_customer_cancel_restores_stock(setup):
    client, address, product, item_id = setup
    order = order_of(place(client, address))
    product.refresh_from_db()
    assert product.stock == 3
    r = client.post(
        f"/api/orders/{order.pk}/cancel",
        {"reason": "found_cheaper", "note": "ailleurs"}, format="json",
    )
    assert r.status_code == 200, r.content
    body = r.json()
    assert body["status"] == "cancelled" and body["can_cancel"] is False
    assert body["cancel_reason"] == "found_cheaper"
    assert body["cancelled_by"] == "customer"
    product.refresh_from_db()
    assert product.stock == 5 and product.sold_count == 0
    order.refresh_from_db()
    assert order.cancelled_at is not None
    assert order.history.filter(status="cancelled").count() == 1


@pytest.mark.django_db
def test_customer_cancel_validation(setup):
    client, address, *_ = setup
    order = order_of(place(client, address))
    url = f"/api/orders/{order.pk}/cancel"
    assert client.post(url, {}, format="json").status_code == 400
    assert client.post(url, {"reason": "nope"}, format="json").status_code == 400
    r = client.post(url, {"reason": "other"}, format="json")
    assert r.status_code == 400 and "note" in err(r)["details"]
    r = client.post(url, {"reason": "other", "note": "   "}, format="json")
    assert r.status_code == 400
    r = client.post(url, {"reason": "other", "note": "Trop cher"}, format="json")
    assert r.status_code == 200
    order.refresh_from_db()
    assert order.cancel_note == "Trop cher"


@pytest.mark.django_db
@pytest.mark.parametrize("current", ["received", "confirmed"])
def test_customer_can_cancel_in_early_statuses(setup, current):
    client, address, *_ = setup
    order = order_of(place(client, address))
    Order.objects.filter(pk=order.pk).update(status=current)
    r = client.post(
        f"/api/orders/{order.pk}/cancel", {"reason": "changed_mind"}, format="json"
    )
    assert r.status_code == 200


@pytest.mark.django_db
@pytest.mark.parametrize("current", ["preparing", "shipped", "out_for_delivery", "delivered"])
def test_customer_cannot_cancel_later(setup, current):
    client, address, product, _ = setup
    order = order_of(place(client, address))
    Order.objects.filter(pk=order.pk).update(status=current)
    r = client.post(
        f"/api/orders/{order.pk}/cancel", {"reason": "changed_mind"}, format="json"
    )
    assert r.status_code == 422 and err(r)["code"] == "ORDER_NOT_CANCELLABLE"
    product.refresh_from_db()
    assert product.stock == 3


@pytest.mark.django_db
def test_customer_cancel_twice_409(setup):
    client, address, *_ = setup
    order = order_of(place(client, address))
    url = f"/api/orders/{order.pk}/cancel"
    assert client.post(url, {"reason": "changed_mind"}, format="json").status_code == 200
    r = client.post(url, {"reason": "changed_mind"}, format="json")
    assert r.status_code == 409 and err(r)["code"] == "INVALID_TRANSITION"


# --- Recus ------------------------------------------------------------------------


def bank_order(client, address):
    return order_of(place(client, address, payment_method="bank_transfer"))


def upload(client, order, content=PNG, name="recu.png", ctype="image/png"):
    from django.core.files.uploadedfile import SimpleUploadedFile

    return client.post(
        f"/api/orders/{order.pk}/receipt",
        {"file": SimpleUploadedFile(name, content, content_type=ctype)},
        format="multipart",
    )


@pytest.mark.django_db
@pytest.mark.parametrize(
    "content,name,ctype,expected",
    [
        (PNG, "a.png", "image/png", "image/png"),
        (JPEG, "a.jpg", "image/jpeg", "image/jpeg"),
        (PDF, "a.pdf", "application/pdf", "application/pdf"),
        (b"RIFF\x00\x00\x00\x00WEBPVP8 " + b"0" * 20, "a.webp", "image/webp", "image/webp"),
    ],
)
def test_receipt_accepts_by_signature(setup, django_capture_on_commit_callbacks,
                                       content, name, ctype, expected):
    client, address, *_ = setup
    order = bank_order(client, address)
    with django_capture_on_commit_callbacks(execute=True):
        r = upload(client, order, content, name, ctype)
    assert r.status_code == 201, r.content
    body = r.json()
    assert body["payment_status"] == "receipt_submitted"
    assert body["receipt"]["status"] == "pending"
    assert body["receipt"]["content_type"] == expected
    assert body["can_submit_receipt"] is False
    order.refresh_from_db()
    assert order.payment_status == "receipt_submitted"


@pytest.mark.django_db
def test_receipt_notifies_admins(setup, admin_client, django_capture_on_commit_callbacks):
    client, address, *_ = setup
    order = bank_order(client, address)
    with django_capture_on_commit_callbacks(execute=True):
        upload(client, order)
    n = AdminNotification.objects.get(recipient=admin_client.user, kind="pending_receipt")
    assert "1 reçu" in n.title and n.link == "/validations"


@pytest.mark.django_db
def test_receipt_text_file_rejected(setup):
    client, address, *_ = setup
    order = bank_order(client, address)
    r = upload(client, order, b"hello world, not an image", "recu.png", "image/png")
    assert r.status_code == 400 and err(r)["code"] == "VALIDATION_ERROR"
    assert "file" in err(r)["details"]
    assert PaymentReceipt.objects.count() == 0
    order.refresh_from_db()
    assert order.payment_status == "pending"


@pytest.mark.django_db
def test_receipt_too_large_rejected(setup):
    client, address, *_ = setup
    order = bank_order(client, address)
    r = upload(client, order, PNG + b"0" * (5 * 1024 * 1024))
    assert r.status_code == 400 and "file" in err(r)["details"]
    assert PaymentReceipt.objects.count() == 0


@pytest.mark.django_db
def test_receipt_missing_file_400(setup):
    client, address, *_ = setup
    order = bank_order(client, address)
    r = client.post(f"/api/orders/{order.pk}/receipt", {}, format="multipart")
    assert r.status_code == 400


@pytest.mark.django_db
def test_receipt_refused_for_cod(setup):
    client, address, *_ = setup
    order = order_of(place(client, address))
    r = upload(client, order)
    assert r.status_code == 422 and err(r)["code"] == "RECEIPT_NOT_ALLOWED"


@pytest.mark.django_db
def test_receipt_refused_on_cancelled_order(setup):
    client, address, *_ = setup
    order = bank_order(client, address)
    client.post(f"/api/orders/{order.pk}/cancel", {"reason": "changed_mind"}, format="json")
    r = upload(client, order)
    assert r.status_code == 422 and err(r)["code"] == "RECEIPT_NOT_ALLOWED"


@pytest.mark.django_db
def test_receipt_already_submitted_409(setup):
    client, address, *_ = setup
    order = bank_order(client, address)
    assert upload(client, order).status_code == 201
    r = upload(client, order)
    assert r.status_code == 409 and err(r)["code"] == "RECEIPT_ALREADY_SUBMITTED"
    assert PaymentReceipt.objects.count() == 1


@pytest.mark.django_db
def test_receipt_resubmit_after_reject(setup, admin_client):
    client, address, *_ = setup
    order = bank_order(client, address)
    upload(client, order)
    receipt = PaymentReceipt.objects.get()
    r = admin_client.post(
        f"/api/admin/receipts/{receipt.pk}/reject", {"reason": "Illisible"}, format="json"
    )
    assert r.status_code == 200
    detail = client.get(f"/api/orders/{order.pk}").json()
    assert detail["payment_status"] == "rejected" and detail["can_submit_receipt"] is True
    assert detail["receipt"]["rejection_reason"] == "Illisible"
    assert upload(client, order, JPEG, "b.jpg", "image/jpeg").status_code == 201
    assert PaymentReceipt.objects.count() == 2
    latest = client.get(f"/api/orders/{order.pk}").json()["receipt"]
    assert latest["status"] == "pending"


@pytest.mark.django_db
def test_receipt_after_approval_refused(setup, admin_client):
    client, address, *_ = setup
    order = bank_order(client, address)
    upload(client, order)
    admin_client.post(f"/api/admin/receipts/{PaymentReceipt.objects.get().pk}/approve")
    r = upload(client, order)
    assert r.status_code == 422 and err(r)["code"] == "PAYMENT_ALREADY_VALIDATED"


@pytest.mark.django_db
def test_receipt_file_served_to_owner_only(setup, other_client, api_client):
    client, address, *_ = setup
    order = bank_order(client, address)
    url = f"/api/orders/{order.pk}/receipt/file"
    assert client.get(url).status_code == 404  # aucun recu
    upload(client, order, PDF, "r.pdf", "application/pdf")
    r = client.get(url)
    assert r.status_code == 200
    assert r["Content-Type"] == "application/pdf"
    assert r["Cache-Control"] == "private, no-store"
    assert b"".join(r.streaming_content).startswith(b"%PDF")
    assert other_client.get(url).status_code == 404
    assert api_client.get(url).status_code == 401


@pytest.mark.django_db
def test_receipt_file_not_in_public_media(setup, client):
    """Le fichier est stocke sous un nom aleatoire, hors chemin d'origine."""
    api, address, *_ = setup
    order = bank_order(api, address)
    upload(api, order, PNG, "secret-name.png")
    receipt = PaymentReceipt.objects.get()
    assert "secret-name" not in receipt.file.name
    assert receipt.file.name.startswith(f"receipts/{order.pk}/")


# --- Approbation / rejet (service et transitions de paiement) ---------------------


@pytest.mark.django_db
def test_approve_and_reject_flow_emails(setup, admin_client, django_capture_on_commit_callbacks):
    client, address, *_ = setup
    order = bank_order(client, address)
    upload(client, order)
    receipt = PaymentReceipt.objects.get()
    mail.outbox.clear()
    with django_capture_on_commit_callbacks(execute=True):
        r = admin_client.post(f"/api/admin/receipts/{receipt.pk}/approve")
    assert r.status_code == 200 and r.json()["status"] == "approved"
    order.refresh_from_db()
    assert order.payment_status == "approved"
    receipt.refresh_from_db()
    assert receipt.validated_by == admin_client.user and receipt.validated_at
    assert len(mail.outbox) == 1 and "validé" in mail.outbox[0].subject


@pytest.mark.django_db
def test_reject_sets_status_and_emails(setup, admin_client, django_capture_on_commit_callbacks):
    client, address, *_ = setup
    order = bank_order(client, address)
    upload(client, order)
    receipt = PaymentReceipt.objects.get()
    mail.outbox.clear()
    with django_capture_on_commit_callbacks(execute=True):
        r = admin_client.post(
            f"/api/admin/receipts/{receipt.pk}/reject", {"reason": "Montant faux"}, format="json"
        )
    assert r.status_code == 200
    order.refresh_from_db()
    assert order.payment_status == "rejected"
    assert len(mail.outbox) == 1 and "Montant faux" in mail.outbox[0].body


# --- Machine a etats (service) ----------------------------------------------------


def make_order(client, address, method="cod"):
    return order_of(place(client, address, payment_method=method))


@pytest.mark.django_db
def test_valid_transitions_chain_cod(setup, admin_client):
    client, address, *_ = setup
    order = make_order(client, address)
    for target in ["confirmed", "preparing", "shipped", "out_for_delivery", "delivered"]:
        order = services.change_status(order, target, actor=admin_client.user)
        assert order.status == target
    order.refresh_from_db()
    assert order.payment_status == "paid"
    assert order.confirmed_at and order.shipped_at and order.delivered_at
    assert [h.status for h in order.history.all()] == [
        "received", "confirmed", "preparing", "shipped", "out_for_delivery", "delivered",
    ]


@pytest.mark.django_db
def test_shipped_can_skip_to_delivered(setup, admin_client):
    client, address, *_ = setup
    order = make_order(client, address)
    Order.objects.filter(pk=order.pk).update(status="shipped")
    order.refresh_from_db()
    assert services.change_status(order, "delivered", actor=admin_client.user).status == "delivered"


@pytest.mark.django_db
@pytest.mark.parametrize(
    "current,target",
    [
        ("received", "preparing"),
        ("received", "delivered"),
        ("confirmed", "shipped"),
        ("preparing", "confirmed"),
        ("shipped", "preparing"),
        ("delivered", "shipped"),
        ("cancelled", "confirmed"),
        ("preparing", "delivered"),
    ],
)
def test_invalid_transitions(setup, admin_client, current, target):
    client, address, *_ = setup
    order = make_order(client, address)
    Order.objects.filter(pk=order.pk).update(status=current)
    order.refresh_from_db()
    with pytest.raises(Exception) as exc:
        services.change_status(order, target, actor=admin_client.user)
    assert exc.value.error_code == "INVALID_TRANSITION"
    assert exc.value.status_code == 422
    order.refresh_from_db()
    assert order.status == current


@pytest.mark.django_db
def test_same_status_is_409(setup, admin_client):
    client, address, *_ = setup
    order = make_order(client, address)
    with pytest.raises(Exception) as exc:
        services.change_status(order, "received", actor=admin_client.user)
    assert exc.value.status_code == 409


@pytest.mark.django_db
def test_bank_transfer_blocks_preparing_until_approved(setup, admin_client):
    client, address, *_ = setup
    order = bank_order(client, address)
    order = services.change_status(order, "confirmed", actor=admin_client.user)
    with pytest.raises(Exception) as exc:
        services.change_status(order, "preparing", actor=admin_client.user)
    assert exc.value.error_code == "PAYMENT_NOT_VALIDATED"
    order.refresh_from_db()
    assert order.status == "confirmed"
    Order.objects.filter(pk=order.pk).update(payment_status="approved")
    order.refresh_from_db()
    assert services.change_status(order, "preparing", actor=admin_client.user).status == "preparing"
    for target in ("shipped", "delivered"):
        order = services.change_status(order, target, actor=admin_client.user)
    order.refresh_from_db()
    assert order.payment_status == "paid"


@pytest.mark.django_db
def test_available_actions(setup):
    client, address, *_ = setup
    order = bank_order(client, address)
    a = services.available_actions(order)
    assert a["confirm"] is True and a["cancel"] is True and a["payment_blocked"] is False
    assert a["next_statuses"] == ["confirmed"]
    Order.objects.filter(pk=order.pk).update(status="confirmed")
    order.refresh_from_db()
    a = services.available_actions(order)
    assert a["payment_blocked"] is True and a["confirm"] is False
    Order.objects.filter(pk=order.pk).update(status="preparing")
    order.refresh_from_db()
    a = services.available_actions(order)
    assert a["can_ship"] is True and a["cancel"] is True
    Order.objects.filter(pk=order.pk).update(status="shipped")
    order.refresh_from_db()
    a = services.available_actions(order)
    assert a["cancel"] is False and a["next_statuses"] == ["out_for_delivery", "delivered"]


@pytest.mark.django_db
def test_timeline_pending_steps(setup):
    client, address, *_ = setup
    order = make_order(client, address)
    steps = services.timeline(order)
    assert [s["done"] for s in steps] == [True, False, False, False, False, False]
    assert steps[1]["at"] is None
    client.post(f"/api/orders/{order.pk}/cancel", {"reason": "changed_mind"}, format="json")
    order.refresh_from_db()
    steps = services.timeline(order)
    assert [s["status"] for s in steps] == ["received", "cancelled"]


# --- Overdue receipts -------------------------------------------------------------


@pytest.mark.django_db
def test_notify_overdue_receipts_only_once(setup, admin_client):
    client, address, *_ = setup
    order = bank_order(client, address)
    upload(client, order)
    receipt = PaymentReceipt.objects.get()
    assert services.notify_overdue_receipts() == 0
    PaymentReceipt.objects.filter(pk=receipt.pk).update(
        submitted_at=timezone.now() - timedelta(hours=25)
    )
    assert services.notify_overdue_receipts() == 1
    assert AdminNotification.objects.filter(
        recipient=admin_client.user, kind="pending_receipt", title__contains="24 h"
    ).count() == 1
    assert services.notify_overdue_receipts() == 0
    assert AdminNotification.objects.filter(
        recipient=admin_client.user, title__contains="24 h"
    ).count() == 1
    receipt.refresh_from_db()
    assert receipt.overdue_notified_at is not None


@pytest.mark.django_db
def test_notify_overdue_ignores_processed_and_uses_hours_setting(setup, admin_client):
    client, address, *_ = setup
    order = bank_order(client, address)
    upload(client, order)
    receipt = PaymentReceipt.objects.get()
    PaymentReceipt.objects.filter(pk=receipt.pk).update(
        submitted_at=timezone.now() - timedelta(hours=30)
    )
    PaymentSettings.load()
    PaymentSettings.objects.update(receipt_validation_hours=48)
    assert services.notify_overdue_receipts() == 0
    PaymentSettings.objects.update(receipt_validation_hours=24)
    admin_client.post(f"/api/admin/receipts/{receipt.pk}/approve")
    assert services.notify_overdue_receipts() == 0


@pytest.mark.django_db
def test_check_payment_receipts_command(setup, admin_client):
    from io import StringIO

    from django.core.management import call_command

    client, address, *_ = setup
    order = bank_order(client, address)
    upload(client, order)
    PaymentReceipt.objects.update(submitted_at=timezone.now() - timedelta(hours=100))
    out = StringIO()
    call_command("check_payment_receipts", stdout=out)
    assert "1 recu" in out.getvalue()
    out = StringIO()
    call_command("check_payment_receipts", stdout=out)
    assert out.getvalue() == ""
