"""Tests du Module 12 — codes promo, promotions produit, API publique et back-office."""
import csv
import io
import uuid
from datetime import timedelta
from decimal import Decimal

import pytest
from django.core.management import call_command
from django.utils import timezone

from apps.backoffice.models import AuditLog
from apps.cart.models import Cart
from apps.orders.models import Order
from apps.promotions import services
from apps.promotions.models import Coupon, CouponRedemption, Promotion, PromotionProduct
from tests.test_catalog import make_product, make_variant
from tests.test_confirmations import address_payload, result  # noqa: F401
from tests.test_orders import (  # noqa: F401  (fixtures reutilisees)
    _media_tmp,
    add_to_cart,
    err,
    make_address,
    other_client,
    place,
    setup,
)
from tests.test_orders_admin import make_order  # noqa: F401

NOW = timezone.now


def make_coupon(code="PROMO10", **kw):
    data = dict(name="Promo test", type=Coupon.Type.PERCENT, value=Decimal("10"))
    data.update(kw)
    return Coupon.objects.create(code=code, **data)


def apply(client, code):
    return client.post("/api/cart/coupon", {"code": code}, format="json")


def make_promotion(products, *, value="20", kind="percent", starts=None, ends=None, **kw):
    starts = starts or NOW() - timedelta(hours=1)
    ends = ends or NOW() + timedelta(days=2)
    promotion = Promotion.objects.create(
        name=kw.pop("name", "Soldes"), discount_type=kind, value=Decimal(value),
        starts_at=starts, ends_at=ends, **kw,
    )
    for product in products:
        PromotionProduct.objects.create(promotion=promotion, product=product)
    return promotion


def promo_payload(products, **kw):
    data = {
        "name": "Soldes d'été", "discount_type": "percent", "value": "25",
        "starts_at": (NOW() - timedelta(hours=1)).isoformat(),
        "ends_at": (NOW() + timedelta(days=3)).isoformat(),
        "product_ids": [str(p.pk) for p in products],
    }
    data.update(kw)
    return data


def coupon_payload(**kw):
    data = {"code": "ete25", "name": "Été", "type": "percent", "value": "25"}
    data.update(kw)
    return data


# --- Panier : POST / DELETE /api/cart/coupon --------------------------------------


@pytest.mark.django_db
def test_cart_coupon_requires_auth(api_client):
    assert api_client.post("/api/cart/coupon", {"code": "X"}, format="json").status_code == 401
    assert api_client.delete("/api/cart/coupon").status_code == 401


@pytest.mark.django_db
def test_cart_coupon_apply_case_insensitive(setup):
    client, *_ = setup
    make_coupon("PROMO10")
    r = apply(client, "  promo10 ")
    assert r.status_code == 200, r.content
    s = r.json()["summary"]
    assert s["subtotal"] == "2000.00" and s["discount"] == "200.00" and s["total"] == "1800.00"
    c = s["coupon"]
    assert c["code"] == "PROMO10" and c["name"] == "Promo test" and c["type"] == "percent"
    assert c["value"] == "10.00" and c["free_shipping"] is False
    assert c["discount"] == "200.00" and c["valid"] is True and c["error"] is None
    assert client.get("/api/cart").json()["summary"]["coupon"]["code"] == "PROMO10"


@pytest.mark.django_db
def test_cart_coupon_missing_code_400(setup):
    client, *_ = setup
    assert client.post("/api/cart/coupon", {}, format="json").status_code == 400


@pytest.mark.django_db
def test_cart_coupon_unknown_and_inactive(setup):
    client, *_ = setup
    r = apply(client, "NOPE")
    assert r.status_code == 422 and err(r)["code"] == "INVALID_COUPON"
    make_coupon("OFF", is_active=False)
    r = apply(client, "off")
    assert r.status_code == 422 and err(r)["code"] == "INVALID_COUPON"
    assert Cart.objects.get(user=client.user).coupon is None


@pytest.mark.django_db
def test_cart_coupon_not_started_and_expired(setup):
    client, *_ = setup
    make_coupon("SOON", starts_at=NOW() + timedelta(days=1))
    make_coupon("OLD", ends_at=NOW() - timedelta(days=1))
    r = apply(client, "SOON")
    assert r.status_code == 422 and err(r)["code"] == "COUPON_NOT_STARTED"
    r = apply(client, "OLD")
    assert r.status_code == 422 and err(r)["code"] == "COUPON_EXPIRED"


@pytest.mark.django_db
def test_cart_coupon_min_order_not_reached(setup):
    client, *_ = setup
    make_coupon("BIG", min_order_amount=Decimal("2500"))
    r = apply(client, "BIG")
    assert r.status_code == 422
    e = err(r)
    assert e["code"] == "COUPON_MIN_ORDER_NOT_REACHED"
    assert e["details"]["min_order_amount"] == "2500.00" and e["details"]["missing"] == "500.00"


