"""Pages de contenu (CGU, FAQ, confidentialite...) et messages de support (Module 9)."""
from django.conf import settings
from django.db import models

from apps.core.models import TimeStampedModel


class Page(TimeStampedModel):
    """Page editable depuis le back-office, lue par l'app mobile (`GET /api/content/<slug>`).

    Les pages « systeme » sont referencees par l'app (detail produit, recap
    commande, login, parametres) : leur slug est fige et elles ne peuvent pas
    etre supprimees.
    """

    slug = models.SlugField(max_length=80, unique=True)
    title_fr = models.CharField("titre (FR)", max_length=160)
    title_en = models.CharField("titre (EN)", max_length=160, blank=True)
    body_fr = models.TextField("contenu (FR)", blank=True)
    body_en = models.TextField("contenu (EN)", blank=True)
    is_published = models.BooleanField("publiee", default=True)
    is_system = models.BooleanField("page systeme", default=False, editable=False)
    position = models.PositiveSmallIntegerField(default=0)

    class Meta:
        verbose_name = "page"
        ordering = ("position", "slug")

    def __str__(self):
        return self.title_fr

    def title_for(self, language):
        return (self.title_en if language == "en" else "") or self.title_fr

    def body_for(self, language):
        return (self.body_en if language == "en" else "") or self.body_fr


class SupportTicket(TimeStampedModel):
    """Message envoye depuis « Nous contacter » (app mobile)."""

    class Status(models.TextChoices):
        OPEN = "open", "Ouvert"
        RESOLVED = "resolved", "Traité"

    class Subject(models.TextChoices):
        ORDER = "order", "Commande"
        PAYMENT = "payment", "Paiement"
        DELIVERY = "delivery", "Livraison"
        PRODUCT = "product", "Produit"
        ACCOUNT = "account", "Compte"
        OTHER = "other", "Autre"

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="support_tickets",
    )
    name = models.CharField("nom", max_length=170)
    email = models.EmailField()
    phone = models.CharField("telephone", max_length=20, blank=True)
    subject = models.CharField("sujet", max_length=20, choices=Subject.choices, default=Subject.OTHER)
    order_number = models.CharField("numero de commande", max_length=20, blank=True)
    message = models.TextField(max_length=2000)
    status = models.CharField(
        max_length=10, choices=Status.choices, default=Status.OPEN, db_index=True
    )
    admin_note = models.CharField("note interne", max_length=500, blank=True)
    resolved_at = models.DateTimeField(null=True, blank=True)
    resolved_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="+",
    )

    class Meta:
        verbose_name = "message de support"
        verbose_name_plural = "messages de support"
        ordering = ("-created_at",)

    def __str__(self):
        return f"{self.name} · {self.get_subject_display()}"
