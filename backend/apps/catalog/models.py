"""Catalogue : categories, marques, couleurs, produits, variantes, bannieres."""
from decimal import Decimal

from django.contrib.postgres.fields import ArrayField
from django.contrib.postgres.indexes import GinIndex
from django.contrib.postgres.search import SearchVector
from django.db import models

from apps.core.models import TimeStampedModel, UUIDModel

# Configuration full-text partagee par l'index GIN et les requetes de recherche
# (catalogue multilingue FR / EN / AR : pas de racinisation).
SEARCH_CONFIG = "simple"


def product_search_vector():
    """Expression indexee (GIN) : les requetes doivent utiliser la meme pour profiter de l'index."""
    return SearchVector("name", "description", config=SEARCH_CONFIG)


class AgeRange(models.TextChoices):
    """Tranches d'age Wladi (enfants de 0 a 18 ans, ecran Figma 173:6905)."""

    BABY = "0-2", "0–2 ans"
    TODDLER = "3-5", "3–5 ans"
    KID = "6-9", "6–9 ans"
    PRETEEN = "10-13", "10–13 ans"
    TEEN = "14-18", "14–18 ans"


class Audience(models.TextChoices):
    """Public vise par un produit."""

    UNISEX = "unisex", "Mixte"
    BOY = "boy", "Garcon"
    GIRL = "girl", "Fille"


class TryOnSlot(models.TextChoices):
    """Type de vetement pour l'essayage virtuel (Module 15) : un article par type."""

    TOP = "top", "Haut"
    BOTTOM = "bottom", "Bas"
    FULL_BODY = "full_body", "Robe / une piece"
    OUTERWEAR = "outerwear", "Veste / manteau"
    SHOES = "shoes", "Chaussures"


class TryOnMode(models.TextChoices):
    """Reglage de l'essayage d'une categorie ou d'un produit.

    `auto` : type deduit (cf. `apps.catalog.tryon`) ; `none` : non essayable ;
    sinon le type est force.
    """

    AUTO = "auto", "Automatique"
    NONE = "none", "Desactive"
    TOP = TryOnSlot.TOP.value, TryOnSlot.TOP.label
    BOTTOM = TryOnSlot.BOTTOM.value, TryOnSlot.BOTTOM.label
    FULL_BODY = TryOnSlot.FULL_BODY.value, TryOnSlot.FULL_BODY.label
    OUTERWEAR = TryOnSlot.OUTERWEAR.value, TryOnSlot.OUTERWEAR.label
    SHOES = TryOnSlot.SHOES.value, TryOnSlot.SHOES.label


class Brand(TimeStampedModel):
    name = models.CharField("nom", max_length=120, unique=True)
    slug = models.SlugField(max_length=140, unique=True)
    logo = models.ImageField("logo", upload_to="brands/", blank=True)
    is_active = models.BooleanField("active", default=True)

    class Meta:
        verbose_name = "marque"
        ordering = ("name",)

    def __str__(self):
        return self.name


class Color(models.Model):
    """Referentiel des couleurs proposees pour les variantes (`options.color` = `name`)."""

    name = models.CharField("nom", max_length=60, unique=True)
    hex = models.CharField("code hexadecimal", max_length=7)
    position = models.PositiveIntegerField("ordre", default=0)

    class Meta:
        verbose_name = "couleur"
        ordering = ("position", "name")

    def __str__(self):
        return self.name


class Category(TimeStampedModel):
    """Arbre a 2 niveaux : categorie racine (`parent` nul) -> sous-categories."""

    parent = models.ForeignKey(
        "self", on_delete=models.CASCADE, null=True, blank=True, related_name="children"
    )
    name = models.CharField("nom", max_length=120)
    slug = models.SlugField(max_length=140, unique=True)
    image = models.ImageField("image", upload_to="categories/", blank=True)
    position = models.PositiveIntegerField("ordre", default=0)
    is_active = models.BooleanField("active", default=True)
    # Affichee dans la grille « Categories » de l'accueil (10 icones rondes).
    is_featured = models.BooleanField("mise en avant", default=False)
    # Essayage virtuel (Module 15) : `auto` = deduit du nom / slug, puis de la categorie parente.
    tryon_mode = models.CharField(
        "essayage virtuel", max_length=10, choices=TryOnMode.choices, default=TryOnMode.AUTO
    )

    class Meta:
        verbose_name = "categorie"
        ordering = ("position", "name")

    def __str__(self):
        return f"{self.parent.name} / {self.name}" if self.parent_id else self.name