@pytest.mark.django_db
def test_cart_coupon_min_order_uses_selected_lines(auth_client):
    a = make_product("A", price="1000.00", stock=9)
    b = make_product("B", price="1000.00", stock=9)
    add_to_cart(auth_client, a)
    item_b = add_to_cart(auth_client, b)
    make_coupon("MIN", min_order_amount=Decimal("1500"))
    assert apply(auth_client, "MIN").status_code == 200
    # Decocher une ligne : sous le seuil -> reste attache mais invalide, remise nulle.
    r = auth_client.patch(f"/api/cart/items/{item_b}", {"selected": False}, format="json")
    assert r.status_code == 200, r.content
    s = auth_client.get("/api/cart").json()["summary"]
    assert s["coupon"]["code"] == "MIN" and s["coupon"]["valid"] is False
    assert s["coupon"]["error"]["code"] == "COUPON_MIN_ORDER_NOT_REACHED"
    assert s["discount"] == "0.00" and s["total"] == s["subtotal"] == "1000.00"


@pytest.mark.django_db
def test_cart_coupon_usage_limit_and_already_used(setup, other_client):
    client, address, *_ = setup
    coupon = make_coupon("ONCE", max_uses=1, max_uses_per_user=None)
    order = make_order(other_client)
    CouponRedemption.objects.create(coupon=coupon, user=other_client.user, order=order,
                                    amount=Decimal("10"))
    r = apply(client, "ONCE")
    assert r.status_code == 422 and err(r)["code"] == "COUPON_USAGE_LIMIT_REACHED"
    # Une commande annulee libere l'utilisation.
    Order.objects.filter(pk=order.pk).update(status="cancelled")
    assert apply(client, "ONCE").status_code == 200
    client.delete("/api/cart/coupon")

    per_user = make_coupon("PERUSER")  # max_uses_per_user = 1 par defaut
    mine = make_order(client, name="Mine")
    CouponRedemption.objects.create(coupon=per_user, user=client.user, order=mine,
                                    amount=Decimal("0"))
    r = apply(client, "PERUSER")
    assert r.status_code == 422 and err(r)["code"] == "COUPON_ALREADY_USED"


@pytest.mark.django_db
def test_cart_coupon_remove(setup):
    client, *_ = setup
    make_coupon("PROMO10")
    apply(client, "PROMO10")
    r = client.delete("/api/cart/coupon")
    assert r.status_code == 200
    s = r.json()["summary"]
    assert s["coupon"] is None and s["discount"] == "0.00"
    assert Cart.objects.get(user=client.user).coupon is None


@pytest.mark.django_db
def test_coupon_discount_computation():
    subtotal = Decimal("1999.99")
    pct = Coupon(type="percent", value=Decimal("15"))
    assert services.coupon_discount(pct, subtotal) == Decimal("300.00")
    capped = Coupon(type="percent", value=Decimal("50"), max_discount=Decimal("100"))
    assert services.coupon_discount(capped, subtotal) == Decimal("100.00")
    fixed = Coupon(type="fixed", value=Decimal("500"))
    assert services.coupon_discount(fixed, subtotal) == Decimal("500.00")
    assert services.coupon_discount(fixed, Decimal("300")) == Decimal("300.00")
    free = Coupon(type="free_shipping")
    assert services.coupon_discount(free, subtotal) == Decimal("0.00")
    assert services.coupon_discount(free, subtotal, Decimal("600")) == Decimal("600.00")


@pytest.mark.django_db
def test_cart_free_shipping_coupon_discount_zero(setup):
    client, *_ = setup
    make_coupon("FREESHIP", type="free_shipping", value=Decimal("0"))
    s = apply(client, "FREESHIP").json()["summary"]
    assert s["coupon"]["free_shipping"] is True
    assert s["discount"] == "0.00" and s["total"] == "2000.00"


# --- Checkout : preview / creation -----------------------------------------------


@pytest.mark.django_db
def test_preview_uses_cart_coupon(setup):
    client, address, *_ = setup
    make_coupon("PROMO10", name="Back to school")
    apply(client, "PROMO10")
    r = client.post("/api/orders/preview", {"address_id": str(address.pk)}, format="json")
    assert r.status_code == 200
    s = r.json()["summary"]
    assert s["discount"] == "200.00" and s["discount_label"] == "Back to school"
    assert s["coupon_code"] == "PROMO10" and s["total"] == "2400.00"
    assert s["coupon"]["valid"] is True and s["coupon"]["discount"] == "200.00"


@pytest.mark.django_db
def test_preview_explicit_coupon_and_errors(setup):
    client, address, *_ = setup
    make_coupon("FIX", type="fixed", value=Decimal("300"))
    r = client.post("/api/orders/preview",
                    {"address_id": str(address.pk), "coupon_code": "fix"}, format="json")
    assert r.json()["summary"]["discount"] == "300.00"
    make_coupon("EXP", ends_at=NOW() - timedelta(days=1))
    r = client.post("/api/orders/preview",
                    {"address_id": str(address.pk), "coupon_code": "EXP"}, format="json")
    assert r.status_code == 422 and err(r)["code"] == "COUPON_EXPIRED"


