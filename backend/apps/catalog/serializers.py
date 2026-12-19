from pathlib import Path

from django.conf import settings
from rest_framework import serializers

from . import services, tryon
from .models import (
    AgeRange,
    Audience,
    Banner,
    Brand,
    Category,
    Color,
    Product,
    ProductAttribute,
    ProductImage,
    ProductVariant,
    PromoStrip,
    TryOnMode,
)

IMAGE_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp"}
IMAGE_FORMATS = {"PNG", "JPEG", "WEBP"}


def validate_catalog_image(image):
    """PNG / JPG / WebP, taille <= MAX_PRODUCT_IMAGE_SIZE (5 Mo par defaut)."""
    if not image:
        return image
    if image.size > settings.MAX_PRODUCT_IMAGE_SIZE:
        limit = settings.MAX_PRODUCT_IMAGE_SIZE // (1024 * 1024)
        raise serializers.ValidationError(f"L'image ne doit pas dépasser {limit} Mo.")
    fmt = getattr(getattr(image, "image", None), "format", None)
    if Path(image.name).suffix.lower() not in IMAGE_EXTENSIONS or (fmt and fmt not in IMAGE_FORMATS):
        raise serializers.ValidationError("Formats acceptés : PNG, JPG, WebP.")
    return image


def file_url(field, request):
    if not field:
        return None
    url = field.url
    return request.build_absolute_uri(url) if request is not None else url


class FileUrlField(serializers.Field):
    """Sortie : URL absolue du fichier (ou null)."""

    def __init__(self, **kwargs):
        kwargs["read_only"] = True
        super().__init__(**kwargs)

    def get_attribute(self, instance):
        return getattr(instance, self.source)

    def to_representation(self, value):
        return file_url(value, self.context.get("request"))


# --- Public ---------------------------------------------------------------------

class BrandSerializer(serializers.ModelSerializer):
    logo = FileUrlField()

    class Meta:
        model = Brand
        fields = ("id", "name", "slug", "logo")


class ColorSerializer(serializers.ModelSerializer):
    class Meta:
        model = Color
        fields = ("id", "name", "hex", "position")


class CategoryRefSerializer(serializers.ModelSerializer):
    image = FileUrlField()
    parent = serializers.SerializerMethodField()

    class Meta:
        model = Category
        fields = ("id", "name", "slug", "image", "parent")

    def get_parent(self, obj):
        if obj.parent_id is None:
            return None
        return {"id": obj.parent_id, "name": obj.parent.name, "slug": obj.parent.slug}


class CategoryTreeSerializer(serializers.ModelSerializer):
    image = FileUrlField()
    children = serializers.SerializerMethodField()

    class Meta:
        model = Category
        fields = ("id", "name", "slug", "image", "position", "children")

    def get_children(self, obj):
        children = [c for c in obj.children.all() if c.is_active]
        return CategoryRefSerializer(children, many=True, context=self.context).data


class ProductImageSerializer(serializers.ModelSerializer):
    image = FileUrlField()
    thumbnail = FileUrlField()

    class Meta:
        model = ProductImage
        fields = ("id", "image", "thumbnail", "position")


