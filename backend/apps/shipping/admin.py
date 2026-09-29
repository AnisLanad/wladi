from django.contrib import admin

from .models import (
    Commune,
    DeliveryService,
    DeliverySettings,
    IntegrationSettings,
    Wilaya,
    WilayaDeliveryRate,
)


@admin.register(Wilaya)
class WilayaAdmin(admin.ModelAdmin):
    list_display = ("code", "name", "name_ar")
    search_fields = ("name", "name_ar")


@admin.register(Commune)
class CommuneAdmin(admin.ModelAdmin):
    list_display = ("id", "name", "wilaya")
    list_filter = ("wilaya",)
    search_fields = ("name", "name_ar")


@admin.register(DeliverySettings)
class DeliverySettingsAdmin(admin.ModelAdmin):
    filter_horizontal = ("excluded_wilayas",)
    readonly_fields = ("updated_at", "updated_by")


@admin.register(WilayaDeliveryRate)
class WilayaDeliveryRateAdmin(admin.ModelAdmin):
    list_display = (
        "wilaya",
        "home_delivery_fee",
        "stopdesk_fee",
        "home_delivery_days",
        "stopdesk_delivery_days",
    )


@admin.register(DeliveryService)
class DeliveryServiceAdmin(admin.ModelAdmin):
    list_display = ("name", "code", "integration_mode", "is_active", "is_default")


@admin.register(IntegrationSettings)
class IntegrationSettingsAdmin(admin.ModelAdmin):
    # Les secrets chiffres ne sont jamais affiches.
    list_display = ("provider", "is_connected", "connected_at", "last_checked_at")
    exclude = ("encrypted_credentials",)
    readonly_fields = ("connected_at", "connected_by", "last_checked_at", "last_error")