class ProductQuerySet(models.QuerySet):
    def published(self):
        return self.filter(status=Product.Status.PUBLISHED)

    def with_stock_status(self, status):
        if status == Product.StockStatus.IN_STOCK:
            return self.filter(stock__gt=0)
        if status == Product.StockStatus.BACKORDER:
            return self.filter(stock__lte=0, allow_backorder=True)
        if status == Product.StockStatus.OUT_OF_STOCK:
            return self.filter(stock__lte=0, allow_backorder=False)
        return self


class Product(UUIDModel, TimeStampedModel):
    class Status(models.TextChoices):
        DRAFT = "draft", "Brouillon"
        PUBLISHED = "published", "Publie"
        ARCHIVED = "archived", "Archive"

    class StockStatus(models.TextChoices):
        IN_STOCK = "in_stock", "En stock"
        OUT_OF_STOCK = "out_of_stock", "Rupture"
        BACKORDER = "backorder", "Precommande"

    category = models.ForeignKey(
        Category, on_delete=models.PROTECT, null=True, blank=True, related_name="products"
    )
    brand = models.ForeignKey(
        Brand, on_delete=models.SET_NULL, null=True, blank=True, related_name="products"
    )
    name = models.CharField("nom", max_length=200)
    slug = models.SlugField(max_length=220, unique=True)
    description = models.TextField("description", blank=True)
    price = models.DecimalField("prix", max_digits=12, decimal_places=2, default=Decimal("0"))
    compare_at_price = models.DecimalField(
        "prix barre", max_digits=12, decimal_places=2, null=True, blank=True
    )
    sku = models.CharField("SKU", max_length=64, unique=True, null=True, blank=True)
    # Somme du stock des variantes quand il y en a (cf. services.sync_stock).
    stock = models.IntegerField("stock", default=0)
    status = models.CharField(max_length=16, choices=Status.choices, default=Status.DRAFT)
    allow_backorder = models.BooleanField("precommande autorisee", default=False)
    backorder_lead_time = models.PositiveIntegerField(
        "delai de precommande (jours)", null=True, blank=True
    )
    planned_launch_at = models.DateTimeField("lancement planifie", null=True, blank=True)
    # Publication demandee pour `planned_launch_at` (cf. services.publish_due_products).
    is_scheduled = models.BooleanField("publication planifiee", default=False)
    published_at = models.DateTimeField(null=True, blank=True)
    video_url = models.URLField("video", blank=True)
    rating_avg = models.DecimalField(max_digits=3, decimal_places=2, default=Decimal("0"))
    rating_count = models.PositiveIntegerField(default=0)
    sold_count = models.PositiveIntegerField(default=0)
    fit = models.CharField("coupe", max_length=40, blank=True)
    season = models.CharField("saison", max_length=40, blank=True)
    # Wladi : tranches d'age et public vise (filtres et accueil personnalise, Module 14).
    # Liste vide = tous ages.
    age_ranges = ArrayField(
        models.CharField(max_length=5, choices=AgeRange.choices),
        verbose_name="tranches d'age", default=list, blank=True,
    )
    audience = models.CharField(
        "public", max_length=8, choices=Audience.choices, default=Audience.UNISEX
    )
    # Essayage virtuel (Module 15) : `auto` = type de la categorie ; photo de reference
    # (nulle = photo principale), de preference un packshot du vetement seul.
    tryon_mode = models.CharField(
        "essayage virtuel", max_length=10, choices=TryOnMode.choices, default=TryOnMode.AUTO
    )
    tryon_image = models.ForeignKey(
        "ProductImage", on_delete=models.SET_NULL, null=True, blank=True, related_name="+",
        verbose_name="photo d'essayage",
    )

    objects = ProductQuerySet.as_manager()

    class Meta:
        verbose_name = "produit"
        ordering = ("-created_at",)
        indexes = [
            models.Index(fields=("category", "price", "status"), name="product_cat_price_status"),
            models.Index(fields=("status", "-published_at"), name="product_status_published"),
            GinIndex(product_search_vector(), name="product_search_gin"),
            GinIndex(fields=("age_ranges",), name="product_age_ranges_gin"),
        ]

    def __str__(self):
        return self.name

    @property
    def stock_status(self):
        if self.stock > 0:
            return self.StockStatus.IN_STOCK
        if self.allow_backorder:
            return self.StockStatus.BACKORDER
        return self.StockStatus.OUT_OF_STOCK

    @property
    def discount_percent(self):
        if self.compare_at_price and self.compare_at_price > self.price > 0:
            return int(round((1 - self.price / self.compare_at_price) * 100))
        return 0

    @property
    def main_image(self):
        images = getattr(self, "_prefetched_objects_cache", {}).get("images")
        if images is not None:
            return images[0] if images else None
        return self.images.first()