class ProductListSerializer(serializers.ModelSerializer):
    """Carte produit (component set `Product Card`)."""

    category = serializers.SerializerMethodField()
    brand = serializers.SerializerMethodField()
    image = serializers.SerializerMethodField()
    thumbnail = serializers.SerializerMethodField()
    stock_status = serializers.CharField(read_only=True)
    discount_percent = serializers.IntegerField(read_only=True)
    is_favorite = serializers.SerializerMethodField()

    class Meta:
        model = Product
        fields = (
            "id",
            "slug",
            "name",
            "category",
            "brand",
            "price",
            "compare_at_price",
            "discount_percent",
            "image",
            "thumbnail",
            "rating_avg",
            "rating_count",
            "sold_count",
            "stock_status",
            "is_favorite",
        )

    def get_category(self, obj):
        if obj.category_id is None:
            return None
        return {"id": obj.category_id, "name": obj.category.name, "slug": obj.category.slug}

    def get_brand(self, obj):
        if obj.brand_id is None:
            return None
        return {"id": obj.brand_id, "name": obj.brand.name, "slug": obj.brand.slug}

    def get_image(self, obj):
        image = obj.main_image
        return file_url(image.image, self.context.get("request")) if image else None

    def get_thumbnail(self, obj):
        image = obj.main_image
        if image is None:
            return None
        return file_url(image.thumbnail or image.image, self.context.get("request"))

    def get_is_favorite(self, obj):
        # `favorite_ids` est injecte par les vues (cf. apps.catalog.views.public_context).
        return obj.id in (self.context.get("favorite_ids") or ())


class ProductAttributeSerializer(serializers.ModelSerializer):
    class Meta:
        model = ProductAttribute
        fields = ("id", "name", "value", "position")
        read_only_fields = ("id", "position")


class ProductVariantSerializer(serializers.ModelSerializer):
    effective_price = serializers.SerializerMethodField()

    class Meta:
        model = ProductVariant
        fields = ("id", "options", "sku", "price", "effective_price", "stock")

    def get_effective_price(self, obj):
        return str(obj.price if obj.price is not None else obj.product.price)


class ProductDetailSerializer(ProductListSerializer):
    category = serializers.SerializerMethodField()
    images = ProductImageSerializer(many=True, read_only=True)
    attributes = ProductAttributeSerializer(many=True, read_only=True)
    variants = ProductVariantSerializer(many=True, read_only=True)
    sizes = serializers.SerializerMethodField()
    colors = serializers.SerializerMethodField()
    similar = serializers.SerializerMethodField()
    tryon_slot = serializers.SerializerMethodField()

    class Meta(ProductListSerializer.Meta):
        fields = ProductListSerializer.Meta.fields + (
            "description",
            "sku",
            "stock",
            "allow_backorder",
            "backorder_lead_time",
            "video_url",
            "fit",
            "season",
            "age_ranges",
            "audience",
            "images",
            "attributes",
            "variants",
            "sizes",
            "colors",
            "similar",
            "tryon_slot",
        )

    def get_category(self, obj):
        if obj.category_id is None:
            return None
        return CategoryRefSerializer(obj.category, context=self.context).data

    def get_tryon_slot(self, obj):
        """Type de vetement essayable (Module 15), ou null."""
        return tryon.effective_slot(obj)

    def get_sizes(self, obj):
        return services.sort_sizes({str(v.options["size"]) for v in obj.variants.all()
                                    if v.options.get("size")})

    def get_colors(self, obj):
        names = sorted({str(v.options["color"]) for v in obj.variants.all()
                        if v.options.get("color")})
        hex_by_name = {c.name.lower(): c.hex for c in Color.objects.filter(name__in=names)}
        return [{"name": n, "hex": hex_by_name.get(n.lower(), "")} for n in names]

    def get_similar(self, obj):
        similar = services.similar_products(obj).select_related("category", "brand")
        return ProductListSerializer(
            similar.prefetch_related("images"), many=True, context=self.context
        ).data


class BannerSerializer(serializers.ModelSerializer):
    image = FileUrlField()

    class Meta:
        model = Banner
        fields = ("id", "title", "subtitle", "image", "link", "tab", "position")


class PromoStripSerializer(serializers.ModelSerializer):
    class Meta:
        model = PromoStrip
        fields = ("id", "text", "link")


