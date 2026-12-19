"""Profils enfants et centres d'interet (Module 14, onboarding Wladi)."""
from django.conf import settings
from django.db import models

from apps.catalog.models import AgeRange
from apps.core.models import TimeStampedModel, UUIDModel

MAX_CHILDREN = 10


class Interest(models.Model):
    """Centre d'interet propose a l'etape 4 (« Qu'est-ce qui leur plait ? »).

    `category_slug` relie l'interet a une categorie racine du catalogue (et a ses
    sous-categories) pour personnaliser l'accueil ; vide = pas de rattachement.
    """

    class Tone(models.TextChoices):
        PINK = "pink", "Rose"
        BLUE = "blue", "Bleu"
        GREEN = "green", "Vert"
        YELLOW = "yellow", "Jaune"

    slug = models.SlugField(max_length=60, unique=True)
    name = models.CharField("nom (FR)", max_length=80)
    name_en = models.CharField("nom (EN)", max_length=80, blank=True)
    name_ar = models.CharField("nom (AR)", max_length=80, blank=True)
    tone = models.CharField("couleur", max_length=8, choices=Tone.choices, default=Tone.BLUE)
    category_slug = models.SlugField("categorie liee", max_length=140, blank=True)
    position = models.PositiveIntegerField("ordre", default=0)
    is_active = models.BooleanField("actif", default=True)
    users = models.ManyToManyField(
        settings.AUTH_USER_MODEL, related_name="interests", blank=True
    )

    class Meta:
        verbose_name = "centre d'interet"
        ordering = ("position", "name")

    def __str__(self):
        return self.name


class Child(UUIDModel, TimeStampedModel):
    """Enfant pour qui le parent achete (etape 3 « Pour qui achetons-nous ? »)."""

    class Gender(models.TextChoices):
        BOY = "boy", "Garcon"
        GIRL = "girl", "Fille"

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="children"
    )
    first_name = models.CharField("prenom", max_length=60, blank=True)
    gender = models.CharField("genre", max_length=4, choices=Gender.choices)
    age_range = models.CharField("tranche d'age", max_length=5, choices=AgeRange.choices)
    position = models.PositiveSmallIntegerField("ordre", default=0)

    class Meta:
        verbose_name = "enfant"
        ordering = ("position", "created_at")
        indexes = [models.Index(fields=("user", "position"), name="child_user_position")]

    def __str__(self):
        return self.first_name or f"{self.get_gender_display()} {self.age_range}"
