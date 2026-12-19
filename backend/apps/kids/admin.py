from django.contrib import admin

from .models import Child, Interest


@admin.register(Interest)
class InterestAdmin(admin.ModelAdmin):
    list_display = ("name", "slug", "tone", "category_slug", "position", "is_active")
    list_editable = ("position", "is_active")
    prepopulated_fields = {"slug": ("name",)}


@admin.register(Child)
class ChildAdmin(admin.ModelAdmin):
    list_display = ("__str__", "user", "gender", "age_range", "created_at")
    list_filter = ("gender", "age_range")
    search_fields = ("first_name", "user__email")