class ProductQuerySerializer(serializers.Serializer):
    """Parametres de `GET /api/products` (valides avant le filtrage)."""

    SORTS = ("relevance", "newest", "price_asc", "price_desc", "popular", "rating")

    q = serializers.CharField(required=False, allow_blank=True, max_length=100)
    # Liste d'identifiants produits separes par des virgules (favoris invite).
    ids = serializers.CharField(required=False, allow_blank=True)
    category = serializers.SlugField(required=False)
    brand = serializers.CharField(required=False)
    min_price = serializers.DecimalField(max_digits=12, decimal_places=2, required=False,
                                         min_value=0)
    max_price = serializers.DecimalField(max_digits=12, decimal_places=2, required=False,
                                         min_value=0)
    size = serializers.CharField(required=False)
    color = serializers.CharField(required=False)
    fit = serializers.CharField(required=False)
    season = serializers.CharField(required=False)
    # Wladi : `?age=6-9,10-13` (produits de ces tranches + tous ages), `?audience=girl`
    # (produits fille + mixtes).
    age = serializers.CharField(required=False)
    audience = serializers.ChoiceField(choices=Audience.choices, required=False)
    min_rating = serializers.DecimalField(max_digits=3, decimal_places=2, required=False,
                                          min_value=0, max_value=5)
    in_stock = serializers.BooleanField(required=False, allow_null=True, default=None)
    # Module 12 : produits remises (prix barre) / d'une promotion en cours.
    on_sale = serializers.BooleanField(required=False, default=False)
    promotion = serializers.IntegerField(required=False, min_value=1)
    sort = serializers.ChoiceField(choices=SORTS, required=False)

    def validate(self, attrs):
        low, high = attrs.get("min_price"), attrs.get("max_price")
        if low is not None and high is not None and low > high:
            raise serializers.ValidationError({"max_price": "Doit être ≥ au prix minimum."})
        return attrs


# --- Admin ----------------------------------------------------------------------

class AdminCategorySerializer(serializers.ModelSerializer):
    image = serializers.ImageField(required=False, allow_null=True,
                                   validators=[validate_catalog_image])
    parent = serializers.PrimaryKeyRelatedField(
        queryset=Category.objects.all(), required=False, allow_null=True
    )
    slug = serializers.SlugField(required=False)
    product_count = serializers.IntegerField(read_only=True, default=0)
    children_count = serializers.IntegerField(read_only=True, default=0)
    tryon_mode = serializers.ChoiceField(choices=TryOnMode.choices, required=False)

    class Meta:
        model = Category
        fields = (
            "id", "parent", "name", "slug", "image", "position", "is_active", "is_featured",
            "tryon_mode", "product_count", "children_count", "created_at", "updated_at",
        )
        read_only_fields = ("created_at", "updated_at")

    def to_representation(self, instance):
        data = super().to_representation(instance)
        data["image"] = file_url(instance.image, self.context.get("request"))
        # Type essayable effectif (mode `auto` : deduit du nom / slug ou du parent).
        data["tryon_slot"] = tryon.category_slot(instance)
        return data

    def validate(self, attrs):
        services.validate_category_parent(self.instance, attrs.get(
            "parent", self.instance.parent if self.instance else None
        ))
        return attrs


class AdminBrandSerializer(serializers.ModelSerializer):
    logo = serializers.ImageField(required=False, allow_null=True,
                                  validators=[validate_catalog_image])
    slug = serializers.SlugField(required=False)
    product_count = serializers.IntegerField(read_only=True, default=0)

    class Meta:
        model = Brand
        fields = ("id", "name", "slug", "logo", "is_active", "product_count", "created_at")
        read_only_fields = ("created_at",)

    def to_representation(self, instance):
        data = super().to_representation(instance)
        data["logo"] = file_url(instance.logo, self.context.get("request"))
        return data


class AdminColorSerializer(serializers.ModelSerializer):
    hex = serializers.RegexField(r"^#[0-9A-Fa-f]{6}$", error_messages={
        "invalid": "Format attendu : #RRGGBB."
    })

    class Meta:
        model = Color
        fields = ("id", "name", "hex", "position")

    def validate_hex(self, value):
        return value.upper()


