"""Regles metier des codes promo et des promotions produit (Module 12).

Codes promo :
- un seul code par commande (pas de cumul entre codes) ; il s'ajoute aux prix barres ;
- validite : actif, dans sa periode, montant minimum (sous-total des articles), nombre
  d'utilisations total et par client ; une commande annulee libere son utilisation ;
- remise : pourcentage du sous-total (plafonnable), montant fixe (au plus le
  sous-total) ou livraison offerte (remise = frais de livraison).

Promotions produit :
- pendant la periode, le prix du produit (et des variantes a prix propre) est remise
  et l'ancien prix devient le prix barre ; a la fin, les prix d'origine sont restaures
  (sauf si l'admin a modifie le prix entre-temps) ;
- un produit ne peut pas etre dans deux promotions actives dont les periodes se
  chevauchent.
"""
from decimal import ROUND_HALF_UP, Decimal

from django.db import transaction
from django.db.models import Count, Q, Sum
from django.utils import timezone
from rest_framework import status

from apps.backoffice.services import diff, log_admin_action
from apps.catalog.models import Product, ProductVariant
from apps.core.exceptions import ApiError

from .models import Coupon, CouponRedemption, PeriodStatus, Promotion, PromotionProduct

ZERO = Decimal("0.00")
CENT = Decimal("0.01")
CANCELLED = "cancelled"  # OrderStatus.CANCELLED (pas d'import de apps.orders : cycle)


def business_error(message, error_code, *, status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
                   **details):
    return ApiError(message, status_code=status_code, error_code=error_code,
                    details=details or None)


def money(value):
    return Decimal(value).quantize(CENT, rounding=ROUND_HALF_UP)


# --- Codes promo --------------------------------------------------------------------

def normalize_code(code):
    return (code or "").strip().upper()


def redemptions_counted(coupon):
    """Utilisations prises en compte (commandes non annulees)."""
    return coupon.redemptions.exclude(order__status=CANCELLED)


def find_coupon(code):
    """Code actif ou non ; 422 `INVALID_COUPON` s'il n'existe pas."""
    coupon = Coupon.objects.filter(code=normalize_code(code)).first()
    if coupon is None:
        raise business_error(
            "Ce code promo n'est pas valide.", "INVALID_COUPON", code=normalize_code(code)
        )
    return coupon


def validate_coupon(coupon, user, subtotal, *, now=None):
    """Leve une erreur 422 explicite si le code n'est pas utilisable pour ce panier."""
    state = coupon.status_at(now)
    if state == PeriodStatus.INACTIVE:
        raise business_error("Ce code promo n'est pas valide.", "INVALID_COUPON", code=coupon.code)
    if state == PeriodStatus.SCHEDULED:
        raise business_error(
            "Ce code promo n'est pas encore actif.", "COUPON_NOT_STARTED",
            code=coupon.code, starts_at=coupon.starts_at.isoformat(),
        )
    if state == PeriodStatus.EXPIRED:
        raise business_error(
            "Ce code promo a expiré.", "COUPON_EXPIRED",
            code=coupon.code, ends_at=coupon.ends_at.isoformat(),
        )
    if coupon.min_order_amount and subtotal < coupon.min_order_amount:
        missing = coupon.min_order_amount - subtotal
        raise business_error(
            f"Ce code est valable dès {coupon.min_order_amount:.2f} d'achat "
            f"(il manque {missing:.2f}).",
            "COUPON_MIN_ORDER_NOT_REACHED",
            code=coupon.code,
            min_order_amount=f"{coupon.min_order_amount:.2f}",
            missing=f"{missing:.2f}",
        )
    counted = redemptions_counted(coupon)
    if coupon.max_uses is not None and counted.count() >= coupon.max_uses:
        raise business_error(
            "Ce code promo a atteint son nombre maximal d'utilisations.",
            "COUPON_USAGE_LIMIT_REACHED", code=coupon.code,
        )
    if (
        user is not None and getattr(user, "is_authenticated", False)
        and coupon.max_uses_per_user is not None
        and counted.filter(user=user).count() >= coupon.max_uses_per_user
    ):
        raise business_error(
            "Vous avez déjà utilisé ce code promo.", "COUPON_ALREADY_USED", code=coupon.code
        )
    return coupon


def coupon_discount(coupon, subtotal, shipping_fee=None):
    """Remise en devise ; `shipping_fee` inconnu (panier) -> 0 pour la livraison offerte."""
    if coupon.type == Coupon.Type.FREE_SHIPPING:
        return money(shipping_fee or ZERO)
    if coupon.type == Coupon.Type.PERCENT:
        amount = money(subtotal * coupon.value / Decimal(100))
        if coupon.max_discount is not None:
            amount = min(amount, coupon.max_discount)
    else:
        amount = coupon.value
    return money(max(min(amount, subtotal), ZERO))


