"""Tests du Module 3 — Catalogue, endpoints publics (`apps.catalog.views`)."""
import io
from decimal import Decimal

import pytest
from django.core.files.uploadedfile import SimpleUploadedFile
from django.utils import timezone
from rest_framework import status

from apps.catalog.models import Banner, Brand, Category, Color, Product, ProductVariant


def _png_upload(name="image.png", color=(10, 20, 30), size=(20, 20)):
    from PIL import Image

    buffer = io.BytesIO()
    Image.new("RGB", size, color).save(buffer, format="PNG")
    buffer.seek(0)
    return SimpleUploadedFile(name, buffer.read(), content_type="image/png")


@pytest.fixture(autouse=True)
def _media_tmp(settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path


def make_category(name="Men's", parent=None, is_active=True, **kwargs):
    from django.utils.text import slugify

    return Category.objects.create(
        name=name, slug=slugify(f"{parent.slug}-{name}" if parent else name), parent=parent,
        is_active=is_active, **kwargs,
    )


def make_brand(name="Nike", is_active=True):
    from django.utils.text import slugify

    return Brand.objects.create(name=name, slug=slugify(name), is_active=is_active)


def make_product(
    name="Produit",
    *,
    category=None,
    brand=None,
    price="1000.00",
    compare_at_price=None,
    status=Product.Status.PUBLISHED,
    stock=5,
    allow_backorder=False,
    fit="",
    season="",
    rating_avg="0.00",
    rating_count=0,
    sold_count=0,
    published_at=None,
    with_image=False,
    **kwargs,
):
    from django.utils.text import slugify

    product = Product.objects.create(
        name=name,
        slug=slugify(name) + "-" + str(Product.objects.count()),
        category=category,
        brand=brand,
        price=Decimal(price),
        compare_at_price=Decimal(compare_at_price) if compare_at_price else None,
        status=status,
        stock=stock,
        allow_backorder=allow_backorder,
        fit=fit,
        season=season,
        rating_avg=Decimal(rating_avg),
        rating_count=rating_count,
        sold_count=sold_count,
        published_at=published_at or (timezone.now() if status == Product.Status.PUBLISHED else None),
        **kwargs,
    )
    if with_image:
        image = product.images.model(product=product, position=0)
        image.image.save("img0.png", _png_upload(), save=False)
        image.thumbnail.save("thumb0.png", _png_upload(), save=False)
        image.save()
    return product


def make_variant(product, **options_and_kwargs):
    options = options_and_kwargs.pop("options", {})
    return ProductVariant.objects.create(product=product, options=options, **options_and_kwargs)


# --- GET /api/products -------------------------------------------------------


@pytest.mark.django_db
def test_products_list_only_published(api_client):
    make_product("Publié", status=Product.Status.PUBLISHED)
    make_product("Brouillon", status=Product.Status.DRAFT)
    make_product("Archivé", status=Product.Status.ARCHIVED)

    response = api_client.get("/api/products")

    assert response.status_code == status.HTTP_200_OK
    body = response.json()
    assert [p["name"] for p in body["data"]] == ["Publié"]
    assert body["meta"] == {"page": 1, "limit": 20, "total": 1}


@pytest.mark.django_db
def test_products_list_guest_works_without_token(api_client):
    make_product("Produit")

    response = api_client.get("/api/products")

    assert response.status_code == status.HTTP_200_OK


@pytest.mark.django_db
def test_products_category_filter_includes_subcategories(api_client):
    root = make_category("Men's")
    child = make_category("Polos", parent=root)
    other_root = make_category("Women's")
    make_product("Polo", category=child)
    make_product("Robe", category=other_root)
    make_product("Autre homme", category=root)

    response = api_client.get(f"/api/products?category={root.slug}")

    names = {p["name"] for p in response.json()["data"]}
    assert names == {"Polo", "Autre homme"}


@pytest.mark.django_db
def test_products_brand_filter_by_slug_and_id_comma_list(api_client):
    nike = make_brand("Nike")
    zara = make_brand("Zara")
    adidas = make_brand("Adidas")
    make_product("Air Max", brand=nike)
    make_product("Chemise", brand=zara)
    make_product("Stan Smith", brand=adidas)

    by_slug = api_client.get(f"/api/products?brand={nike.slug}")
    assert {p["name"] for p in by_slug.json()["data"]} == {"Air Max"}

    by_id_comma = api_client.get(f"/api/products?brand={nike.id},{zara.id}")
    assert {p["name"] for p in by_id_comma.json()["data"]} == {"Air Max", "Chemise"}


@pytest.mark.django_db
def test_products_price_range_filter(api_client):
    make_product("Pas cher", price="1000.00")
    make_product("Moyen", price="5000.00")
    make_product("Cher", price="9000.00")

    response = api_client.get("/api/products?min_price=2000&max_price=6000")

    assert {p["name"] for p in response.json()["data"]} == {"Moyen"}


@pytest.mark.django_db
def test_products_price_range_min_greater_than_max_400(api_client):
    response = api_client.get("/api/products?min_price=6000&max_price=2000")

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
def test_products_size_and_color_filter_case_insensitive_comma_list(api_client):
    p1 = make_product("T-shirt noir")
    make_variant(p1, options={"size": "M", "color": "Noir"})
    p2 = make_product("T-shirt bleu")
    make_variant(p2, options={"size": "L", "color": "Bleu"})
    p3 = make_product("Pantalon")
    make_variant(p3, options={"size": "S", "color": "Rouge"})

    response = api_client.get("/api/products?size=m,l&color=noir,BLEU")

    assert {p["name"] for p in response.json()["data"]} == {"T-shirt noir", "T-shirt bleu"}


@pytest.mark.django_db
def test_products_no_duplicates_when_several_variants_match(api_client):
    product = make_product("Multi variantes")
    make_variant(product, options={"size": "M", "color": "Noir"})
    make_variant(product, options={"size": "L", "color": "Noir"})

    response = api_client.get("/api/products?color=noir")

    data = response.json()["data"]
    assert len(data) == 1


@pytest.mark.django_db
def test_products_fit_and_season_filter(api_client):
    make_product("Regular été", fit="Regular", season="Summer")
    make_product("Slim hiver", fit="Slim", season="Winter")

    response = api_client.get("/api/products?fit=Regular&season=Summer")

    assert {p["name"] for p in response.json()["data"]} == {"Regular été"}


@pytest.mark.django_db
def test_products_min_rating_filter(api_client):
    make_product("Bien noté", rating_avg="4.50")
    make_product("Mal noté", rating_avg="2.00")

    response = api_client.get("/api/products?min_rating=4")

    assert {p["name"] for p in response.json()["data"]} == {"Bien noté"}


@pytest.mark.django_db
def test_products_in_stock_true_includes_backorder(api_client):
    make_product("En stock", stock=5, allow_backorder=False)
    make_product("Précommande", stock=0, allow_backorder=True)
    make_product("Rupture", stock=0, allow_backorder=False)

    response = api_client.get("/api/products?in_stock=true")

    assert {p["name"] for p in response.json()["data"]} == {"En stock", "Précommande"}


@pytest.mark.django_db
def test_products_in_stock_false_only_out_of_stock(api_client):
    make_product("En stock", stock=5, allow_backorder=False)
    make_product("Précommande", stock=0, allow_backorder=True)
    make_product("Rupture", stock=0, allow_backorder=False)

    response = api_client.get("/api/products?in_stock=false")

    assert {p["name"] for p in response.json()["data"]} == {"Rupture"}


@pytest.mark.django_db
def test_products_sort_price_asc_desc(api_client):
    make_product("A", price="3000.00")
    make_product("B", price="1000.00")
    make_product("C", price="2000.00")

    asc = api_client.get("/api/products?sort=price_asc")
    assert [p["name"] for p in asc.json()["data"]] == ["B", "C", "A"]

    desc = api_client.get("/api/products?sort=price_desc")
    assert [p["name"] for p in desc.json()["data"]] == ["A", "C", "B"]


@pytest.mark.django_db
def test_products_sort_newest_default(api_client):
    old = make_product("Vieux", published_at=timezone.now() - timezone.timedelta(days=5))
    new = make_product("Neuf", published_at=timezone.now())

    response = api_client.get("/api/products")

    assert [p["name"] for p in response.json()["data"]] == ["Neuf", "Vieux"]


@pytest.mark.django_db
def test_products_sort_popular(api_client):
    make_product("Peu vendu", sold_count=5)
    make_product("Best-seller", sold_count=500)

    response = api_client.get("/api/products?sort=popular")

    assert [p["name"] for p in response.json()["data"]] == ["Best-seller", "Peu vendu"]


@pytest.mark.django_db
def test_products_sort_rating(api_client):
    make_product("Moyen", rating_avg="3.00")
    make_product("Excellent", rating_avg="4.90")

    response = api_client.get("/api/products?sort=rating")

    assert [p["name"] for p in response.json()["data"]] == ["Excellent", "Moyen"]


@pytest.mark.django_db
def test_products_search_full_text_and_partial_match_default_relevance(api_client):
    make_product("Polo classique piqué", sold_count=10)
    make_product("Robe fluide", sold_count=1)
    make_product("T-shirt polochon", sold_count=1)  # partial "polo" containment via icontains

    response = api_client.get("/api/products?q=polo")

    names = {p["name"] for p in response.json()["data"]}
    assert "Polo classique piqué" in names
    assert "Robe fluide" not in names


@pytest.mark.django_db
def test_products_card_fields(api_client):
    product = make_product(
        "Carte", price="1000.00", compare_at_price="2000.00", with_image=True,
    )

    response = api_client.get("/api/products")

    card = response.json()["data"][0]
    assert card["discount_percent"] == 50
    assert card["stock_status"] == "in_stock"
    assert card["is_favorite"] is False
    assert card["image"] is not None
    assert card["thumbnail"] is not None


@pytest.mark.django_db
def test_products_card_discount_percent_zero_without_compare_at_price(api_client):
    make_product("Sans promo", price="1000.00", compare_at_price=None)

    response = api_client.get("/api/products")

    assert response.json()["data"][0]["discount_percent"] == 0


@pytest.mark.django_db
def test_products_card_stock_status_variants(api_client):
    make_product("Rupture", stock=0, allow_backorder=False)
    make_product("Précommande", stock=0, allow_backorder=True)

    data = {p["name"]: p["stock_status"] for p in api_client.get("/api/products").json()["data"]}
    assert data["Rupture"] == "out_of_stock"
    assert data["Précommande"] == "backorder"


@pytest.mark.django_db
def test_products_card_main_image_is_position_zero(api_client):
    product = make_product("Avec images")
    img1 = product.images.model(product=product, position=1)
    img1.image.save("second.png", _png_upload(color=(1, 1, 1)), save=False)
    img1.save()
    img0 = product.images.model(product=product, position=0)
    img0.image.save("first.png", _png_upload(color=(2, 2, 2)), save=False)
    img0.save()

    response = api_client.get("/api/products")

    assert "first.png" in response.json()["data"][0]["image"]


# --- GET /api/products/<slug> -------------------------------------------------


@pytest.mark.django_db
def test_product_detail_404_for_draft(api_client):
    product = make_product("Brouillon", status=Product.Status.DRAFT)

    response = api_client.get(f"/api/products/{product.slug}")

    assert response.status_code == status.HTTP_404_NOT_FOUND


@pytest.mark.django_db
def test_product_detail_404_for_archived(api_client):
    product = make_product("Archivé", status=Product.Status.ARCHIVED)

    response = api_client.get(f"/api/products/{product.slug}")

    assert response.status_code == status.HTTP_404_NOT_FOUND


@pytest.mark.django_db
def test_product_detail_404_unknown_slug(api_client):
    response = api_client.get("/api/products/inconnu")

    assert response.status_code == status.HTTP_404_NOT_FOUND


@pytest.mark.django_db
def test_product_detail_sizes_sorted_and_colors_with_hex(api_client):
    Color.objects.create(name="Noir", hex="#000000")
    Color.objects.create(name="Bleu", hex="#0000FF")
    product = make_product("Détail")
    make_variant(product, options={"size": "L", "color": "Bleu"})
    make_variant(product, options={"size": "XS", "color": "Noir"})
    make_variant(product, options={"size": "M", "color": "Bleu"})

    response = api_client.get(f"/api/products/{product.slug}")

    body = response.json()
    assert body["sizes"] == ["XS", "M", "L"]
    assert {c["name"]: c["hex"] for c in body["colors"]} == {"Noir": "#000000", "Bleu": "#0000FF"}


@pytest.mark.django_db
def test_product_detail_sizes_numeric_sorted(api_client):
    product = make_product("Jean")
    for size in ("36", "28", "32"):
        make_variant(product, options={"size": size})

    response = api_client.get(f"/api/products/{product.slug}")

    assert response.json()["sizes"] == ["28", "32", "36"]


@pytest.mark.django_db
def test_product_detail_attributes_images_variants(api_client):
    product = make_product("Complet", with_image=True)
    product.attributes.create(name="Écran", value="6 pouces", position=0)
    make_variant(product, options={"size": "M"}, sku="SKU-1", price=None, stock=3)

    response = api_client.get(f"/api/products/{product.slug}")

    body = response.json()
    assert body["attributes"][0]["name"] == "Écran"
    assert len(body["images"]) == 1
    assert body["variants"][0]["options"] == {"size": "M"}
    assert body["variants"][0]["sku"] == "SKU-1"


@pytest.mark.django_db
def test_product_detail_similar_excludes_self_and_only_published(api_client):
    root = make_category("Men's")
    product = make_product("Principal", category=root)
    similar_published = make_product("Similaire publié", category=root, sold_count=10)
    make_product("Similaire brouillon", category=root, status=Product.Status.DRAFT)

    response = api_client.get(f"/api/products/{product.slug}")

    names = {p["name"] for p in response.json()["similar"]}
    assert names == {"Similaire publié"}


@pytest.mark.django_db
def test_product_detail_effective_price_falls_back_to_product_price(api_client):
    product = make_product("Prix", price="1500.00")
    make_variant(product, options={"size": "M"}, price=None)
    make_variant(product, options={"size": "L"}, price="1800.00")

    response = api_client.get(f"/api/products/{product.slug}")

    variants = {tuple(v["options"].items()): v["effective_price"] for v in response.json()["variants"]}
    assert variants[(("size", "M"),)] == "1500.00"
    assert variants[(("size", "L"),)] == "1800.00"


# --- GET /api/products/filters ------------------------------------------------


@pytest.mark.django_db
def test_product_filters_facets(api_client):
    Color.objects.create(name="Noir", hex="#000000")
    brand = make_brand("Nike")
    product = make_product("Chaussure", brand=brand, price="5000.00", fit="Regular",
                           season="Summer")
    make_variant(product, options={"size": "42", "color": "Noir"})

    response = api_client.get("/api/products/filters")

    body = response.json()
    assert {b["slug"] for b in body["brands"]} == {"nike"}
    assert body["sizes"] == ["42"]
    assert body["colors"] == [{"name": "Noir", "hex": "#000000"}]
    assert body["fits"] == ["Regular"]
    assert body["seasons"] == ["Summer"]
    assert body["price"] == {"min": "5000.00", "max": "5000.00"}


# --- GET /api/categories ------------------------------------------------------


@pytest.mark.django_db
def test_categories_tree_hides_inactive_children(api_client):
    root = make_category("Men's")
    make_category("Polos", parent=root, is_active=True)
    make_category("Archivée", parent=root, is_active=False)

    response = api_client.get("/api/categories")

    body = response.json()
    root_data = next(c for c in body["data"] if c["slug"] == root.slug)
    assert [c["name"] for c in root_data["children"]] == ["Polos"]


@pytest.mark.django_db
def test_categories_promo_strip_present(api_client):
    from apps.catalog.models import PromoStrip

    PromoStrip.objects.create(text="Promo", is_active=True)

    response = api_client.get("/api/categories")

    assert response.json()["promo_strip"]["text"] == "Promo"


@pytest.mark.django_db
def test_category_products_scoped_to_category_and_children(api_client):
    root = make_category("Men's")
    child = make_category("Polos", parent=root)
    other = make_category("Women's")
    make_product("Polo", category=child)
    make_product("Robe", category=other)

    response = api_client.get(f"/api/categories/{root.slug}/products")

    assert {p["name"] for p in response.json()["data"]} == {"Polo"}


# --- GET /api/brands -----------------------------------------------------------


@pytest.mark.django_db
def test_brands_list_only_active_with_published_products(api_client):
    active_with_products = make_brand("Nike")
    make_product("Chaussure", brand=active_with_products, status=Product.Status.PUBLISHED)

    inactive = make_brand("Inactive", is_active=False)
    make_product("Produit inactif", brand=inactive, status=Product.Status.PUBLISHED)

    active_without_products = make_brand("Sans produit")

    active_with_draft_only = make_brand("Que du brouillon")
    make_product("Brouillon", brand=active_with_draft_only, status=Product.Status.DRAFT)

    response = api_client.get("/api/brands")

    names = {b["name"] for b in response.json()["data"]}
    assert names == {"Nike"}


# --- GET /api/search -----------------------------------------------------------


@pytest.mark.django_db
def test_search_suggestions_products_and_categories(api_client):
    make_category("Polos")
    make_product("Polo classique")

    response = api_client.get("/api/search?q=polo")

    body = response.json()
    assert len(body["products"]) >= 1
    assert len(body["categories"]) >= 1


@pytest.mark.django_db
def test_search_suggestions_limited_to_8_products(api_client):
    for i in range(10):
        make_product(f"Polo {i}")

    response = api_client.get("/api/search?q=polo")

    assert len(response.json()["products"]) <= 8


@pytest.mark.django_db
def test_search_suggestions_empty_q_returns_empty(api_client):
    make_product("Polo")

    response = api_client.get("/api/search?q=")

    assert response.json() == {"products": [], "categories": []}


@pytest.mark.django_db
def test_search_image_requires_account(api_client):
    """Recherche par image (Module 16, tests detailles dans test_imagesearch.py) : l'ancien
    stub 501 du catalogue est remplace ; reservee aux comptes connectes."""
    response = api_client.post("/api/search/image")

    assert response.status_code == status.HTTP_401_UNAUTHORIZED


# --- GET /api/home -------------------------------------------------------------


@pytest.mark.django_db
def test_home_tabs_start_with_all(api_client):
    root = make_category("Men's", is_featured=True)

    response = api_client.get("/api/home")

    tabs = response.json()["tabs"]
    assert tabs[0] == {"slug": "all", "name": "Tout"}
    assert {"slug": root.slug, "name": "Men's"} in tabs


@pytest.mark.django_db
def test_home_tab_filters_products(api_client):
    men = make_category("Men's")
    women = make_category("Women's")
    make_product("Polo", category=men, published_at=timezone.now())
    make_product("Robe", category=women, published_at=timezone.now())

    response = api_client.get(f"/api/home?tab={men.slug}")

    names = {p["name"] for p in response.json()["new_products"]}
    assert names == {"Polo"}


@pytest.mark.django_db
def test_home_unknown_tab_404(api_client):
    response = api_client.get("/api/home?tab=inconnu")

    assert response.status_code == status.HTTP_404_NOT_FOUND


@pytest.mark.django_db
def test_home_daily_deals_only_discounted(api_client):
    make_product("Promo", price="1000.00", compare_at_price="2000.00")
    make_product("Sans promo", price="1000.00", compare_at_price=None)

    response = api_client.get("/api/home")

    names = {p["name"] for p in response.json()["daily_deals"]}
    assert names == {"Promo"}


@pytest.mark.django_db
def test_home_banners_filtered_by_tab(api_client):
    men = make_category("Men's")
    general = Banner.objects.create(title="Général", tab="", is_active=True)
    men_banner = Banner.objects.create(title="Hommes", tab=men.slug, is_active=True)
    women_banner = Banner.objects.create(title="Femmes", tab="women-fake", is_active=True)
    for banner in (general, men_banner, women_banner):
        banner.image.save("b.png", _png_upload(), save=False)
        banner.save()

    response = api_client.get(f"/api/home?tab={men.slug}")

    titles = {b["title"] for b in response.json()["banners"]}
    assert titles == {"Général", "Hommes"}