class AdminBannerSerializer(serializers.ModelSerializer):
    image = serializers.ImageField(validators=[validate_catalog_image])

    class Meta:
        model = Banner
        fields = ("id", "title", "subtitle", "image", "link", "tab", "position", "is_active",
                  "created_at", "updated_at")
        read_only_fields = ("created_at", "updated_at")

    def to_representation(self, instance):
        data = super().to_representation(instance)
        data["image"] = file_url(instance.image, self.context.get("request"))
        return data


class AdminPromoStripSerializer(serializers.ModelSerializer):
    class Meta:
        model = PromoStrip
        fields = ("id", "text", "link", "position", "is_active", "created_at", "updated_at")
        read_only_fields = ("created_at", "updated_at")


class AdminProductListSerializer(serializers.ModelSerializer):
    """Ligne `Product_row` de la liste catalogue."""

    category = serializers.SerializerMethodField()
    brand = serializers.SerializerMethodField()
    thumbnail = serializers.SerializerMethodField()
    stock_status = serializers.CharField(read_only=True)

    class Meta:
        model = Product
        fields = (
            "id", "slug", "name", "sku", "category", "brand", "thumbnail", "price",
            "compare_at_price", "stock", "stock_status", "status", "is_scheduled",
            "planned_launch_at", "sold_count", "created_at", "updated_at",
        )

    def get_category(self, obj):
        if obj.category_id is None:
            return None
        return {"id": obj.category_id, "name": str(obj.category)}

    def get_brand(self, obj):
        return {"id": obj.brand_id, "name": obj.brand.name} if obj.brand_id else None

    def get_thumbnail(self, obj):
        image = obj.main_image
        if image is None:
            return None
        return file_url(image.thumbnail or image.image, self.context.get("request"))


class AdminProductSerializer(AdminProductListSerializer):
    """Detail admin (formulaire 4 onglets + panneaux Publication / Completion)."""

    images = ProductImageSerializer(many=True, read_only=True)
    attributes = ProductAttributeSerializer(many=True, read_only=True)
    variants = serializers.SerializerMethodField()
    completion = serializers.SerializerMethodField()
    is_low_stock = serializers.SerializerMethodField()
    tryon_slot = serializers.SerializerMethodField()
    tryon_suggested_slot = serializers.SerializerMethodField()

    class Meta(AdminProductListSerializer.Meta):
        fields = AdminProductListSerializer.Meta.fields + (
            "description", "allow_backorder", "backorder_lead_time", "video_url", "fit",
            "season", "age_ranges", "audience", "rating_avg", "rating_count", "published_at", "images", "attributes",
            "variants", "completion", "is_low_stock", "tryon_mode", "tryon_image",
            "tryon_slot", "tryon_suggested_slot",
        )

    def get_tryon_slot(self, obj):
        """Type essayable effectif (null : non essayable ou sans photo)."""
        return tryon.effective_slot(obj)

    def get_tryon_suggested_slot(self, obj):
        """Type que donnerait le mode `auto` (libelle « Automatique (Haut) » de l'admin)."""
        if obj.tryon_mode == TryOnMode.AUTO:
            return tryon.declared_slot(obj)
        clone = Product(name=obj.name, category=obj.category, tryon_mode=TryOnMode.AUTO)
        return tryon.declared_slot(clone)

    def get_category(self, obj):
        if obj.category_id is None:
            return None
        return {"id": obj.category_id, "name": str(obj.category),
                "parent": obj.category.parent_id}

    def get_variants(self, obj):
        return AdminVariantSerializer(obj.variants.all(), many=True).data

    def get_completion(self, obj):
        return services.completion(obj)

    def get_is_low_stock(self, obj):
        return services.is_low_stock(obj)