@pytest.mark.django_db
def test_preview_free_shipping_equals_fee(setup):
    client, address, *_ = setup
    make_coupon("SHIP", type="free_shipping", value=Decimal("0"))
    r = client.post("/api/orders/preview",
                    {"address_id": str(address.pk), "coupon_code": "SHIP"}, format="json")
    s = r.json()["summary"]
    assert s["shipping_fee"] == "600.00" and s["discount"] == "600.00"
    assert s["total"] == "2000.00" and s["coupon"]["free_shipping"] is True


@pytest.mark.django_db
def test_preview_invalid_cart_coupon_is_soft_but_creation_422(setup):
    client, address, *_ = setup
    coupon = make_coupon("PROMO10")
    apply(client, "PROMO10")
    Coupon.objects.filter(pk=coupon.pk).update(ends_at=NOW() - timedelta(minutes=1))
    r = client.post("/api/orders/preview", {"address_id": str(address.pk)}, format="json")
    assert r.status_code == 200
    s = r.json()["summary"]
    assert s["discount"] == "0.00" and s["total"] == "2600.00"
    assert s["coupon"]["valid"] is False and s["coupon"]["error"]["code"] == "COUPON_EXPIRED"
    r = place(client, address)
    assert r.status_code == 422 and err(r)["code"] == "COUPON_EXPIRED"
    assert Order.objects.count() == 0


@pytest.mark.django_db
def test_place_order_redeems_and_clears_cart_coupon(setup):
    client, address, product, _ = setup
    coupon = make_coupon("PROMO10", name="Rentrée")
    apply(client, "PROMO10")
    r = place(client, address)
    assert r.status_code == 201, r.content
    order = Order.objects.get(pk=r.json()["id"])
    assert order.discount == Decimal("200.00") and order.discount_label == "Rentrée"
    assert order.coupon_code == "PROMO10"
    assert order.total == Decimal("2400.00")
    redemption = CouponRedemption.objects.get(order=order)
    assert redemption.coupon == coupon and redemption.user == client.user
    assert redemption.amount == Decimal("200.00")
    assert Cart.objects.get(user=client.user).coupon is None
    detail = client.get(f"/api/orders/{order.pk}").json()
    assert detail["coupon_code"] == "PROMO10"


@pytest.mark.django_db
def test_place_order_explicit_code_without_cart_code(setup):
    client, address, *_ = setup
    make_coupon("FIX", type="fixed", value=Decimal("100"))
    r = place(client, address, coupon_code="Fix")
    assert r.status_code == 201
    assert Order.objects.get(pk=r.json()["id"]).discount == Decimal("100.00")


@pytest.mark.django_db
def test_place_order_invalid_explicit_code_rolls_back(setup):
    client, address, product, _ = setup
    make_coupon("ONCE", max_uses=1)
    stock = product.stock
    r = place(client, address, coupon_code="UNKNOWN")
    assert r.status_code == 422 and err(r)["code"] == "INVALID_COUPON"
    assert Order.objects.count() == 0 and CouponRedemption.objects.count() == 0
    product.refresh_from_db()
    assert product.stock == stock


@pytest.mark.django_db
def test_cancelled_order_frees_coupon_use(setup):
    client, address, product, _ = setup
    make_coupon("PROMO10")
    r = place(client, address, coupon_code="PROMO10")
    assert r.status_code == 201
    order_id = r.json()["id"]
    # Deja utilise (1 par client).
    add_to_cart(client, product, quantity=1)
    r2 = client.post("/api/orders/preview",
                     {"address_id": str(address.pk), "coupon_code": "PROMO10"}, format="json")
    assert r2.status_code == 422 and err(r2)["code"] == "COUPON_ALREADY_USED"
    r = client.post(f"/api/orders/{order_id}/cancel", {"reason": "changed_mind"}, format="json")
    assert r.status_code == 200, r.content
    r3 = client.post("/api/orders/preview",
                     {"address_id": str(address.pk), "coupon_code": "PROMO10"}, format="json")
    assert r3.status_code == 200 and r3.json()["summary"]["discount"] != "0.00"


@pytest.mark.django_db
def test_address_change_updates_free_shipping_discount(auth_client, admin_client):
    address = make_address(auth_client.user, wilaya=16)
    add_to_cart(auth_client, make_product("P", price="1000.00", stock=20), quantity=1)
    make_coupon("SHIP", type="free_shipping", value=Decimal("0"))
    r = place(auth_client, address, coupon_code="SHIP")
    assert r.status_code == 201, r.content
    order = Order.objects.get(pk=r.json()["id"])
    assert order.discount == order.shipping_fee == Decimal("600.00")
    from apps.shipping.models import WilayaDeliveryRate
    WilayaDeliveryRate.objects.create(wilaya_id=31, home_delivery_fee=Decimal("850.00"))
    res = admin_client.post(
        f"/api/admin/confirmations/{order.pk}/result",
        {"result": "address_change_requested", "address": address_payload(order, wilaya=31)},
        format="json",
    )
    assert res.status_code == 200, res.content
    order.refresh_from_db()
    assert order.shipping_fee == Decimal("850.00") and order.discount == Decimal("850.00")
    assert order.total == order.subtotal - order.discount + order.shipping_fee + order.tax
    assert order.coupon_redemption.amount == Decimal("850.00")


