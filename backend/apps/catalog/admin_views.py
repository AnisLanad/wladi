"""Back-office catalogue, monte sous /api/admin/ (permission IsAdmin)."""
from django.db.models import Count, Q
from django.shortcuts import get_object_or_404
from rest_framework import status
from rest_framework.parsers import FormParser, JSONParser, MultiPartParser
from rest_framework.response import Response

from apps.backoffice.services import diff, log_admin_action
from apps.core.admin_api import AdminAPIView, AdminListAPIView, AdminModelViewSet

from . import services
from .filters import search
from .models import Banner, Brand, Category, Color, Product, PromoStrip
from .serializers import (
    AdminAttributeItemSerializer,
    AdminBannerSerializer,
    AdminBrandSerializer,
    AdminCategorySerializer,
    AdminColorSerializer,
    AdminProductListSerializer,
    AdminProductSerializer,
    AdminProductWriteSerializer,
    AdminPromoStripSerializer,
    AdminVariantSerializer,
    BulkActionSerializer,
    ImageOrderSerializer,
    ImageUploadSerializer,
    ProductAttributeSerializer,
    ProductImageSerializer,
)

UPLOAD_PARSERS = (JSONParser, MultiPartParser, FormParser)

# Onglets de la liste catalogue -> filtre (« Out of stock » est derive du stock).
TABS = {
    "all": Q(),
    "published": Q(status=Product.Status.PUBLISHED),
    "out_of_stock": Q(stock__lte=0, allow_backorder=False) & ~Q(status=Product.Status.ARCHIVED),
    "drafts": Q(status=Product.Status.DRAFT),
    "archived": Q(status=Product.Status.ARCHIVED),
}


def admin_products():
    return Product.objects.select_related("category", "category__parent", "brand").prefetch_related(
        "images"
    )


def get_product(pk):
    return get_object_or_404(admin_products(), pk=pk)


def product_response(product, request, status_code=status.HTTP_200_OK):
    product = get_product(product.pk)
    data = AdminProductSerializer(product, context={"request": request}).data
    return Response(data, status=status_code)


class ProductListCreateView(AdminListAPIView):
    """GET /api/admin/products (?tab=&q=&category=&brand=&status=&stock_status=&sort=&export=csv)
    POST /api/admin/products — cree un brouillon.
    """

    serializer_class = AdminProductListSerializer
    filter_backends = ()
    SORTS = {"name", "price", "stock", "created_at", "updated_at", "sold_count"}
    export_filename = "catalogue"
    export_fields = (
        ("name", "Produit"),
        ("sku", "SKU"),
        (lambda p: str(p.category) if p.category_id else "", "Catégorie"),
        (lambda p: p.brand.name if p.brand_id else "", "Marque"),
        ("price", "Prix"),
        ("stock", "Stock"),
        ("stock_status", "Disponibilité"),
        ("status", "Statut"),
        ("sold_count", "Vendus"),
        ("created_at", "Créé le"),
    )

    def filtered(self, *, with_tab=True):
        params = self.request.query_params
        queryset = admin_products()
        if params.get("category"):
            category = Category.objects.filter(pk=params["category"]).first() if params[
                "category"
            ].isdigit() else Category.objects.filter(slug=params["category"]).first()
            ids = services.category_and_descendants(category) if category else []
            queryset = queryset.filter(category_id__in=ids)
        if params.get("brand", "").isdigit():
            queryset = queryset.filter(brand_id=params["brand"])
        if params.get("status") in Product.Status.values:
            queryset = queryset.filter(status=params["status"])
        if params.get("stock_status") in Product.StockStatus.values:
            queryset = queryset.with_stock_status(params["stock_status"])
        queryset = search(queryset, params.get("q"))
        if with_tab:
            queryset = queryset.filter(TABS.get(params.get("tab", "all"), Q()))
        return queryset.distinct()

    def get_queryset(self):
        sort = self.request.query_params.get("sort", "-created_at")
        if sort.lstrip("-") not in self.SORTS:
            sort = "-created_at"
        return self.filtered().order_by(sort, "-created_at")

    def filter_queryset(self, queryset):
        return queryset

    def list(self, request, *args, **kwargs):
        response = super().list(request, *args, **kwargs)
        if isinstance(getattr(response, "data", None), dict) and "meta" in response.data:
            base = Product.objects.filter(pk__in=self.filtered(with_tab=False).values("pk"))
            response.data["meta"]["counts"] = base.aggregate(
                **{tab: Count("pk", filter=condition) for tab, condition in TABS.items()}
            )
        return response

    def post(self, request):
        serializer = AdminProductWriteSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        product = services.create_product(
            serializer.validated_data, actor=request.user, request=request
        )
        return product_response(product, request, status.HTTP_201_CREATED)