def coupon_error_payload(error):
    return {"code": error.error_code, "message": str(error.detail), "details": error.details}


def coupon_payload(coupon, *, discount=None, error=None):
    """Bloc `coupon` des reponses panier / checkout."""
    return {
        "code": coupon.code,
        "name": coupon.name,
        "type": coupon.type,
        "value": f"{coupon.value:.2f}",
        "free_shipping": coupon.type == Coupon.Type.FREE_SHIPPING,
        "discount": f"{discount:.2f}" if discount is not None else None,
        "valid": error is None,
        "error": coupon_error_payload(error) if error is not None else None,
    }


def evaluate_coupon(coupon, user, subtotal, shipping_fee=None):
    """`(remise, erreur)` sans lever : remise nulle si le code n'est plus valable."""
    try:
        validate_coupon(coupon, user, subtotal)
    except ApiError as error:
        return ZERO, error
    return coupon_discount(coupon, subtotal, shipping_fee), None


@transaction.atomic
def redeem(coupon, user, order, amount):
    """Enregistre l'utilisation (verrou du code : limites revalidees sans course)."""
    locked = Coupon.objects.select_for_update().get(pk=coupon.pk)
    counted = redemptions_counted(locked)
    if locked.max_uses is not None and counted.count() >= locked.max_uses:
        raise business_error(
            "Ce code promo a atteint son nombre maximal d'utilisations.",
            "COUPON_USAGE_LIMIT_REACHED", code=locked.code,
        )
    if locked.max_uses_per_user is not None and (
        counted.filter(user=user).count() >= locked.max_uses_per_user
    ):
        raise business_error(
            "Vous avez déjà utilisé ce code promo.", "COUPON_ALREADY_USED", code=locked.code
        )
    return CouponRedemption.objects.create(coupon=locked, user=user, order=order, amount=amount)


def free_shipping_redemption(order):
    """Utilisation « livraison offerte » de la commande (frais recalcules sur changement
    d'adresse : la remise suit les nouveaux frais)."""
    redemption = (
        CouponRedemption.objects.select_related("coupon").filter(order=order).first()
    )
    if redemption and redemption.coupon.type == Coupon.Type.FREE_SHIPPING:
        return redemption
    return None


def coupon_stats(coupon):
    counted = redemptions_counted(coupon)
    data = counted.aggregate(
        uses=Count("pk"),
        customers=Count("user", distinct=True),
        discount_total=Sum("amount"),
        revenue=Sum("order__total"),
    )
    return {
        "uses": data["uses"],
        "customers": data["customers"],
        "discount_total": f"{data['discount_total'] or ZERO:.2f}",
        "revenue": f"{data['revenue'] or ZERO:.2f}",
        "cancelled": coupon.redemptions.filter(order__status=CANCELLED).count(),
        "remaining": (
            max(coupon.max_uses - data["uses"], 0) if coupon.max_uses is not None else None
        ),
    }


def public_coupons(now=None):
    """Codes publics valables maintenant (ecran « Offres »)."""
    now = now or timezone.now()
    return [
        c for c in Coupon.objects.filter(is_active=True, is_public=True)
        .filter(Q(starts_at__isnull=True) | Q(starts_at__lte=now))
        .filter(Q(ends_at__isnull=True) | Q(ends_at__gt=now))
        .order_by("ends_at", "-created_at")
        if c.max_uses is None or redemptions_counted(c).count() < c.max_uses
    ]


COUPON_FIELDS = (
    "code", "name", "description", "type", "value", "max_discount", "min_order_amount",
    "max_uses", "max_uses_per_user", "starts_at", "ends_at", "is_active", "is_public",
)


def _check_code_free(code, instance=None):
    queryset = Coupon.objects.filter(code=normalize_code(code))
    if instance is not None:
        queryset = queryset.exclude(pk=instance.pk)
    if queryset.exists():
        raise business_error(
            "Ce code existe déjà.", "COUPON_CODE_TAKEN", status_code=status.HTTP_409_CONFLICT,
            code=normalize_code(code),
        )


@transaction.atomic
def create_coupon(actor, data, *, request=None):
    _check_code_free(data["code"])
    coupon = Coupon.objects.create(created_by=actor, **data)
    log_admin_action(actor, "coupon.create", target=coupon, request=request)
    return coupon