# --- Promotions produit : services ------------------------------------------------


def test_discount_label():
    p = Promotion(discount_type="percent", value=Decimal("30.00"))
    assert services.discount_label(p) == "-30%"
    p = Promotion(discount_type="fixed", value=Decimal("500"))
    assert services.discount_label(p) == "-500.00 DZD"


@pytest.mark.django_db
def test_save_promotion_applies_and_reverts(admin_client):
    product = make_product("Tee", price="1000.00")
    variant = make_variant(product, options={"size": "M"}, price=Decimal("1200.00"))
    plain = make_variant(product, options={"size": "L"})
    promotion = services.save_promotion(
        admin_client.user, dict(name="S", description="", discount_type="percent",
                                value=Decimal("20"), starts_at=NOW() - timedelta(hours=1),
                                ends_at=NOW() + timedelta(days=1), is_active=True),
        [product],
    )
    assert promotion.is_applied
    product.refresh_from_db(); variant.refresh_from_db(); plain.refresh_from_db()
    assert product.price == Decimal("800.00") and product.compare_at_price == Decimal("1000.00")
    assert variant.price == Decimal("960.00") and plain.price is None
    services.revert_promotion(promotion)
    product.refresh_from_db(); variant.refresh_from_db()
    assert product.price == Decimal("1000.00") and product.compare_at_price is None
    assert variant.price == Decimal("1200.00")


@pytest.mark.django_db
def test_apply_keeps_higher_existing_compare_at_price():
    product = make_product("Tee", price="1000.00", compare_at_price="1500.00")
    promotion = make_promotion([product], value="10")
    services.apply_promotion(promotion)
    product.refresh_from_db()
    assert product.price == Decimal("900.00") and product.compare_at_price == Decimal("1500.00")
    services.revert_promotion(promotion)
    product.refresh_from_db()
    assert product.price == Decimal("1000.00") and product.compare_at_price == Decimal("1500.00")


@pytest.mark.django_db
def test_revert_skips_price_changed_by_admin():
    product = make_product("Tee", price="1000.00")
    promotion = make_promotion([product], value="20")
    services.apply_promotion(promotion)
    product.refresh_from_db()
    product.price = Decimal("700.00")
    product.save()
    services.revert_promotion(promotion)
    product.refresh_from_db()
    assert product.price == Decimal("700.00")  # modifie par l'admin : conserve
    assert product.compare_at_price == Decimal("1000.00") or product.compare_at_price is None


@pytest.mark.django_db
def test_sync_promotions_and_command(capsys):
    started = make_product("Started", price="1000.00")
    future = make_product("Future", price="1000.00")
    ending = make_product("Ending", price="1000.00")
    p_started = make_promotion([started], name="A")
    p_future = make_promotion([future], name="F", starts=NOW() + timedelta(days=1),
                              ends=NOW() + timedelta(days=2))
    p_end = make_promotion([ending], name="E")
    services.apply_promotion(p_end)
    Promotion.objects.filter(pk=p_end.pk).update(ends_at=NOW() - timedelta(minutes=1),
                                                 starts_at=NOW() - timedelta(days=1))
    call_command("apply_promotions")
    out = capsys.readouterr().out
    assert "1 promotion(s) appliquee(s), 1 restauree(s)" in out
    for p in (started, future, ending):
        p.refresh_from_db()
    assert started.price == Decimal("800.00")
    assert future.price == Decimal("1000.00")
    assert ending.price == Decimal("1000.00")
    p_started.refresh_from_db(); p_future.refresh_from_db(); p_end.refresh_from_db()
    assert p_started.is_applied and not p_future.is_applied and not p_end.is_applied
    # La promotion future demarre : appliquee par sync.
    Promotion.objects.filter(pk=p_future.pk).update(starts_at=NOW() - timedelta(minutes=1))
    applied, reverted = services.sync_promotions()
    assert [p.pk for p in applied] == [p_future.pk] and reverted == []
    future.refresh_from_db()
    assert future.price == Decimal("800.00")


# --- Promotions produit : admin API -----------------------------------------------

PROMOS = "/api/admin/promotions"
COUPONS = "/api/admin/coupons"


@pytest.mark.django_db
@pytest.mark.parametrize(
    "method,path",
    [
        ("get", COUPONS), ("post", COUPONS), ("get", f"{COUPONS}/1"),
        ("patch", f"{COUPONS}/1"), ("delete", f"{COUPONS}/1"),
        ("get", f"{COUPONS}/1/redemptions"),
        ("get", PROMOS), ("post", PROMOS), ("get", f"{PROMOS}/1"),
        ("patch", f"{PROMOS}/1"), ("delete", f"{PROMOS}/1"),
    ],
)
def test_module12_admin_permissions(api_client, auth_client, method, path):
    assert getattr(auth_client, method)(path, {}, format="json").status_code == 403
    assert getattr(api_client, method)(path, {}, format="json").status_code == 401


