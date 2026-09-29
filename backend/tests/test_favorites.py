"""Tests du Module 4 — Favoris (`apps.favorites`) et champ `is_favorite` du catalogue."""
import uuid

import pytest
from django.db import IntegrityError, transaction
from rest_framework import status
from rest_framework.test import APIClient
from rest_framework_simplejwt.tokens import RefreshToken

from apps.catalog.models import Product
from apps.favorites.models import Favorite
from tests.test_catalog import make_product

PUBLISHED = Product.Status.PUBLISHED


def _client_for(user):
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {RefreshToken.for_user(user).access_token}")
    return client


@pytest.fixture
def other_client(db, django_user_model):
    user = django_user_model.objects.create_user(
        email="other@example.com", password="motdepasse123", is_verified=True
    )
    client = _client_for(user)
    client.user = user
    return client


def _fav(user, product):
    return Favorite.objects.create(user=user, product=product)


# --- Auth -------------------------------------------------------------------


@pytest.mark.django_db
@pytest.mark.parametrize(
    "method,path",
    [
        ("get", "/api/favorites"),
        ("get", "/api/favorites/ids"),
        ("post", f"/api/favorites/{uuid.uuid4()}"),
        ("delete", f"/api/favorites/{uuid.uuid4()}"),
        ("post", "/api/favorites/merge"),
    ],
)
def test_favorites_routes_require_auth(api_client, method, path):
    response = getattr(api_client, method)(path)
    assert response.status_code == status.HTTP_401_UNAUTHORIZED
    assert "error" in response.json()


# --- GET /api/favorites ------------------------------------------------------


@pytest.mark.django_db
def test_list_empty(auth_client):
    response = auth_client.get("/api/favorites")
    assert response.status_code == 200
    assert response.json() == {"data": [], "meta": {"page": 1, "limit": 20, "total": 0}}


@pytest.mark.django_db
def test_list_most_recent_first_with_is_favorite_and_meta(auth_client):
    a, b, c = make_product("A"), make_product("B"), make_product("C")
    for p in (a, b, c):
        _fav(auth_client.user, p)

    body = auth_client.get("/api/favorites").json()

    assert [p["name"] for p in body["data"]] == ["C", "B", "A"]
    assert all(p["is_favorite"] is True for p in body["data"])
    assert body["meta"] == {"page": 1, "limit": 20, "total": 3}


@pytest.mark.django_db
def test_list_pagination(auth_client):
    for i in range(3):
        _fav(auth_client.user, make_product(f"P{i}"))

    body = auth_client.get("/api/favorites?page=2&limit=2").json()

    assert [p["name"] for p in body["data"]] == ["P0"]
    assert body["meta"] == {"page": 2, "limit": 2, "total": 3}


@pytest.mark.django_db
def test_list_isolated_between_users(auth_client, other_client):
    mine, theirs = make_product("Mien"), make_product("Leur")
    _fav(auth_client.user, mine)
    _fav(other_client.user, theirs)

    names = [p["name"] for p in auth_client.get("/api/favorites").json()["data"]]

    assert names == ["Mien"]


@pytest.mark.django_db
@pytest.mark.parametrize("new_status", [Product.Status.DRAFT, Product.Status.ARCHIVED])
def test_list_hides_unpublished_products(auth_client, new_status):
    kept, hidden = make_product("Visible"), make_product("Masque")
    _fav(auth_client.user, kept)
    _fav(auth_client.user, hidden)
    Product.objects.filter(pk=hidden.pk).update(status=new_status)

    response = auth_client.get("/api/favorites")

    assert response.status_code == 200
    body = response.json()
    assert [p["name"] for p in body["data"]] == ["Visible"]
    assert body["meta"]["total"] == 1


# --- GET /api/favorites/ids --------------------------------------------------


@pytest.mark.django_db
def test_ids_sorted_strings(auth_client):
    products = [make_product(f"P{i}") for i in range(4)]
    for p in products:
        _fav(auth_client.user, p)

    ids = auth_client.get("/api/favorites/ids").json()["product_ids"]

    assert ids == sorted(str(p.id) for p in products)


@pytest.mark.django_db
def test_ids_empty_and_isolated(auth_client, other_client):
    _fav(other_client.user, make_product("X"))
    assert auth_client.get("/api/favorites/ids").json() == {"product_ids": []}


# --- POST /api/favorites/<id> ------------------------------------------------


