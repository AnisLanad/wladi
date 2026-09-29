"""Carnet d'adresses de livraison du client (Module 6, formulaire Figma 28)."""
from django.conf import settings
from django.db import models

from apps.core.models import TimeStampedModel, UUIDModel


class Address(UUIDModel, TimeStampedModel):
    COUNTRY = "DZ"

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="addresses"
    )
    first_name = models.CharField("prenom", max_length=80)
    last_name = models.CharField("nom", max_length=80)
    # Normalise au format international « +213XXXXXXXXX ».
    phone = models.CharField("telephone", max_length=20)
    # Algerie uniquement (champ « Country/Region » verrouille sur la maquette).
    country = models.CharField("pays", max_length=2, default=COUNTRY, editable=False)
    wilaya = models.ForeignKey(
        "shipping.Wilaya", on_delete=models.PROTECT, related_name="addresses"
    )
    commune = models.ForeignKey(
        "shipping.Commune", on_delete=models.PROTECT, related_name="addresses"
    )
    postcode = models.CharField("code postal", max_length=5)
    street = models.CharField("rue", max_length=255)
    is_default = models.BooleanField("par defaut", default=False)

    class Meta:
        verbose_name = "adresse"
        ordering = ("-is_default", "-created_at", "id")
        constraints = [
            models.UniqueConstraint(
                fields=("user",),
                condition=models.Q(is_default=True),
                name="address_single_default_per_user",
            )
        ]
        indexes = [models.Index(fields=("user", "-created_at"), name="address_user_created")]

    def __str__(self):
        return f"{self.full_name} — {self.street}, {self.commune}"

    @property
    def full_name(self):
        return f"{self.first_name} {self.last_name}".strip()