@pytest.mark.django_db
def test_admin_promotion_create_applies_and_audits(admin_client):
    product = make_product("Tee", price="1000.00")
    r = admin_client.post(PROMOS, promo_payload([product]), format="json")
    assert r.status_code == 201, r.content
    body = r.json()
    assert body["is_applied"] is True and body["status"] == "active"
    assert body["label"] == "-25%" and body["product_count"] == 1
    assert body["products"][0]["original_price"] == "1000.00"
    assert body["products"][0]["promo_price"] == "750.00"
    product.refresh_from_db()
    assert product.price == Decimal("750.00") and product.compare_at_price == Decimal("1000.00")
    assert AuditLog.objects.filter(action="promotion.create").exists()


@pytest.mark.django_db
def test_admin_promotion_future_not_applied(admin_client):
    product = make_product("Tee", price="1000.00")
    r = admin_client.post(PROMOS, promo_payload(
        [product], starts_at=(NOW() + timedelta(days=1)).isoformat(),
        ends_at=(NOW() + timedelta(days=2)).isoformat()), format="json")
    assert r.status_code == 201
    assert r.json()["is_applied"] is False and r.json()["status"] == "scheduled"
    product.refresh_from_db()
    assert product.price == Decimal("1000.00")
    assert r.json()["products"][0]["promo_price"] == "750.00"


@pytest.mark.django_db
def test_admin_promotion_validation(admin_client):
    product = make_product("Tee", price="1000.00")
    end_before = admin_client.post(PROMOS, promo_payload(
        [product], ends_at=(NOW() - timedelta(days=1)).isoformat()), format="json")
    assert end_before.status_code == 400
    assert end_before.json()["error"]["code"] == "VALIDATION_ERROR"
    assert admin_client.post(PROMOS, promo_payload([product], value="100"),
                             format="json").status_code == 400
    assert admin_client.post(PROMOS, promo_payload([product], value="0"),
                             format="json").status_code == 400
    assert admin_client.post(PROMOS, promo_payload([]), format="json").status_code == 400
    r = admin_client.post(PROMOS, promo_payload([product], product_ids=[str(uuid.uuid4())]),
                          format="json")
    assert r.status_code == 400 and "product_ids" in r.json()["error"]["details"]
    assert admin_client.post(PROMOS, {}, format="json").status_code == 400
    assert Promotion.objects.count() == 0


@pytest.mark.django_db
def test_admin_promotion_overlap_and_exceeds_price(admin_client):
    product = make_product("Tee", price="1000.00")
    assert admin_client.post(PROMOS, promo_payload([product]), format="json").status_code == 201
    r = admin_client.post(PROMOS, promo_payload([product], name="Bis"), format="json")
    assert r.status_code == 422 and r.json()["error"]["code"] == "PROMOTION_OVERLAP"
    # Periodes qui ne se chevauchent pas : accepte.
    r = admin_client.post(PROMOS, promo_payload(
        [product], name="Plus tard",
        starts_at=(NOW() + timedelta(days=10)).isoformat(),
        ends_at=(NOW() + timedelta(days=11)).isoformat()), format="json")
    assert r.status_code == 201, r.content
    # Promotion inactive : pas de chevauchement.
    r = admin_client.post(PROMOS, promo_payload([product], name="Off", is_active=False),
                          format="json")
    assert r.status_code == 201
    cheap = make_product("Cheap", price="500.00")
    r = admin_client.post(PROMOS, promo_payload([cheap], discount_type="fixed", value="500"),
                          format="json")
    assert r.status_code == 422 and r.json()["error"]["code"] == "PROMOTION_EXCEEDS_PRICE"
    cheap.refresh_from_db()
    assert cheap.price == Decimal("500.00")


@pytest.mark.django_db
def test_admin_promotion_patch_restarts_from_original_prices(admin_client):
    product = make_product("Tee", price="1000.00")
    pid = admin_client.post(PROMOS, promo_payload([product]), format="json").json()["id"]
    r = admin_client.patch(f"{PROMOS}/{pid}", {"value": "50"}, format="json")
    assert r.status_code == 200, r.content
    product.refresh_from_db()
    assert product.price == Decimal("500.00") and product.compare_at_price == Decimal("1000.00")
    assert r.json()["products"][0]["original_price"] == "1000.00"
    # Fixe = prix d'origine (et non le prix remise) => refuse.
    r = admin_client.patch(f"{PROMOS}/{pid}", {"discount_type": "fixed", "value": "1000"},
                           format="json")
    assert r.status_code == 422 and r.json()["error"]["code"] == "PROMOTION_EXCEEDS_PRICE"
    assert AuditLog.objects.filter(action="promotion.update").exists()
    # Desactiver : prix restaures.
    r = admin_client.patch(f"{PROMOS}/{pid}", {"is_active": False}, format="json")
    assert r.status_code == 200 and r.json()["status"] == "inactive"
    product.refresh_from_db()
    assert product.price == Decimal("1000.00") and product.compare_at_price is None