@pytest.mark.django_db
def test_add_creates_then_is_idempotent(auth_client):
    product = make_product("Produit")

    first = auth_client.post(f"/api/favorites/{product.id}")
    second = auth_client.post(f"/api/favorites/{product.id}")

    assert first.status_code == status.HTTP_201_CREATED
    assert first.json() == {"product_id": str(product.id), "is_favorite": True}
    assert second.status_code == status.HTTP_200_OK
    assert second.json() == {"product_id": str(product.id), "is_favorite": True}
    assert Favorite.objects.filter(user=auth_client.user).count() == 1


@pytest.mark.django_db
def test_add_unknown_product_404(auth_client):
    response = auth_client.post(f"/api/favorites/{uuid.uuid4()}")

    assert response.status_code == 404
    error = response.json()["error"]
    assert "code" in error and "message" in error
    assert Favorite.objects.count() == 0


@pytest.mark.django_db
@pytest.mark.parametrize("new_status", [Product.Status.DRAFT, Product.Status.ARCHIVED])
def test_add_unpublished_product_404(auth_client, new_status):
    product = make_product("Non publié", status=new_status)

    response = auth_client.post(f"/api/favorites/{product.id}")

    assert response.status_code == 404
    assert "error" in response.json()
    assert Favorite.objects.count() == 0


# --- DELETE /api/favorites/<id> ----------------------------------------------


@pytest.mark.django_db
def test_delete_removes_favorite(auth_client):
    product = make_product("Produit")
    _fav(auth_client.user, product)

    response = auth_client.delete(f"/api/favorites/{product.id}")

    assert response.status_code == 204
    assert Favorite.objects.count() == 0


@pytest.mark.django_db
def test_delete_is_idempotent_even_for_unknown_product(auth_client):
    assert auth_client.delete(f"/api/favorites/{uuid.uuid4()}").status_code == 204
    product = make_product("Pas favori")
    assert auth_client.delete(f"/api/favorites/{product.id}").status_code == 204


@pytest.mark.django_db
def test_delete_does_not_touch_other_users(auth_client, other_client):
    product = make_product("Produit")
    _fav(other_client.user, product)

    assert auth_client.delete(f"/api/favorites/{product.id}").status_code == 204

    assert Favorite.objects.filter(user=other_client.user, product=product).exists()


# --- POST /api/favorites/merge -----------------------------------------------


@pytest.mark.django_db
def test_merge_adds_published_ignores_invalid_and_returns_all_ids(auth_client):
    already = make_product("Déjà")
    new = make_product("Nouveau")
    draft = make_product("Draft", status=Product.Status.DRAFT)
    archived = make_product("Archivé", status=Product.Status.ARCHIVED)
    _fav(auth_client.user, already)

    response = auth_client.post(
        "/api/favorites/merge",
        {
            "product_ids": [
                str(already.id), str(new.id), str(new.id), str(draft.id),
                str(archived.id), str(uuid.uuid4()),
            ]
        },
        format="json",
    )

    assert response.status_code == 200
    assert response.json()["product_ids"] == sorted([str(already.id), str(new.id)])
    assert set(Favorite.objects.values_list("product_id", flat=True)) == {already.id, new.id}


@pytest.mark.django_db
def test_merge_empty_list_returns_existing(auth_client):
    product = make_product("P")
    _fav(auth_client.user, product)

    response = auth_client.post("/api/favorites/merge", {"product_ids": []}, format="json")

    assert response.status_code == 200
    assert response.json() == {"product_ids": [str(product.id)]}


@pytest.mark.django_db
def test_merge_exactly_200_ids_accepted(auth_client):
    ids = [str(uuid.uuid4()) for _ in range(200)]
    response = auth_client.post("/api/favorites/merge", {"product_ids": ids}, format="json")
    assert response.status_code == 200


@pytest.mark.django_db
def test_merge_more_than_200_ids_400(auth_client):
    ids = [str(uuid.uuid4()) for _ in range(201)]

    response = auth_client.post("/api/favorites/merge", {"product_ids": ids}, format="json")

    assert response.status_code == 400
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
def test_merge_invalid_uuid_400(auth_client):
    response = auth_client.post(
        "/api/favorites/merge", {"product_ids": ["pas-un-uuid"]}, format="json"
    )
    assert response.status_code == 400
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
def test_merge_missing_field_400(auth_client):
    response = auth_client.post("/api/favorites/merge", {}, format="json")
    assert response.status_code == 400
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
def test_merge_does_not_leak_other_users_favorites(auth_client, other_client):
    _fav(other_client.user, make_product("Leur"))
    mine = make_product("Mien")

    ids = auth_client.post(
        "/api/favorites/merge", {"product_ids": [str(mine.id)]}, format="json"
    ).json()["product_ids"]

    assert ids == [str(mine.id)]