class AdminProductWriteSerializer(serializers.ModelSerializer):
    name = serializers.CharField(max_length=200)
    category = serializers.PrimaryKeyRelatedField(
        queryset=Category.objects.all(), required=False, allow_null=True
    )
    brand = serializers.PrimaryKeyRelatedField(
        queryset=Brand.objects.all(), required=False, allow_null=True
    )
    sku = serializers.CharField(max_length=64, required=False, allow_null=True, allow_blank=True)
    price = serializers.DecimalField(max_digits=12, decimal_places=2, min_value=0, required=False)
    compare_at_price = serializers.DecimalField(
        max_digits=12, decimal_places=2, min_value=0, required=False, allow_null=True
    )
    stock = serializers.IntegerField(min_value=0, required=False)
    age_ranges = serializers.ListField(
        child=serializers.ChoiceField(choices=AgeRange.choices), required=False, max_length=5
    )
    audience = serializers.ChoiceField(choices=Audience.choices, required=False)
    tryon_mode = serializers.ChoiceField(choices=TryOnMode.choices, required=False)
    tryon_image = serializers.PrimaryKeyRelatedField(
        queryset=ProductImage.objects.all(), required=False, allow_null=True
    )

    class Meta:
        model = Product
        fields = services.PRODUCT_FIELDS

    def validate_tryon_image(self, value):
        """La photo d'essayage doit appartenir au produit (aucune photo a la creation)."""
        if value is not None and (self.instance is None or value.product_id != self.instance.pk):
            raise serializers.ValidationError("Cette photo n'appartient pas au produit.")
        return value

    def validate_age_ranges(self, value):
        """Doublons retires, ordre de `AgeRange` (0-2 -> 14-18)."""
        return [code for code in AgeRange.values if code in set(value)]

    def validate_sku(self, value):
        if not value:
            return None
        clash = Product.objects.filter(sku=value)
        if self.instance is not None:
            clash = clash.exclude(pk=self.instance.pk)
        if clash.exists() or ProductVariant.objects.filter(sku=value).exists():
            raise serializers.ValidationError("Ce SKU est déjà utilisé.")
        return value

    def validate(self, attrs):
        price = attrs.get("price", getattr(self.instance, "price", 0))
        compare = attrs.get("compare_at_price", getattr(self.instance, "compare_at_price", None))
        if compare is not None and compare <= price:
            raise serializers.ValidationError(
                {"compare_at_price": "Le prix barré doit être supérieur au prix."}
            )
        return attrs


class AdminVariantSerializer(serializers.ModelSerializer):
    id = serializers.IntegerField(required=False)
    options = serializers.DictField(child=serializers.CharField(max_length=60, allow_blank=True),
                                    required=False)
    sku = serializers.CharField(max_length=64, required=False, allow_null=True, allow_blank=True)
    price = serializers.DecimalField(
        max_digits=12, decimal_places=2, min_value=0, required=False, allow_null=True
    )
    stock = serializers.IntegerField(min_value=0, required=False)

    class Meta:
        model = ProductVariant
        fields = ("id", "options", "sku", "price", "stock", "sold_count")
        read_only_fields = ("sold_count",)

    def validate_options(self, value):
        return {k: v.strip() for k, v in value.items() if v and v.strip()}

    def validate_sku(self, value):
        return value or None


class AdminAttributeItemSerializer(serializers.Serializer):
    name = serializers.CharField(max_length=80)
    value = serializers.CharField(max_length=255)


class ImageUploadSerializer(serializers.Serializer):
    images = serializers.ListField(
        child=serializers.ImageField(validators=[validate_catalog_image]),
        allow_empty=False, max_length=20,
    )


class ImageOrderSerializer(serializers.Serializer):
    ids = serializers.ListField(child=serializers.IntegerField(), allow_empty=False)


class BulkActionSerializer(serializers.Serializer):
    ids = serializers.ListField(child=serializers.UUIDField(), allow_empty=False, max_length=200)
    action = serializers.ChoiceField(choices=services.BULK_ACTIONS)
