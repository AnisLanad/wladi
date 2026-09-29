"""Tests du Module 11 — avis et notes produits (client, moderation admin, seed)."""
import csv
import io
import uuid
from decimal import Decimal

import pytest
from django.core.management import call_command

from apps.backoffice.models import AdminNotification, AuditLog
from apps.catalog.models import Product
from apps.orders.models import Order
from apps.reviews.models import Review
from tests.test_catalog import _png_upload, make_product
from tests.test_orders import _media_tmp, other_client  # noqa: F401
from tests.test_orders_admin import make_order, shop  # noqa: F401


def delivered(client, name="Tee", **kw):
    """Commande livree du client ; renvoie (commande, produit)."""
    order = make_order(client, name=name, **kw)
    Order.objects.filter(pk=order.pk).update(status="delivered")
    order.refresh_from_db()
    return order, order.items.first().product


def url(product):
    return f"/api/products/{product.pk}/reviews"


def make_review(user, product, rating=5, status="approved", order=None, **kw):
    review = Review.objects.create(
        user=user, product=product, rating=rating, status=status, order=order, **kw
    )
    return review


@pytest.fixture
def buyers(django_user_model):
    return [
        django_user_model.objects.create_user(
            email=f"u{i}@example.com", password="x", first_name=f"Prenom{i}", last_name="Nom",
            is_verified=True,
        )
        for i in range(6)
    ]


def refreshed(product):
    product.refresh_from_db()
    return product


# --- Liste publique ---------------------------------------------------------------


@pytest.mark.django_db
def test_list_public_only_approved_and_summary(api_client, buyers):
    product = make_product("Pull")
    make_review(buyers[0], product, 5)
    make_review(buyers[1], product, 4)
    make_review(buyers[2], product, 1, status="pending")
    make_review(buyers[3], product, 2, status="rejected")
    r = api_client.get(url(product))
    assert r.status_code == 200
    body = r.json()
    assert len(body["data"]) == 2
    assert body["meta"]["total"] == 2 and {"page", "limit"} <= set(body["meta"])
    assert body["meta"]["summary"] == {
        "average": 4.5, "count": 2, "distribution": {"1": 0, "2": 0, "3": 0, "4": 1, "5": 1},
    }
    assert body["meta"]["mine"] is None and body["meta"]["can_review"] is False
    first = body["data"][0]
    assert {"id", "rating", "title", "comment", "images", "author_name",
            "verified_purchase", "is_mine", "created_at", "updated_at"} <= set(first)
    assert "status" not in first


@pytest.mark.django_db
def test_list_empty_summary_zero(api_client):
    product = make_product("Vide")
    body = api_client.get(url(product)).json()
    assert body["data"] == []
    assert body["meta"]["summary"]["average"] == 0 and body["meta"]["summary"]["count"] == 0


@pytest.mark.django_db
def test_list_unknown_or_unpublished_product_404(api_client):
    assert api_client.get(f"/api/products/{uuid.uuid4()}/reviews").status_code == 404
    draft = make_product("Brouillon", status=Product.Status.DRAFT)
    assert api_client.get(url(draft)).status_code == 404


@pytest.mark.django_db
def test_list_sorts(api_client, buyers):
    product = make_product("Tri")
    a = make_review(buyers[0], product, 3)
    b = make_review(buyers[1], product, 5)
    c = make_review(buyers[2], product, 1)

    def ids(sort):
        return [x["id"] for x in api_client.get(url(product), {"sort": sort}).json()["data"]]

    assert ids("newest") == [c.pk, b.pk, a.pk]
    assert ids("oldest") == [a.pk, b.pk, c.pk]
    assert ids("rating_desc") == [b.pk, a.pk, c.pk]
    assert ids("rating_asc") == [c.pk, a.pk, b.pk]


