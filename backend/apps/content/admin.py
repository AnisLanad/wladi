from django.contrib import admin

from .models import Page, SupportTicket


@admin.register(Page)
class PageAdmin(admin.ModelAdmin):
    list_display = ("slug", "title_fr", "is_published", "is_system", "updated_at")
    list_filter = ("is_published", "is_system")
    search_fields = ("slug", "title_fr", "title_en")
    readonly_fields = ("is_system", "created_at", "updated_at")


@admin.register(SupportTicket)
class SupportTicketAdmin(admin.ModelAdmin):
    list_display = ("created_at", "name", "email", "subject", "status")
    list_filter = ("status", "subject")
    search_fields = ("name", "email", "phone", "order_number", "message")
    readonly_fields = ("created_at", "updated_at", "resolved_at")
    raw_id_fields = ("user", "resolved_by")
