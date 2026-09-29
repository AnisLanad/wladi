"""Tests du Module 8 — alertes de stock, depublication automatique, geo communes."""
import pytest

from apps.backoffice.models import AdminNotification, AuditLog, StoreSettings
from apps.catalog import services as catalog_services
from apps.catalog.models import Product
from tests.test_catalog import make_product, make_variant

ALERTS = "/api/admin/stock-alerts"


def set_store(**kw):
    StoreSettings.load()
    StoreSettings.objects.update(**kw)


def move(product, new_stock):
    previous = product.stock
    product.stock = new_stock
    product.save(update_fields=["stock"])
    return catalog_services.sync_stock(product, previous_stock=previous)


def notifs(title_part):
    return AdminNotification.objects.filter(kind="stock_alert", title__contains=title_part)


@pytest.mark.django_db
def test_low_stock_alert_on_crossing_threshold(admin_client):
    set_store(critical_stock_threshold=5)
    p = make_product("Tee", stock=20)
    move(p, 10)
    assert notifs("Stock critique").count() == 0
    move(p, 5)  # egalite avec le seuil : alerte
    assert notifs("Stock critique").count() == 1
    move(p, 3)  # deja sous le seuil : pas de nouvelle alerte
    assert notifs("Stock critique").count() == 1


@pytest.mark.django_db
def test_no_low_stock_alert_when_reaching_zero(admin_client):
    set_store(critical_stock_threshold=5)
    p = make_product("Tee", stock=8)
    move(p, 0)
    assert notifs("Stock critique").count() == 0
    assert AdminNotification.objects.filter(kind="stock_alert").count() == 1  # rupture


@pytest.mark.django_db
def test_low_stock_alert_with_variants(admin_client):
    set_store(critical_stock_threshold=5)
    p = make_product("Var", stock=0)
    v1 = make_variant(p, options={"size": "S"}, stock=4)
    make_variant(p, options={"size": "M"}, stock=4)
    catalog_services.sync_stock(p, previous_stock=8)
    assert notifs("Stock critique").count() == 0
    v1.stock = 0
    v1.save()
    catalog_services.sync_stock(p, previous_stock=8)
    p.refresh_from_db()
    assert p.stock == 4 and notifs("Stock critique").count() == 1


@pytest.mark.django_db
def test_auto_unpublish_on_stockout(admin_client):
    set_store(auto_unpublish_out_of_stock=True)
    p = make_product("Tee", stock=3)
    move(p, 0)
    p.refresh_from_db()
    assert p.status == Product.Status.DRAFT
    assert AuditLog.objects.filter(action="product.auto_unpublish").exists()


@pytest.mark.django_db
def test_no_auto_unpublish_when_disabled_or_backorder(admin_client):
    set_store(auto_unpublish_out_of_stock=False)
    a = make_product("A", stock=3)
    move(a, 0)
    a.refresh_from_db()
    assert a.status == Product.Status.PUBLISHED
    set_store(auto_unpublish_out_of_stock=True)
    b = make_product("B", stock=3, allow_backorder=True)
    move(b, 0)
    b.refresh_from_db()
    assert b.status == Product.Status.PUBLISHED


@pytest.mark.django_db
def test_stock_alerts_endpoint(admin_client):
    set_store(critical_stock_threshold=5)
    make_product("Out1", stock=0)
    make_product("Low1", stock=2)
    make_product("Low2", stock=5)
    make_product("Fine", stock=6)
    make_product("Backorder", stock=0, allow_backorder=True)
    make_product("Archived out", stock=0, status=Product.Status.ARCHIVED)
    make_product("Archived low", stock=1, status=Product.Status.ARCHIVED)
    body = admin_client.get(ALERTS).json()
    assert body["threshold"] == 5
    assert body["out_of_stock"]["count"] == 1
    assert [p["name"] for p in body["out_of_stock"]["products"]] == ["Out1"]
    assert body["low_stock"]["count"] == 2
    assert [p["name"] for p in body["low_stock"]["products"]] == ["Low1", "Low2"]
    assert {"id", "name", "stock", "status"} <= set(body["low_stock"]["products"][0])


@pytest.mark.django_db
def test_stock_alerts_limits_rows_but_counts_all(admin_client):
    set_store(critical_stock_threshold=5)
    for i in range(7):
        make_product(f"Low{i}", stock=1)
    body = admin_client.get(ALERTS).json()
    assert body["low_stock"]["count"] == 7 and len(body["low_stock"]["products"]) == 5


@pytest.mark.django_db
def test_stock_alerts_follows_workflow_threshold(admin_client):
    make_product("Mid", stock=8)
    assert admin_client.get(ALERTS).json()["low_stock"]["count"] == 0
    admin_client.patch("/api/admin/settings/workflow", {"critical_stock_threshold": 10},
                       format="json")
    assert admin_client.get(ALERTS).json()["low_stock"]["count"] == 1


# --- Communes ----------------------------------------------------------------------


@pytest.mark.django_db
def test_admin_communes(admin_client):
    r = admin_client.get("/api/admin/geo/communes", {"wilaya": 16})
    assert r.status_code == 200
    body = r.json()
    assert body["meta"]["total"] == len(body["data"]) > 0
    assert {"id", "name"} <= set(body["data"][0])
    assert admin_client.get("/api/admin/geo/communes", {"wilaya": 31}).json()["data"] != body["data"]


@pytest.mark.django_db
@pytest.mark.parametrize("params", [{}, {"wilaya": "abc"}, {"wilaya": 999}])
def test_admin_communes_invalid_wilaya_400(admin_client, params):
    r = admin_client.get("/api/admin/geo/communes", params)
    assert r.status_code == 400