@pytest.mark.django_db
@pytest.mark.parametrize("params", [
    {"sort": "bogus"}, {"rating": 0}, {"rating": 6}, {"rating": "abc"},
])
def test_list_invalid_params_400(api_client, params):
    product = make_product("Bad")
    r = api_client.get(url(product), params)
    assert r.status_code == 400
    assert r.json()["error"]["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
def test_list_filters_rating_and_photos_and_pagination(api_client, buyers):
    product = make_product("Filtre")
    make_review(buyers[0], product, 5, images=["reviews/a.png"])
    make_review(buyers[1], product, 5)
    make_review(buyers[2], product, 3, images=["reviews/b.png"])
    assert api_client.get(url(product), {"rating": 5}).json()["meta"]["total"] == 2
    photos = api_client.get(url(product), {"with_photos": "true"}).json()
    assert photos["meta"]["total"] == 2
    assert all(x["images"] for x in photos["data"])
    assert photos["data"][0]["images"][0].startswith("http")
    # le resume ignore les filtres
    assert photos["meta"]["summary"]["count"] == 3
    page = api_client.get(url(product), {"limit": 2, "page": 2}).json()
    assert len(page["data"]) == 1 and page["meta"]["total"] == 3


@pytest.mark.django_db
def test_author_name_formats(api_client, django_user_model):
    product = make_product("Noms")
    full = django_user_model.objects.create_user(
        email="a@x.dz", password="x", first_name="Amira", last_name="kaci")
    only_first = django_user_model.objects.create_user(
        email="b@x.dz", password="x", first_name="Nassim")
    anon = django_user_model.objects.create_user(email="c@x.dz", password="x")
    for user in (full, only_first, anon):
        make_review(user, product)
    names = {x["author_name"] for x in api_client.get(url(product)).json()["data"]}
    assert names == {"Amira K.", "Nassim", "Client"}


@pytest.mark.django_db
def test_verified_purchase_flag(api_client, shop):
    order, product = delivered(shop)
    make_review(shop.user, product, order=order)
    data = api_client.get(url(product)).json()["data"]
    assert data[0]["verified_purchase"] is True
    Review.objects.update(order=None)
    assert api_client.get(url(product)).json()["data"][0]["verified_purchase"] is False


@pytest.mark.django_db
def test_list_mine_and_can_review(shop, other_client):
    order, product = delivered(shop)
    body = shop.get(url(product)).json()
    assert body["meta"]["can_review"] is True and body["meta"]["mine"] is None
    # un autre client sans commande livree
    assert other_client.get(url(product)).json()["meta"]["can_review"] is False
    review = make_review(shop.user, product, 4, status="rejected",
                         order=order, rejection_reason="Hors sujet")
    body = shop.get(url(product)).json()
    assert body["data"] == []  # non approuve : absent de la liste
    assert body["meta"]["can_review"] is False
    assert body["meta"]["mine"]["id"] == review.pk
    assert body["meta"]["mine"]["status"] == "rejected"
    assert body["meta"]["mine"]["rejection_reason"] == "Hors sujet"
    assert body["meta"]["mine"]["is_mine"] is True


@pytest.mark.django_db
def test_can_review_false_when_order_not_delivered(shop):
    order = make_order(shop)
    product = order.items.first().product
    assert shop.get(url(product)).json()["meta"]["can_review"] is False


@pytest.mark.django_db
def test_is_mine_flag_in_list(shop, other_client):
    _, product = delivered(shop)
    make_review(shop.user, product)
    make_review(other_client.user, product, 3)
    flags = {x["is_mine"] for x in shop.get(url(product)).json()["data"]}
    assert flags == {True, False}


# --- Creation ---------------------------------------------------------------------


@pytest.mark.django_db
def test_create_requires_auth(api_client):
    product = make_product("Auth")
    assert api_client.post(url(product), {"rating": 5}, format="json").status_code == 401


@pytest.mark.django_db
def test_create_unknown_product_404(shop):
    assert shop.post(f"/api/products/{uuid.uuid4()}/reviews", {"rating": 5},
                     format="json").status_code == 404


@pytest.mark.django_db
def test_create_pending_by_default_notifies_admin(
    shop, admin_client, django_capture_on_commit_callbacks
):
    order, product = delivered(shop)
    with django_capture_on_commit_callbacks(execute=True):
        r = shop.post(url(product), {"rating": 4, "title": " Bien ", "comment": "Top"},
                      format="json")
    assert r.status_code == 201, r.content
    body = r.json()
    assert body["status"] == "pending" and body["rating"] == 4
    assert body["title"] == "Bien" and body["verified_purchase"] is True
    review = Review.objects.get(pk=body["id"])
    assert review.order_id == order.pk and review.user == shop.user
    product = refreshed(product)
    assert product.rating_count == 0 and product.rating_avg == Decimal("0.00")
    notif = AdminNotification.objects.get(recipient=admin_client.user)
    assert notif.kind == "system" and notif.title == "Nouvel avis à modérer"
    assert notif.link == f"/reviews?tab=pending&review={review.pk}"


@pytest.mark.django_db
def test_create_auto_approve_updates_rating(
    shop, settings, admin_client, django_capture_on_commit_callbacks
):
    settings.REVIEWS_AUTO_APPROVE = True
    _, product = delivered(shop)
    with django_capture_on_commit_callbacks(execute=True):
        r = shop.post(url(product), {"rating": 5}, format="json")
    assert r.status_code == 201 and r.json()["status"] == "approved"
    product = refreshed(product)
    assert product.rating_count == 1 and product.rating_avg == Decimal("5.00")
    assert not AdminNotification.objects.filter(title="Nouvel avis à modérer").exists()


@pytest.mark.django_db
@pytest.mark.parametrize("body", [
    {}, {"rating": 0}, {"rating": 6}, {"rating": "x"},
    {"rating": 5, "title": "t" * 121}, {"rating": 5, "comment": "c" * 2001},
    {"rating": 5, "order_id": "pas-un-uuid"},
])
def test_create_validation_400(shop, body):
    _, product = delivered(shop)
    r = shop.post(url(product), body, format="json")
    assert r.status_code == 400
    assert r.json()["error"]["code"] == "VALIDATION_ERROR"
    assert not Review.objects.exists()


@pytest.mark.django_db
def test_create_boundary_lengths_ok(shop):
    _, product = delivered(shop)
    r = shop.post(url(product), {"rating": 1, "title": "t" * 120, "comment": "c" * 2000},
                  format="json")
    assert r.status_code == 201


@pytest.mark.django_db
def test_create_not_purchased_422(shop):
    product = make_product("Jamais achete")
    r = shop.post(url(product), {"rating": 5}, format="json")
    assert r.status_code == 422 and r.json()["error"]["code"] == "NOT_PURCHASED"


@pytest.mark.django_db
def test_create_order_not_delivered_422(shop):
    order = make_order(shop)
    product = order.items.first().product
    r = shop.post(url(product), {"rating": 5}, format="json")
    assert r.status_code == 422 and r.json()["error"]["code"] == "NOT_PURCHASED"


@pytest.mark.django_db
def test_create_other_customers_order_422(shop, other_client):
    _, product = delivered(other_client)
    r = shop.post(url(product), {"rating": 5}, format="json")
    assert r.status_code == 422 and r.json()["error"]["code"] == "NOT_PURCHASED"


@pytest.mark.django_db
def test_create_order_id_of_other_order_422(shop):
    order_a, product = delivered(shop, name="A")
    order_b, _ = delivered(shop, name="B")
    r = shop.post(url(product), {"rating": 5, "order_id": str(order_b.pk)}, format="json")
    assert r.status_code == 422 and r.json()["error"]["code"] == "NOT_PURCHASED"
    ok = shop.post(url(product), {"rating": 5, "order_id": str(order_a.pk)}, format="json")
    assert ok.status_code == 201


@pytest.mark.django_db
def test_create_twice_409(shop):
    _, product = delivered(shop)
    assert shop.post(url(product), {"rating": 5}, format="json").status_code == 201
    r = shop.post(url(product), {"rating": 3}, format="json")
    assert r.status_code == 409 and r.json()["error"]["code"] == "ALREADY_REVIEWED"
    assert Review.objects.count() == 1


@pytest.mark.django_db
def test_create_multipart_with_images(shop, settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path
    _, product = delivered(shop)
    r = shop.post(url(product), {
        "rating": 5, "comment": "Photos",
        "images": [_png_upload("a.png"), _png_upload("b.png")],
    }, format="multipart")
    assert r.status_code == 201, r.content
    images = r.json()["images"]
    assert len(images) == 2 and all(i.startswith("http") for i in images)
    review = Review.objects.get()
    assert len(review.images) == 2
    assert all((tmp_path / name).exists() for name in review.images)


@pytest.mark.django_db
def test_create_too_many_images_400(shop, settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path
    _, product = delivered(shop)
    r = shop.post(url(product), {
        "rating": 5, "images": [_png_upload(f"{i}.png") for i in range(5)],
    }, format="multipart")
    assert r.status_code == 400 and r.json()["error"]["code"] == "VALIDATION_ERROR"
    assert not Review.objects.exists()


@pytest.mark.django_db
def test_create_four_images_ok(shop, settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path
    _, product = delivered(shop)
    r = shop.post(url(product), {
        "rating": 5, "images": [_png_upload(f"{i}.png") for i in range(4)],
    }, format="multipart")
    assert r.status_code == 201 and len(r.json()["images"]) == 4


@pytest.mark.django_db
def test_create_oversized_or_non_image_400(shop, settings, tmp_path):
    from django.core.files.uploadedfile import SimpleUploadedFile

    settings.MEDIA_ROOT = tmp_path
    settings.MAX_IMAGE_UPLOAD_SIZE = 10
    _, product = delivered(shop)
    r = shop.post(url(product), {"rating": 5, "images": [_png_upload()]}, format="multipart")
    assert r.status_code == 400
    settings.MAX_IMAGE_UPLOAD_SIZE = 2 * 1024 * 1024
    fake = SimpleUploadedFile("x.png", b"pas une image", content_type="image/png")
    r = shop.post(url(product), {"rating": 5, "images": [fake]}, format="multipart")
    assert r.status_code == 400


# --- Detail / modification / suppression du client --------------------------------


@pytest.fixture
def approved(shop):
    order, product = delivered(shop)
    review = make_review(shop.user, product, 5, order=order, title="Top")
    from apps.reviews.services import recompute_rating
    recompute_rating(product.pk)
    return review


@pytest.mark.django_db
def test_detail_requires_auth_and_ownership(api_client, approved, other_client):
    path = f"/api/reviews/{approved.pk}"
    for method in ("get", "patch", "delete"):
        assert getattr(api_client, method)(path).status_code == 401
        assert getattr(other_client, method)(path).status_code == 404
    assert Review.objects.filter(pk=approved.pk).exists()


@pytest.mark.django_db
def test_detail_get_owner(shop, approved):
    r = shop.get(f"/api/reviews/{approved.pk}")
    assert r.status_code == 200 and r.json()["status"] == "approved"
    assert shop.get("/api/reviews/999999").status_code == 404


@pytest.mark.django_db
def test_patch_returns_to_pending_and_leaves_average(shop, approved):
    product = refreshed(approved.product)
    assert product.rating_count == 1 and product.rating_avg == Decimal("5.00")
    approved.rejection_reason = "x"
    approved.moderated_by = shop.user
    approved.save()
    r = shop.patch(f"/api/reviews/{approved.pk}", {"rating": 2, "comment": "Bof"}, format="json")
    assert r.status_code == 200, r.content
    body = r.json()
    assert body["status"] == "pending" and body["rating"] == 2 and body["comment"] == "Bof"
    assert body["title"] == "Top"  # partiel
    approved.refresh_from_db()
    assert approved.rejection_reason == "" and approved.moderated_by is None
    assert approved.moderated_at is None
    product = refreshed(approved.product)
    assert product.rating_count == 0 and product.rating_avg == Decimal("0.00")


@pytest.mark.django_db
def test_patch_rejected_becomes_pending_and_validation(shop):
    _, product = delivered(shop)
    review = make_review(shop.user, product, 2, status="rejected", rejection_reason="Non")
    assert shop.patch(f"/api/reviews/{review.pk}", {"rating": 9}, format="json").status_code == 400
    r = shop.patch(f"/api/reviews/{review.pk}", {"comment": "Corrigé"}, format="json")
    assert r.json()["status"] == "pending" and r.json()["rejection_reason"] == ""


@pytest.mark.django_db
def test_patch_auto_approve_keeps_approved(shop, settings, approved):
    settings.REVIEWS_AUTO_APPROVE = True
    r = shop.patch(f"/api/reviews/{approved.pk}", {"rating": 3}, format="json")
    assert r.json()["status"] == "approved"
    product = refreshed(approved.product)
    assert product.rating_count == 1 and product.rating_avg == Decimal("3.00")


@pytest.mark.django_db
def test_patch_images_replace_and_remove(
    shop, settings, tmp_path, approved, django_capture_on_commit_callbacks
):
    settings.MEDIA_ROOT = tmp_path
    path = f"/api/reviews/{approved.pk}"
    with django_capture_on_commit_callbacks(execute=True):
        r = shop.patch(path, {"images": [_png_upload("n1.png")]}, format="multipart")
    assert r.status_code == 200 and len(r.json()["images"]) == 1
    approved.refresh_from_db()
    first = approved.images[0]
    assert (tmp_path / first).exists()
    with django_capture_on_commit_callbacks(execute=True):
        r = shop.patch(path, {"images": [_png_upload("n2.png"), _png_upload("n3.png")]},
                       format="multipart")
    approved.refresh_from_db()
    assert len(approved.images) == 2 and first not in approved.images
    assert not (tmp_path / first).exists()
    kept = list(approved.images)
    with django_capture_on_commit_callbacks(execute=True):
        r = shop.patch(path, {"remove_images": "true"}, format="multipart")
    approved.refresh_from_db()
    assert r.json()["images"] == [] and approved.images == []
    assert not any((tmp_path / n).exists() for n in kept)


@pytest.mark.django_db
def test_delete_by_owner_recomputes(shop, approved, django_capture_on_commit_callbacks):
    with django_capture_on_commit_callbacks(execute=True):
        r = shop.delete(f"/api/reviews/{approved.pk}")
    assert r.status_code == 204
    assert not Review.objects.filter(pk=approved.pk).exists()
    product = refreshed(approved.product)
    assert product.rating_count == 0 and product.rating_avg == Decimal("0.00")
    assert not AuditLog.objects.filter(action="review.delete").exists()


@pytest.mark.django_db
def test_delete_pending_leaves_average_untouched(shop):
    _, product = delivered(shop)
    Product.objects.filter(pk=product.pk).update(rating_avg=Decimal("4.00"), rating_count=3)
    review = make_review(shop.user, product, 1, status="pending")
    assert shop.delete(f"/api/reviews/{review.pk}").status_code == 204
    product = refreshed(product)
    assert product.rating_count == 3 and product.rating_avg == Decimal("4.00")


@pytest.mark.django_db
def test_delete_then_can_review_again(shop, approved):
    shop.delete(f"/api/reviews/{approved.pk}")
    assert shop.get(url(approved.product)).json()["meta"]["can_review"] is True


# --- Recalcul de la moyenne -------------------------------------------------------


@pytest.mark.django_db
def test_rating_avg_half_up_rounding(buyers):
    from apps.reviews.services import recompute_rating

    product = make_product("Arrondi")
    # 5 + 5 + 4 = 14 / 3 = 4.6666 -> 4.67
    for user, rating in zip(buyers, (5, 5, 4)):
        make_review(user, product, rating)
    recompute_rating(product.pk)
    product = refreshed(product)
    assert product.rating_avg == Decimal("4.67") and product.rating_count == 3


@pytest.mark.django_db
def test_rating_half_up_exact_tie(django_user_model):
    from apps.reviews.services import recompute_rating

    product = make_product("Tie")
    users = [django_user_model.objects.create_user(email=f"t{i}@x.dz", password="x")
             for i in range(8)]
    for user, rating in zip(users, (5, 4, 4, 4, 4, 4, 4, 4)):
        make_review(user, product, rating)
    recompute_rating(product.pk)  # 33 / 8 = 4.125 -> 4.13
    assert refreshed(product).rating_avg == Decimal("4.13")


# --- Admin ------------------------------------------------------------------------


ADMIN = "/api/admin/reviews"


@pytest.mark.django_db
@pytest.mark.parametrize("method,path", [
    ("get", ADMIN), ("get", f"{ADMIN}/1"), ("delete", f"{ADMIN}/1"),
    ("post", f"{ADMIN}/1/approve"), ("post", f"{ADMIN}/1/reject"),
])
def test_admin_forbidden_for_non_admin_and_anonymous(api_client, auth_client, method, path):
    assert getattr(api_client, method)(path).status_code == 401
    assert getattr(auth_client, method)(path).status_code == 403


@pytest.fixture
def board(buyers):
    """Trois produits, quatre avis (2 pending, 1 approved, 1 rejected)."""
    p1 = make_product("Robe rouge")
    p2 = make_product("Sac cuir")
    reviews = {
        "pending1": make_review(buyers[0], p1, 4, status="pending", title="Joli",
                                comment="Très belle robe"),
        "pending2": make_review(buyers[1], p2, 1, status="pending", comment="Cassé"),
        "approved": make_review(buyers[2], p1, 5, status="approved"),
        "rejected": make_review(buyers[3], p2, 2, status="rejected", rejection_reason="Spam"),
    }
    return p1, p2, reviews


@pytest.mark.django_db
def test_admin_list_tabs_and_counts(admin_client, board):
    _, _, r = board
    body = admin_client.get(ADMIN).json()
    assert body["meta"]["total"] == 4
    assert body["meta"]["counts"] == {"all": 4, "pending": 2, "approved": 1, "rejected": 1}
    for tab, key in [("pending", 2), ("approved", 1), ("rejected", 1), ("all", 4)]:
        got = admin_client.get(ADMIN, {"tab": tab}).json()
        assert got["meta"]["total"] == key
    approved = admin_client.get(ADMIN, {"tab": "approved"}).json()["data"][0]
    assert approved["id"] == r["approved"].pk and approved["status_label"] == "Approuvé"


@pytest.mark.django_db
def test_admin_list_row_shape(admin_client, board):
    row = admin_client.get(ADMIN, {"tab": "rejected"}).json()["data"][0]
    assert set(row) >= {"id", "product", "customer", "order", "rating", "title", "comment",
                        "images", "status", "status_label", "rejection_reason", "created_at",
                        "updated_at", "moderated_at", "moderated_by"}
    assert set(row["product"]) == {"id", "name", "slug", "thumbnail"}
    assert set(row["customer"]) == {"id", "name", "email", "phone"}
    assert row["order"] is None and row["rejection_reason"] == "Spam"


@pytest.mark.django_db
def test_admin_list_filters(admin_client, board):
    p1, p2, r = board
    assert admin_client.get(ADMIN, {"rating": 5}).json()["meta"]["total"] == 1
    assert admin_client.get(ADMIN, {"product": str(p1.pk)}).json()["meta"]["total"] == 2
    assert admin_client.get(ADMIN, {"product": "pas-un-uuid"}).json()["data"] == []
    # les compteurs suivent les filtres, pas l'onglet
    counts = admin_client.get(ADMIN, {"product": str(p2.pk), "tab": "pending"}).json()["meta"]
    assert counts["counts"] == {"all": 2, "pending": 1, "approved": 0, "rejected": 1}


@pytest.mark.django_db
def test_admin_list_search_fields(admin_client, board, shop):
    p1, _, r = board
    order, product = delivered(shop, name="Écharpe")
    make_review(shop.user, product, 3, order=order, title="Chaude")

    def ids(q):
        return {x["id"] for x in admin_client.get(ADMIN, {"q": q}).json()["data"]}

    assert ids("Robe rouge") == {r["pending1"].pk, r["approved"].pk}  # produit
    assert ids("u1@example.com") == {r["pending2"].pk}  # email
    assert ids("Prenom3") == {r["rejected"].pk}  # prenom
    assert len(ids("Nom")) == 4  # nom
    assert ids("Joli") == {r["pending1"].pk}  # titre
    assert ids("Cassé") == {r["pending2"].pk}  # commentaire
    assert ids(order.number) == {Review.objects.get(order=order).pk}  # n° commande
    assert ids("zzzzz") == set()


@pytest.mark.django_db
def test_admin_list_sorting(admin_client, board):
    _, _, r = board
    asc = [x["rating"] for x in admin_client.get(ADMIN, {"sort": "rating"}).json()["data"]]
    desc = [x["rating"] for x in admin_client.get(ADMIN, {"sort": "-rating"}).json()["data"]]
    assert asc == sorted(asc) and desc == sorted(desc, reverse=True)
    names = [x["product"]["name"] for x in admin_client.get(ADMIN, {"sort": "product"}).json()["data"]]
    assert names == sorted(names)
    # cle inconnue : tri par defaut, pas d'erreur
    assert admin_client.get(ADMIN, {"sort": "nimporte"}).status_code == 200
    for key in ("created_at", "customer", "status"):
        assert admin_client.get(ADMIN, {"sort": f"-{key}"}).status_code == 200


@pytest.mark.django_db
def test_admin_list_csv_export(admin_client, board):
    r = admin_client.get(ADMIN, {"export": "csv", "tab": "pending"})
    assert r.status_code == 200 and r["Content-Type"].startswith("text/csv")
    text = b"".join(r.streaming_content).decode("utf-8-sig")
    rows = list(csv.reader(io.StringIO(text), delimiter=";" if ";" in text.splitlines()[0] else ","))
    assert len(rows) == 3  # entete + 2 avis en attente
    assert "Produit" in rows[0] and "Note" in rows[0]


@pytest.mark.django_db
def test_admin_detail_and_404(admin_client, board):
    _, _, r = board
    row = admin_client.get(f"{ADMIN}/{r['pending1'].pk}").json()
    assert row["id"] == r["pending1"].pk and row["title"] == "Joli"
    assert admin_client.get(f"{ADMIN}/999999").status_code == 404


@pytest.mark.django_db
def test_admin_detail_with_order(admin_client, shop):
    order, product = delivered(shop)
    review = make_review(shop.user, product, order=order)
    row = admin_client.get(f"{ADMIN}/{review.pk}").json()
    assert row["order"] == {"id": str(order.pk), "number": order.number}
    assert row["customer"]["email"] == shop.user.email


@pytest.mark.django_db
def test_admin_approve_flow(admin_client, board):
    p1, _, r = board
    review = r["pending1"]
    resp = admin_client.post(f"{ADMIN}/{review.pk}/approve")
    assert resp.status_code == 200
    body = resp.json()
    assert body["status"] == "approved" and body["moderated_by"] == admin_client.user.email
    assert body["moderated_at"] is not None
    p1 = refreshed(p1)
    assert p1.rating_count == 2 and p1.rating_avg == Decimal("4.50")
    log = AuditLog.objects.get(action="review.approve")
    assert log.target_id == str(review.pk) and log.actor == admin_client.user
    again = admin_client.post(f"{ADMIN}/{review.pk}/approve")
    assert again.status_code == 422 and again.json()["error"]["code"] == "ALREADY_MODERATED"
    assert AuditLog.objects.filter(action="review.approve").count() == 1


@pytest.mark.django_db
def test_admin_reject_with_and_without_reason(admin_client, board):
    _, _, r = board
    resp = admin_client.post(f"{ADMIN}/{r['pending1'].pk}/reject", {"reason": " Injurieux "},
                             format="json")
    assert resp.status_code == 200
    assert resp.json()["status"] == "rejected" and resp.json()["rejection_reason"] == "Injurieux"
    log = AuditLog.objects.get(action="review.reject")
    assert log.changes["reason"] == "Injurieux"
    resp = admin_client.post(f"{ADMIN}/{r['pending2'].pk}/reject")
    assert resp.status_code == 200 and resp.json()["rejection_reason"] == ""
    again = admin_client.post(f"{ADMIN}/{r['rejected'].pk}/reject", {}, format="json")
    assert again.status_code == 422 and again.json()["error"]["code"] == "ALREADY_MODERATED"


@pytest.mark.django_db
def test_admin_reject_reason_too_long_400(admin_client, board):
    _, _, r = board
    resp = admin_client.post(f"{ADMIN}/{r['pending1'].pk}/reject", {"reason": "x" * 256},
                             format="json")
    assert resp.status_code == 400 and resp.json()["error"]["code"] == "VALIDATION_ERROR"
    r["pending1"].refresh_from_db()
    assert r["pending1"].status == "pending"


@pytest.mark.django_db
def test_admin_reject_approved_leaves_average(admin_client, board):
    from apps.reviews.services import recompute_rating

    p1, _, r = board
    recompute_rating(p1.pk)
    assert refreshed(p1).rating_count == 1
    admin_client.post(f"{ADMIN}/{r['approved'].pk}/reject", {"reason": "Faux"}, format="json")
    p1 = refreshed(p1)
    assert p1.rating_count == 0 and p1.rating_avg == Decimal("0.00")
    # refus puis approbation : re-entre dans la moyenne, motif vide
    resp = admin_client.post(f"{ADMIN}/{r['approved'].pk}/approve")
    assert resp.json()["rejection_reason"] == ""
    assert refreshed(p1).rating_count == 1


@pytest.mark.django_db
def test_admin_moderate_unknown_404(admin_client):
    assert admin_client.post(f"{ADMIN}/999999/approve").status_code == 404
    assert admin_client.post(f"{ADMIN}/999999/reject").status_code == 404
    assert admin_client.delete(f"{ADMIN}/999999").status_code == 404


@pytest.mark.django_db
def test_admin_delete_logs_and_recomputes(admin_client, board):
    from apps.reviews.services import recompute_rating

    p1, _, r = board
    recompute_rating(p1.pk)
    assert refreshed(p1).rating_count == 1
    resp = admin_client.delete(f"{ADMIN}/{r['approved'].pk}")
    assert resp.status_code == 204
    assert not Review.objects.filter(pk=r["approved"].pk).exists()
    assert AuditLog.objects.filter(action="review.delete",
                                   target_id=str(r["approved"].pk)).count() == 1
    p1 = refreshed(p1)
    assert p1.rating_count == 0 and p1.rating_avg == Decimal("0.00")


# --- Detail de commande client ----------------------------------------------------


@pytest.mark.django_db
def test_order_detail_review_flags(shop):
    order, product = delivered(shop)
    item = shop.get(f"/api/orders/{order.pk}").json()["items"][0]
    assert item["review_status"] is None and item["can_review"] is True
    review = make_review(shop.user, product, status="rejected", order=order)
    item = shop.get(f"/api/orders/{order.pk}").json()["items"][0]
    assert item["review_status"] == "rejected" and item["can_review"] is False
    for status in ("pending", "approved"):
        Review.objects.filter(pk=review.pk).update(status=status)
        item = shop.get(f"/api/orders/{order.pk}").json()["items"][0]
        assert item["review_status"] == status and item["can_review"] is False


@pytest.mark.django_db
def test_order_detail_product_deleted_cannot_review(shop):
    order, product = delivered(shop)
    from apps.orders.models import OrderItem
    OrderItem.objects.filter(order=order).update(product=None)
    item = shop.get(f"/api/orders/{order.pk}").json()["items"][0]
    assert item["review_status"] is None and item["can_review"] is False


@pytest.mark.django_db
def test_order_detail_not_delivered_has_no_review_keys(shop):
    order = make_order(shop)
    item = shop.get(f"/api/orders/{order.pk}").json()["items"][0]
    assert "review_status" not in item and "can_review" not in item


# --- Suppression en cascade -------------------------------------------------------


@pytest.mark.django_db
def test_order_deletion_keeps_review(shop):
    order, product = delivered(shop)
    review = make_review(shop.user, product, order=order)
    Order.objects.filter(pk=order.pk).delete()
    review.refresh_from_db()
    assert review.order_id is None


# --- seed_dev ---------------------------------------------------------------------


@pytest.mark.django_db
def test_seed_reviews_idempotent(settings):
    settings.DEBUG = True
    call_command("seed_dev", stdout=io.StringIO())
    count = Review.objects.count()
    assert count > 0
    assert Review.objects.filter(status="pending").count() == 1
    call_command("seed_dev", stdout=io.StringIO())
    assert Review.objects.count() == count
    seeded = Product.objects.filter(reviews__status="approved").first()
    assert seeded.rating_count == seeded.reviews.filter(status="approved").count()
