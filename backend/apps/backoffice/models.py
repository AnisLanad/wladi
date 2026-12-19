"""Socle du back-office : parametres boutique, journal d'audit, alertes admin."""
from django.conf import settings
from django.db import models

from apps.core.models import TimeStampedModel


class Language(models.TextChoices):
    FR = "fr", "Français"
    EN = "en", "English"
    AR = "ar", "العربية"


class StoreSettings(TimeStampedModel):
    """Parametres generaux de la boutique (singleton, pk = 1).

    Les onglets Delivery / Payment / Workflow / Integrations (Module 9) ajoutent
    leurs champs ici ou dans des modeles lies.
    """

    SINGLETON_PK = 1

    id = models.PositiveSmallIntegerField(primary_key=True, default=SINGLETON_PK, editable=False)
    store_name = models.CharField("nom de la boutique", max_length=120, default="Wladi")
    contact_email = models.EmailField("email de contact", blank=True)
    contact_phone = models.CharField("telephone de contact", max_length=20, blank=True)
    timezone = models.CharField("fuseau horaire", max_length=64, default="Africa/Algiers")
    currency = models.CharField("devise", max_length=3, default="DZD")
    default_language = models.CharField(
        "langue par defaut", max_length=2, choices=Language.choices, default=Language.FR
    )
    logo = models.ImageField("logo", upload_to="store/", blank=True)
    # Seuil « stock faible » des produits (edite dans Settings > Workflow, Module 8).
    critical_stock_threshold = models.PositiveIntegerField("seuil de stock critique", default=5)
    # Settings > Workflow : un produit sans stock (toutes variantes a 0) repasse en brouillon.
    auto_unpublish_out_of_stock = models.BooleanField(
        "depublication automatique en rupture", default=False
    )
    # Quantite maximale d'un meme article (ligne de panier / de commande), Module 5.
    max_qty_per_order = models.PositiveIntegerField(
        "quantite max par article", default=10
    )

    class Meta:
        verbose_name = "parametres boutique"
        verbose_name_plural = "parametres boutique"

    def __str__(self):
        return self.store_name

    def save(self, *args, **kwargs):
        self.pk = self.SINGLETON_PK
        super().save(*args, **kwargs)

    @classmethod
    def load(cls):
        obj, _ = cls.objects.get_or_create(pk=cls.SINGLETON_PK)
        return obj


class AuditLog(models.Model):
    """Trace d'une action d'administration (cf. `services.log_admin_action`)."""

    actor = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, related_name="audit_logs"
    )
    # Copie de l'email : la trace reste lisible si le compte est supprime.
    actor_email = models.EmailField(blank=True)
    action = models.CharField(max_length=64)
    target_type = models.CharField(max_length=64, blank=True)
    target_id = models.CharField(max_length=64, blank=True)
    target_label = models.CharField(max_length=200, blank=True)
    changes = models.JSONField(default=dict, blank=True)
    ip_address = models.GenericIPAddressField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True, db_index=True)

    class Meta:
        verbose_name = "journal d'audit"
        verbose_name_plural = "journal d'audit"
        ordering = ("-created_at",)
        indexes = [models.Index(fields=("target_type", "target_id"))]

    def __str__(self):
        return f"{self.actor_email} · {self.action}"


class AdminNotification(models.Model):
    """Alerte de la cloche du back-office, par administrateur destinataire."""

    class Kind(models.TextChoices):
        NEW_ORDER = "new_order", "Nouvelle commande"
        PENDING_RECEIPT = "pending_receipt", "Reçu à valider"
        STOCK_ALERT = "stock_alert", "Alerte stock"
        CONFIRMATION = "confirmation", "Confirmation d'appel"
        WEEKLY_REPORT = "weekly_report", "Rapport hebdomadaire"
        SYSTEM = "system", "Système"

    recipient = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="admin_notifications"
    )
    kind = models.CharField(max_length=32, choices=Kind.choices, default=Kind.SYSTEM)
    title = models.CharField(max_length=200)
    body = models.CharField(max_length=500, blank=True)
    # Chemin de l'app admin vers lequel la notification renvoie (ex. /orders/<id>).
    link = models.CharField(max_length=300, blank=True)
    read_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = "notification admin"
        ordering = ("-created_at",)
        indexes = [models.Index(fields=("recipient", "read_at", "-created_at"))]

    def __str__(self):
        return self.title


class AdminPreferences(models.Model):
    """Preferences de notification d'un administrateur (page Mon profil)."""

    user = models.OneToOneField(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="admin_preferences"
    )
    notify_new_orders = models.BooleanField(default=True)
    notify_pending_receipts = models.BooleanField(default=True)
    notify_stock_alerts = models.BooleanField(default=True)
    notify_weekly_reports = models.BooleanField(default=True)

    class Meta:
        verbose_name = "preferences admin"
        verbose_name_plural = "preferences admin"

    # Type de notification -> preference qui l'autorise (SYSTEM : toujours envoyee).
    KIND_FIELDS = {
        AdminNotification.Kind.NEW_ORDER: "notify_new_orders",
        AdminNotification.Kind.CONFIRMATION: "notify_new_orders",
        AdminNotification.Kind.PENDING_RECEIPT: "notify_pending_receipts",
        AdminNotification.Kind.STOCK_ALERT: "notify_stock_alerts",
        AdminNotification.Kind.WEEKLY_REPORT: "notify_weekly_reports",
    }
