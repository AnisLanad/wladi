"""Logique metier du catalogue (stock, completion, publication, medias)."""
import io
import re
import uuid
from pathlib import Path

from django.core.files.base import ContentFile
from django.db import transaction
from django.db.models import Max, Min, Q, Sum
from django.utils import timezone
from django.utils.text import slugify
from PIL import Image
from rest_framework import status

from apps.backoffice.models import AdminNotification, StoreSettings
from apps.backoffice.services import diff, log_admin_action, notify_admins
from apps.core.exceptions import ApiError

from .models import (
    AgeRange,
    Banner,
    Brand,
    Category,
    Color,
    Product,
    ProductAttribute,
    ProductImage,
    ProductVariant,
)

THUMBNAIL_SIZE = (400, 400)


# --- Slugs -----------------------------------------------------------------

def unique_slug(model, value, *, instance=None, max_length=200):
    base = slugify(value)[:max_length] or uuid.uuid4().hex[:8]
    slug, n = base, 2
    queryset = model.objects.all()
    if instance is not None and instance.pk:
        queryset = queryset.exclude(pk=instance.pk)
    while queryset.filter(slug=slug).exists():
        suffix = f"-{n}"
        slug = f"{base[: max_length - len(suffix)]}{suffix}"
        n += 1
    return slug


# --- Categories --------------------------------------------------------------

def category_and_descendants(category):
    """Ids de la categorie et de ses sous-categories (arbre a 2 niveaux)."""
    return [category.pk, *category.children.values_list("pk", flat=True)]


def validate_category_parent(category, parent):
    if parent is None:
        return
    if category is not None and category.pk and parent.pk == category.pk:
        raise ApiError(
            "Une catégorie ne peut pas être son propre parent.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="INVALID_PARENT",
        )
    if parent.parent_id is not None:
        raise ApiError(
            "Le catalogue est limité à deux niveaux de catégories.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="CATEGORY_DEPTH",
        )
    if category is not None and category.pk and category.children.exists():
        raise ApiError(
            "Une catégorie qui a des sous-catégories ne peut pas devenir une sous-catégorie.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="CATEGORY_DEPTH",
        )


def delete_category(category, *, actor, request=None):
    if Product.objects.filter(category_id__in=category_and_descendants(category)).exists():
        raise ApiError(
            "Cette catégorie contient des produits : déplacez-les avant de la supprimer.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="CATEGORY_NOT_EMPTY",
        )
    log_admin_action(actor, "category.delete", target=category, request=request)
    category.delete()


# --- Stock -------------------------------------------------------------------

def is_low_stock(product):
    threshold = StoreSettings.load().critical_stock_threshold
    return 0 < product.stock <= threshold


def _notify_out_of_stock(product):
    notify_admins(
        AdminNotification.Kind.STOCK_ALERT,
        f"Rupture de stock : {product.name}",
        body="Le produit n'est plus disponible à la vente.",
        link=f"/catalogue/{product.pk}",
    )


def _notify_low_stock(product, threshold):
    notify_admins(
        AdminNotification.Kind.STOCK_ALERT,
        f"Stock critique : {product.name}",
        body=f"Plus que {product.stock} unité(s) (seuil : {threshold}).",
        link=f"/catalogue/{product.pk}",
    )


def _auto_unpublish(product):
    """Settings > Workflow : un produit publie sans stock (ni precommande) repasse en
    brouillon ; journalise sans acteur."""
    if product.status != Product.Status.PUBLISHED or product.allow_backorder:
        return
    product.status = Product.Status.DRAFT
    product.save(update_fields=["status", "updated_at"])
    log_admin_action(
        None, "product.auto_unpublish", target=product,
        changes={"status": [Product.Status.PUBLISHED, Product.Status.DRAFT]},
    )


