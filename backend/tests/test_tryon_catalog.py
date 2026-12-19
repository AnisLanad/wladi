"""Tests du Module 15 — essayage virtuel : inference du type de vetement (catalogue, panier, admin)."""
import pytest
from rest_framework import status

from apps.catalog import tryon
from apps.catalog.models import Category, Product
from tests.test_catalog import _png_upload, make_category, make_product


@pytest.fixture(autouse=True)
def _media_tmp(settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path


def add_image(product, position=1):
    image = product.images.create(position=position)
    image.image.save(f"extra{position}.png", _png_upload(), save=False)
    image.save()
    return image


def fresh(product):
    """Relit le produit avec ses relations (comme les vues)."""
    return (Product.objects.select_related("category", "category__parent", "tryon_image")
            .prefetch_related("images").get(pk=product.pk))


# --- guess_slot ---------------------------------------------------------------------


@pytest.mark.parametrize(
    "text,expected",
    [
        ("T-shirt rayé", "top"),
        ("tshirt", "top"),
        ("Tee-shirt coton", "top"),
        ("Jean slim", "bottom"),
        ("Jeans", "bottom"),
        ("Robe d'été", "full_body"),
        ("Pyjama dinosaures", "full_body"),
        ("Veste en jean", "outerwear"),
        ("Baskets blanches", "shoes"),
        ("BASKETS", "shoes"),
        ("Écharpe", None),
        ("Chaussettes", None),
        ("", None),
        (None, None),
    ],
)
def test_guess_slot(text, expected):
    assert tryon.guess_slot(text) == expected


def test_guess_slot_accents_and_case():
    assert tryon.guess_slot("IMPERMÉABLE") == "outerwear"
    assert tryon.guess_slot("Débardeur") == "top"
    assert tryon.guess_slot("Ballerines") == "shoes"


def test_guess_slot_exact_words_not_prefix():
    assert tryon.guess_slot("teepee") is None
    assert tryon.guess_slot("polo") == "top"


def test_guess_slot_pantoufle_is_shoes_not_other():
    assert tryon.guess_slot("pantoufle") == "shoes"


def test_guess_slot_first_text_with_a_match_wins():
    assert tryon.guess_slot("Accessoires", "Jupe") == "bottom"
    assert tryon.guess_slot("Robe", "Jupe") == "full_body"


def test_guess_slot_from_product_name_uses_first_significant_word():
    assert tryon.guess_slot_from_product_name("Jupe plissée avec t-shirt") == "bottom"
    assert tryon.guess_slot_from_product_name("La robe rouge") == "full_body"
    assert tryon.guess_slot_from_product_name("Lot de 2 bodies") is None
    assert tryon.guess_slot_from_product_name("") is None
    assert tryon.guess_slot_from_product_name("Le") is None


# --- declared_slot / effective_slot -------------------------------------------------


@pytest.mark.django_db
def test_product_name_has_priority_over_category():
    category = make_category("Robes & jupes")
    product = make_product("Jupe plissée", category=category, with_image=True)
    assert tryon.declared_slot(fresh(product)) == "bottom"


@pytest.mark.django_db
def test_category_used_when_name_says_nothing():
    category = make_category("Jeans")
    product = make_product("Modèle Alpha", category=category, with_image=True)
    assert tryon.effective_slot(fresh(product)) == "bottom"


@pytest.mark.django_db
def test_category_inherits_from_parent():
    parent = make_category("Chaussures")
    # Slug sans rapport avec le parent : le type ne peut venir que de l'heritage.
    child = Category.objects.create(name="Été", slug="ete", parent=parent)
    product = make_product("Modèle Alpha", category=child, with_image=True)
    assert tryon.effective_slot(fresh(product)) == "shoes"


@pytest.mark.django_db
def test_category_none_disables_even_with_clear_product_name():
    category = make_category("Jeans", tryon_mode="none")
    product = make_product("Jean slim", category=category, with_image=True)
    assert tryon.effective_slot(fresh(product)) is None


@pytest.mark.django_db
def test_category_forced_slot():
    category = make_category("Divers", tryon_mode="outerwear")
    product = make_product("Modèle Alpha", category=category, with_image=True)
    assert tryon.effective_slot(fresh(product)) == "outerwear"


@pytest.mark.django_db
def test_product_mode_forced_overrides_everything():
    category = make_category("Jeans", tryon_mode="none")
    product = make_product("Jean slim", category=category, tryon_mode="top", with_image=True)
    assert tryon.effective_slot(fresh(product)) == "top"


@pytest.mark.django_db
def test_product_mode_none_disables():
    product = make_product("T-shirt", tryon_mode="none", with_image=True)
    assert tryon.effective_slot(fresh(product)) is None


@pytest.mark.django_db
def test_product_without_image_is_not_effective():
    product = make_product("T-shirt", with_image=False)
    assert tryon.declared_slot(fresh(product)) == "top"
    assert tryon.effective_slot(fresh(product)) is None


@pytest.mark.django_db
def test_product_without_category_uses_name():
    product = make_product("Baskets", with_image=True)
    assert tryon.effective_slot(fresh(product)) == "shoes"


@pytest.mark.django_db
def test_reference_image_defaults_to_main_image():
    product = make_product("T-shirt", with_image=True)
    assert tryon.reference_image(fresh(product)).position == 0


@pytest.mark.django_db
def test_reference_image_uses_own_tryon_image():
    product = make_product("T-shirt", with_image=True)
    second = add_image(product)
    product.tryon_image = second
    product.save()
    assert tryon.reference_image(fresh(product)).pk == second.pk
    # Sans prefetch (chemin `tryon_image.product_id`)
    assert tryon.reference_image(Product.objects.get(pk=product.pk)).pk == second.pk


@pytest.mark.django_db
def test_reference_image_ignores_other_product_image():
    product = make_product("T-shirt", with_image=True)
    other = make_product("Autre", with_image=True)
    foreign = other.images.first()
    product.tryon_image = foreign
    product.save()
    assert tryon.reference_image(fresh(product)).pk == product.images.first().pk
    assert tryon.reference_image(Product.objects.get(pk=product.pk)).pk == product.images.first().pk


# --- API publique -------------------------------------------------------------------


@pytest.mark.django_db
def test_product_detail_exposes_tryon_slot(api_client):
    product = make_product("Robe fleurie", with_image=True)
    r = api_client.get(f"/api/products/{product.slug}")
    assert r.status_code == status.HTTP_200_OK
    assert r.json()["tryon_slot"] == "full_body"


@pytest.mark.django_db
def test_product_detail_tryon_slot_null_when_not_eligible(api_client):
    product = make_product("Robe fleurie", with_image=False)
    assert api_client.get(f"/api/products/{product.slug}").json()["tryon_slot"] is None


@pytest.mark.django_db
def test_cart_lines_expose_tryon_slot(auth_client):
    product = make_product("Jean slim", with_image=True)
    other = make_product("Écharpe", with_image=True)
    for p in (product, other):
        r = auth_client.post("/api/cart/items", {"product_id": str(p.pk)}, format="json")
        assert r.status_code in (200, 201), r.content
    items = auth_client.get("/api/cart").json()["items"]
    slots = {i["product"]["name"]: i["product"]["tryon_slot"] for i in items}
    assert slots == {"Jean slim": "bottom", "Écharpe": None}


@pytest.mark.django_db
def test_cart_preview_exposes_tryon_slot(api_client):
    product = make_product("Veste", with_image=True)
    r = api_client.post("/api/cart/preview",
                        {"items": [{"product_id": str(product.pk), "quantity": 1}]},
                        format="json")
    assert r.status_code == 200
    assert r.json()["items"][0]["product"]["tryon_slot"] == "outerwear"


# --- API admin ----------------------------------------------------------------------


@pytest.mark.django_db
def test_admin_product_patch_tryon_mode(admin_client):
    product = make_product("Modèle Alpha", with_image=True)
    r = admin_client.patch(f"/api/admin/products/{product.pk}", {"tryon_mode": "bottom"},
                           format="json")
    assert r.status_code == 200, r.content
    body = r.json()
    assert body["tryon_mode"] == "bottom"
    assert body["tryon_slot"] == "bottom"
    product.refresh_from_db()
    assert product.tryon_mode == "bottom"


@pytest.mark.django_db
def test_admin_product_patch_tryon_mode_invalid_400(admin_client):
    product = make_product("Modèle Alpha", with_image=True)
    r = admin_client.patch(f"/api/admin/products/{product.pk}", {"tryon_mode": "hat"},
                           format="json")
    assert r.status_code == 400
    assert r.json()["error"]["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
def test_admin_product_patch_tryon_image_own_and_null(admin_client):
    product = make_product("T-shirt", with_image=True)
    second = add_image(product)
    r = admin_client.patch(f"/api/admin/products/{product.pk}", {"tryon_image": second.pk},
                           format="json")
    assert r.status_code == 200, r.content
    assert r.json()["tryon_image"] == second.pk
    r = admin_client.patch(f"/api/admin/products/{product.pk}", {"tryon_image": None},
                           format="json")
    assert r.status_code == 200
    product.refresh_from_db()
    assert product.tryon_image_id is None


@pytest.mark.django_db
def test_admin_product_patch_tryon_image_of_other_product_400(admin_client):
    product = make_product("T-shirt", with_image=True)
    other = make_product("Autre", with_image=True)
    r = admin_client.patch(f"/api/admin/products/{product.pk}",
                           {"tryon_image": other.images.first().pk}, format="json")
    assert r.status_code == 400
    assert "tryon_image" in r.json()["error"]["details"]
    product.refresh_from_db()
    assert product.tryon_image_id is None


@pytest.mark.django_db
def test_admin_product_suggested_slot(admin_client):
    product = make_product("Baskets", tryon_mode="top", with_image=True)
    body = admin_client.get(f"/api/admin/products/{product.pk}").json()
    assert body["tryon_mode"] == "top"
    assert body["tryon_slot"] == "top"
    assert body["tryon_suggested_slot"] == "shoes"


@pytest.mark.django_db
def test_admin_product_suggested_slot_auto_equals_declared(admin_client):
    product = make_product("Jean", with_image=False)
    body = admin_client.get(f"/api/admin/products/{product.pk}").json()
    assert body["tryon_slot"] is None
    assert body["tryon_suggested_slot"] == "bottom"


@pytest.mark.django_db
def test_admin_category_tryon_mode_write_and_slot_read(admin_client):
    category = make_category("Jeans")
    r = admin_client.get(f"/api/admin/categories/{category.pk}")
    assert r.status_code == 200
    assert r.json()["tryon_slot"] == "bottom"
    assert r.json()["tryon_mode"] == "auto"

    r = admin_client.patch(f"/api/admin/categories/{category.pk}", {"tryon_mode": "none"},
                           format="json")
    assert r.status_code == 200, r.content
    assert r.json()["tryon_mode"] == "none"
    assert r.json()["tryon_slot"] is None
    assert Category.objects.get(pk=category.pk).tryon_mode == "none"

    r = admin_client.patch(f"/api/admin/categories/{category.pk}", {"tryon_mode": "bad"},
                           format="json")
    assert r.status_code == 400


@pytest.mark.django_db
def test_admin_category_tryon_slot_is_read_only(admin_client):
    category = make_category("Divers")
    admin_client.patch(f"/api/admin/categories/{category.pk}", {"tryon_slot": "top"},
                       format="json")
    category.refresh_from_db()
    assert category.tryon_mode == "auto"
    assert tryon.category_slot(category) is None
