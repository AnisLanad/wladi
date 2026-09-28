from django.contrib import admin

from .models import (
    Banner,
    Brand,
    Category,
    Color,
    Product,
    ProductAttribute,
    ProductImage,
    ProductVariant,
    PromoStrip,
)


@admin.register(Category)
class CategoryAdmin(admin.ModelAdmin):
    list_display = ("name", "parent", "position", "is_active", "is_featured")
    list_filter = ("is_active", "is_featured", "parent")
    search_fields = ("name", "slug")
    prepopulated_fields = {"slug": ("name",)}


@admin.register(Brand)
class BrandAdmin(admin.ModelAdmin):
    list_display = ("name", "is_active")
    search_fields = ("name",)
    prepopulated_fields = {"slug": ("name",)}


@admin.register(Color)
class ColorAdmin(admin.ModelAdmin):
    list_display = ("name", "hex", "position")


class ProductImageInline(admin.TabularInline):
    model = ProductImage
    extra = 0


class ProductAttributeInline(admin.TabularInline):
    model = ProductAttribute
    extra = 0


class ProductVariantInline(admin.TabularInline):
    model = ProductVariant
    extra = 0


@admin.register(Product)
class ProductAdmin(admin.ModelAdmin):
    list_display = ("name", "category", "brand", "price", "stock", "status", "created_at")
    list_filter = ("status", "category", "brand", "allow_backorder")
    search_fields = ("name", "sku", "slug")
    prepopulated_fields = {"slug": ("name",)}
    inlines = (ProductImageInline, ProductAttributeInline, ProductVariantInline)


@admin.register(Banner)
class BannerAdmin(admin.ModelAdmin):
    list_display = ("title", "tab", "position", "is_active")


@admin.register(PromoStrip)
class PromoStripAdmin(admin.ModelAdmin):
    list_display = ("text", "position", "is_active")
