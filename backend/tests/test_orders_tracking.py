"""Tests du Module 8 — suivi client (« Mes achats », reorder) et synchronisation Yalidine."""
import uuid
from datetime import timedelta

import pytest
from django.utils import timezone

from apps.backoffice.models import StoreSettings
from apps.cart.models import CartItem
from apps.catalog.models import Product
from apps.orders import services
from apps.orders.models import Order
from apps.shipping.yalidine import YalidineError
from tests.test_catalog import make_product
from tests.test_orders import (  # noqa: F401  (fixtures reutilisees)
    _media_tmp,
    add_to_cart,
    make_address,
    other_client,
    place,
)
from tests.test_orders_admin import make_order, shop  # noqa: F401


class FakeStatusClient:
    def __init__(self, statuses=None, error=None):
        self.statuses = statuses or {}
        self.error = error
        self.calls = []

    def parcel_status(self, tracking):
        self.calls.append(tracking)
        if self.error:
            raise self.error
        return self.statuses.get(tracking)


def shipped(order, tracking="TRK1", status="shipped", **extra):
    Order.objects.filter(pk=order.pk).update(
        status=status, tracking_number=tracking, delivery_service="yalidine", **extra
    )
    order.refresh_from_db()
    return order


# --- Liste client ------------------------------------------------------------------


@pytest.mark.django_db
def test_orders_list_requires_auth(api_client):
    assert api_client.get("/api/orders").status_code == 401


@pytest.mark.django_db
def test_orders_list_tabs_counts_and_isolation(shop, other_client):
    a, b, c, d = (make_order(shop, name=n) for n in "ABCD")
    Order.objects.filter(pk=b.pk).update(status="shipped")
    Order.objects.filter(pk=c.pk).update(status="delivered")
    Order.objects.filter(pk=d.pk).update(status="cancelled")
    make_order(other_client, name="Autre")
    body = shop.get("/api/orders").json()
    assert body["meta"]["total"] == 4
    assert body["meta"]["counts"] == {"in_progress": 2, "completed": 1, "cancelled": 1}
    assert {"page", "limit"} <= set(body["meta"])
    for tab, ids in [("in_progress", {a.pk, b.pk}), ("completed", {c.pk}),
                     ("cancelled", {d.pk})]:
        data = shop.get("/api/orders", {"tab": tab}).json()["data"]
        assert {r["id"] for r in data} == {str(i) for i in ids}
    data = shop.get("/api/orders", {"status": "shipped"}).json()["data"]
    assert [r["id"] for r in data] == [str(b.pk)]
    assert other_client.get("/api/orders").json()["meta"]["total"] == 1


@pytest.mark.django_db
def test_orders_list_pagination_and_order(shop):
    orders = [make_order(shop, name=f"P{i}") for i in range(3)]
    body = shop.get("/api/orders", {"limit": 2, "page": 1}).json()
    assert len(body["data"]) == 2 and body["meta"]["total"] == 3
    assert body["data"][0]["id"] == str(orders[-1].pk)  # plus recentes d'abord
    assert len(shop.get("/api/orders", {"limit": 2, "page": 2}).json()["data"]) == 1


# --- Detail client -----------------------------------------------------------------


@pytest.mark.django_db
def test_detail_tracking_url_flags(shop, settings):
    settings.YALIDINE_TRACKING_URL = "https://track.test/?t={tracking}"
    order = make_order(shop)
    body = shop.get(f"/api/orders/{order.pk}").json()
    assert body["tracking_url"] is None
    assert body["awaiting_call"] is True and body["callback_at"] is None
    assert body["can_reorder"] is False and body["can_review"] is False
    shipped(order, tracking="AB 12")
    body = shop.get(f"/api/orders/{order.pk}").json()
    assert body["tracking_url"] == "https://track.test/?t=AB%2012"
    assert body["awaiting_call"] is False
    Order.objects.filter(pk=order.pk).update(status="delivered")
    body = shop.get(f"/api/orders/{order.pk}").json()
    assert body["can_review"] is True and body["can_reorder"] is True
    Order.objects.filter(pk=order.pk).update(status="cancelled")
    body = shop.get(f"/api/orders/{order.pk}").json()
    assert body["can_review"] is False and body["can_reorder"] is True