class ProductDetailView(AdminAPIView):
    """GET / PATCH / DELETE /api/admin/products/<id>"""

    def get(self, request, pk):
        return product_response(get_product(pk), request)

    def patch(self, request, pk):
        product = get_product(pk)
        serializer = AdminProductWriteSerializer(product, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        services.update_product(product, serializer.validated_data, actor=request.user,
                                request=request)
        return product_response(product, request)

    def delete(self, request, pk):
        services.delete_product(get_product(pk), actor=request.user, request=request)
        return Response(status=status.HTTP_204_NO_CONTENT)


class ProductPublishView(AdminAPIView):
    """POST /api/admin/products/<id>/publish — 422 PRODUCT_INCOMPLETE si completion < 100 %."""

    def post(self, request, pk):
        product = services.publish_product(get_product(pk), actor=request.user, request=request)
        return product_response(product, request)


class ProductStatusView(AdminAPIView):
    """POST /api/admin/products/<id>/unpublish (brouillon) et /archive."""

    target = Product.Status.DRAFT

    def post(self, request, pk):
        product = services.set_status(get_product(pk), self.target, actor=request.user,
                                      request=request)
        return product_response(product, request)


class ProductArchiveView(ProductStatusView):
    target = Product.Status.ARCHIVED


class ProductBulkView(AdminAPIView):
    """POST /api/admin/products/bulk { ids, action: publish|archive|draft|delete }"""

    def post(self, request):
        serializer = BulkActionSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return Response(services.bulk_action(
            serializer.validated_data["ids"], serializer.validated_data["action"],
            actor=request.user, request=request,
        ))


class ProductImagesView(AdminAPIView):
    """POST /api/admin/products/<id>/images (multipart, champ `images` repete)."""

    parser_classes = (MultiPartParser, FormParser)

    def post(self, request, pk):
        product = get_product(pk)
        serializer = ImageUploadSerializer(data={"images": request.FILES.getlist("images")})
        serializer.is_valid(raise_exception=True)
        images = services.add_images(product, serializer.validated_data["images"],
                                     actor=request.user, request=request)
        data = ProductImageSerializer(images, many=True, context={"request": request}).data
        return Response({"data": data}, status=status.HTTP_201_CREATED)


class ProductImageOrderView(AdminAPIView):
    """POST /api/admin/products/<id>/images/reorder { ids: [...] } — la premiere = principale."""

    def post(self, request, pk):
        product = get_product(pk)
        serializer = ImageOrderSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        images = services.reorder_images(product, serializer.validated_data["ids"],
                                         actor=request.user, request=request)
        data = ProductImageSerializer(images, many=True, context={"request": request}).data
        return Response({"data": data})


class ProductImageDetailView(AdminAPIView):
    """DELETE /api/admin/products/<id>/images/<image_id>"""

    def delete(self, request, pk, image_id):
        services.delete_image(get_product(pk), image_id, actor=request.user, request=request)
        return Response(status=status.HTTP_204_NO_CONTENT)


class ProductAttributesView(AdminAPIView):
    """GET / POST / PUT (remplace tout) /api/admin/products/<id>/attributes"""

    def get(self, request, pk):
        data = ProductAttributeSerializer(get_product(pk).attributes.all(), many=True).data
        return Response({"data": data})

    def post(self, request, pk):
        product = get_product(pk)
        serializer = AdminAttributeItemSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        attribute = services.save_attribute(product, serializer.validated_data,
                                            actor=request.user, request=request)
        return Response(ProductAttributeSerializer(attribute).data, status=status.HTTP_201_CREATED)

    def put(self, request, pk):
        product = get_product(pk)
        serializer = AdminAttributeItemSerializer(data=request.data, many=True)
        serializer.is_valid(raise_exception=True)
        attributes = services.replace_attributes(product, serializer.validated_data,
                                                 actor=request.user, request=request)
        return Response({"data": ProductAttributeSerializer(attributes, many=True).data})


class ProductAttributeDetailView(AdminAPIView):
    """PATCH / DELETE /api/admin/products/<id>/attributes/<attr_id>"""

    def patch(self, request, pk, item_id):
        product = get_product(pk)
        attribute = get_object_or_404(product.attributes, pk=item_id)
        serializer = AdminAttributeItemSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        attribute = services.save_attribute(product, serializer.validated_data, instance=attribute,
                                            actor=request.user, request=request)
        return Response(ProductAttributeSerializer(attribute).data)

    def delete(self, request, pk, item_id):
        product = get_product(pk)
        attribute = get_object_or_404(product.attributes, pk=item_id)
        services.delete_attribute(product, attribute, actor=request.user, request=request)
        return Response(status=status.HTTP_204_NO_CONTENT)


class ProductVariantsView(AdminAPIView):
    """GET / POST / PUT (remplace tout) /api/admin/products/<id>/variants"""

    def get(self, request, pk):
        return Response({"data": AdminVariantSerializer(get_product(pk).variants.all(),
                                                        many=True).data})

    def post(self, request, pk):
        product = get_product(pk)
        serializer = AdminVariantSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = {k: v for k, v in serializer.validated_data.items() if k != "id"}
        variant = services.save_variant(product, data, actor=request.user, request=request)
        return Response(AdminVariantSerializer(variant).data, status=status.HTTP_201_CREATED)

    def put(self, request, pk):
        product = get_product(pk)
        serializer = AdminVariantSerializer(data=request.data, many=True)
        serializer.is_valid(raise_exception=True)
        variants = services.replace_variants(product, serializer.validated_data,
                                             actor=request.user, request=request)
        return Response({"data": AdminVariantSerializer(variants, many=True).data})


class ProductVariantDetailView(AdminAPIView):
    """PATCH / DELETE /api/admin/products/<id>/variants/<variant_id>"""

    def patch(self, request, pk, item_id):
        product = get_product(pk)
        variant = get_object_or_404(product.variants, pk=item_id)
        serializer = AdminVariantSerializer(variant, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        data = {k: v for k, v in serializer.validated_data.items() if k != "id"}
        variant = services.save_variant(product, data, instance=variant, actor=request.user,
                                        request=request)
        return Response(AdminVariantSerializer(variant).data)

    def delete(self, request, pk, item_id):
        product = get_product(pk)
        variant = get_object_or_404(product.variants, pk=item_id)
        services.delete_variant(product, variant, actor=request.user, request=request)
        return Response(status=status.HTTP_204_NO_CONTENT)


# --- Referentiels (CRUD generique) -------------------------------------------------

class AuditedViewSet(AdminModelViewSet):
    """CRUD journalise (`<audit_domain>.create|update|delete`)."""

    audit_domain = ""
    parser_classes = UPLOAD_PARSERS

    def perform_create(self, serializer):
        instance = serializer.save(**self.extra_save_kwargs(serializer))
        log_admin_action(self.request.user, f"{self.audit_domain}.create", target=instance,
                         request=self.request)

    def perform_update(self, serializer):
        before = {f: getattr(serializer.instance, f) for f in serializer.validated_data}
        instance = serializer.save(**self.extra_save_kwargs(serializer))
        after = {f: getattr(instance, f) for f in serializer.validated_data}
        log_admin_action(self.request.user, f"{self.audit_domain}.update", target=instance,
                         changes=diff(before, after), request=self.request)

    def perform_destroy(self, instance):
        log_admin_action(self.request.user, f"{self.audit_domain}.delete", target=instance,
                         request=self.request)
        instance.delete()

    def extra_save_kwargs(self, serializer):
        return {}


class SluggedMixin:
    slug_source = "name"

    def extra_save_kwargs(self, serializer):
        data = serializer.validated_data
        if data.get("slug"):
            return {"slug": services.unique_slug(self.queryset.model, data["slug"],
                                                 instance=serializer.instance)}
        if serializer.instance is None or (self.slug_source in data and not serializer.instance.slug):
            return {"slug": services.unique_slug(self.queryset.model, data[self.slug_source],
                                                 instance=serializer.instance)}
        return {}


class CategoryViewSet(SluggedMixin, AuditedViewSet):
    """/api/admin/categories (?parent=<id>|root, ?q=, ?sort=)"""

    audit_domain = "category"
    serializer_class = AdminCategorySerializer
    queryset = Category.objects.all()
    search_fields = ("name", "slug")
    ordering_fields = ("position", "name", "created_at")
    ordering = ("position", "name")
    export_filename = "categories"
    export_fields = (("name", "Nom"), ("parent.name", "Parent"), ("slug", "Slug"),
                     ("position", "Ordre"), ("is_active", "Active"))

    def get_queryset(self):
        queryset = Category.objects.select_related("parent").annotate(
            product_count=Count("products", distinct=True),
            children_count=Count("children", distinct=True),
        )
        parent = self.request.query_params.get("parent")
        if parent == "root":
            queryset = queryset.filter(parent__isnull=True)
        elif parent and parent.isdigit():
            queryset = queryset.filter(parent_id=parent)
        return queryset

    def perform_destroy(self, instance):
        services.delete_category(instance, actor=self.request.user, request=self.request)


class BrandViewSet(SluggedMixin, AuditedViewSet):
    audit_domain = "brand"
    serializer_class = AdminBrandSerializer
    queryset = Brand.objects.all()
    search_fields = ("name",)
    ordering_fields = ("name", "created_at")
    ordering = ("name",)
    export_filename = "marques"
    export_fields = (("name", "Nom"), ("slug", "Slug"), ("is_active", "Active"))

    def get_queryset(self):
        return Brand.objects.annotate(product_count=Count("products"))


class ColorViewSet(AuditedViewSet):
    audit_domain = "color"
    serializer_class = AdminColorSerializer
    queryset = Color.objects.all()
    search_fields = ("name", "hex")
    ordering_fields = ("position", "name")
    ordering = ("position", "name")


class BannerViewSet(AuditedViewSet):
    audit_domain = "banner"
    serializer_class = AdminBannerSerializer
    queryset = Banner.objects.all()
    search_fields = ("title", "subtitle")
    ordering_fields = ("position", "title", "created_at")
    ordering = ("position", "-created_at")


class PromoStripViewSet(AuditedViewSet):
    audit_domain = "promo_strip"
    serializer_class = AdminPromoStripSerializer
    queryset = PromoStrip.objects.all()
    search_fields = ("text",)
    ordering_fields = ("position", "created_at")
    ordering = ("position", "-created_at")


class StockAlertsView(AdminAPIView):
    """GET /api/admin/stock-alerts — ruptures et stocks critiques (dashboard, Module 8)."""

    def get(self, request):
        return Response(services.stock_alerts())
