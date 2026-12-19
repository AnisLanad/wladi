from rest_framework import serializers

from apps.catalog import tryon
from apps.catalog.serializers import file_url

from .services import MERGE_LIMIT

MAX_QUANTITY_INPUT = 999


# --- Entrees ----------------------------------------------------------------------

class VariantOptionsSerializer(serializers.Serializer):
    size = serializers.CharField(required=False, allow_blank=True, max_length=40)
    color = serializers.CharField(required=False, allow_blank=True, max_length=60)


class AddItemSerializer(serializers.Serializer):
    """Corps de `POST /api/cart/items` : variante par id, par options, ou par defaut."""

    product_id = serializers.UUIDField()
    variant_id = serializers.IntegerField(required=False, allow_null=True, min_value=1)
    options = VariantOptionsSerializer(required=False)
    quantity = serializers.IntegerField(
        required=False, default=1, min_value=1, max_value=MAX_QUANTITY_INPUT
    )


class UpdateItemSerializer(serializers.Serializer):
    """Corps de `PATCH /api/cart/items/<id>`."""

    quantity = serializers.IntegerField(
        required=False, min_value=1, max_value=MAX_QUANTITY_INPUT
    )
    selected = serializers.BooleanField(required=False)

    def validate(self, attrs):
        if not attrs:
            raise serializers.ValidationError("Indiquez `quantity` et/ou `selected`.")
        return attrs


class SelectAllSerializer(serializers.Serializer):
    """Corps de `PATCH /api/cart` (bouton « All »)."""

    selected = serializers.BooleanField()


class GuestLineSerializer(serializers.Serializer):
    product_id = serializers.UUIDField()
    variant_id = serializers.IntegerField(required=False, allow_null=True, min_value=1)
    quantity = serializers.IntegerField(min_value=1, max_value=MAX_QUANTITY_INPUT)
    selected = serializers.BooleanField(required=False, default=True)


class GuestCartSerializer(serializers.Serializer):
    """Corps de `POST /api/cart/merge` et `POST /api/cart/preview` (panier local invite)."""

    items = GuestLineSerializer(many=True, allow_empty=True, max_length=MERGE_LIMIT)


class RecommendationQuerySerializer(serializers.Serializer):
    product_ids = serializers.CharField(required=False, allow_blank=True)
    limit = serializers.IntegerField(required=False, default=10, min_value=1, max_value=20)

    def validate_product_ids(self, value):
        field = serializers.UUIDField()
        ids = []
        for raw in (value or "").split(","):
            try:
                ids.append(field.to_internal_value(raw.strip()))
            except serializers.ValidationError:
                continue  # identifiants invalides ignores, comme `?ids=` du catalogue
        return ids


# --- Sorties ----------------------------------------------------------------------

def money(value):
    return f"{value:.2f}"


def serialize_line(line, request):
    product, variant = line.product, line.variant
    image = product.main_image
    options = (variant.options or {}) if variant is not None else {}
    return {
        "id": str(line.item.pk) if line.item is not None else None,
        "product": {
            "id": str(product.pk),
            "slug": product.slug,
            "name": product.name,
            "category": (
                {"id": product.category_id, "name": product.category.name,
                 "slug": product.category.slug}
                if product.category_id else None
            ),
            "brand": product.brand.name if product.brand_id else None,
            "thumbnail": file_url(image.thumbnail or image.image, request) if image else None,
            "compare_at_price": (
                money(product.compare_at_price) if product.compare_at_price else None
            ),
            # Essayage virtuel (Module 15) : type de vetement, ou null si non essayable.
            "tryon_slot": tryon.effective_slot(product),
        },
        "variant_id": variant.pk if variant is not None else None,
        "options": options,
        "size": options.get("size"),
        "color": options.get("color"),
        "quantity": line.quantity,
        "selected": line.selected,
        "unit_price": money(line.unit_price),
        "line_total": money(line.line_total),
        "price_changed": line.price_changed,
        "previous_price": money(line.previous_price) if line.price_changed else None,
        "status": line.status,
        "available_stock": line.available,
        "max_quantity": line.max_quantity,
        "is_backorder": line.is_backorder,
        "backorder_lead_time": product.backorder_lead_time if line.is_backorder else None,
    }


def cart_payload(lines, summary, request):
    """Reponse commune de toutes les routes du panier."""
    return {
        "items": [serialize_line(line, request) for line in lines],
        "summary": {
            **summary,
            **{k: money(summary[k]) for k in ("subtotal", "savings", "discount", "total")},
        },
    }


class CouponCodeSerializer(serializers.Serializer):
    """Corps de `POST /api/cart/coupon` (Module 12)."""

    code = serializers.CharField(max_length=40, trim_whitespace=True)