@pytest.mark.django_db
def test_tracking_url_manual_carrier_is_none(shop):
    order = make_order(shop)
    Order.objects.filter(pk=order.pk).update(tracking_number="X1", delivery_service="manual")
    order.refresh_from_db()
    assert services.tracking_url(order) is None


# --- Reorder -----------------------------------------------------------------------


REORDER = "/api/orders/{}/reorder"


@pytest.mark.django_db
def test_reorder_requires_auth(api_client):
    assert api_client.post(REORDER.format(uuid.uuid4())).status_code == 401


@pytest.mark.django_db
def test_reorder_adds_available_and_skips_unavailable(shop):
    address = make_address(shop.user)
    good = make_product("Good", price="1000.00", stock=20)
    gone = make_product("Gone", price="500.00", stock=20)
    add_to_cart(shop, good, quantity=2)
    add_to_cart(shop, gone, quantity=1)
    order = Order.objects.get(pk=place(shop, address).json()["id"])
    Product.objects.filter(pk=gone.pk).update(status=Product.Status.DRAFT)
    r = shop.post(REORDER.format(order.pk))
    assert r.status_code == 200, r.content
    body = r.json()
    assert [(a["name"], a["quantity"]) for a in body["added"]] == [("Good", 2)]
    assert [(s["name"], s["reason"]) for s in body["skipped"]] == [("Gone", "unavailable")]
    assert CartItem.objects.get(cart__user=shop.user).quantity == 2


@pytest.mark.django_db
def test_reorder_caps_quantity_to_stock_and_max(shop):
    address = make_address(shop.user)
    product = make_product("Cap", price="1000.00", stock=5)
    add_to_cart(shop, product, quantity=5)
    order = Order.objects.get(pk=place(shop, address).json()["id"])
    Product.objects.filter(pk=product.pk).update(stock=3)
    body = shop.post(REORDER.format(order.pk)).json()
    assert body["added"][0]["quantity"] == 3 and body["added"][0]["requested"] == 5
    # plafond par article
    StoreSettings.load()
    StoreSettings.objects.update(max_qty_per_order=1)
    CartItem.objects.all().delete()
    body = shop.post(REORDER.format(order.pk)).json()
    assert body["added"][0]["quantity"] == 1


@pytest.mark.django_db
def test_reorder_nothing_addable_422(shop):
    address = make_address(shop.user)
    product = make_product("Old", price="1000.00", stock=5)
    add_to_cart(shop, product, quantity=1)
    order = Order.objects.get(pk=place(shop, address).json()["id"])
    Product.objects.filter(pk=product.pk).update(status=Product.Status.ARCHIVED)
    r = shop.post(REORDER.format(order.pk))
    assert r.status_code == 422 and r.json()["error"]["code"] == "NOTHING_TO_REORDER"
    assert not CartItem.objects.filter(cart__user=shop.user).exists()


@pytest.mark.django_db
def test_reorder_out_of_stock_skipped_with_reason(shop):
    address = make_address(shop.user)
    ok = make_product("Ok", price="1000.00", stock=10)
    out = make_product("Out", price="1000.00", stock=5)
    add_to_cart(shop, ok, quantity=1)
    add_to_cart(shop, out, quantity=1)
    order = Order.objects.get(pk=place(shop, address).json()["id"])
    Product.objects.filter(pk=out.pk).update(stock=0)
    body = shop.post(REORDER.format(order.pk)).json()
    assert [s["reason"] for s in body["skipped"]] == ["out_of_stock"]


@pytest.mark.django_db
def test_reorder_other_customers_order_404(shop, other_client):
    order = make_order(other_client)
    assert shop.post(REORDER.format(order.pk)).status_code == 404
    assert shop.post(REORDER.format(uuid.uuid4())).status_code == 404


