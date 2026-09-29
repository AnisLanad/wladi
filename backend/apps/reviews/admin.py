from django.contrib import admin

from .models import Review


@admin.register(Review)
class ReviewAdmin(admin.ModelAdmin):
    list_display = ("product", "user", "rating", "status", "created_at")
    list_filter = ("status", "rating")
    search_fields = ("product__name", "user__email", "comment")
    autocomplete_fields = ("product", "user")
    raw_id_fields = ("order", "moderated_by")
    readonly_fields = ("created_at", "updated_at", "moderated_at")
