"""Recherche par image (Module 16) : reglages, index des photos produits, journal."""
from decimal import Decimal

from django.conf import settings
from django.db import models

from apps.catalog.models import ProductImage
from apps.core.models import TimeStampedModel


class ImageSearchSettings(TimeStampedModel):
    """Reglages de l'admin (singleton, pk = 1) : Parametres > Recherche par image."""

    SINGLETON_PK = 1

    id = models.PositiveSmallIntegerField(primary_key=True, default=SINGLETON_PK, editable=False)
    enabled = models.BooleanField("active", default=True)
    # Recherches payantes par client et par jour (journee de la boutique) ; les recherches
    # servies par le cache (meme photo) et les echecs ne sont pas decomptes.
    daily_user_limit = models.PositiveSmallIntegerField("recherches par client et par jour",
                                                        default=30)
    # Garde-fou du budget : plus aucune recherche payante au-dela, tous clients confondus.
    daily_search_limit = models.PositiveIntegerField("recherches par jour (tous clients)",
                                                     default=1000)
    # Dernier passage de l'indexation (`index_product_images`, chaque minute).
    indexed_at = models.DateTimeField(null=True, blank=True, editable=False)

    class Meta:
        verbose_name = "reglages de la recherche par image"
        verbose_name_plural = "reglages de la recherche par image"

    def __str__(self):
        return "Recherche par image"

    def save(self, *args, **kwargs):
        self.pk = self.SINGLETON_PK
        super().save(*args, **kwargs)

    @classmethod
    def load(cls):
        obj, _ = cls.objects.get_or_create(pk=cls.SINGLETON_PK)
        return obj


class ProductImageEmbedding(TimeStampedModel):
    """Vecteur d'une photo produit pour un modele d'embedding (float32 normalise).

    `source` = nom du fichier indexe : une photo remplacee est reindexee. `vector` vide =
    echec (`attempts` essais, `error_code`) ; abandon apres `MAX_ATTEMPTS`.
    """

    image = models.ForeignKey(ProductImage, on_delete=models.CASCADE, related_name="embeddings")
    model = models.CharField("modele", max_length=100)
    source = models.CharField("fichier indexe", max_length=255)
    vector = models.BinaryField(null=True, blank=True)
    dimensions = models.PositiveSmallIntegerField(default=0)
    attempts = models.PositiveSmallIntegerField(default=0)
    error_code = models.CharField(max_length=40, blank=True)
    cost_usd = models.DecimalField("cout (USD)", max_digits=10, decimal_places=6,
                                   default=Decimal("0"))

    class Meta:
        verbose_name = "vecteur de photo produit"
        verbose_name_plural = "vecteurs de photos produits"
        constraints = [
            models.UniqueConstraint(fields=("image", "model"), name="imagesearch_unique_image_model"),
        ]
        indexes = [models.Index(fields=("model", "updated_at"), name="imagesearch_model_updated")]

    def __str__(self):
        return f"{self.image_id} / {self.model}"


class ImageSearchLog(models.Model):
    """Une recherche par image (statistiques, quotas). La photo n'est jamais conservee."""

    class Status(models.TextChoices):
        SUCCEEDED = "succeeded", "Resultats"
        APPROXIMATE = "approx", "Proches seulement"
        NO_MATCH = "no_match", "Aucun resultat"
        FAILED = "failed", "Echec"

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True,
                             blank=True, related_name="image_searches")
    created_at = models.DateTimeField(auto_now_add=True)
    status = models.CharField(max_length=10, choices=Status.choices)
    model = models.CharField("modele", max_length=100, blank=True)
    results_count = models.PositiveSmallIntegerField(default=0)
    top_score = models.FloatField(null=True, blank=True)
    cost_usd = models.DecimalField("cout (USD)", max_digits=10, decimal_places=6,
                                   default=Decimal("0"))
    latency_ms = models.PositiveIntegerField(null=True, blank=True)
    cache_hit = models.BooleanField(default=False)
    # Recherche payante reussie : decomptee dans les quotas (client et jour).
    counted = models.BooleanField(default=False)
    error_code = models.CharField(max_length=40, blank=True)

    class Meta:
        verbose_name = "recherche par image"
        verbose_name_plural = "recherches par image"
        ordering = ("-created_at",)
        indexes = [
            models.Index(fields=("user", "created_at"), name="imagesearch_log_user_day"),
            models.Index(fields=("created_at",), name="imagesearch_log_day"),
        ]

    def __str__(self):
        return f"{self.created_at:%Y-%m-%d %H:%M} {self.status}"