def sync_stock(product, *, previous_stock=None):
    """Recalcule le stock produit depuis ses variantes et alerte au franchissement du
    seuil critique puis de la rupture (Module 8 : depublication automatique optionnelle).

    Point d'entree unique des mouvements de stock (edition admin, commandes au Module 7).
    """
    if previous_stock is None:
        previous_stock = product.stock
    if product.variants.exists():
        product.stock = product.variants.aggregate(total=Sum("stock"))["total"] or 0
        product.save(update_fields=["stock", "updated_at"])
    store = StoreSettings.load()
    threshold = store.critical_stock_threshold
    if previous_stock > 0 and product.stock <= 0:
        _notify_out_of_stock(product)
        if store.auto_unpublish_out_of_stock:
            _auto_unpublish(product)
    elif previous_stock > threshold >= product.stock > 0:
        _notify_low_stock(product, threshold)
    return product


def stock_alerts(limit=5):
    """Encart « Alertes stock » du dashboard : ruptures et stocks critiques."""
    threshold = StoreSettings.load().critical_stock_threshold
    active = Product.objects.exclude(status=Product.Status.ARCHIVED)
    out = active.with_stock_status(Product.StockStatus.OUT_OF_STOCK).order_by("-updated_at")
    low = active.filter(stock__gt=0, stock__lte=threshold).order_by("stock", "name")

    def rows(queryset):
        return [
            {"id": str(p.pk), "name": p.name, "stock": p.stock, "status": p.status}
            for p in queryset[:limit]
        ]

    return {
        "threshold": threshold,
        "out_of_stock": {"count": out.count(), "products": rows(out)},
        "low_stock": {"count": low.count(), "products": rows(low)},
    }


def out_of_stock_count():
    return Product.objects.exclude(status=Product.Status.ARCHIVED).with_stock_status(
        Product.StockStatus.OUT_OF_STOCK
    ).count()


# --- Completion / publication --------------------------------------------------

COMPLETION_ITEMS = ("title", "category", "description", "main_image", "variants", "stock")


def completion(product):
    """`{percent, items: {cle: bool}, missing: [cles]}` (checklist du panneau Completion)."""
    items = {
        "title": bool(product.name.strip()),
        "category": product.category_id is not None,
        "description": bool(product.description.strip()),
        "main_image": product.images.exists(),
        "variants": product.variants.exists(),
        "stock": product.stock > 0 or product.allow_backorder,
    }
    done = sum(items.values())
    return {
        "percent": round(done * 100 / len(items)),
        "items": items,
        "missing": [key for key, ok in items.items() if not ok],
    }


def _ensure_complete(product):
    state = completion(product)
    if state["missing"]:
        raise ApiError(
            "Le produit est incomplet : " + ", ".join(state["missing"]) + ".",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="PRODUCT_INCOMPLETE",
        )


@transaction.atomic
def publish_product(product, *, actor, request=None):
    """Publie maintenant, ou planifie si `planned_launch_at` est dans le futur."""
    _ensure_complete(product)
    now = timezone.now()
    if product.planned_launch_at and product.planned_launch_at > now:
        product.is_scheduled = True
        action = "product.schedule"
    else:
        product.status = Product.Status.PUBLISHED
        product.is_scheduled = False
        product.published_at = product.published_at or now
        action = "product.publish"
    product.save(update_fields=["status", "is_scheduled", "published_at", "updated_at"])
    log_admin_action(
        actor, action, target=product,
        changes={"planned_launch_at": str(product.planned_launch_at or "")}, request=request,
    )
    return product


def set_status(product, new_status, *, actor, request=None):
    if new_status == Product.Status.PUBLISHED:
        return publish_product(product, actor=actor, request=request)
    before = product.status
    product.status = new_status
    product.is_scheduled = False
    product.save(update_fields=["status", "is_scheduled", "updated_at"])
    log_admin_action(
        actor, f"product.{'archive' if new_status == Product.Status.ARCHIVED else 'unpublish'}",
        target=product, changes={"status": [before, new_status]}, request=request,
    )
    return product


def publish_due_products(now=None):
    """Publie les produits planifies dont la date est atteinte (tache periodique)."""
    now = now or timezone.now()
    published = []
    due = Product.objects.filter(
        is_scheduled=True, planned_launch_at__lte=now
    ).exclude(status=Product.Status.PUBLISHED)
    for product in due:
        if completion(product)["missing"]:
            continue
        product.status = Product.Status.PUBLISHED
        product.is_scheduled = False
        product.published_at = now
        product.save(update_fields=["status", "is_scheduled", "published_at", "updated_at"])
        log_admin_action(None, "product.publish_scheduled", target=product)
        published.append(product)
    return published