@transaction.atomic
def update_coupon(coupon, actor, data, *, request=None):
    if "code" in data:
        _check_code_free(data["code"], coupon)
        if normalize_code(data["code"]) != coupon.code and coupon.redemptions.exists():
            raise business_error(
                "Ce code a déjà été utilisé : son code ne peut plus être modifié.",
                "COUPON_USED",
            )
    before = {field: getattr(coupon, field) for field in data}
    for field, value in data.items():
        setattr(coupon, field, value)
    coupon.save()
    changes = diff(before, {field: getattr(coupon, field) for field in data})
    if changes:
        log_admin_action(actor, "coupon.update", target=coupon, changes=changes, request=request)
    return coupon


@transaction.atomic
def delete_coupon(coupon, actor, *, request=None):
    if coupon.redemptions.exists():
        raise business_error(
            "Ce code a déjà été utilisé : désactivez-le plutôt que de le supprimer.",
            "COUPON_USED",
        )
    log_admin_action(actor, "coupon.delete", target=coupon, request=request)
    coupon.delete()


# --- Promotions produit -------------------------------------------------------------

def promo_price(price, promotion):
    """Prix remise (jamais negatif)."""
    if price is None:
        return None
    if promotion.discount_type == Promotion.DiscountType.PERCENT:
        reduced = price * (Decimal(100) - promotion.value) / Decimal(100)
    else:
        reduced = price - promotion.value
    return money(max(reduced, ZERO))


def _apply_item(item, promotion):
    product = Product.objects.select_for_update().get(pk=item.product_id)
    item.original_price = product.price
    item.original_compare_at_price = product.compare_at_price
    item.applied_price = promo_price(product.price, promotion)
    # L'ancien prix devient le prix barre (on garde un prix barre plus haut s'il existait).
    item.applied_compare_at_price = max(product.compare_at_price or ZERO, product.price)
    product.price = item.applied_price
    product.compare_at_price = item.applied_compare_at_price
    product.save(update_fields=["price", "compare_at_price", "updated_at"])
    variant_prices = {}
    for variant in ProductVariant.objects.select_for_update().filter(
        product_id=product.pk, price__isnull=False
    ):
        reduced = promo_price(variant.price, promotion)
        variant_prices[str(variant.pk)] = [f"{variant.price:.2f}", f"{reduced:.2f}"]
        variant.price = reduced
        variant.save(update_fields=["price", "updated_at"])
    item.variant_prices = variant_prices
    item.save()


def _revert_item(item):
    """Restaure les prix d'origine, sauf ceux modifies par l'admin pendant la promotion."""
    product = Product.objects.select_for_update().filter(pk=item.product_id).first()
    if product is not None and item.applied_price is not None:
        fields = []
        if product.price == item.applied_price:
            product.price = item.original_price
            fields.append("price")
        if product.compare_at_price == item.applied_compare_at_price:
            product.compare_at_price = item.original_compare_at_price
            fields.append("compare_at_price")
        if fields:
            product.save(update_fields=[*fields, "updated_at"])
        for variant_id, (original, applied) in (item.variant_prices or {}).items():
            ProductVariant.objects.filter(
                pk=int(variant_id), product_id=product.pk, price=Decimal(applied)
            ).update(price=Decimal(original), updated_at=timezone.now())
    item.applied_price = item.applied_compare_at_price = None
    item.original_price = item.original_compare_at_price = None
    item.variant_prices = {}
    item.save()


@transaction.atomic
def apply_promotion(promotion):
    promotion = Promotion.objects.select_for_update().get(pk=promotion.pk)
    if promotion.is_applied:
        return promotion
    for item in promotion.items.all():
        _apply_item(item, promotion)
    promotion.is_applied = True
    promotion.save(update_fields=["is_applied", "updated_at"])
    return promotion


@transaction.atomic
def revert_promotion(promotion):
    promotion = Promotion.objects.select_for_update().get(pk=promotion.pk)
    if not promotion.is_applied:
        return promotion
    for item in promotion.items.all():
        _revert_item(item)
    promotion.is_applied = False
    promotion.save(update_fields=["is_applied", "updated_at"])
    return promotion


def sync_promotions(now=None):
    """Applique les promotions commencees et restaure les promotions terminees.

    Retourne `(appliquees, restaurees)`. Les restaurations passent en premier pour
    qu'une promotion qui en suit une autre sur le meme produit parte des prix d'origine.
    """
    now = now or timezone.now()
    reverted = [
        revert_promotion(p) for p in Promotion.objects.filter(is_applied=True)
        if not p.should_run(now)
    ]
    applied = [
        apply_promotion(p)
        for p in Promotion.objects.filter(
            is_applied=False, is_active=True, starts_at__lte=now, ends_at__gt=now
        )
    ]
    return applied, reverted


