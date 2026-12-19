"""Essayage virtuel IA (Module 15) : reglages, cache des rendus, journal des demandes."""
from decimal import Decimal

from django.conf import settings
from django.db import models

from apps.catalog.models import AgeRange
from apps.core.models import TimeStampedModel, UUIDModel


class TryOnSettings(TimeStampedModel):
    """Reglages de l'admin (singleton, pk = 1) : Parametres > Essayage IA."""

    SINGLETON_PK = 1

    id = models.PositiveSmallIntegerField(primary_key=True, default=SINGLETON_PK, editable=False)
    enabled = models.BooleanField("active", default=True)
    # Nouvelles generations par client et par jour (journee de la boutique) ; les rendus deja
    # en cache et les echecs ne sont pas decomptes.
    daily_user_limit = models.PositiveSmallIntegerField("generations par client et par jour",
                                                        default=5)
    # Garde-fou : plus aucune generation des que la depense du jour l'atteint.
    daily_budget_usd = models.DecimalField("plafond de depense quotidien (USD)", max_digits=8,
                                           decimal_places=2, default=Decimal("1.00"))
    # Battement du worker `run_tryon_worker` (toutes les 30 s) : etat affiche dans l'admin.
    worker_seen_at = models.DateTimeField(null=True, blank=True, editable=False)

    class Meta:
        verbose_name = "reglages de l'essayage virtuel"
        verbose_name_plural = "reglages de l'essayage virtuel"

    def __str__(self):
        return "Essayage virtuel"

    def save(self, *args, **kwargs):
        self.pk = self.SINGLETON_PK
        super().save(*args, **kwargs)

    @classmethod
    def load(cls):
        obj, _ = cls.objects.get_or_create(pk=cls.SINGLETON_PK)
        return obj


class TryOnResult(UUIDModel, TimeStampedModel):
    """Rendu d'une tenue sur un mannequin, partage entre clients (cache).

    `cache_key` = SHA-256 des photos de reference, des types de vetement, du mannequin, du
    modele et de la version du prompt : la meme tenue n'est generee (et payee) qu'une fois.
    La ligne est creee `pending` avant l'appel au fournisseur (contrainte d'unicite) :
    un double tap ou deux clients simultanes ne declenchent qu'une generation.
    """

    class Status(models.TextChoices):
        PENDING = "pending", "En attente"
        PROCESSING = "processing", "En cours"
        SUCCEEDED = "succeeded", "Termine"
        FAILED = "failed", "Echec"

    cache_key = models.CharField(max_length=64, unique=True)
    status = models.CharField(max_length=12, choices=Status.choices, default=Status.PENDING)
    mannequin = models.CharField("mannequin", max_length=5, choices=AgeRange.choices)
    # [{product_id, image_id, slot, name}] dans l'ordre du prompt.
    items = models.JSONField(default=list)
    image = models.ImageField(upload_to="tryon/", blank=True)
    model = models.CharField("modele utilise", max_length=100, blank=True)
    prompt_version = models.CharField(max_length=10)
    cost_usd = models.DecimalField("cout (USD)", max_digits=10, decimal_places=6,
                                   default=Decimal("0"))
    latency_ms = models.PositiveIntegerField(null=True, blank=True)
    attempts = models.PositiveSmallIntegerField(default=0)
    error_code = models.CharField(max_length=40, blank=True)
    started_at = models.DateTimeField(null=True, blank=True)
    completed_at = models.DateTimeField(null=True, blank=True)
    hit_count = models.PositiveIntegerField("reutilisations", default=0)
    last_used_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        verbose_name = "rendu d'essayage"
        verbose_name_plural = "rendus d'essayage"
        ordering = ("-created_at",)
        indexes = [
            models.Index(fields=("status", "created_at"), name="tryon_result_status_created"),
            models.Index(fields=("completed_at",), name="tryon_result_completed"),
        ]

    def __str__(self):
        return f"{self.mannequin} · {', '.join(i.get('name', '') for i in self.items)}"


class TryOnRequest(UUIDModel):
    """Demande d'un client : base du quota quotidien et des droits de lecture du rendu."""

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE,
                             related_name="tryon_requests")
    result = models.ForeignKey(TryOnResult, on_delete=models.CASCADE, related_name="requests")
    # Rendu deja disponible ou deja en cours pour un autre client : rien a payer.
    cache_hit = models.BooleanField(default=False)
    # Decompte du quota (nouvelle generation lancee par ce client).
    counted = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = "demande d'essayage"
        verbose_name_plural = "demandes d'essayage"
        ordering = ("-created_at",)
        indexes = [models.Index(fields=("user", "created_at"), name="tryon_request_user_created")]

    def __str__(self):
        return f"{self.user_id} · {self.result_id}"


class TryOnReport(TimeStampedModel):
    """Signalement d'un rendu par un client (regle Google Play sur les contenus generes par
    IA : signaler sans quitter l'app). Un seul signalement ouvert par client et par rendu."""

    class Reason(models.TextChoices):
        INAPPROPRIATE = "inappropriate", "Choquante ou inappropriée"
        DISTORTED = "distorted", "Déformée ou ratée"
        INACCURATE = "inaccurate", "Ne ressemble pas aux articles"
        OTHER = "other", "Autre problème"

    class Status(models.TextChoices):
        OPEN = "open", "À traiter"
        KEPT = "kept", "Image gardée"
        WITHDRAWN = "withdrawn", "Image retirée"

    result = models.ForeignKey(TryOnResult, on_delete=models.CASCADE, related_name="reports")
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE,
                             related_name="tryon_reports")
    reason = models.CharField("motif", max_length=20, choices=Reason.choices)
    comment = models.CharField("commentaire", max_length=500, blank=True)
    status = models.CharField("statut", max_length=10, choices=Status.choices,
                              default=Status.OPEN, db_index=True)
    resolved_at = models.DateTimeField(null=True, blank=True)
    resolved_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL,
                                    null=True, blank=True, related_name="+")

    class Meta:
        verbose_name = "signalement d'essayage"
        verbose_name_plural = "signalements d'essayage"
        ordering = ("-created_at", "-id")
        constraints = [
            models.UniqueConstraint(fields=("user", "result"), condition=models.Q(status="open"),
                                    name="tryon_report_unique_open"),
        ]

    def __str__(self):
        return f"{self.get_reason_display()} · {self.result}"