# --- Produits (admin) ------------------------------------------------------

PRODUCT_FIELDS = (
    "name", "category", "brand", "description", "price", "compare_at_price", "sku", "stock",
    "allow_backorder", "backorder_lead_time", "planned_launch_at", "video_url", "fit", "season",
    "age_ranges", "audience", "tryon_mode", "tryon_image",
)


def _snapshot(instance, fields):
    return {field: getattr(instance, field) for field in fields}


@transaction.atomic
def create_product(data, *, actor, request=None):
    product = Product(**data)
    product.slug = unique_slug(Product, data.get("name", ""))
    product.status = Product.Status.DRAFT
    product.save()
    log_admin_action(actor, "product.create", target=product, request=request)
    return product


@transaction.atomic
def update_product(product, data, *, actor, request=None):
    previous_stock = product.stock
    before = _snapshot(product, data.keys())
    for field, value in data.items():
        setattr(product, field, value)
    if "name" in data and not product.slug:
        product.slug = unique_slug(Product, product.name, instance=product)
    if "planned_launch_at" in data and not product.planned_launch_at:
        product.is_scheduled = False
    product.save()
    # Avec des variantes, le stock saisi est ignore : c'est leur somme qui fait foi.
    sync_stock(product, previous_stock=previous_stock)
    changes = diff(before, _snapshot(product, data.keys()))
    if changes:
        log_admin_action(actor, "product.update", target=product, changes=changes, request=request)
    return product


def delete_product(product, *, actor, request=None):
    log_admin_action(actor, "product.delete", target=product, request=request)
    product.delete()


BULK_ACTIONS = ("publish", "archive", "draft", "delete")


@transaction.atomic
def bulk_action(ids, action, *, actor, request=None):
    """Action groupee de la liste catalogue ; renvoie `{done: [ids], failed: {id: message}}`."""
    done, failed = [], {}
    for product in Product.objects.filter(pk__in=ids):
        pk = str(product.pk)
        try:
            with transaction.atomic():
                if action == "delete":
                    delete_product(product, actor=actor, request=request)
                elif action == "publish":
                    publish_product(product, actor=actor, request=request)
                else:
                    target = Product.Status.ARCHIVED if action == "archive" else Product.Status.DRAFT
                    set_status(product, target, actor=actor, request=request)
            done.append(pk)
        except ApiError as exc:
            failed[pk] = str(exc.detail)
    return {"done": done, "failed": failed}


# --- Images -----------------------------------------------------------------

def _make_thumbnail(upload):
    upload.seek(0)
    with Image.open(upload) as img:
        img = img.convert("RGBA" if img.mode in ("RGBA", "LA", "P") else "RGB")
        img.thumbnail(THUMBNAIL_SIZE)
        buffer = io.BytesIO()
        img.save(buffer, format="WEBP", quality=80)
    upload.seek(0)
    return ContentFile(buffer.getvalue())


@transaction.atomic
def add_images(product, files, *, actor, request=None):
    start = (product.images.aggregate(m=Max("position"))["m"] or -1) + 1
    created = []
    for offset, upload in enumerate(files):
        stem = f"{product.slug[:40]}-{uuid.uuid4().hex[:8]}"
        image = ProductImage(product=product, position=start + offset)
        image.image.save(f"{stem}{Path(upload.name).suffix.lower()}", upload, save=False)
        image.thumbnail.save(f"{stem}.webp", _make_thumbnail(upload), save=False)
        image.save()
        created.append(image)
    log_admin_action(
        actor, "product.images_add", target=product, changes={"count": len(created)},
        request=request,
    )
    return created


def _delete_files(*fields):
    names = [(f.storage, f.name) for f in fields if f]
    transaction.on_commit(lambda: [storage.delete(name) for storage, name in names])


