from django.contrib import admin

from .models import DeviceToken, Notification, NotificationTemplate, PushCampaign


@admin.register(DeviceToken)
class DeviceTokenAdmin(admin.ModelAdmin):
    list_display = ("user", "platform", "updated_at")
    list_filter = ("platform",)
    search_fields = ("user__email",)
    readonly_fields = ("token", "created_at", "updated_at")


@admin.register(Notification)
class NotificationAdmin(admin.ModelAdmin):
    list_display = ("title", "user", "type", "read_at", "created_at")
    list_filter = ("type",)
    search_fields = ("title", "user__email")


@admin.register(NotificationTemplate)
class NotificationTemplateAdmin(admin.ModelAdmin):
    list_display = ("trigger", "channel", "is_active", "updated_at")
    list_filter = ("channel", "is_active")


@admin.register(PushCampaign)
class PushCampaignAdmin(admin.ModelAdmin):
    list_display = ("title", "audience", "status", "scheduled_at", "sent_at", "recipients_count")
    list_filter = ("status", "audience")