@pytest.mark.django_db
def test_admin_promotion_delete_restores(admin_client):
    product = make_product("Tee", price="1000.00")
    pid = admin_client.post(PROMOS, promo_payload([product]), format="json").json()["id"]
    r = admin_client.delete(f"{PROMOS}/{pid}")
    assert r.status_code == 204
    product.refresh_from_db()
    assert product.price == Decimal("1000.00") and product.compare_at_price is None
    assert not Promotion.objects.exists()
    assert AuditLog.objects.filter(action="promotion.delete").exists()
    assert admin_client.get(f"{PROMOS}/{pid}").status_code == 404
    assert admin_client.delete(f"{PROMOS}/{pid}").status_code == 404


@pytest.mark.django_db
def test_admin_promotion_list_tabs_and_search(admin_client):
    a, b, c, d = (make_product(n, price="1000.00") for n in ("Alpha", "Beta", "Gamma", "Delta"))
    make_promotion([a], name="Active promo")
    make_promotion([b], name="Future promo", starts=NOW() + timedelta(days=1),
                   ends=NOW() + timedelta(days=2))
    make_promotion([c], name="Old promo", starts=NOW() - timedelta(days=3),
                   ends=NOW() - timedelta(days=2))
    make_promotion([d], name="Off promo", is_active=False)
    r = admin_client.get(PROMOS)
    assert r.status_code == 200 and r.json()["meta"]["total"] == 4
    counts = r.json()["meta"]["counts"]
    assert counts == {"all": 4, "active": 1, "scheduled": 1, "expired": 1, "inactive": 1}
    for tab, name in (("active", "Active promo"), ("scheduled", "Future promo"),
                      ("expired", "Old promo"), ("inactive", "Off promo")):
        data = admin_client.get(PROMOS, {"tab": tab}).json()["data"]
        assert [p["name"] for p in data] == [name]
    assert [p["name"] for p in admin_client.get(PROMOS, {"q": "Gamma"}).json()["data"]] == [
        "Old promo"
    ]
    assert admin_client.get(PROMOS, {"q": "future"}).json()["meta"]["total"] == 1


@pytest.mark.django_db
def test_admin_promotion_detail(admin_client):
    product = make_product("Tee", price="1000.00")
    promotion = make_promotion([product])
    body = admin_client.get(f"{PROMOS}/{promotion.pk}").json()
    assert body["name"] == "Soldes" and body["products"][0]["name"] == "Tee"
    assert admin_client.get(f"{PROMOS}/999999").status_code == 404


# --- Codes promo : admin API ------------------------------------------------------


@pytest.mark.django_db
def test_admin_coupon_create(admin_client):
    r = admin_client.post(COUPONS, coupon_payload(), format="json")
    assert r.status_code == 201, r.content
    body = r.json()
    assert body["code"] == "ETE25" and body["value"] == "25.00" and body["status"] == "active"
    assert body["stats"]["uses"] == 0 and body["stats"]["remaining"] is None
    assert body["recent_redemptions"] == []
    assert Coupon.objects.get(code="ETE25").created_by == admin_client.user
    assert AuditLog.objects.filter(action="coupon.create").exists()


@pytest.mark.django_db
def test_admin_coupon_create_conflict_case_insensitive(admin_client):
    make_coupon("ETE25")
    r = admin_client.post(COUPONS, coupon_payload(code="ete25"), format="json")
    assert r.status_code == 409 and r.json()["error"]["code"] == "COUPON_CODE_TAKEN"


@pytest.mark.django_db
@pytest.mark.parametrize("payload", [
    {"code": "ab"}, {"code": "bad code!"}, {"name": ""},
    {"type": "weird"}, {"type": "percent", "value": "0"}, {"type": "percent", "value": "101"},
    {"type": "fixed", "value": "0"}, {"value": "-5"}, {"max_uses": 0},
    {"starts_at": "2030-01-02T00:00:00Z", "ends_at": "2030-01-01T00:00:00Z"},
])
def test_admin_coupon_create_validation(admin_client, payload):
    r = admin_client.post(COUPONS, coupon_payload(**payload), format="json")
    assert r.status_code == 400, r.content
    assert r.json()["error"]["code"] == "VALIDATION_ERROR"
    assert Coupon.objects.count() == 0


@pytest.mark.django_db
def test_admin_coupon_percent_100_allowed_and_free_shipping_value_reset(admin_client):
    assert admin_client.post(COUPONS, coupon_payload(code="FULL", value="100"),
                             format="json").status_code == 201
    r = admin_client.post(COUPONS, coupon_payload(code="SHIP", type="free_shipping",
                                                  value="0", max_discount="50"), format="json")
    assert r.status_code == 201, r.content
    assert r.json()["max_discount"] is None


