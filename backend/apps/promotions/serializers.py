from decimal import Decimal

from rest_framework import serializers

from apps.catalog.models import Product
from apps.catalog.serializers import file_url

from . import services
from .models import Coupon, Promotion

MAX_PROMOTION_PRODUCTS = 500


def money(value):
    return f"{value:.2f}" if value is not None else None


# --- Entrees (admin) ------------------------------------------------------------------

class CouponInputSerializer(serializers.Serializer):
    """Corps de `POST /api/admin/coupons` (et `PATCH`, partiel)."""

    code = serializers.RegexField(
        r"^[A-Za-z0-9_-]{3,40}$", max_length=40,
        error_messages={"invalid": "3 à 40 caractères : lettres, chiffres, - ou _."},
    )
    name = serializers.CharField(max_length=120)
    description = serializers.CharField(max_length=300, required=False, allow_blank=True)
    type = serializers.ChoiceField(choices=Coupon.Type.choices)
    value = serializers.DecimalField(max_digits=12, decimal_places=2, min_value=Decimal("0"),
                                     required=False, default=Decimal("0"))
    max_discount = serializers.DecimalField(max_digits=12, decimal_places=2, required=False,
                                            allow_null=True, min_value=Decimal("0.01"))
    min_order_amount = serializers.DecimalField(max_digits=12, decimal_places=2,
                                                required=False, allow_null=True,
                                                min_value=Decimal("0"))
    max_uses = serializers.IntegerField(required=False, allow_null=True, min_value=1)
    max_uses_per_user = serializers.IntegerField(required=False, allow_null=True, min_value=1)
    starts_at = serializers.DateTimeField(required=False, allow_null=True)
    ends_at = serializers.DateTimeField(required=False, allow_null=True)
    is_active = serializers.BooleanField(required=False, default=True)
    is_public = serializers.BooleanField(required=False, default=False)

    def validate_code(self, value):
        return services.normalize_code(value)

    def validate(self, attrs):
        instance = self.instance

        def current(field):
            if field in attrs:
                return attrs[field]
            return getattr(instance, field, None)

        kind, value = current("type"), current("value") or Decimal("0")
        if kind == Coupon.Type.PERCENT and not (Decimal("0") < value <= Decimal("100")):
            raise serializers.ValidationError({"value": ["Pourcentage entre 0 et 100."]})
        if kind == Coupon.Type.FIXED and value <= 0:
            raise serializers.ValidationError({"value": ["Le montant doit être positif."]})
        if kind == Coupon.Type.FREE_SHIPPING and "value" in attrs:
            attrs["value"] = Decimal("0")
        if kind != Coupon.Type.PERCENT and current("max_discount") is not None:
            attrs["max_discount"] = None
        starts, ends = current("starts_at"), current("ends_at")
        if starts and ends and ends <= starts:
            raise serializers.ValidationError({"ends_at": ["Doit être après la date de début."]})
        return attrs


class PromotionInputSerializer(serializers.Serializer):
    """Corps de `POST /api/admin/promotions` (et `PATCH`, partiel)."""

    name = serializers.CharField(max_length=120)
    description = serializers.CharField(max_length=300, required=False, allow_blank=True)
    discount_type = serializers.ChoiceField(choices=Promotion.DiscountType.choices)
    value = serializers.DecimalField(max_digits=12, decimal_places=2, min_value=Decimal("0.01"))
    starts_at = serializers.DateTimeField()
    ends_at = serializers.DateTimeField()
    is_active = serializers.BooleanField(required=False, default=True)
    product_ids = serializers.ListField(
        child=serializers.UUIDField(), allow_empty=False, max_length=MAX_PROMOTION_PRODUCTS
    )

    def validate(self, attrs):
        instance = self.instance

        def current(field):
            return attrs[field] if field in attrs else getattr(instance, field, None)

        if current("discount_type") == Promotion.DiscountType.PERCENT and (
            current("value") is not None and current("value") >= 100
        ):
            raise serializers.ValidationError({"value": ["Pourcentage inférieur à 100."]})
        starts, ends = current("starts_at"), current("ends_at")
        if starts and ends and ends <= starts:
            raise serializers.ValidationError({"ends_at": ["Doit être après la date de début."]})
        if "product_ids" in attrs:
            ids = list(dict.fromkeys(attrs["product_ids"]))
            products = list(Product.objects.filter(pk__in=ids))
            if len(products) != len(ids):
                found = {p.pk for p in products}
                raise serializers.ValidationError({"product_ids": [
                    f"Produit introuvable : {pk}" for pk in ids if pk not in found
                ]})
            attrs["products"] = products
        return attrs


