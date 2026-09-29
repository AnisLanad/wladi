"""Panier persistant des utilisateurs connectes (Module 5).

Les invites gardent leur panier en local sur le mobile (cf. `POST /api/cart/preview`
et `POST /api/cart/merge`).
"""
from decimal import Decimal

from django.conf import settings
from django.db import models

from apps.core.models import TimeStampedModel, UUIDModel


class Cart(TimeStampedModel):
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="cart"
    )
    # Code promo saisi (Module 12) : revalide a chaque lecture et a la commande.
    coupon = models.ForeignKey(
        "promotions.Coupon", on_delete=models.SET_NULL, null=True, blank=True, related_name="+"
    )

    class Meta:
        verbose_name = "panier"

    def __str__(self):
        return f"Panier de {self.user_id}"


class CartItem(UUIDModel, TimeStampedModel):
    """Ligne de panier : un produit (et sa variante) avec une quantite.

    `unit_price` est le prix vu par le client lors de la derniere lecture : il sert
    a signaler un changement de prix (`price_changed`), jamais a facturer.
    """

    cart = models.ForeignKey(Cart, on_delete=models.CASCADE, related_name="items")
    product = models.ForeignKey(
        "catalog.Product", on_delete=models.CASCADE, related_name="cart_items"
    )
    variant = models.ForeignKey(
        "catalog.ProductVariant",
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name="cart_items",
    )
    quantity = models.PositiveIntegerField("quantite", default=1)
    unit_price = models.DecimalField(
        "prix unitaire (instantane)", max_digits=12, decimal_places=2, default=Decimal("0")
    )
    # Coche = inclus dans le total et dans le checkout (« Checkout(1) »).
    selected = models.BooleanField("selectionne", default=True)

    class Meta:
        verbose_name = "article du panier"
        verbose_name_plural = "articles du panier"
        # Le plus recemment ajoute en premier.
        ordering = ("-created_at", "-id")
        constraints = [
            models.UniqueConstraint(
                fields=("cart", "product", "variant"),
                name="cart_item_unique_line",
                nulls_distinct=False,
            )
        ]

    def __str__(self):
        return f"{self.quantity} x {self.product_id}"
