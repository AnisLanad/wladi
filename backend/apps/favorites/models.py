"""Favoris : association utilisateur <-> produit (Module 4)."""
from django.conf import settings
from django.db import models

from apps.core.models import TimeStampedModel


class Favorite(TimeStampedModel):
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="favorites"
    )
    product = models.ForeignKey(
        "catalog.Product", on_delete=models.CASCADE, related_name="favorites"
    )

    class Meta:
        verbose_name = "favori"
        verbose_name_plural = "favoris"
        # Le plus recemment ajoute en premier (ordre de l'ecran Favoris).
        ordering = ("-created_at", "-id")
        constraints = [
            models.UniqueConstraint(fields=("user", "product"), name="favorite_unique_user_product")
        ]
        indexes = [models.Index(fields=("user", "-created_at"), name="favorite_user_created")]

    def __str__(self):
        return f"{self.user_id} ♥ {self.product_id}"
