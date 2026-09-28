"""Tests du Module 3 — Catalogue, back-office (`apps.catalog.admin_views`, /api/admin/*)."""
import io
from decimal import Decimal

import pytest
from django.core.files.uploadedfile import SimpleUploadedFile
from django.utils import timezone
from rest_framework import status

from apps.backoffice.models import AdminNotification, AuditLog
from apps.catalog.models import Brand, Category, Color, Product, ProductVariant
from apps.catalog.services import completion, publish_due_products

PASSWORD = "motdepasse123"


def _png_upload(name="image.png", color=(10, 20, 30), size=(20, 20)):
    from PIL import Image

    buffer = io.BytesIO()
    Image.new("RGB", size, color).save(buffer, format="PNG")
    buffer.seek(0)
    return SimpleUploadedFile(name, buffer.read(), content_type="image/png")


@pytest.fixture(autouse=True)
def _media_tmp(settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path


@pytest.fixture
def customer_client(db, django_user_model):
    """Client authentifié, non-admin (customer) : doit se voir refuser /api/admin/*."""
    from rest_framework_simplejwt.tokens import RefreshToken

    user = django_user_model.objects.create_user(
        email="client@example.com", password=PASSWORD, is_verified=True
    )
    from rest_framework.test import APIClient

    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {RefreshToken.for_user(user).access_token}")
    client.user = user
    return client


def make_category(name="Men's", parent=None, **kwargs):
    from django.utils.text import slugify

    return Category.objects.create(
        name=name, slug=slugify(f"{parent.slug}-{name}" if parent else name), parent=parent,
        **kwargs,
    )


def make_brand(name="Nike"):
    from django.utils.text import slugify

    return Brand.objects.create(name=name, slug=slugify(name))


def make_product(name="Produit", **kwargs):
    from django.utils.text import slugify

    kwargs.setdefault("price", Decimal("1000.00"))
    kwargs.setdefault("status", Product.Status.DRAFT)
    return Product.objects.create(
        name=name, slug=slugify(name) + "-" + str(Product.objects.count()), **kwargs
    )


def complete_product(**kwargs):
    """Produit qui satisfait toutes les conditions de `completion()`."""
    category = kwargs.pop("category", None) or make_category(name=f"Cat-{Product.objects.count()}")
    product = make_product(category=category, description="Une description.", stock=0, **kwargs)
    ProductVariant.objects.create(product=product, options={"size": "M"}, stock=5)
    image = product.images.create(position=0)
    image.image.save("main.png", _png_upload(), save=False)
    image.save()
    # `stock` du produit = somme des variantes (cf. `services.sync_stock`, non appelé ici car
    # la variante est créée directement en base, hors service).
    product.stock = 5
    product.save(update_fields=["stock"])
    product.refresh_from_db()
    return product


# --- Permissions ----------------------------------------------------------------


@pytest.mark.django_db
def test_admin_products_anonymous_401(api_client):
    response = api_client.get("/api/admin/products")

    assert response.status_code == status.HTTP_401_UNAUTHORIZED


@pytest.mark.django_db
def test_admin_products_customer_403(customer_client):
    response = customer_client.get("/api/admin/products")

    assert response.status_code == status.HTTP_403_FORBIDDEN


# --- GET /api/admin/products (liste) --------------------------------------------


@pytest.mark.django_db
def test_admin_products_list_tabs_and_counts(admin_client):
    make_product("Publié", status=Product.Status.PUBLISHED, stock=5)
    make_product("Brouillon", status=Product.Status.DRAFT, stock=5)
    make_product("Archivé", status=Product.Status.ARCHIVED, stock=5)
    make_product("Rupture", status=Product.Status.PUBLISHED, stock=0, allow_backorder=False)

    response = admin_client.get("/api/admin/products")

    assert response.status_code == status.HTTP_200_OK
    counts = response.json()["meta"]["counts"]
    assert counts == {"all": 4, "published": 2, "out_of_stock": 1, "drafts": 1, "archived": 1}


@pytest.mark.django_db
def test_admin_products_list_tab_filters(admin_client):
    make_product("Publié", status=Product.Status.PUBLISHED)
    make_product("Brouillon", status=Product.Status.DRAFT)

    response = admin_client.get("/api/admin/products?tab=drafts")

    assert [p["name"] for p in response.json()["data"]] == ["Brouillon"]


@pytest.mark.django_db
def test_admin_products_list_search(admin_client):
    make_product("Polo classique", sku="LJZ-0001")
    make_product("Robe fluide", sku="LJZ-0002")

    response = admin_client.get("/api/admin/products?q=polo")

    assert [p["name"] for p in response.json()["data"]] == ["Polo classique"]


@pytest.mark.django_db
def test_admin_products_list_category_and_brand_filters(admin_client):
    men = make_category("Men's")
    women = make_category("Women's")
    nike = make_brand("Nike")
    make_product("Chaussure homme", category=men, brand=nike)
    make_product("Robe", category=women)

    response = admin_client.get(f"/api/admin/products?category={men.id}&brand={nike.id}")

    assert [p["name"] for p in response.json()["data"]] == ["Chaussure homme"]


@pytest.mark.django_db
def test_admin_products_list_sort_whitelist_falls_back(admin_client):
    make_product("A")
    make_product("B")

    response = admin_client.get("/api/admin/products?sort=not-a-real-field")

    assert response.status_code == status.HTTP_200_OK


@pytest.mark.django_db
def test_admin_products_list_sort_by_price(admin_client):
    make_product("Cher", price=Decimal("9000.00"))
    make_product("Pas cher", price=Decimal("1000.00"))

    response = admin_client.get("/api/admin/products?sort=price")

    assert [p["name"] for p in response.json()["data"]] == ["Pas cher", "Cher"]


@pytest.mark.django_db
def test_admin_products_list_csv_export(admin_client):
    make_product("Export moi")

    response = admin_client.get("/api/admin/products?export=csv")

    assert response.status_code == status.HTTP_200_OK
    assert response["Content-Type"].startswith("text/csv")


# --- POST /api/admin/products (creation) ----------------------------------------


@pytest.mark.django_db
def test_admin_product_create_always_draft(admin_client):
    response = admin_client.post("/api/admin/products", {"name": "Nouveau produit"}, format="json")

    assert response.status_code == status.HTTP_201_CREATED
    body = response.json()
    assert body["status"] == "draft"
    assert body["slug"]


@pytest.mark.django_db
def test_admin_product_create_unique_slug_generation(admin_client):
    Product.objects.create(name="Doublon", slug="doublon", price=Decimal("10.00"))

    response = admin_client.post("/api/admin/products", {"name": "Doublon"}, format="json")

    assert response.status_code == status.HTTP_201_CREATED
    assert response.json()["slug"] != "doublon"


@pytest.mark.django_db
def test_admin_product_create_logs_audit_action(admin_client):
    admin_client.post("/api/admin/products", {"name": "Journalisé"}, format="json")

    log = AuditLog.objects.filter(action="product.create").first()
    assert log is not None
    assert log.actor_email == admin_client.user.email


@pytest.mark.django_db
def test_admin_product_create_validation_error_missing_name(admin_client):
    response = admin_client.post("/api/admin/products", {}, format="json")

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"


# --- GET / PATCH / DELETE /api/admin/products/<id> ------------------------------


@pytest.mark.django_db
def test_admin_product_detail_404(admin_client):
    response = admin_client.get("/api/admin/products/00000000-0000-0000-0000-000000000000")

    assert response.status_code == status.HTTP_404_NOT_FOUND


@pytest.mark.django_db
def test_admin_product_patch_compare_at_price_must_be_greater_than_price(admin_client):
    product = make_product("Produit", price=Decimal("1000.00"))

    response = admin_client.patch(
        f"/api/admin/products/{product.id}", {"compare_at_price": "900.00"}, format="json"
    )

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert "compare_at_price" in response.json()["error"]["details"]


@pytest.mark.django_db
def test_admin_product_patch_compare_at_price_valid(admin_client):
    product = make_product("Produit", price=Decimal("1000.00"))

    response = admin_client.patch(
        f"/api/admin/products/{product.id}", {"compare_at_price": "1500.00"}, format="json"
    )

    assert response.status_code == status.HTTP_200_OK
    assert response.json()["compare_at_price"] == "1500.00"


@pytest.mark.django_db
def test_admin_product_patch_sku_unique_vs_products(admin_client):
    make_product("Existant", sku="SKU-1")
    other = make_product("Autre")

    response = admin_client.patch(f"/api/admin/products/{other.id}", {"sku": "SKU-1"}, format="json")

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert "sku" in response.json()["error"]["details"]


@pytest.mark.django_db
def test_admin_product_patch_sku_unique_vs_variants(admin_client):
    product_with_variant = make_product("Avec variante")
    ProductVariant.objects.create(product=product_with_variant, sku="VAR-1", options={})
    other = make_product("Autre")

    response = admin_client.patch(f"/api/admin/products/{other.id}", {"sku": "VAR-1"}, format="json")

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert "sku" in response.json()["error"]["details"]


@pytest.mark.django_db
def test_admin_product_stock_ignored_when_variants_exist(admin_client):
    product = make_product("Avec variantes")
    ProductVariant.objects.create(product=product, options={"size": "M"}, stock=3)
    ProductVariant.objects.create(product=product, options={"size": "L"}, stock=4)

    response = admin_client.patch(f"/api/admin/products/{product.id}", {"stock": 999}, format="json")

    assert response.status_code == status.HTTP_200_OK
    assert response.json()["stock"] == 7


@pytest.mark.django_db
def test_admin_product_delete(admin_client):
    product = make_product("À supprimer")

    response = admin_client.delete(f"/api/admin/products/{product.id}")

    assert response.status_code == status.HTTP_204_NO_CONTENT
    assert not Product.objects.filter(pk=product.id).exists()
    assert AuditLog.objects.filter(action="product.delete").exists()


# --- Completion / publication ----------------------------------------------------


@pytest.mark.django_db
def test_completion_service_computation():
    product = make_product("Incomplet")

    state = completion(product)

    assert state["items"]["title"] is True
    assert state["items"]["category"] is False
    assert state["items"]["description"] is False
    assert state["items"]["main_image"] is False
    assert state["items"]["variants"] is False
    assert state["items"]["stock"] is False
    assert state["percent"] == round(1 / 6 * 100)
    assert "category" in state["missing"]


@pytest.mark.django_db
def test_admin_product_publish_incomplete_422(admin_client):
    product = make_product("Incomplet")

    response = admin_client.post(f"/api/admin/products/{product.id}/publish")

    assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    assert response.json()["error"]["code"] == "PRODUCT_INCOMPLETE"
    product.refresh_from_db()
    assert product.status == Product.Status.DRAFT


@pytest.mark.django_db
def test_admin_product_publish_complete_nominal(admin_client):
    product = complete_product(name="Complet")

    response = admin_client.post(f"/api/admin/products/{product.id}/publish")

    assert response.status_code == status.HTTP_200_OK
    body = response.json()
    assert body["status"] == "published"
    assert body["is_scheduled"] is False
    assert AuditLog.objects.filter(action="product.publish", target_id=str(product.id)).exists()


@pytest.mark.django_db
def test_admin_product_publish_future_planned_launch_stays_draft_scheduled(admin_client):
    future = timezone.now() + timezone.timedelta(days=3)
    product = complete_product(name="Planifié", planned_launch_at=future)

    response = admin_client.post(f"/api/admin/products/{product.id}/publish")

    assert response.status_code == status.HTTP_200_OK
    body = response.json()
    assert body["status"] == "draft"
    assert body["is_scheduled"] is True


@pytest.mark.django_db
def test_publish_due_products_publishes_only_due_and_complete():
    past = timezone.now() - timezone.timedelta(hours=1)
    due_complete = complete_product(name="Échu complet", planned_launch_at=past, is_scheduled=True)
    due_incomplete = make_product(
        "Échu incomplet", planned_launch_at=past, is_scheduled=True
    )
    not_due = complete_product(
        name="Pas encore", planned_launch_at=timezone.now() + timezone.timedelta(days=1),
        is_scheduled=True,
    )

    published = publish_due_products()

    ids = {p.id for p in published}
    assert due_complete.id in ids
    assert due_incomplete.id not in ids
    assert not_due.id not in ids
    due_complete.refresh_from_db()
    assert due_complete.status == Product.Status.PUBLISHED
    due_incomplete.refresh_from_db()
    assert due_incomplete.status == Product.Status.DRAFT


@pytest.mark.django_db
def test_management_command_publishes_due_products(capsys):
    from django.core.management import call_command

    past = timezone.now() - timezone.timedelta(hours=1)
    due_complete = complete_product(name="Commande échue", planned_launch_at=past, is_scheduled=True)

    call_command("publish_scheduled_products")

    due_complete.refresh_from_db()
    assert due_complete.status == Product.Status.PUBLISHED


@pytest.mark.django_db
def test_admin_product_unpublish(admin_client):
    product = complete_product(name="Publié")
    product.status = Product.Status.PUBLISHED
    product.save()

    response = admin_client.post(f"/api/admin/products/{product.id}/unpublish")

    assert response.status_code == status.HTTP_200_OK
    assert response.json()["status"] == "draft"


@pytest.mark.django_db
def test_admin_product_archive(admin_client):
    product = make_product("À archiver", status=Product.Status.PUBLISHED)

    response = admin_client.post(f"/api/admin/products/{product.id}/archive")

    assert response.status_code == status.HTTP_200_OK
    assert response.json()["status"] == "archived"


# --- Bulk actions ------------------------------------------------------------


@pytest.mark.django_db
def test_admin_products_bulk_publish_done_and_failed(admin_client):
    ok_product = complete_product(name="OK")
    bad_product = make_product("Incomplet")

    response = admin_client.post(
        "/api/admin/products/bulk",
        {"ids": [str(ok_product.id), str(bad_product.id)], "action": "publish"},
        format="json",
    )

    assert response.status_code == status.HTTP_200_OK
    body = response.json()
    assert body["done"] == [str(ok_product.id)]
    assert str(bad_product.id) in body["failed"]
    ok_product.refresh_from_db()
    assert ok_product.status == Product.Status.PUBLISHED


@pytest.mark.django_db
def test_admin_products_bulk_delete(admin_client):
    product = make_product("À supprimer en masse")

    response = admin_client.post(
        "/api/admin/products/bulk", {"ids": [str(product.id)], "action": "delete"}, format="json"
    )

    assert response.status_code == status.HTTP_200_OK
    assert response.json()["done"] == [str(product.id)]
    assert not Product.objects.filter(pk=product.id).exists()


# --- Images -------------------------------------------------------------------


@pytest.mark.django_db
def test_admin_product_images_upload(admin_client):
    product = make_product("Avec images")

    response = admin_client.post(
        f"/api/admin/products/{product.id}/images",
        {"images": [_png_upload("a.png"), _png_upload("b.png")]},
        format="multipart",
    )

    assert response.status_code == status.HTTP_201_CREATED
    data = response.json()["data"]
    assert len(data) == 2
    assert data[0]["thumbnail"] is not None
    assert product.images.count() == 2


@pytest.mark.django_db
def test_admin_product_images_reject_too_large(admin_client, settings):
    settings.MAX_PRODUCT_IMAGE_SIZE = 10
    product = make_product("Trop grosse image")

    response = admin_client.post(
        f"/api/admin/products/{product.id}/images",
        {"images": [_png_upload("big.png")]},
        format="multipart",
    )

    assert response.status_code == status.HTTP_400_BAD_REQUEST


@pytest.mark.django_db
def test_admin_product_images_reject_bad_extension(admin_client):
    product = make_product("Mauvais format")
    bad_file = SimpleUploadedFile("doc.txt", b"not-an-image", content_type="text/plain")

    response = admin_client.post(
        f"/api/admin/products/{product.id}/images", {"images": [bad_file]}, format="multipart"
    )

    assert response.status_code == status.HTTP_400_BAD_REQUEST


@pytest.mark.django_db
def test_admin_product_images_reorder(admin_client):
    product = make_product("Réordonner")
    img0 = product.images.create(position=0)
    img0.image.save("i0.png", _png_upload(), save=False)
    img0.save()
    img1 = product.images.create(position=1)
    img1.image.save("i1.png", _png_upload(), save=False)
    img1.save()

    response = admin_client.post(
        f"/api/admin/products/{product.id}/images/reorder", {"ids": [img1.id, img0.id]},
        format="json",
    )

    assert response.status_code == status.HTTP_200_OK
    img0.refresh_from_db()
    img1.refresh_from_db()
    assert img1.position == 0
    assert img0.position == 1


@pytest.mark.django_db
def test_admin_product_images_reorder_missing_id_422(admin_client):
    product = make_product("Réordonner incomplet")
    img0 = product.images.create(position=0)
    img0.image.save("i0.png", _png_upload(), save=False)
    img0.save()
    img1 = product.images.create(position=1)
    img1.image.save("i1.png", _png_upload(), save=False)
    img1.save()

    response = admin_client.post(
        f"/api/admin/products/{product.id}/images/reorder", {"ids": [img0.id]}, format="json"
    )

    assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    assert response.json()["error"]["code"] == "INVALID_ORDER"


@pytest.mark.django_db
def test_admin_product_images_delete_renumbers_positions(admin_client):
    product = make_product("Suppression image")
    images = []
    for i in range(3):
        img = product.images.create(position=i)
        img.image.save(f"i{i}.png", _png_upload(), save=False)
        img.save()
        images.append(img)

    response = admin_client.delete(f"/api/admin/products/{product.id}/images/{images[0].id}")

    assert response.status_code == status.HTTP_204_NO_CONTENT
    remaining = list(product.images.order_by("position"))
    assert [img.position for img in remaining] == [0, 1]
    assert [img.id for img in remaining] == [images[1].id, images[2].id]


# --- Attributs -----------------------------------------------------------------


@pytest.mark.django_db
def test_admin_product_attributes_put_replaces_all(admin_client):
    product = make_product("Attributs")
    product.attributes.create(name="Ancien", value="Valeur", position=0)

    response = admin_client.put(
        f"/api/admin/products/{product.id}/attributes",
        [{"name": "Écran", "value": "6 pouces"}, {"name": "RAM", "value": "8 Go"}],
        format="json",
    )

    assert response.status_code == status.HTTP_200_OK
    names = [a["name"] for a in response.json()["data"]]
    assert names == ["Écran", "RAM"]
    assert product.attributes.count() == 2


@pytest.mark.django_db
def test_admin_product_attributes_post_and_patch_and_delete(admin_client):
    product = make_product("Attributs CRUD")

    created = admin_client.post(
        f"/api/admin/products/{product.id}/attributes",
        {"name": "Couleur", "value": "Noir"},
        format="json",
    )
    assert created.status_code == status.HTTP_201_CREATED
    attr_id = created.json()["id"]

    patched = admin_client.patch(
        f"/api/admin/products/{product.id}/attributes/{attr_id}",
        {"value": "Blanc"},
        format="json",
    )
    assert patched.status_code == status.HTTP_200_OK
    assert patched.json()["value"] == "Blanc"

    deleted = admin_client.delete(f"/api/admin/products/{product.id}/attributes/{attr_id}")
    assert deleted.status_code == status.HTTP_204_NO_CONTENT
    assert product.attributes.count() == 0


# --- Variantes -----------------------------------------------------------------


@pytest.mark.django_db
def test_admin_product_variants_put_replace_keeps_ids_and_sold_count(admin_client):
    product = make_product("Variantes")
    variant = ProductVariant.objects.create(
        product=product, options={"size": "M"}, stock=5, sold_count=12
    )
    other = ProductVariant.objects.create(product=product, options={"size": "L"}, stock=2)

    response = admin_client.put(
        f"/api/admin/products/{product.id}/variants",
        [
            {"id": variant.id, "options": {"size": "M"}, "stock": 8},
            {"options": {"size": "XL"}, "stock": 3},
        ],
        format="json",
    )

    assert response.status_code == status.HTTP_200_OK
    variant.refresh_from_db()
    assert variant.stock == 8
    assert variant.sold_count == 12
    assert not ProductVariant.objects.filter(pk=other.pk).exists()
    assert ProductVariant.objects.filter(product=product, options={"size": "XL"}).exists()


@pytest.mark.django_db
def test_admin_product_variants_post_patch_delete(admin_client):
    product = make_product("Variantes CRUD")

    created = admin_client.post(
        f"/api/admin/products/{product.id}/variants",
        {"options": {"size": "M"}, "sku": "V-1", "stock": 4},
        format="json",
    )
    assert created.status_code == status.HTTP_201_CREATED
    variant_id = created.json()["id"]

    patched = admin_client.patch(
        f"/api/admin/products/{product.id}/variants/{variant_id}", {"stock": 9}, format="json"
    )
    assert patched.status_code == status.HTTP_200_OK
    assert patched.json()["stock"] == 9

    deleted = admin_client.delete(f"/api/admin/products/{product.id}/variants/{variant_id}")
    assert deleted.status_code == status.HTTP_204_NO_CONTENT
    assert not ProductVariant.objects.filter(pk=variant_id).exists()


@pytest.mark.django_db
def test_admin_product_variant_sku_clash_409(admin_client):
    product = make_product("SKU clash")
    ProductVariant.objects.create(product=product, options={"size": "M"}, sku="DUP-1")

    response = admin_client.post(
        f"/api/admin/products/{product.id}/variants",
        {"options": {"size": "L"}, "sku": "DUP-1", "stock": 1},
        format="json",
    )

    assert response.status_code == status.HTTP_409_CONFLICT
    assert response.json()["error"]["code"] == "SKU_TAKEN"


@pytest.mark.django_db
def test_admin_product_stock_is_sum_of_variant_stocks(admin_client):
    product = make_product("Somme stock")

    admin_client.post(
        f"/api/admin/products/{product.id}/variants",
        {"options": {"size": "M"}, "stock": 3},
        format="json",
    )
    admin_client.post(
        f"/api/admin/products/{product.id}/variants",
        {"options": {"size": "L"}, "stock": 4},
        format="json",
    )

    product.refresh_from_db()
    assert product.stock == 7


@pytest.mark.django_db
def test_admin_product_stock_reaching_zero_creates_notification(admin_client):
    product = make_product("Vers rupture", status=Product.Status.PUBLISHED)
    variant = ProductVariant.objects.create(product=product, options={"size": "M"}, stock=3)
    product.stock = 3
    product.save(update_fields=["stock"])

    response = admin_client.patch(
        f"/api/admin/products/{product.id}/variants/{variant.id}", {"stock": 0}, format="json"
    )

    assert response.status_code == status.HTTP_200_OK
    assert AdminNotification.objects.filter(
        kind=AdminNotification.Kind.STOCK_ALERT, link=f"/catalogue/{product.id}"
    ).exists()


@pytest.mark.django_db
def test_admin_product_stock_already_zero_no_duplicate_notification(admin_client):
    product = make_product("Déjà en rupture", status=Product.Status.PUBLISHED)
    variant = ProductVariant.objects.create(product=product, options={"size": "M"}, stock=0)
    product.stock = 0
    product.save(update_fields=["stock"])

    before = AdminNotification.objects.filter(kind=AdminNotification.Kind.STOCK_ALERT).count()

    admin_client.patch(
        f"/api/admin/products/{product.id}/variants/{variant.id}", {"stock": 0}, format="json"
    )

    after = AdminNotification.objects.filter(kind=AdminNotification.Kind.STOCK_ALERT).count()
    assert after == before


# --- Categories CRUD -------------------------------------------------------------


@pytest.mark.django_db
def test_admin_categories_auto_slug(admin_client):
    response = admin_client.post("/api/admin/categories", {"name": "Nouvelle Catégorie"},
                                 format="json")

    assert response.status_code == status.HTTP_201_CREATED
    assert response.json()["slug"] == "nouvelle-categorie"


@pytest.mark.django_db
def test_admin_categories_parent_root_filter(admin_client):
    root = make_category("Men's")
    make_category("Polos", parent=root)

    response = admin_client.get("/api/admin/categories?parent=root")

    assert [c["name"] for c in response.json()["data"]] == ["Men's"]


@pytest.mark.django_db
def test_admin_categories_max_depth_422(admin_client):
    root = make_category("Men's")
    child = make_category("Polos", parent=root)

    response = admin_client.post(
        "/api/admin/categories", {"name": "Sous-sous-cat", "parent": child.id}, format="json"
    )

    assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    assert response.json()["error"]["code"] == "CATEGORY_DEPTH"


@pytest.mark.django_db
def test_admin_categories_delete_with_products_422(admin_client):
    category = make_category("Avec produit")
    make_product("Produit", category=category)

    response = admin_client.delete(f"/api/admin/categories/{category.id}")

    assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    assert response.json()["error"]["code"] == "CATEGORY_NOT_EMPTY"


@pytest.mark.django_db
def test_admin_categories_delete_empty_ok(admin_client):
    category = make_category("Vide")

    response = admin_client.delete(f"/api/admin/categories/{category.id}")

    assert response.status_code == status.HTTP_204_NO_CONTENT


# --- Brands -----------------------------------------------------------------------


@pytest.mark.django_db
def test_admin_brands_crud(admin_client):
    created = admin_client.post("/api/admin/brands", {"name": "Adidas"}, format="json")
    assert created.status_code == status.HTTP_201_CREATED
    brand_id = created.json()["id"]

    listed = admin_client.get("/api/admin/brands")
    assert any(b["name"] == "Adidas" for b in listed.json()["data"])

    patched = admin_client.patch(f"/api/admin/brands/{brand_id}", {"is_active": False},
                                 format="json")
    assert patched.status_code == status.HTTP_200_OK
    assert patched.json()["is_active"] is False

    deleted = admin_client.delete(f"/api/admin/brands/{brand_id}")
    assert deleted.status_code == status.HTTP_204_NO_CONTENT


# --- Colors -----------------------------------------------------------------------


@pytest.mark.django_db
def test_admin_colors_hex_validation_and_uppercase(admin_client):
    invalid = admin_client.post("/api/admin/colors", {"name": "Noir", "hex": "not-a-color"},
                                format="json")
    assert invalid.status_code == status.HTTP_400_BAD_REQUEST

    valid = admin_client.post("/api/admin/colors", {"name": "Noir", "hex": "#1a1a1a"},
                              format="json")
    assert valid.status_code == status.HTTP_201_CREATED
    assert valid.json()["hex"] == "#1A1A1A"


# --- Banners ----------------------------------------------------------------------


@pytest.mark.django_db
def test_admin_banners_image_required(admin_client):
    response = admin_client.post("/api/admin/banners", {"title": "Sans image"}, format="json")

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert "image" in response.json()["error"]["details"]


@pytest.mark.django_db
def test_admin_banners_create_with_image(admin_client):
    response = admin_client.post(
        "/api/admin/banners", {"title": "Avec image", "image": _png_upload()}, format="multipart"
    )

    assert response.status_code == status.HTTP_201_CREATED
    assert response.json()["image"]


# --- Promo strips -------------------------------------------------------------------


@pytest.mark.django_db
def test_admin_promo_strips_crud(admin_client):
    created = admin_client.post("/api/admin/promo-strips", {"text": "Promo !"}, format="json")
    assert created.status_code == status.HTTP_201_CREATED
    strip_id = created.json()["id"]

    patched = admin_client.patch(f"/api/admin/promo-strips/{strip_id}", {"is_active": False},
                                 format="json")
    assert patched.status_code == status.HTTP_200_OK
    assert patched.json()["is_active"] is False

    deleted = admin_client.delete(f"/api/admin/promo-strips/{strip_id}")
    assert deleted.status_code == status.HTTP_204_NO_CONTENT


# --- Seed dev (idempotence) -------------------------------------------------------


@pytest.mark.django_db
def test_seed_catalog_idempotent(settings, tmp_path):
    from django.core.management import call_command

    settings.DEBUG = True
    settings.MEDIA_ROOT = tmp_path

    call_command("seed_dev")
    count_after_first = Product.objects.count()
    assert count_after_first > 0

    call_command("seed_dev")

    assert Product.objects.count() == count_after_first
