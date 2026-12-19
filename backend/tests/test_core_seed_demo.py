"""Tests de la commande `manage.py seed_demo` (catalogue Wladi enfants 0-18 ans)."""
import io
from decimal import Decimal

import pytest
from django.core.management import call_command

from apps.catalog.models import AgeRange, Audience, Category, Product
from apps.core.demo import data as D
from apps.orders.models import Order, OrderItem

ROOT_SLUGS = ["clothing", "shoes", "school", "toys", "sports", "arts-crafts", "books",
              "music", "baby-care", "tech", "outdoor"]


def seed(*args):
    call_command("seed_demo", *args, stdout=io.StringIO())


@pytest.fixture
def media(settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path


def test_data_contract():
    assert [c[0] for c in D.CATEGORIES] == ROOT_SLUGS
    valid_ages = set(AgeRange.values)
    covered = set()
    for row in D.PRODUCTS + D.DRAFT_PRODUCTS:
        assert 1 <= len(row["ages"]) <= 3 and set(row["ages"]) <= valid_ages, row["slug"]
        assert row["audience"] in Audience.values, row["slug"]
        covered.update(row["ages"])
    assert covered == valid_ages
    assert {r["audience"] for r in D.PRODUCTS} == set(Audience.values)
    assert not set(r["slug"] for r in D.PRODUCTS) & set(D.LEGACY_PRODUCT_SLUGS)


@pytest.mark.django_db
def test_seed_demo_kid_catalog_and_idempotent(media):
    seed()
    roots = set(Category.objects.filter(parent__isnull=True).values_list("slug", flat=True))
    assert roots == set(ROOT_SLUGS)
    published = Product.objects.published()
    assert published.count() == len(D.PRODUCTS)
    assert not published.filter(age_ranges=[]).exists()
    assert all(p.images.exists() for p in published)
    assert not Product.objects.filter(slug__in=D.LEGACY_PRODUCT_SLUGS).exists()
    counts = (Product.objects.count(), Order.objects.count(), Category.objects.count())

    seed()
    assert (Product.objects.count(), Order.objects.count(), Category.objects.count()) == counts


@pytest.mark.django_db
def test_purge_keeps_real_users_and_their_orders(media, django_user_model):
    # Ancien produit adulte de demo + compte reel qui l'a commande.
    legacy_cat = Category.objects.create(name="Beauty", slug="beauty")
    perfume = Product.objects.create(name="Lipstick & eyeshadow set",
                                     slug="lipstick-eyeshadow-set", category=legacy_cat,
                                     price=Decimal("4500"), status=Product.Status.PUBLISHED)
    makeup = Product.objects.create(name="Makeup", slug="the-ordinary-vitamin-c",
                                    category=legacy_cat, price=Decimal("3500"))
    real = django_user_model.objects.create_user(email="parent@example.dz", password="x")
    order = Order.objects.create(number="WLD-REAL-1", user=real, payment_method="cod",
                                 total=Decimal("4500"))
    item = OrderItem.objects.create(order=order, product=perfume, product_name=perfume.name,
                                    quantity=1, unit_price=Decimal("4500"))
    seed()
    demo_orders = Order.objects.exclude(pk=order.pk).count()
    assert demo_orders > 0

    seed("--purge")

    assert django_user_model.objects.filter(pk=real.pk).exists()
    assert Order.objects.filter(pk=order.pk).exists()
    item.refresh_from_db()
    perfume.refresh_from_db()
    assert item.product_id == perfume.pk  # produit archive, pas supprime
    assert perfume.status == Product.Status.ARCHIVED and perfume.category_id is None
    assert not Product.objects.filter(pk=makeup.pk).exists()
    assert not Category.objects.filter(slug="beauty").exists()
    # Demo recreee : memes volumes, catalogue enfants uniquement.
    assert Order.objects.exclude(pk=order.pk).count() == demo_orders
    assert Product.objects.published().count() == len(D.PRODUCTS)
    assert set(Category.objects.filter(parent__isnull=True).values_list("slug", flat=True)) \
        == set(ROOT_SLUGS)