def running_promotions(now=None):
    now = now or timezone.now()
    return Promotion.objects.filter(
        is_active=True, is_applied=True, starts_at__lte=now, ends_at__gt=now
    )


def _check_products(promotion_data, products, instance=None):
    """Chevauchement de periodes et remise fixe superieure au prix."""
    if not promotion_data.get("is_active", True) or not products:
        return
    overlapping = PromotionProduct.objects.filter(
        product__in=products,
        promotion__is_active=True,
        promotion__starts_at__lt=promotion_data["ends_at"],
        promotion__ends_at__gt=promotion_data["starts_at"],
    ).select_related("product", "promotion")
    if instance is not None:
        overlapping = overlapping.exclude(promotion=instance)
    conflicts = [
        {"product_id": str(i.product_id), "product": i.product.name,
         "promotion_id": i.promotion_id, "promotion": i.promotion.name}
        for i in overlapping
    ]
    if conflicts:
        raise business_error(
            "Certains produits sont déjà dans une promotion sur la même période.",
            "PROMOTION_OVERLAP", products=conflicts,
        )
    if promotion_data["discount_type"] == Promotion.DiscountType.FIXED:
        too_cheap = []
        for product in products:
            # Prix de reference : le prix d'origine si la promotion est deja appliquee.
            base = product.price
            if instance is not None and instance.is_applied:
                item = instance.items.filter(product=product).first()
                if item is not None and item.original_price is not None:
                    base = item.original_price
            if promotion_data["value"] >= base:
                too_cheap.append({"product_id": str(product.pk), "product": product.name,
                                  "price": f"{base:.2f}"})
        if too_cheap:
            raise business_error(
                "La remise dépasse le prix de certains produits.",
                "PROMOTION_EXCEEDS_PRICE", products=too_cheap,
            )


PROMOTION_FIELDS = ("name", "description", "discount_type", "value", "starts_at", "ends_at",
                    "is_active")


@transaction.atomic
def save_promotion(actor, data, products, *, instance=None, request=None):
    """Creation / modification. Une promotion en cours est restauree, modifiee puis
    reappliquee (les prix repartent toujours des prix d'origine)."""
    merged = {f: data.get(f, getattr(instance, f, None)) for f in PROMOTION_FIELDS}
    merged.setdefault("is_active", True)
    if merged["description"] is None:
        merged["description"] = ""
    if merged["is_active"] is None:
        merged["is_active"] = True
    if merged["ends_at"] <= merged["starts_at"]:
        raise business_error(
            "La date de fin doit être postérieure au début.", "VALIDATION_ERROR",
            status_code=status.HTTP_400_BAD_REQUEST, ends_at=["Doit être après le début."],
        )
    if products is None and instance is not None:
        products = list(instance.products.all())
    _check_products(merged, products, instance)

    if instance is None:
        promotion = Promotion.objects.create(created_by=actor, **merged)
        before = None
    else:
        before = {f: getattr(instance, f) for f in PROMOTION_FIELDS}
        before["products"] = sorted(str(pk) for pk in instance.items.values_list("product_id",
                                                                                  flat=True))
        promotion = revert_promotion(instance)
        for field, value in merged.items():
            setattr(promotion, field, value)
        promotion.save()
    wanted = {p.pk for p in products}
    promotion.items.exclude(product_id__in=wanted).delete()
    existing = set(promotion.items.values_list("product_id", flat=True))
    PromotionProduct.objects.bulk_create(
        PromotionProduct(promotion=promotion, product_id=pk) for pk in wanted - existing
    )
    if promotion.should_run():
        promotion = apply_promotion(promotion)
    if before is None:
        log_admin_action(actor, "promotion.create", target=promotion, request=request)
    else:
        after = {f: getattr(promotion, f) for f in PROMOTION_FIELDS}
        after["products"] = sorted(str(pk) for pk in wanted)
        changes = diff(before, after)
        if changes:
            log_admin_action(actor, "promotion.update", target=promotion, changes=changes,
                             request=request)
    return promotion


@transaction.atomic
def delete_promotion(promotion, actor, *, request=None):
    promotion = revert_promotion(promotion)
    log_admin_action(actor, "promotion.delete", target=promotion, request=request)
    promotion.delete()


def discount_label(promotion, currency="DZD"):
    if promotion.discount_type == Promotion.DiscountType.PERCENT:
        return f"-{promotion.value.normalize():f}%"
    return f"-{promotion.value:.2f} {currency}"