@pytest.mark.django_db
def test_admin_coupon_patch_and_audit(admin_client):
    coupon = make_coupon("ETE25")
    r = admin_client.patch(f"{COUPONS}/{coupon.pk}",
                           {"value": "30", "is_public": True}, format="json")
    assert r.status_code == 200, r.content
    coupon.refresh_from_db()
    assert coupon.value == Decimal("30.00") and coupon.is_public is True
    assert AuditLog.objects.filter(action="coupon.update").exists()
    # Valeur invalide selon le type existant
    assert admin_client.patch(f"{COUPONS}/{coupon.pk}", {"value": "150"},
                              format="json").status_code == 400
    make_coupon("OTHER")
    r = admin_client.patch(f"{COUPONS}/{coupon.pk}", {"code": "other"}, format="json")
    assert r.status_code == 409 and r.json()["error"]["code"] == "COUPON_CODE_TAKEN"
    assert admin_client.patch(f"{COUPONS}/9999", {"value": "5"}, format="json").status_code == 404


@pytest.mark.django_db
def test_admin_coupon_used_cannot_rename_or_delete(admin_client, auth_client):
    make_order(auth_client)
    order = Order.objects.get()
    coupon = make_coupon("USED")
    CouponRedemption.objects.create(coupon=coupon, user=auth_client.user, order=order,
                                    amount=Decimal("100"))
    r = admin_client.patch(f"{COUPONS}/{coupon.pk}", {"code": "RENAMED"}, format="json")
    assert r.status_code == 422 and r.json()["error"]["code"] == "COUPON_USED"
    # Meme code (autre casse) : autorise.
    assert admin_client.patch(f"{COUPONS}/{coupon.pk}", {"code": "used", "name": "N"},
                              format="json").status_code == 200
    r = admin_client.delete(f"{COUPONS}/{coupon.pk}")
    assert r.status_code == 422 and r.json()["error"]["code"] == "COUPON_USED"
    assert Coupon.objects.filter(pk=coupon.pk).exists()


@pytest.mark.django_db
def test_admin_coupon_delete_unused(admin_client):
    coupon = make_coupon("BYE")
    assert admin_client.delete(f"{COUPONS}/{coupon.pk}").status_code == 204
    assert not Coupon.objects.exists()
    assert AuditLog.objects.filter(action="coupon.delete").exists()
    assert admin_client.delete(f"{COUPONS}/{coupon.pk}").status_code == 404


@pytest.mark.django_db
def test_admin_coupon_stats_and_redemptions(admin_client, auth_client, other_client):
    o1 = make_order(auth_client, name="A", price="1000.00")
    o2 = make_order(other_client, name="B", price="2000.00")
    o3 = make_order(auth_client, name="C", price="3000.00")
    coupon = make_coupon("STAT", max_uses=10, max_uses_per_user=None)
    CouponRedemption.objects.create(coupon=coupon, user=auth_client.user, order=o1,
                                    amount=Decimal("100"))
    CouponRedemption.objects.create(coupon=coupon, user=other_client.user, order=o2,
                                    amount=Decimal("200"))
    CouponRedemption.objects.create(coupon=coupon, user=auth_client.user, order=o3,
                                    amount=Decimal("300"))
    Order.objects.filter(pk=o3.pk).update(status="cancelled")
    body = admin_client.get(f"{COUPONS}/{coupon.pk}").json()
    st = body["stats"]
    assert st["uses"] == 2 and st["customers"] == 2 and st["cancelled"] == 1
    assert st["discount_total"] == "300.00" and st["remaining"] == 8
    assert Decimal(st["revenue"]) == o1.total + o2.total
    assert len(body["recent_redemptions"]) == 3
    assert body["uses"] == 2
    r = admin_client.get(f"{COUPONS}/{coupon.pk}/redemptions", {"limit": 2})
    assert r.status_code == 200
    assert r.json()["meta"]["total"] == 3 and len(r.json()["data"]) == 2
    assert {"order", "customer", "amount"} <= set(r.json()["data"][0])
    assert admin_client.get(f"{COUPONS}/9999/redemptions").status_code == 404


@pytest.mark.django_db
def test_admin_coupon_list_tabs_filters_sort_export(admin_client, auth_client):
    make_coupon("ACTIVE1", type="percent")
    make_coupon("SCHED", type="fixed", value=Decimal("100"), starts_at=NOW() + timedelta(days=1))
    make_coupon("EXPIRED", ends_at=NOW() - timedelta(days=1))
    make_coupon("INACT", is_active=False)
    r = admin_client.get(COUPONS)
    assert r.status_code == 200
    assert r.json()["meta"]["counts"] == {
        "all": 4, "active": 1, "scheduled": 1, "expired": 1, "inactive": 1
    }
    for tab, code in (("active", "ACTIVE1"), ("scheduled", "SCHED"), ("expired", "EXPIRED"),
                      ("inactive", "INACT")):
        assert [c["code"] for c in admin_client.get(COUPONS, {"tab": tab}).json()["data"]] == [code]
    assert [c["code"] for c in admin_client.get(COUPONS, {"type": "fixed"}).json()["data"]] == [
        "SCHED"
    ]
    assert [c["code"] for c in admin_client.get(COUPONS, {"q": "expi"}).json()["data"]] == [
        "EXPIRED"
    ]
    # Tri par utilisations
    order = make_order(auth_client)
    CouponRedemption.objects.create(coupon=Coupon.objects.get(code="SCHED"),
                                    user=auth_client.user, order=order, amount=Decimal("1"))
    data = admin_client.get(COUPONS, {"sort": "-uses"}).json()["data"]
    assert data[0]["code"] == "SCHED" and data[0]["uses"] == 1
    data = admin_client.get(COUPONS, {"sort": "code"}).json()["data"]
    assert [c["code"] for c in data] == sorted(c["code"] for c in data)
    r = admin_client.get(COUPONS, {"export": "csv"})
    assert r.status_code == 200 and "text/csv" in r["Content-Type"]
    rows = list(csv.reader(
        io.StringIO(b"".join(r.streaming_content).decode("utf-8-sig")), delimiter=";"))
    assert rows[0][0] == "Code" and len(rows) == 5