# --- Base --------------------------------------------------------------------


@pytest.mark.django_db
def test_unique_constraint_user_product(auth_client):
    product = make_product("P")
    _fav(auth_client.user, product)
    with pytest.raises(IntegrityError), transaction.atomic():
        Favorite.objects.create(user=auth_client.user, product=product)


@pytest.mark.django_db
def test_favorites_deleted_with_product(auth_client):
    product = make_product("P")
    _fav(auth_client.user, product)
    product.delete()
    assert Favorite.objects.count() == 0


# --- is_favorite dans le catalogue ------------------------------------------


@pytest.mark.django_db
def test_products_list_is_favorite_per_user(api_client, auth_client, other_client):
    fav, plain = make_product("Fav"), make_product("Plain")
    _fav(auth_client.user, fav)

    def flags(client):
        return {p["name"]: p["is_favorite"] for p in client.get("/api/products").json()["data"]}

    assert flags(auth_client) == {"Fav": True, "Plain": False}
    assert flags(api_client) == {"Fav": False, "Plain": False}
    assert flags(other_client) == {"Fav": False, "Plain": False}


@pytest.mark.django_db
def test_product_detail_and_similar_is_favorite(api_client, auth_client):
    from tests.test_catalog import make_category

    cat = make_category("Cat")
    main = make_product("Principal", category=cat)
    similar = make_product("Similaire", category=cat)
    _fav(auth_client.user, main)
    _fav(auth_client.user, similar)

    body = auth_client.get(f"/api/products/{main.slug}").json()
    assert body["is_favorite"] is True
    guest = api_client.get(f"/api/products/{main.slug}").json()
    assert guest["is_favorite"] is False

    assert [p["name"] for p in body["similar"]] == ["Similaire"]
    assert body["similar"][0]["is_favorite"] is True
    assert guest["similar"][0]["is_favorite"] is False


@pytest.mark.django_db
def test_search_is_favorite(api_client, auth_client, other_client):
    product = make_product("Chemise rouge")
    _fav(auth_client.user, product)

    mine = auth_client.get("/api/search?q=Chemise").json()["products"]
    guest = api_client.get("/api/search?q=Chemise").json()["products"]
    other = other_client.get("/api/search?q=Chemise").json()["products"]

    assert mine and mine[0]["is_favorite"] is True
    assert guest[0]["is_favorite"] is False
    assert other[0]["is_favorite"] is False


@pytest.mark.django_db
def test_home_is_favorite(api_client, auth_client):
    product = make_product("Nouveauté")
    _fav(auth_client.user, product)

    def flags(client):
        payload = client.get("/api/home").json()
        found = []

        def walk(node):
            if isinstance(node, dict):
                if node.get("id") == str(product.id):
                    found.append(node["is_favorite"])
                for value in node.values():
                    walk(value)
            elif isinstance(node, list):
                for value in node:
                    walk(value)

        walk(payload)
        return found

    mine, guest = flags(auth_client), flags(api_client)
    assert mine and all(mine)
    assert guest and not any(guest)


# --- GET /api/products?ids= --------------------------------------------------


@pytest.mark.django_db
def test_products_ids_filter(api_client):
    a, b, c = make_product("A"), make_product("B"), make_product("C")
    draft = make_product("D", status=Product.Status.DRAFT)

    response = api_client.get(f"/api/products?ids={a.id},{c.id},{draft.id}")

    assert response.status_code == 200
    assert {p["name"] for p in response.json()["data"]} == {"A", "C"}


@pytest.mark.django_db
def test_products_ids_invalid_values_ignored(api_client):
    a = make_product("A")
    make_product("B")

    response = api_client.get(f"/api/products?ids={a.id},nope,,123")

    assert response.status_code == 200
    assert [p["name"] for p in response.json()["data"]] == ["A"]


@pytest.mark.django_db
def test_products_ids_empty_returns_empty_list(api_client):
    make_product("A")

    response = api_client.get("/api/products?ids=")

    assert response.status_code == 200
    assert response.json()["data"] == []
    assert response.json()["meta"]["total"] == 0
