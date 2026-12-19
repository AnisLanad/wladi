"""Django admin (depannage uniquement) : lecture des reglages, de l'index et du journal."""
from django.contrib import admin

from .models import ImageSearchLog, ImageSearchSettings, ProductImageEmbedding


@admin.register(ImageSearchSettings)
class ImageSearchSettingsAdmin(admin.ModelAdmin):
    list_display = ("__str__", "enabled", "daily_user_limit", "daily_search_limit", "indexed_at")


@admin.register(ProductImageEmbedding)
class ProductImageEmbeddingAdmin(admin.ModelAdmin):
    list_display = ("image", "model", "dimensions", "attempts", "error_code", "updated_at")
    list_filter = ("model", "error_code")
    exclude = ("vector",)
    readonly_fields = ("image", "model", "source", "dimensions", "attempts", "error_code",
                       "cost_usd")


@admin.register(ImageSearchLog)
class ImageSearchLogAdmin(admin.ModelAdmin):
    list_display = ("created_at", "user", "status", "results_count", "top_score", "cost_usd",
                    "latency_ms", "cache_hit")
    list_filter = ("status", "model", "cache_hit")
    readonly_fields = [field.name for field in ImageSearchLog._meta.fields]
