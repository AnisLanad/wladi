from django.contrib import admin

from .models import Address


@admin.register(Address)
class AddressAdmin(admin.ModelAdmin):
    list_display = ("full_name", "user", "wilaya", "commune", "phone", "is_default")
    list_filter = ("wilaya", "is_default")
    search_fields = ("user__email", "first_name", "last_name", "phone", "street")
    autocomplete_fields = ("user",)
    raw_id_fields = ("commune",)
    readonly_fields = ("created_at", "updated_at")
