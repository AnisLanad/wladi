"""Tests du Module 5 — Panier (`apps.cart`)."""
import uuid

import pytest
from rest_framework.test import APIClient
from rest_framework_simplejwt.tokens import RefreshToken

from apps.backoffice.models import StoreSettings
from apps.cart.models import Cart, CartItem
from apps.catalog.models import Product
from tests.test_catalog import make_category, make_product, make_variant

DRAFT = Product.Status.DRAFT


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


def add(client, product, **body):
    body.setdefault("product_id", str(product.pk))
    return client.post("/api/cart/items", body, format="json")


def err(response):
    return response.json()["error"]


# --- Auth ---------------------------------------------------------------------


@pytest.mark.django_db
@pytest.mark.parametrize(
    "method,path",
    [
        ("get", "/api/cart"),
        ("patch", "/api/cart"),
        ("delete", "/api/cart"),
        ("post", "/api/cart/items"),
        ("patch", f"/api/cart/items/{uuid.uuid4()}"),
        ("delete", f"/api/cart/items/{uuid.uuid4()}"),
        ("post", "/api/cart/merge"),
    ],
)
def test_cart_routes_require_auth(api_client, method, path):
    assert getattr(api_client, method)(path).status_code == 401


# --- GET / PATCH / DELETE /api/cart ------------------------------------------


@pytest.mark.django_db
def test_get_creates_empty_cart(auth_client):
    r = auth_client.get("/api/cart")
    assert r.status_code == 200
    body = r.json()
    assert body["items"] == []
    s = body["summary"]
    assert s["count"] == 0 and s["quantity"] == 0 and s["selected_count"] == 0
    assert s["subtotal"] == "0.00" and s["total"] == "0.00" and s["discount"] == "0.00"
    assert s["max_qty_per_order"] == 10
    assert s["has_issues"] is False and s["can_checkout"] is False
    assert Cart.objects.filter(user=auth_client.user).exists()


