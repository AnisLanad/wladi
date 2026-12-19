from django.contrib import admin

from .models import TryOnReport, TryOnRequest, TryOnResult, TryOnSettings


@admin.register(TryOnSettings)
class TryOnSettingsAdmin(admin.ModelAdmin):
    list_display = ("__str__", "enabled", "daily_user_limit", "daily_budget_usd", "worker_seen_at")
    readonly_fields = ("worker_seen_at",)


@admin.register(TryOnResult)
class TryOnResultAdmin(admin.ModelAdmin):
    list_display = ("created_at", "status", "mannequin", "model", "cost_usd", "latency_ms",
                    "hit_count", "error_code")
    list_filter = ("status", "mannequin", "model")
    readonly_fields = ("cache_key", "items", "created_at", "updated_at", "started_at",
                       "completed_at")
    search_fields = ("cache_key",)


@admin.register(TryOnRequest)
class TryOnRequestAdmin(admin.ModelAdmin):
    list_display = ("created_at", "user", "result", "cache_hit", "counted")
    list_filter = ("cache_hit", "counted")
    raw_id_fields = ("user", "result")


@admin.register(TryOnReport)
class TryOnReportAdmin(admin.ModelAdmin):
    list_display = ("created_at", "reason", "status", "user", "result", "resolved_at")
    list_filter = ("status", "reason")
    raw_id_fields = ("user", "result", "resolved_by")