@transaction.atomic
def delete_image(product, image_id, *, actor, request=None):
    image = product.images.filter(pk=image_id).first()
    if image is None:
        raise ApiError("Image introuvable.", status_code=404, error_code="NOT_FOUND")
    _delete_files(image.image, image.thumbnail)
    image.delete()
    # `.order_by(...)` force une requete fraiche : `product.images.all()` renverrait le cache
    # `prefetch_related` (obsolete apres la suppression) quand `product` en est issu.
    _renumber(product.images.order_by("position", "id"))
    log_admin_action(actor, "product.images_delete", target=product, request=request)


def _renumber(images):
    for position, image in enumerate(images):
        if image.position != position:
            image.position = position
            image.save(update_fields=["position"])


@transaction.atomic
def reorder_images(product, ids, *, actor, request=None):
    images = {img.pk: img for img in product.images.all()}
    if set(ids) != set(images):
        raise ApiError(
            "La liste doit contenir toutes les images du produit.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="INVALID_ORDER",
        )
    _renumber([images[pk] for pk in ids])
    log_admin_action(actor, "product.images_reorder", target=product, request=request)
    return product.images.order_by("position", "id")


# --- Attributs et variantes -----------------------------------------------------

@transaction.atomic
def replace_attributes(product, items, *, actor, request=None):
    product.attributes.all().delete()
    ProductAttribute.objects.bulk_create(
        ProductAttribute(product=product, position=i, **item) for i, item in enumerate(items)
    )
    log_admin_action(
        actor, "product.attributes_update", target=product,
        changes={"count": len(items)}, request=request,
    )
    return product.attributes.all()


def save_attribute(product, data, *, instance=None, actor, request=None):
    if instance is None:
        position = (product.attributes.aggregate(m=Max("position"))["m"] or -1) + 1
        instance = ProductAttribute(product=product, position=position)
    for field, value in data.items():
        setattr(instance, field, value)
    instance.save()
    log_admin_action(actor, "product.attributes_update", target=product, request=request)
    return instance


def delete_attribute(product, instance, *, actor, request=None):
    instance.delete()
    log_admin_action(actor, "product.attributes_update", target=product, request=request)


def _check_variant_sku(sku, *, exclude_pk=None):
    if not sku:
        return
    clash = ProductVariant.objects.filter(sku=sku).exclude(pk=exclude_pk).exists()
    if clash or Product.objects.filter(sku=sku).exists():
        raise ApiError(
            f"Le SKU « {sku} » est déjà utilisé.",
            status_code=status.HTTP_409_CONFLICT,
            error_code="SKU_TAKEN",
        )


@transaction.atomic
def save_variant(product, data, *, instance=None, actor, request=None):
    previous_stock = product.stock
    _check_variant_sku(data.get("sku"), exclude_pk=instance.pk if instance else None)
    instance = instance or ProductVariant(product=product)
    for field, value in data.items():
        setattr(instance, field, value)
    instance.save()
    sync_stock(product, previous_stock=previous_stock)
    log_admin_action(actor, "product.variants_update", target=product, request=request)
    return instance


@transaction.atomic
def replace_variants(product, items, *, actor, request=None):
    """Remplace toutes les variantes (tableau « Variants & Stock »).

    Un element avec `id` met a jour la variante existante (conserve `sold_count`).
    """
    previous_stock = product.stock
    existing = {v.pk: v for v in product.variants.all()}
    keep = {item["id"] for item in items if item.get("id") in existing}
    product.variants.exclude(pk__in=keep).delete()
    for item in items:
        data = {k: v for k, v in item.items() if k != "id"}
        instance = existing.get(item.get("id"))
        _check_variant_sku(data.get("sku"), exclude_pk=instance.pk if instance else None)
        instance = instance or ProductVariant(product=product)
        for field, value in data.items():
            setattr(instance, field, value)
        instance.save()
    if not items:
        product.stock = 0
        product.save(update_fields=["stock", "updated_at"])
    sync_stock(product, previous_stock=previous_stock)
    log_admin_action(
        actor, "product.variants_update", target=product,
        changes={"count": len(items)}, request=request,
    )
    return product.variants.all()


@transaction.atomic
def delete_variant(product, instance, *, actor, request=None):
    previous_stock = product.stock
    instance.delete()
    if not product.variants.exists():
        product.stock = 0
        product.save(update_fields=["stock", "updated_at"])
    sync_stock(product, previous_stock=previous_stock)
    log_admin_action(actor, "product.variants_update", target=product, request=request)