# --- API publique -----------------------------------------------------------------


@pytest.mark.django_db
def test_public_promotions_running_only_with_published_products(api_client):
    on = make_product("On", price="1000.00")
    draft = make_product("Draft", price="1000.00", status="draft")
    running = make_promotion([on, draft], name="Running", value="30")
    services.apply_promotion(running)
    make_promotion([make_product("F", price="10.00")], name="Future",
                   starts=NOW() + timedelta(days=1), ends=NOW() + timedelta(days=2))
    # Promotion sans produit publie : masquee.
    make_promotion([make_product("D2", price="10.00", status="draft")], name="OnlyDraft")
    make_promotion([make_product("Off", price="10.00")], name="Off", is_active=False)
    r = api_client.get("/api/promotions")
    assert r.status_code == 200
    body = r.json()
    assert [p["name"] for p in body["data"]] == ["Running"]
    p = body["data"][0]
    assert p["label"] == "-30%" and p["product_count"] == 1
    assert [x["name"] for x in p["products"]] == ["On"]
    assert body["meta"]["total"] == 1


@pytest.mark.django_db
def test_public_promotions_coupons(api_client):
    make_coupon("PUB", is_public=True, name="Public")
    make_coupon("PRIV", is_public=False)
    make_coupon("OFF", is_public=True, is_active=False)
    make_coupon("OLD", is_public=True, ends_at=NOW() - timedelta(days=1))
    make_coupon("SOON", is_public=True, starts_at=NOW() + timedelta(days=1))
    make_coupon("FULL", is_public=True, max_uses=1)
    body = api_client.get("/api/promotions").json()
    assert {c["code"] for c in body["coupons"]} == {"PUB", "FULL"}
    assert body["meta"]["coupons"] == 2
    assert set(body["coupons"][0]) >= {"code", "name", "type", "value", "ends_at"}


@pytest.mark.django_db
def test_public_coupon_hidden_when_exhausted(api_client, auth_client):
    order = make_order(auth_client)
    coupon = make_coupon("FULL", is_public=True, max_uses=1)
    red = CouponRedemption.objects.create(coupon=coupon, user=auth_client.user, order=order,
                                          amount=Decimal("1"))
    assert api_client.get("/api/promotions").json()["coupons"] == []
    Order.objects.filter(pk=red.order_id).update(status="cancelled")
    assert len(api_client.get("/api/promotions").json()["coupons"]) == 1


@pytest.mark.django_db
def test_products_on_sale_and_promotion_filters(api_client):
    sale = make_product("Sale", price="800.00", compare_at_price="1000.00")
    normal = make_product("Normal", price="500.00")
    promo_product = make_product("Promo", price="1000.00")
    other = make_product("Other", price="1000.00")
    p1 = make_promotion([promo_product], name="P1")
    services.apply_promotion(p1)
    p2 = make_promotion([other], name="P2", starts=NOW() + timedelta(days=1),
                        ends=NOW() + timedelta(days=2))
    names = lambda r: {x["name"] for x in r.json()["data"]}  # noqa: E731
    r = api_client.get("/api/products", {"on_sale": "true"})
    assert names(r) == {"Sale", "Promo"}
    assert names(api_client.get("/api/products")) == {"Sale", "Normal", "Promo", "Other"}
    assert names(api_client.get("/api/products", {"promotion": p1.pk})) == {"Promo"}
    assert names(api_client.get("/api/products", {"promotion": p2.pk})) == set()
    assert api_client.get("/api/products", {"promotion": "0"}).status_code == 400
    assert normal.pk


@pytest.mark.django_db
def test_seed_dev_promotions_idempotent(settings):
    settings.DEBUG = True
    call_command("seed_dev")
    call_command("seed_dev")
    assert Coupon.objects.filter(code__in=["BACK2SCHOOL", "BIENVENUE500", "LIVRAISON"]).count() == 3
    assert Coupon.objects.get(code="LIVRAISON").is_public is False
    assert Promotion.objects.filter(name="Summer sale").count() == 1
    promotion = Promotion.objects.get(name="Summer sale")
    assert promotion.is_applied and promotion.items.count() > 0
    for item in promotion.items.select_related("product"):
        assert item.product.price == services.promo_price(item.original_price, promotion)
