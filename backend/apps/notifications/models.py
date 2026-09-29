"""Notifications client (Module 10) : appareils, boite de reception, modeles, campagnes."""
from django.conf import settings
from django.db import models

from apps.core.models import TimeStampedModel


class DeviceToken(TimeStampedModel):
    """Jeton FCM d'un appareil (un utilisateur peut en avoir plusieurs)."""

    class Platform(models.TextChoices):
        ANDROID = "android", "Android"
        IOS = "ios", "iOS"
        WEB = "web", "Web"

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="device_tokens"
    )
    # Un jeton identifie un appareil : il change de proprietaire si un autre compte s'y connecte.
    token = models.CharField(max_length=512, unique=True)
    platform = models.CharField(max_length=10, choices=Platform.choices)

    class Meta:
        verbose_name = "appareil (push)"
        verbose_name_plural = "appareils (push)"
        ordering = ("-updated_at",)

    def __str__(self):
        return f"{self.user} · {self.get_platform_display()}"


class NotificationType(models.TextChoices):
    ORDER = "order", "Commande"
    PROMO = "promo", "Promotion"
    PRODUCT = "product", "Produit"
    SYSTEM = "system", "Système"


class Notification(models.Model):
    """Notification de la boite de reception de l'app (ecran Notifications)."""

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="notifications"
    )
    type = models.CharField(max_length=16, choices=NotificationType.choices)
    title = models.CharField(max_length=120)
    body = models.CharField(max_length=500, blank=True)
    # Cible du deep-link (`{"type": "order", "order_id": ...}`), cf. services.deep_link.
    data = models.JSONField(default=dict, blank=True)
    campaign = models.ForeignKey(
        "PushCampaign", on_delete=models.SET_NULL, null=True, blank=True,
        related_name="notifications",
    )
    read_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = "notification client"
        ordering = ("-created_at", "-id")
        indexes = [models.Index(fields=("user", "read_at", "-created_at"))]

    def __str__(self):
        return self.title


class TemplateTrigger(models.TextChoices):
    """Evenement declencheur : statut de commande ou resultat de validation du recu."""

    RECEIVED = "received", "Reçue"
    CONFIRMED = "confirmed", "Confirmée"
    PREPARING = "preparing", "En préparation"
    SHIPPED = "shipped", "Expédiée"
    OUT_FOR_DELIVERY = "out_for_delivery", "En cours de livraison"
    DELIVERED = "delivered", "Livrée"
    CANCELLED = "cancelled", "Annulée"
    RECEIPT_APPROVED = "receipt_approved", "Reçu approuvé"
    RECEIPT_REJECTED = "receipt_rejected", "Reçu refusé"


class TemplateChannel(models.TextChoices):
    PUSH = "push", "Push"
    SMS = "sms", "SMS"


class NotificationTemplate(TimeStampedModel):
    """Message transactionnel (page Notifications > Transactional templates)."""

    trigger = models.CharField(max_length=24, choices=TemplateTrigger.choices)
    channel = models.CharField(
        max_length=8, choices=TemplateChannel.choices, default=TemplateChannel.PUSH
    )
    # Titre de la notification push (ignore pour un SMS).
    title_fr = models.CharField(max_length=65, blank=True)
    title_en = models.CharField(max_length=65, blank=True)
    message_fr = models.CharField(max_length=500)
    message_en = models.CharField(max_length=500, blank=True)
    is_active = models.BooleanField(default=True)
    updated_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True,
        related_name="+",
    )

    class Meta:
        verbose_name = "modele de notification"
        verbose_name_plural = "modeles de notification"
        ordering = ("channel", "id")
        constraints = [
            models.UniqueConstraint(
                fields=("trigger", "channel"), name="notification_template_trigger_channel"
            )
        ]

    def __str__(self):
        return f"{self.get_trigger_display()} · {self.get_channel_display()}"


class CampaignAudience(models.TextChoices):
    ALL = "all", "Tous les utilisateurs"
    BY_WILAYA = "by_wilaya", "Par région"
    BY_CATEGORY_INTEREST = "by_category_interest", "Par intérêt catégorie"
    ACTIVE_30D = "active_30d", "Actifs (30 j)"
    INACTIVE_30D = "inactive_30d", "Inactifs (30 j)"
    NEW_30D = "new_30d", "Nouveaux (< 30 j)"


class CampaignLanguage(models.TextChoices):
    ALL = "all", "Toutes"
    FR = "fr", "Français"
    EN = "en", "English"


class PushCampaign(TimeStampedModel):
    """Notification push marketing (page Notifications > Push notifications)."""

    TITLE_MAX = 65
    BODY_MAX = 178

    class Status(models.TextChoices):
        DRAFT = "draft", "Brouillon"
        SCHEDULED = "scheduled", "Programmée"
        SENT = "sent", "Envoyée"
        CANCELLED = "cancelled", "Annulée"

    title = models.CharField(max_length=TITLE_MAX)
    body = models.CharField(max_length=BODY_MAX)
    audience = models.CharField(
        max_length=24, choices=CampaignAudience.choices, default=CampaignAudience.ALL
    )
    # `{"wilayas": [16, 31]}` ou `{"categories": [3, 7]}` selon l'audience.
    audience_params = models.JSONField(default=dict, blank=True)
    language = models.CharField(
        max_length=3, choices=CampaignLanguage.choices, default=CampaignLanguage.ALL
    )
    status = models.CharField(max_length=10, choices=Status.choices, default=Status.DRAFT)
    scheduled_at = models.DateTimeField(null=True, blank=True)
    sent_at = models.DateTimeField(null=True, blank=True)
    recipients_count = models.PositiveIntegerField(default=0)
    # Notifications push effectivement remises a FCM (0 si FCM n'est pas connecte).
    pushed_count = models.PositiveIntegerField(default=0)
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True,
        related_name="+",
    )

    class Meta:
        verbose_name = "campagne push"
        verbose_name_plural = "campagnes push"
        ordering = ("-created_at",)
        indexes = [models.Index(fields=("status", "scheduled_at"))]

    def __str__(self):
        return self.title