# --- Lecture publique ---------------------------------------------------------

def facets(queryset):
    """Facettes du tiroir Filtres pour un ensemble de produits publies."""
    sizes, colors = set(), set()
    options = ProductVariant.objects.filter(product__in=queryset).values_list("options", flat=True)
    for option in options:
        if option.get("size"):
            sizes.add(str(option["size"]))
        if option.get("color"):
            colors.add(str(option["color"]))
    hex_by_name = {c.name.lower(): c.hex for c in Color.objects.all()}
    price = queryset.aggregate(min=Min("price"), max=Max("price"))
    return {
        "brands": list(
            Brand.objects.filter(products__in=queryset).distinct().values("id", "name", "slug")
        ),
        "sizes": sort_sizes(sizes),
        "colors": [{"name": n, "hex": hex_by_name.get(n.lower(), "")} for n in sorted(colors)],
        "fits": sorted(set(queryset.exclude(fit="").values_list("fit", flat=True))),
        "seasons": sorted(set(queryset.exclude(season="").values_list("season", flat=True))),
        "age_ranges": age_range_facets(queryset),
        "price": {"min": str(price["min"] or 0), "max": str(price["max"] or 0)},
    }


SIZE_ORDER = ["XXS", "XS", "S", "M", "L", "XL", "XXL", "XXXL"]
# Tailles enfant : « 3 mois », « 18 mois », « 2 ans », « 10 ans »… (ordonnees en mois).
KID_SIZE_RE = re.compile(r"^\s*(\d+(?:[.,]\d+)?)\s*(mois|ans?)\s*$", re.IGNORECASE)


def age_range_facets(queryset):
    """Tranches d'age presentes (ordre de `AgeRange`) ; un produit « tous ages » n'en ajoute pas."""
    present = set()
    for ranges in queryset.exclude(age_ranges=[]).values_list("age_ranges", flat=True):
        present.update(ranges)
    return [value for value in AgeRange.values if value in present]


def sort_sizes(sizes):
    def key(size):
        upper = size.upper()
        if upper in SIZE_ORDER:
            return (0, SIZE_ORDER.index(upper), "")
        kid = KID_SIZE_RE.match(size)
        if kid:
            number = float(kid.group(1).replace(",", "."))
            months = number if kid.group(2).lower() == "mois" else number * 12
            return (1, months, "")
        try:
            return (2, float(size), "")
        except ValueError:
            return (3, 0, size)

    return sorted(sizes, key=key)


def similar_products(product, limit=8):
    queryset = Product.objects.published().exclude(pk=product.pk)
    if product.category_id:
        queryset = queryset.filter(
            Q(category_id=product.category_id)
            | Q(category__parent_id=product.category.parent_id or product.category_id)
        )
    return queryset.order_by("-sold_count", "-created_at")[:limit]


def home_payload(tab=None):
    """Sections de l'accueil ; `tab` = slug d'une categorie racine (vide / `all` = tout)."""
    products = Product.objects.published().select_related("category", "brand").prefetch_related(
        "images"
    )
    categories = Category.objects.filter(is_active=True)
    tab_category = None
    if tab and tab != "all":
        tab_category = Category.objects.filter(slug=tab, parent__isnull=True).first()
        if tab_category is None:
            raise ApiError("Onglet inconnu.", status_code=404, error_code="NOT_FOUND")
        products = products.filter(category_id__in=category_and_descendants(tab_category))
        categories = categories.filter(parent=tab_category)
    else:
        categories = categories.filter(is_featured=True)

    banners = Banner.objects.filter(is_active=True).filter(Q(tab="") | Q(tab=tab or ""))
    return {
        "tabs": Category.objects.filter(parent__isnull=True, is_active=True),
        "banners": banners,
        "categories": categories[:10],
        "new_products": products.order_by("-published_at", "-created_at")[:8],
        "daily_deals": [p for p in products.filter(compare_at_price__isnull=False)
                        .order_by("-compare_at_price")[:40] if p.discount_percent][:8],
        "best_sellers": products.order_by("-sold_count", "-rating_avg")[:8],
        "tab": tab_category,
    }