@pytest.mark.django_db
def test_select_all_and_validation(auth_client):
    a, b = make_product("A"), make_product("B")
    add(auth_client, a)
    add(auth_client, b)
    r = auth_client.patch("/api/cart", {"selected": False}, format="json")
    assert r.status_code == 200
    assert r.json()["summary"]["selected_count"] == 0
    assert r.json()["summary"]["can_checkout"] is False
    r = auth_client.patch("/api/cart", {"selected": True}, format="json")
    assert r.json()["summary"]["selected_count"] == 2
    r = auth_client.patch("/api/cart", {}, format="json")
    assert r.status_code == 400
    assert err(r)["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
def test_clear_cart(auth_client, other_client):
    p = make_product("A")
    add(auth_client, p)
    add(other_client, p)
    assert auth_client.delete("/api/cart").status_code == 204
    assert auth_client.get("/api/cart").json()["items"] == []
    assert len(other_client.get("/api/cart").json()["items"]) == 1


# --- POST /api/cart/items ----------------------------------------------------


@pytest.mark.django_db
def test_add_item_nominal_without_variant(auth_client):
    p = make_product("A", price="1500.00", compare_at_price="2000.00")
    r = add(auth_client, p, quantity=2)
    assert r.status_code == 201
    body = r.json()
    line = body["items"][0]
    assert line["variant_id"] is None
    assert line["quantity"] == 2
    assert line["unit_price"] == "1500.00" and line["line_total"] == "3000.00"
    assert line["status"] == "available" and line["selected"] is True
    assert line["available_stock"] == 5 and line["max_quantity"] == 5
    assert line["is_backorder"] is False and line["backorder_lead_time"] is None
    s = body["summary"]
    assert (s["count"], s["quantity"], s["selected_count"]) == (1, 2, 1)
    assert s["subtotal"] == "3000.00" and s["total"] == "3000.00"
    assert s["savings"] == "1000.00"
    assert s["can_checkout"] is True and s["has_issues"] is False


@pytest.mark.django_db
def test_add_default_quantity_is_one(auth_client):
    p = make_product("A")
    assert add(auth_client, p).json()["items"][0]["quantity"] == 1


@pytest.mark.django_db
def test_add_unknown_and_unpublished_product_404(auth_client):
    assert auth_client.post(
        "/api/cart/items", {"product_id": str(uuid.uuid4())}, format="json"
    ).status_code == 404
    draft = make_product("Brouillon", status=DRAFT)
    assert add(auth_client, draft).status_code == 404
    assert CartItem.objects.count() == 0


@pytest.mark.django_db
@pytest.mark.parametrize("body", [{"quantity": 0}, {"quantity": -1}, {}, {"product_id": "nope"}])
def test_add_validation_400(auth_client, body):
    p = make_product("A")
    payload = {"product_id": str(p.pk), **body} if "product_id" not in body and body != {} else body
    r = auth_client.post("/api/cart/items", payload, format="json")
    assert r.status_code == 400
    assert err(r)["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
def test_default_variant_is_first_in_stock(auth_client):
    p = make_product("A")
    make_variant(p, options={"size": "S"}, stock=0)
    v2 = make_variant(p, options={"size": "M"}, stock=3)
    make_variant(p, options={"size": "L"}, stock=9)
    assert add(auth_client, p).json()["items"][0]["variant_id"] == v2.pk


@pytest.mark.django_db
def test_default_variant_first_when_all_out_of_stock_gives_422(auth_client):
    p = make_product("A")
    make_variant(p, options={"size": "S"}, stock=0)
    make_variant(p, options={"size": "M"}, stock=0)
    r = add(auth_client, p)
    assert r.status_code == 422
    assert err(r)["code"] == "OUT_OF_STOCK"
    assert err(r)["details"] == {"available": 0}


@pytest.mark.django_db
def test_variant_price_overrides_product_price(auth_client):
    p = make_product("A", price="1000.00")
    v = make_variant(p, options={"size": "M"}, stock=4, price="1200.00")
    line = add(auth_client, p, variant_id=v.pk).json()["items"][0]
    assert line["unit_price"] == "1200.00"
    assert line["size"] == "M"


@pytest.mark.django_db
def test_variant_from_other_product_422(auth_client):
    p, q = make_product("A"), make_product("B")
    v = make_variant(q, options={"size": "M"}, stock=4)
    r = add(auth_client, p, variant_id=v.pk)
    assert r.status_code == 422 and err(r)["code"] == "INVALID_VARIANT"


@pytest.mark.django_db
def test_options_match_case_insensitive(auth_client):
    p = make_product("A")
    make_variant(p, options={"size": "S", "color": "Noir"}, stock=4)
    v = make_variant(p, options={"size": "M", "color": "Noir"}, stock=4)
    r = add(auth_client, p, options={"size": "m", "color": "NOIR"})
    assert r.status_code == 201
    assert r.json()["items"][0]["variant_id"] == v.pk


@pytest.mark.django_db
def test_options_without_match_422(auth_client):
    p = make_product("A")
    make_variant(p, options={"size": "S"}, stock=4)
    r = add(auth_client, p, options={"size": "XXL"})
    assert r.status_code == 422 and err(r)["code"] == "INVALID_VARIANT"


@pytest.mark.django_db
def test_add_same_line_accumulates_and_reselects(auth_client):
    p = make_product("A", stock=8)
    add(auth_client, p, quantity=2)
    auth_client.patch("/api/cart", {"selected": False}, format="json")
    body = add(auth_client, p, quantity=3).json()
    assert len(body["items"]) == 1
    assert body["items"][0]["quantity"] == 5
    assert body["items"][0]["selected"] is True
    assert CartItem.objects.count() == 1


@pytest.mark.django_db
def test_add_different_variants_make_different_lines(auth_client):
    p = make_product("A")
    v1 = make_variant(p, options={"size": "S"}, stock=4)
    v2 = make_variant(p, options={"size": "M"}, stock=4)
    add(auth_client, p, variant_id=v1.pk)
    body = add(auth_client, p, variant_id=v2.pk).json()
    assert len(body["items"]) == 2


@pytest.mark.django_db
def test_add_max_quantity_exceeded_checked_first(auth_client):
    p = make_product("A", stock=2)
    r = add(auth_client, p, quantity=11)
    assert r.status_code == 422
    assert err(r)["code"] == "MAX_QUANTITY_EXCEEDED"
    assert err(r)["details"]["max_quantity"] == 10


@pytest.mark.django_db
def test_add_accumulated_over_max_rolls_back(auth_client):
    p = make_product("A", stock=50)
    add(auth_client, p, quantity=8)
    r = add(auth_client, p, quantity=3)
    assert r.status_code == 422 and err(r)["code"] == "MAX_QUANTITY_EXCEEDED"
    assert CartItem.objects.get().quantity == 8


@pytest.mark.django_db
def test_add_out_of_stock_and_insufficient(auth_client):
    empty = make_product("Vide", stock=0)
    r = add(auth_client, empty)
    assert r.status_code == 422 and err(r)["code"] == "OUT_OF_STOCK"
    assert err(r)["details"]["available"] == 0
    low = make_product("Peu", stock=2)
    r = add(auth_client, low, quantity=3)
    assert r.status_code == 422 and err(r)["code"] == "INSUFFICIENT_STOCK"
    assert err(r)["details"]["available"] == 2
    assert CartItem.objects.count() == 0


@pytest.mark.django_db
def test_add_uses_variant_stock(auth_client):
    p = make_product("A", stock=100)
    v = make_variant(p, options={"size": "S"}, stock=1)
    r = add(auth_client, p, variant_id=v.pk, quantity=2)
    assert r.status_code == 422 and err(r)["code"] == "INSUFFICIENT_STOCK"
    assert err(r)["details"]["available"] == 1


@pytest.mark.django_db
def test_backorder_ignores_stock_but_not_max(auth_client):
    p = make_product("Pre", stock=0, allow_backorder=True, backorder_lead_time=7)
    r = add(auth_client, p, quantity=5)
    assert r.status_code == 201
    line = r.json()["items"][0]
    assert line["is_backorder"] is True
    assert line["backorder_lead_time"] == 7
    assert line["available_stock"] is None
    assert line["max_quantity"] == 10
    assert line["status"] == "available"
    r = add(auth_client, p, quantity=6)
    assert err(r)["code"] == "MAX_QUANTITY_EXCEEDED"


@pytest.mark.django_db
def test_max_qty_per_order_setting_changes_limit(auth_client):
    p = make_product("A", stock=50)
    settings_obj = StoreSettings.load()
    settings_obj.max_qty_per_order = 3
    settings_obj.save()
    assert add(auth_client, p, quantity=4).status_code == 422
    r = add(auth_client, p, quantity=3)
    assert r.status_code == 201
    assert r.json()["summary"]["max_qty_per_order"] == 3
    assert r.json()["items"][0]["max_quantity"] == 3


# --- PATCH / DELETE /api/cart/items/<id> ------------------------------------


def _line_id(client, product):
    r = add(client, product, quantity=1)
    return r.json()["items"][0]["id"]


@pytest.mark.django_db
def test_update_quantity_and_selected(auth_client):
    p = make_product("A", stock=8)
    lid = _line_id(auth_client, p)
    r = auth_client.patch(f"/api/cart/items/{lid}", {"quantity": 4}, format="json")
    assert r.status_code == 200
    assert r.json()["items"][0]["quantity"] == 4
    r = auth_client.patch(f"/api/cart/items/{lid}", {"selected": False}, format="json")
    assert r.json()["items"][0]["selected"] is False
    assert r.json()["summary"]["total"] == "0.00"
    assert r.json()["summary"]["can_checkout"] is False


@pytest.mark.django_db
def test_update_validation_and_business_errors(auth_client):
    p = make_product("A", stock=3)
    lid = _line_id(auth_client, p)
    assert auth_client.patch(f"/api/cart/items/{lid}", {}, format="json").status_code == 400
    assert auth_client.patch(
        f"/api/cart/items/{lid}", {"quantity": 0}, format="json"
    ).status_code == 400
    r = auth_client.patch(f"/api/cart/items/{lid}", {"quantity": 5}, format="json")
    assert r.status_code == 422 and err(r)["code"] == "INSUFFICIENT_STOCK"
    assert CartItem.objects.get().quantity == 1
    r = auth_client.patch(f"/api/cart/items/{lid}", {"quantity": 11}, format="json")
    assert err(r)["code"] == "MAX_QUANTITY_EXCEEDED"


@pytest.mark.django_db
def test_update_other_user_404(auth_client, other_client):
    p = make_product("A")
    lid = _line_id(other_client, p)
    r = auth_client.patch(f"/api/cart/items/{lid}", {"quantity": 2}, format="json")
    assert r.status_code == 404
    assert auth_client.delete(f"/api/cart/items/{lid}").status_code == 404
    assert CartItem.objects.get().quantity == 1


@pytest.mark.django_db
def test_update_unknown_item_404(auth_client):
    r = auth_client.patch(f"/api/cart/items/{uuid.uuid4()}", {"quantity": 2}, format="json")
    assert r.status_code == 404


@pytest.mark.django_db
def test_decrease_always_allowed_even_when_in_excess(auth_client):
    p = make_product("A", stock=8)
    lid = _line_id(auth_client, p)
    auth_client.patch(f"/api/cart/items/{lid}", {"quantity": 8}, format="json")
    Product.objects.filter(pk=p.pk).update(stock=3)
    body = auth_client.get("/api/cart").json()
    assert body["items"][0]["status"] == "insufficient_stock"
    assert body["summary"]["has_issues"] is True
    assert body["summary"]["can_checkout"] is False
    assert body["summary"]["total"] == "0.00"
    # augmenter reste refuse
    r = auth_client.patch(f"/api/cart/items/{lid}", {"quantity": 9}, format="json")
    assert r.status_code == 422
    # diminuer (encore en exces) autorise
    r = auth_client.patch(f"/api/cart/items/{lid}", {"quantity": 5}, format="json")
    assert r.status_code == 200
    assert r.json()["items"][0]["quantity"] == 5
    r = auth_client.patch(f"/api/cart/items/{lid}", {"quantity": 3}, format="json")
    assert r.json()["items"][0]["status"] == "available"
    assert r.json()["summary"]["can_checkout"] is True


@pytest.mark.django_db
def test_delete_item_returns_200_with_cart(auth_client):
    a, b = make_product("A"), make_product("B")
    lid = _line_id(auth_client, a)
    add(auth_client, b)
    r = auth_client.delete(f"/api/cart/items/{lid}")
    assert r.status_code == 200
    assert len(r.json()["items"]) == 1
    assert r.json()["items"][0]["product"]["name"] == "B"


# --- Statuts de ligne / résumé ----------------------------------------------


@pytest.mark.django_db
def test_line_statuses_and_summary_only_counts_selected_available(auth_client):
    ok = make_product("Ok", price="1000.00", compare_at_price="1500.00", stock=5)
    gone = make_product("Gone", price="500.00", stock=5)
    oos = make_product("Oos", price="300.00", stock=5)
    unsel = make_product("Unsel", price="200.00", stock=5)
    add(auth_client, ok, quantity=2)
    add(auth_client, gone)
    add(auth_client, oos)
    lid = _line_id(auth_client, unsel)
    auth_client.patch(f"/api/cart/items/{lid}", {"selected": False}, format="json")
    Product.objects.filter(pk=gone.pk).update(status=DRAFT)
    Product.objects.filter(pk=oos.pk).update(stock=0)

    body = auth_client.get("/api/cart").json()
    by_name = {i["product"]["name"]: i for i in body["items"]}
    assert by_name["Ok"]["status"] == "available"
    assert by_name["Gone"]["status"] == "unavailable"
    assert by_name["Oos"]["status"] == "out_of_stock"
    s = body["summary"]
    assert s["count"] == 4
    assert s["quantity"] == 5
    assert s["selected_count"] == 3
    assert s["subtotal"] == "2000.00" and s["total"] == "2000.00"
    assert s["savings"] == "1000.00"
    assert s["has_issues"] is True
    assert s["can_checkout"] is False

    # Décocher les lignes bloquantes rend le checkout possible.
    for name in ("Gone", "Oos"):
        auth_client.patch(
            f"/api/cart/items/{by_name[name]['id']}", {"selected": False}, format="json"
        )
    s = auth_client.get("/api/cart").json()["summary"]
    assert s["can_checkout"] is True and s["selected_count"] == 1


@pytest.mark.django_db
def test_price_changed_flagged_once(auth_client):
    p = make_product("A", price="1000.00")
    add(auth_client, p)
    Product.objects.filter(pk=p.pk).update(price="1300.00")
    line = auth_client.get("/api/cart").json()["items"][0]
    assert line["price_changed"] is True
    assert line["previous_price"] == "1000.00"
    assert line["unit_price"] == "1300.00"
    line = auth_client.get("/api/cart").json()["items"][0]
    assert line["price_changed"] is False
    assert line["previous_price"] is None
    assert line["unit_price"] == "1300.00"


@pytest.mark.django_db
def test_savings_ignores_compare_price_not_above(auth_client):
    p = make_product("A", price="1000.00", compare_at_price="1000.00")
    assert add(auth_client, p).json()["summary"]["savings"] == "0.00"


# --- POST /api/cart/merge ----------------------------------------------------


def merge(client, items):
    return client.post("/api/cart/merge", {"items": items}, format="json")


@pytest.mark.django_db
def test_merge_adds_to_account_and_caps(auth_client):
    p = make_product("A", stock=6)
    add(auth_client, p, quantity=4)
    r = merge(auth_client, [{"product_id": str(p.pk), "quantity": 5}])
    assert r.status_code == 200
    assert r.json()["items"][0]["quantity"] == 6  # min(9, stock 6)


@pytest.mark.django_db
def test_merge_caps_by_max_per_order(auth_client):
    p = make_product("A", stock=100)
    r = merge(auth_client, [{"product_id": str(p.pk), "quantity": 50}])
    assert r.json()["items"][0]["quantity"] == 10


@pytest.mark.django_db
def test_merge_backorder_not_capped_by_stock(auth_client):
    p = make_product("A", stock=0, allow_backorder=True)
    r = merge(auth_client, [{"product_id": str(p.pk), "quantity": 7}])
    assert r.json()["items"][0]["quantity"] == 7


@pytest.mark.django_db
def test_merge_ignores_invalid_entries(auth_client):
    ok = make_product("Ok", stock=5)
    draft = make_product("Draft", status=DRAFT)
    oos = make_product("Oos", stock=0)
    other = make_product("Other")
    foreign_variant = make_variant(other, options={"size": "S"}, stock=3)
    r = merge(
        auth_client,
        [
            {"product_id": str(ok.pk), "quantity": 2},
            {"product_id": str(uuid.uuid4()), "quantity": 1},
            {"product_id": str(draft.pk), "quantity": 1},
            {"product_id": str(oos.pk), "quantity": 1},
            {"product_id": str(ok.pk), "variant_id": foreign_variant.pk, "quantity": 1},
        ],
    )
    assert r.status_code == 200
    items = r.json()["items"]
    assert [i["product"]["name"] for i in items] == ["Ok"]
    assert items[0]["quantity"] == 2


@pytest.mark.django_db
def test_merge_respects_selected_flag_and_empty(auth_client):
    p = make_product("A")
    r = merge(auth_client, [{"product_id": str(p.pk), "quantity": 1, "selected": False}])
    assert r.json()["items"][0]["selected"] is False
    assert merge(auth_client, []).status_code == 200


@pytest.mark.django_db
def test_merge_over_100_items_400(auth_client):
    p = make_product("A")
    items = [{"product_id": str(p.pk), "quantity": 1}] * 101
    r = merge(auth_client, items)
    assert r.status_code == 400 and err(r)["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
def test_merge_invalid_quantity_400(auth_client):
    p = make_product("A")
    assert merge(auth_client, [{"product_id": str(p.pk), "quantity": 0}]).status_code == 400


# --- POST /api/cart/preview --------------------------------------------------


def preview(client, items):
    return client.post("/api/cart/preview", {"items": items}, format="json")


@pytest.mark.django_db
def test_preview_public_stores_nothing(api_client):
    p = make_product("A", price="800.00", compare_at_price="1000.00")
    r = preview(api_client, [{"product_id": str(p.pk), "quantity": 2}])
    assert r.status_code == 200
    body = r.json()
    assert body["items"][0]["id"] is None
    assert body["items"][0]["line_total"] == "1600.00"
    assert body["summary"]["total"] == "1600.00"
    assert body["summary"]["savings"] == "400.00"
    assert CartItem.objects.count() == 0 and Cart.objects.count() == 0


@pytest.mark.django_db
def test_preview_ignores_unknown_and_invalid_variant_and_dedupes(api_client):
    p = make_product("A")
    v = make_variant(p, options={"size": "S"}, stock=4)
    other = make_product("B")
    foreign = make_variant(other, options={"size": "S"}, stock=4)
    r = preview(
        api_client,
        [
            {"product_id": str(uuid.uuid4()), "quantity": 1},
            {"product_id": str(p.pk), "variant_id": foreign.pk, "quantity": 1},
            {"product_id": str(p.pk), "variant_id": v.pk, "quantity": 2},
            {"product_id": str(p.pk), "variant_id": v.pk, "quantity": 3},
        ],
    )
    items = r.json()["items"]
    assert len(items) == 1
    assert items[0]["quantity"] == 2


@pytest.mark.django_db
def test_preview_unpublished_is_unavailable_and_excluded_from_total(api_client):
    p = make_product("A", status=DRAFT)
    ok = make_product("B", price="500.00")
    body = preview(
        api_client,
        [
            {"product_id": str(p.pk), "quantity": 1},
            {"product_id": str(ok.pk), "quantity": 1},
        ],
    ).json()
    statuses = {i["product"]["name"]: i["status"] for i in body["items"]}
    assert statuses == {"A": "unavailable", "B": "available"}
    assert body["summary"]["total"] == "500.00"
    assert body["summary"]["has_issues"] is True
    assert body["summary"]["can_checkout"] is False


@pytest.mark.django_db
def test_preview_flags_stock_problems_and_validation(api_client):
    p = make_product("A", stock=2)
    body = preview(api_client, [{"product_id": str(p.pk), "quantity": 5}]).json()
    assert body["items"][0]["status"] == "insufficient_stock"
    assert preview(api_client, [{"product_id": str(p.pk), "quantity": 0}]).status_code == 400
    assert api_client.post("/api/cart/preview", {}, format="json").status_code == 400
    over = [{"product_id": str(p.pk), "quantity": 1}] * 101
    assert preview(api_client, over).status_code == 400


# --- GET /api/cart/recommendations -------------------------------------------


def rec_names(response):
    return [p["name"] for p in response.json()["data"]]


@pytest.mark.django_db
def test_recommendations_same_category_then_best_sellers(api_client):
    cat, other_cat = make_category("Shoes"), make_category("Hats")
    base = make_product("Base", category=cat, sold_count=99)
    a = make_product("A", category=cat, sold_count=5)
    b = make_product("B", category=cat, sold_count=20)
    c = make_product("C", category=other_cat, sold_count=50)
    make_product("Draft", category=cat, status=DRAFT, sold_count=1000)
    r = api_client.get(f"/api/cart/recommendations?product_ids={base.pk}")
    assert r.status_code == 200
    assert rec_names(r) == ["B", "A", "C"]
    assert r.json()["meta"]["total"] == 3
    assert "Base" not in rec_names(r)


@pytest.mark.django_db
def test_recommendations_sibling_categories(api_client):
    parent = make_category("Men")
    s1 = make_category("Shirts", parent=parent)
    s2 = make_category("Pants", parent=parent)
    far = make_category("Kids")
    base = make_product("Base", category=s1)
    make_product("Sibling", category=s2, sold_count=1)
    make_product("Far", category=far, sold_count=100)
    r = api_client.get(f"/api/cart/recommendations?product_ids={base.pk}")
    assert rec_names(r) == ["Sibling", "Far"]


@pytest.mark.django_db
def test_recommendations_never_return_passed_products_and_ignore_bad_ids(api_client):
    cat = make_category("Shoes")
    a = make_product("A", category=cat, sold_count=9)
    b = make_product("B", category=cat, sold_count=8)
    c = make_product("C", category=cat, sold_count=7)
    r = api_client.get(f"/api/cart/recommendations?product_ids={a.pk},{b.pk},garbage")
    assert rec_names(r) == ["C"]
    assert c.name in rec_names(r)


@pytest.mark.django_db
def test_recommendations_without_ids_are_best_sellers(api_client):
    make_product("Low", sold_count=1)
    make_product("High", sold_count=10)
    assert rec_names(api_client.get("/api/cart/recommendations")) == ["High", "Low"]


@pytest.mark.django_db
def test_recommendations_limit(api_client):
    for i in range(5):
        make_product(f"P{i}", sold_count=i)
    r = api_client.get("/api/cart/recommendations?limit=2")
    assert len(r.json()["data"]) == 2
    for bad in ("0", "21", "abc"):
        assert api_client.get(f"/api/cart/recommendations?limit={bad}").status_code == 400
    assert api_client.get("/api/cart/recommendations?limit=20").status_code == 200


@pytest.mark.django_db
def test_recommendations_authenticated_uses_server_cart(auth_client):
    cat = make_category("Shoes")
    base = make_product("Base", category=cat, sold_count=1)
    make_product("Same", category=cat, sold_count=2)
    make_product("Best", sold_count=100)
    add(auth_client, base)
    names = rec_names(auth_client.get("/api/cart/recommendations"))
    assert names == ["Same", "Best"]
    # ids explicites (même vides) priment sur le panier
    names = rec_names(auth_client.get("/api/cart/recommendations?product_ids="))
    assert names == ["Best", "Same", "Base"]
