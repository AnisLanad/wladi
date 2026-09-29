from django.urls import path
from rest_framework.routers import SimpleRouter

from . import admin_views as views

router = SimpleRouter(trailing_slash=False)
router.register("categories", views.CategoryViewSet, basename="admin-category")
router.register("brands", views.BrandViewSet, basename="admin-brand")
router.register("colors", views.ColorViewSet, basename="admin-color")
router.register("banners", views.BannerViewSet, basename="admin-banner")
router.register("promo-strips", views.PromoStripViewSet, basename="admin-promo-strip")

product = "products/<uuid:pk>"

urlpatterns = [
    path("products", views.ProductListCreateView.as_view(), name="admin-products"),
    path("stock-alerts", views.StockAlertsView.as_view(), name="admin-stock-alerts"),
    path("products/bulk", views.ProductBulkView.as_view(), name="admin-products-bulk"),
    path(product, views.ProductDetailView.as_view(), name="admin-product-detail"),
    path(f"{product}/publish", views.ProductPublishView.as_view(), name="admin-product-publish"),
    path(f"{product}/unpublish", views.ProductStatusView.as_view(),
         name="admin-product-unpublish"),
    path(f"{product}/archive", views.ProductArchiveView.as_view(), name="admin-product-archive"),
    path(f"{product}/images", views.ProductImagesView.as_view(), name="admin-product-images"),
    path(f"{product}/images/reorder", views.ProductImageOrderView.as_view(),
         name="admin-product-images-reorder"),
    path(f"{product}/images/<int:image_id>", views.ProductImageDetailView.as_view(),
         name="admin-product-image-detail"),
    path(f"{product}/attributes", views.ProductAttributesView.as_view(),
         name="admin-product-attributes"),
    path(f"{product}/attributes/<int:item_id>", views.ProductAttributeDetailView.as_view(),
         name="admin-product-attribute-detail"),
    path(f"{product}/variants", views.ProductVariantsView.as_view(),
         name="admin-product-variants"),
    path(f"{product}/variants/<int:item_id>", views.ProductVariantDetailView.as_view(),
         name="admin-product-variant-detail"),
    *router.urls,
]
