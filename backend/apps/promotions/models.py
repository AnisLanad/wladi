"""Codes promo et promotions produit (Module 12)."""
from decimal import Decimal

from django.conf import settings
from django.db import models
from django.utils import timezone

from apps.core.models import TimeStampedModel


class PeriodStatus(models.TextChoices):
    """Etat calcule d'un code promo / d'une promotion a un instant donne."""

    ACTIVE = "active", "Active"
    SCHEDULED = "scheduled", "Planifiee"
    EXPIRED = "expired", "Terminee"
    INACTIVE = "inactive", "Desactivee"


def period_status(is_active, starts_at, ends_at, now=None):
    now = now or timezone.now()
    if not is_active:
        return PeriodStatus.INACTIVE
    if starts_at and now < starts_at:
        return PeriodStatus.SCHEDULED
    if ends_at and now >= ends_at:
        return PeriodStatus.EXPIRED
    return PeriodStatus.ACTIVE


class Coupon(TimeStampedModel):
    """Code promo saisi au recapitulatif de commande (Figma 30, « Coupons »)."""

    class Type(models.TextChoices):
        PERCENT = "percent", "Pourcentage"
        FIXED = "fixed", "Montant fixe"
        FREE_SHIPPING = "free_shipping", "Livraison offerte"

    # Toujours stocke en majuscules ; la saisie est insensible a la casse.
    code = models.CharField(max_length=40, unique=True)
    # Libelle du recap : « Discount (Back to school) ».
    name = models.CharField("nom", max_length=120)
    description = models.CharField("description", max_length=300, blank=True)
    type = models.CharField(max_length=16, choices=Type.choices, default=Type.PERCENT)
    value = models.DecimalField("valeur", max_digits=12, decimal_places=2, default=Decimal("0"))
    # Plafond de la remise (codes en pourcentage) ; nul = sans plafond.
    max_discount = models.DecimalField(
        "remise maximale", max_digits=12, decimal_places=2, null=True, blank=True
    )
    min_order_amount = models.DecimalField(
        "montant minimum", max_digits=12, decimal_places=2, null=True, blank=True
    )
    max_uses = models.PositiveIntegerField("utilisations max", null=True, blank=True)
    max_uses_per_user = models.PositiveIntegerField(
        "utilisations max par client", null=True, blank=True, default=1
    )
    starts_at = models.DateTimeField("debut", null=True, blank=True)
    ends_at = models.DateTimeField("fin", null=True, blank=True)
    is_active = models.BooleanField("actif", default=True)
    # Affiche dans l'ecran « Offres » de l'app (sinon code confidentiel).
    is_public = models.BooleanField("public", default=False)
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True,
        related_name="+",
    )

    class Meta:
        verbose_name = "code promo"
        verbose_name_plural = "codes promo"
        ordering = ("-created_at",)

    def __str__(self):
        return self.code

    def save(self, *args, **kwargs):
        self.code = (self.code or "").strip().upper()
        super().save(*args, **kwargs)

    def status_at(self, now=None):
        return period_status(self.is_active, self.starts_at, self.ends_at, now)

    @property
    def status(self):
        return self.status_at()


class CouponRedemption(TimeStampedModel):
    """Utilisation d'un code par une commande ; une commande annulee libere l'utilisation
    (elle n'est plus comptee, cf. `services.redemptions_counted`)."""

    coupon = models.ForeignKey(Coupon, on_delete=models.PROTECT, related_name="redemptions")
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True,
        related_name="coupon_redemptions",
    )
    order = models.OneToOneField(
        "orders.Order", on_delete=models.CASCADE, related_name="coupon_redemption"
    )
    amount = models.DecimalField("remise", max_digits=12, decimal_places=2, default=Decimal("0"))

    class Meta:
        verbose_name = "utilisation de code promo"
        verbose_name_plural = "utilisations de codes promo"
        ordering = ("-created_at",)

    def __str__(self):
        return f"{self.coupon_id} · {self.order_id}"


class Promotion(TimeStampedModel):
    """Promotion produit datee : pendant la periode, le prix des produits est remise et
    l'ancien prix devient le prix barre (`compare_at_price`). Application / restauration
    par `services.sync_promotions()` (commande `apply_promotions`, service `scheduler`)."""

    class DiscountType(models.TextChoices):
        PERCENT = "percent", "Pourcentage"
        FIXED = "fixed", "Montant fixe"

    name = models.CharField("nom", max_length=120)
    description = models.CharField("description", max_length=300, blank=True)
    discount_type = models.CharField(
        max_length=10, choices=DiscountType.choices, default=DiscountType.PERCENT
    )
    value = models.DecimalField("valeur", max_digits=12, decimal_places=2)
    starts_at = models.DateTimeField("debut")
    ends_at = models.DateTimeField("fin")
    is_active = models.BooleanField("active", default=True)
    # Prix des produits actuellement remises par cette promotion.
    is_applied = models.BooleanField("appliquee", default=False, editable=False)
    products = models.ManyToManyField(
        "catalog.Product", through="PromotionProduct", related_name="promotions"
    )
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True,
        related_name="+",
    )

    class Meta:
        verbose_name = "promotion"
        ordering = ("-starts_at", "-created_at")
        constraints = [
            models.CheckConstraint(
                condition=models.Q(ends_at__gt=models.F("starts_at")),
                name="promotion_period_valid",
            )
        ]

    def __str__(self):
        return self.name

    def status_at(self, now=None):
        return period_status(self.is_active, self.starts_at, self.ends_at, now)

    @property
    def status(self):
        return self.status_at()

    def should_run(self, now=None):
        return self.status_at(now) == PeriodStatus.ACTIVE


class PromotionProduct(models.Model):
    """Produit d'une promotion + instantane des prix pour la restauration."""

    promotion = models.ForeignKey(Promotion, on_delete=models.CASCADE, related_name="items")
    product = models.ForeignKey(
        "catalog.Product", on_delete=models.CASCADE, related_name="promotion_items"
    )
    original_price = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    original_compare_at_price = models.DecimalField(
        max_digits=12, decimal_places=2, null=True, blank=True
    )
    applied_price = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    applied_compare_at_price = models.DecimalField(
        max_digits=12, decimal_places=2, null=True, blank=True
    )
    # `{"<variant_id>": ["<prix d'origine>", "<prix remise>"]}` (variantes a prix propre).
    variant_prices = models.JSONField(default=dict, blank=True)

    class Meta:
        verbose_name = "produit en promotion"
        verbose_name_plural = "produits en promotion"
        constraints = [
            models.UniqueConstraint(fields=("promotion", "product"), name="promotion_product_unique")
        ]

    def __str__(self):
        return f"{self.promotion_id} · {self.product_id}"