# --- Synchronisation Yalidine ------------------------------------------------------


@pytest.mark.django_db
def test_apply_carrier_status_out_for_delivery_and_delivered(shop):
    order = shipped(make_order(shop))
    assert services.apply_carrier_status(order, "Sorti en livraison") is not None
    order.refresh_from_db()
    assert order.status == "out_for_delivery" and order.carrier_status == "Sorti en livraison"
    assert order.carrier_synced_at is not None
    services.apply_carrier_status(order, "Livré")
    order.refresh_from_db()
    assert order.status == "delivered" and order.payment_status == "paid"


@pytest.mark.django_db
def test_apply_carrier_status_unknown_records_only(shop):
    order = shipped(make_order(shop))
    assert services.apply_carrier_status(order, "Centre de tri") is None
    order.refresh_from_db()
    assert order.status == "shipped" and order.carrier_status == "Centre de tri"


@pytest.mark.django_db
def test_apply_carrier_status_same_or_invalid_transition_ignored(shop):
    order = shipped(make_order(shop), status="out_for_delivery")
    assert services.apply_carrier_status(order, "En livraison") is None
    # une commande annulee ne repart pas
    Order.objects.filter(pk=order.pk).update(status="cancelled")
    order.refresh_from_db()
    assert services.apply_carrier_status(order, "Livré") is None
    order.refresh_from_db()
    assert order.status == "cancelled"


@pytest.mark.django_db
def test_sync_carrier_statuses_updates_and_respects_interval(shop, settings):
    settings.YALIDINE_SYNC_MINUTES = 30
    a = shipped(make_order(shop, name="A"), tracking="A1")
    b = shipped(make_order(shop, name="B"), tracking="B1",
                carrier_synced_at=timezone.now() - timedelta(minutes=5))
    c = shipped(make_order(shop, name="C"), tracking="C1",
                carrier_synced_at=timezone.now() - timedelta(minutes=45))
    client = FakeStatusClient({"A1": "Livré", "B1": "Livré", "C1": "Sorti en livraison"})
    assert services.sync_carrier_statuses(client=client) == 2
    assert sorted(client.calls) == ["A1", "C1"]
    a.refresh_from_db(), b.refresh_from_db(), c.refresh_from_db()
    assert (a.status, b.status, c.status) == ("delivered", "shipped", "out_for_delivery")


@pytest.mark.django_db
def test_sync_carrier_statuses_ignores_non_yalidine_and_no_tracking(shop):
    manual = shipped(make_order(shop, name="M"), tracking="M1")
    Order.objects.filter(pk=manual.pk).update(delivery_service="manual")
    shipped(make_order(shop, name="N"), tracking="")
    client = FakeStatusClient({"M1": "Livré"})
    assert services.sync_carrier_statuses(client=client) == 0
    assert client.calls == []


@pytest.mark.django_db
def test_sync_carrier_statuses_no_client_returns_zero(shop):
    shipped(make_order(shop))
    assert services.sync_carrier_statuses() == 0


@pytest.mark.django_db
def test_sync_carrier_statuses_network_error_stops_without_crash(shop):
    shipped(make_order(shop, name="A"), tracking="A1")
    shipped(make_order(shop, name="B"), tracking="B1")
    client = FakeStatusClient(error=YalidineError("timeout", status=None))
    assert services.sync_carrier_statuses(client=client) == 0
    assert len(client.calls) == 1  # arret apres le premier echec reseau


@pytest.mark.django_db
def test_sync_carrier_statuses_http_error_continues(shop):
    shipped(make_order(shop, name="A"), tracking="A1")
    shipped(make_order(shop, name="B"), tracking="B1")
    client = FakeStatusClient(error=YalidineError("not found", status=404))
    assert services.sync_carrier_statuses(client=client) == 0
    assert len(client.calls) == 2
