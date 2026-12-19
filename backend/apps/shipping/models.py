"""Livraison : referentiel geographique, tarifs, transporteurs et integrations (Module 6)."""
from decimal import Decimal

from django.conf import settings
from django.core.validators import RegexValidator
from django.db import models

from apps.core.models import TimeStampedModel

# Delai de livraison saisi dans l'admin : « 2-4 » ou « 3 » (jours ouvres).
DAYS_RANGE_RE = r"^\d{1,2}(-\d{1,2})?$"
days_range_validator = RegexValidator(DAYS_RANGE_RE, "Format attendu : « 2-4 » ou « 3 ».")


class DeliveryMode(models.TextChoices):
    HOME = "home", "Livraison à domicile"
    STOPDESK = "stopdesk", "Retrait en bureau (stop-desk)"


class Wilaya(models.Model):
    """Une des 58 wilayas (code officiel = cle primaire)."""

    code = models.PositiveSmallIntegerField(primary_key=True)
    name = models.CharField(max_length=80)
    name_ar = models.CharField(max_length=80, blank=True)

    class Meta:
        ordering = ("code",)

    def __str__(self):
        return f"{self.code:02d} - {self.name}"


class Commune(models.Model):
    """Commune (« District » du formulaire d'adresse)."""

    id = models.PositiveIntegerField(primary_key=True)
    wilaya = models.ForeignKey(Wilaya, on_delete=models.CASCADE, related_name="communes")
    name = models.CharField(max_length=80)
    name_ar = models.CharField(max_length=80, blank=True)

    class Meta:
        ordering = ("wilaya", "name")
        indexes = [models.Index(fields=("wilaya", "name"), name="commune_wilaya_name")]

    def __str__(self):
        return self.name


class DeliverySettings(TimeStampedModel):
    """Tarifs et delais de livraison nationaux (singleton, pk = 1).

    Settings > Delivery de l'admin ; une wilaya peut surcharger ces valeurs
    (`WilayaDeliveryRate`) et etre exclue de la livraison (`excluded_wilayas`).
    """

    SINGLETON_PK = 1

    id = models.PositiveSmallIntegerField(primary_key=True, default=SINGLETON_PK, editable=False)
    home_delivery_fee = models.DecimalField(
        "livraison a domicile", max_digits=12, decimal_places=2, default=Decimal("600")
    )
    stopdesk_fee = models.DecimalField(
        "retrait en stop-desk", max_digits=12, decimal_places=2, default=Decimal("400")
    )
    # Sous-total a partir duquel la livraison est offerte ; vide = jamais.
    free_delivery_from = models.DecimalField(
        "livraison offerte des", max_digits=12, decimal_places=2, null=True, blank=True
    )
    home_delivery_days = models.CharField(
        "delai domicile (jours)", max_length=5, default="2-4", validators=[days_range_validator]
    )
    stopdesk_delivery_days = models.CharField(
        "delai stop-desk (jours)", max_length=5, default="2-3", validators=[days_range_validator]
    )
    excluded_wilayas = models.ManyToManyField(
        Wilaya, blank=True, related_name="+", verbose_name="wilayas non livrees"
    )
    updated_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name="+"
    )

    class Meta:
        verbose_name = "parametres de livraison"
        verbose_name_plural = "parametres de livraison"

    def __str__(self):
        return "Parametres de livraison"

    def save(self, *args, **kwargs):
        self.pk = self.SINGLETON_PK
        super().save(*args, **kwargs)

    @classmethod
    def load(cls):
        obj, _ = cls.objects.get_or_create(pk=cls.SINGLETON_PK)
        return obj


class WilayaDeliveryRate(models.Model):
    """Surcharge tarifaire / de delai pour une wilaya (champ vide = valeur nationale)."""

    wilaya = models.OneToOneField(Wilaya, on_delete=models.CASCADE, related_name="delivery_rate")
    home_delivery_fee = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    stopdesk_fee = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    home_delivery_days = models.CharField(
        max_length=5, blank=True, validators=[days_range_validator]
    )
    stopdesk_delivery_days = models.CharField(
        max_length=5, blank=True, validators=[days_range_validator]
    )

    class Meta:
        verbose_name = "tarif par wilaya"
        verbose_name_plural = "tarifs par wilaya"

    def __str__(self):
        return str(self.wilaya)


class DeliveryService(TimeStampedModel):
    """Transporteur (Yalidine par defaut ; d'autres pourront etre ajoutes)."""

    class IntegrationMode(models.TextChoices):
        API = "api", "API"
        MANUAL = "manual", "Manuel"

    code = models.SlugField(max_length=40, unique=True)
    name = models.CharField(max_length=80)
    description = models.CharField(max_length=200, blank=True)
    logo = models.ImageField(upload_to="carriers/", blank=True)
    is_active = models.BooleanField(default=True)
    is_default = models.BooleanField(default=False)
    integration_mode = models.CharField(
        max_length=10, choices=IntegrationMode.choices, default=IntegrationMode.MANUAL
    )

    class Meta:
        verbose_name = "transporteur"
        ordering = ("-is_default", "name")
        constraints = [
            models.UniqueConstraint(
                fields=("is_default",),
                condition=models.Q(is_default=True),
                name="delivery_service_single_default",
            )
        ]

    def __str__(self):
        return self.name


class IntegrationSettings(TimeStampedModel):
    """Identifiants d'une integration externe, chiffres au repos (Fernet).

    Une ligne par fournisseur : `yalidine` (Module 6), `fcm`, `sms` et `smtp` (Module 10).
    """

    class Provider(models.TextChoices):
        YALIDINE = "yalidine", "Yalidine"
        FCM = "fcm", "Firebase Cloud Messaging"
        SMS = "sms", "Fournisseur SMS"
        SMTP = "smtp", "Serveur email (SMTP)"

    provider = models.CharField(max_length=32, choices=Provider.choices, unique=True)
    # JSON chiffre (cf. `apps.shipping.crypto`) : jamais renvoye en clair par l'API.
    encrypted_credentials = models.TextField(blank=True)
    is_connected = models.BooleanField(default=False)
    connected_at = models.DateTimeField(null=True, blank=True)
    connected_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name="+"
    )
    last_checked_at = models.DateTimeField(null=True, blank=True)
    last_error = models.CharField(max_length=300, blank=True)

    class Meta:
        verbose_name = "integration"

    def __str__(self):
        return self.get_provider_display()
