from django.contrib import admin

from .models import Order, OrderItem, OrderStatusHistory, PaymentReceipt, PaymentSettings


class OrderItemInline(admin.TabularInline):
    model = OrderItem
    extra = 0
    readonly_fields = ("product_name", "options", "quantity", "unit_price", "stock_deducted")
    fields = readonly_fields
    can_delete = False


class OrderStatusHistoryInline(admin.TabularInline):
    model = OrderStatusHistory
    extra = 0
    readonly_fields = ("status", "note", "changed_by", "created_at")
    can_delete = False


class PaymentReceiptInline(admin.TabularInline):
    model = PaymentReceipt
    extra = 0
    readonly_fields = ("status", "submitted_at", "validated_by", "validated_at", "rejection_reason")
    fields = readonly_fields
    can_delete = False


@admin.register(Order)
class OrderAdmin(admin.ModelAdmin):
    """Depannage uniquement : les transitions passent par l'admin Next.js (services)."""

    list_display = ("number", "customer_name", "status", "payment_method", "payment_status",
                    "total", "created_at")
    list_filter = ("status", "payment_method", "payment_status")
    search_fields = ("number", "customer_name", "customer_phone", "user__email")
    readonly_fields = ("number", "user", "status", "payment_status", "subtotal", "shipping_fee",
                       "discount", "tax", "total", "shipping", "created_at")
    inlines = (OrderItemInline, OrderStatusHistoryInline, PaymentReceiptInline)


@admin.register(PaymentSettings)
class PaymentSettingsAdmin(admin.ModelAdmin):
    list_display = ("__str__", "cod_enabled", "bank_transfer_enabled", "updated_at")