class ProductImage(models.Model):
    """Image produit ; `position` 0 = image principale."""

    product = models.ForeignKey(Product, on_delete=models.CASCADE, related_name="images")
    image = models.ImageField(upload_to="products/")
    thumbnail = models.ImageField(upload_to="products/thumbs/", blank=True)
    position = models.PositiveIntegerField(default=0)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = "image produit"
        ordering = ("position", "id")

    def __str__(self):
        return f"{self.product} #{self.position}"


class ProductAttribute(models.Model):
    """Caracteristique libre (ex. Ecran : 6,7 pouces)."""

    product = models.ForeignKey(Product, on_delete=models.CASCADE, related_name="attributes")
    name = models.CharField("nom", max_length=80)
    value = models.CharField("valeur", max_length=255)
    position = models.PositiveIntegerField(default=0)

    class Meta:
        verbose_name = "attribut produit"
        ordering = ("position", "id")

    def __str__(self):
        return f"{self.name}: {self.value}"


class ProductVariant(TimeStampedModel):
    """Declinaison ; `options` = `{"size": "M", "color": "Noir"}` (cles facultatives)."""

    product = models.ForeignKey(Product, on_delete=models.CASCADE, related_name="variants")
    options = models.JSONField(default=dict, blank=True)
    sku = models.CharField(max_length=64, unique=True, null=True, blank=True)
    # Nul : prix du produit.
    price = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    stock = models.IntegerField(default=0)
    sold_count = models.PositiveIntegerField(default=0)

    class Meta:
        verbose_name = "variante"
        ordering = ("id",)

    def __str__(self):
        label = " / ".join(str(v) for v in self.options.values()) or "defaut"
        return f"{self.product} ({label})"


class Banner(TimeStampedModel):
    """Banniere du carrousel de l'accueil ; `tab` vide = tous les onglets."""

    title = models.CharField("titre", max_length=120)
    subtitle = models.CharField("sous-titre", max_length=200, blank=True)
    image = models.ImageField("image", upload_to="banners/")
    # Lien interne de l'app : `product:<slug>`, `category:<slug>` ou URL.
    link = models.CharField("lien", max_length=300, blank=True)
    tab = models.CharField("onglet", max_length=140, blank=True)
    position = models.PositiveIntegerField("ordre", default=0)
    is_active = models.BooleanField("active", default=True)

    class Meta:
        verbose_name = "banniere"
        ordering = ("position", "-created_at")

    def __str__(self):
        return self.title


class PromoStrip(TimeStampedModel):
    """Bandeau texte (« Back to school discount, up to 50% off »)."""

    text = models.CharField("texte", max_length=200)
    link = models.CharField("lien", max_length=300, blank=True)
    position = models.PositiveIntegerField("ordre", default=0)
    is_active = models.BooleanField("actif", default=True)

    class Meta:
        verbose_name = "bandeau promo"
        ordering = ("position", "-created_at")

    def __str__(self):
        return self.text