# --- Sorties --------------------------------------------------------------------------

def coupon_row(coupon, now=None):
    """Ligne admin (`uses` = annotation `uses_count` si presente)."""
    uses = getattr(coupon, "uses_count", None)
    if uses is None:
        uses = services.redemptions_counted(coupon).count()
    return {
        "id": coupon.pk,
        "code": coupon.code,
        "name": coupon.name,
        "description": coupon.description,
        "type": coupon.type,
        "value": money(coupon.value),
        "max_discount": money(coupon.max_discount),
        "min_order_amount": money(coupon.min_order_amount),
        "max_uses": coupon.max_uses,
        "max_uses_per_user": coupon.max_uses_per_user,
        "uses": uses,
        "discount_total": money(getattr(coupon, "discount_sum", None) or Decimal("0")),
        "starts_at": coupon.starts_at,
        "ends_at": coupon.ends_at,
        "is_active": coupon.is_active,
        "is_public": coupon.is_public,
        "status": coupon.status_at(now),
        "created_at": coupon.created_at,
        "updated_at": coupon.updated_at,
    }


def redemption_row(redemption):
    order, user = redemption.order, redemption.user
    return {
        "id": redemption.pk,
        "order": {"id": str(order.pk), "number": order.number, "status": order.status,
                  "total": money(order.total)},
        "customer": (
            {"id": str(user.pk), "name": user.full_name or user.email, "email": user.email}
            if user is not None else None
        ),
        "amount": money(redemption.amount),
        "created_at": redemption.created_at,
    }


def public_coupon(coupon):
    return {
        "code": coupon.code,
        "name": coupon.name,
        "description": coupon.description,
        "type": coupon.type,
        "value": money(coupon.value),
        "max_discount": money(coupon.max_discount),
        "min_order_amount": money(coupon.min_order_amount),
        "ends_at": coupon.ends_at,
    }


def _thumbnail(product, request):
    image = product.main_image
    return file_url(image.thumbnail or image.image, request) if image else None


def promotion_item(item, promotion, request):
    product = item.product
    if promotion.is_applied and item.original_price is not None:
        original, current = item.original_price, product.price
    else:
        original, current = product.price, services.promo_price(product.price, promotion)
    return {
        "id": str(product.pk),
        "name": product.name,
        "slug": product.slug,
        "sku": product.sku,
        "status": product.status,
        "thumbnail": _thumbnail(product, request),
        "original_price": money(original),
        "promo_price": money(current),
        "stock": product.stock,
    }


def promotion_row(promotion, request, *, with_items=False, now=None):
    data = {
        "id": promotion.pk,
        "name": promotion.name,
        "description": promotion.description,
        "discount_type": promotion.discount_type,
        "value": money(promotion.value),
        "label": services.discount_label(promotion),
        "starts_at": promotion.starts_at,
        "ends_at": promotion.ends_at,
        "is_active": promotion.is_active,
        "is_applied": promotion.is_applied,
        "status": promotion.status_at(now),
        "product_count": getattr(promotion, "product_count", None),
        "created_at": promotion.created_at,
        "updated_at": promotion.updated_at,
    }
    if data["product_count"] is None:
        data["product_count"] = promotion.items.count()
    if with_items:
        items = promotion.items.select_related("product").prefetch_related("product__images")
        data["products"] = [promotion_item(item, promotion, request) for item in items]
    return data
