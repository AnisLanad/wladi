from django.contrib import admin

from .models import Coupon, CouponRedemption, Promotion, PromotionProduct


@admin.register(Coupon)
class CouponAdmin(admin.ModelAdmin):
    list_display = ("code", "name", "type", "value", "is_active", "is_public", "starts_at",
                    "ends_at")
    list_filter = ("type", "is_active", "is_public")
    search_fields = ("code", "name")


@admin.register(CouponRedemption)
class CouponRedemptionAdmin(admin.ModelAdmin):
    list_display = ("coupon", "order", "user", "amount", "created_at")
    raw_id_fields = ("coupon", "order", "user")


class PromotionProductInline(admin.TabularInline):
    model = PromotionProduct
    raw_id_fields = ("product",)
    readonly_fields = ("original_price", "original_compare_at_price", "applied_price",
                       "applied_compare_at_price", "variant_prices")
    extra = 0


@admin.register(Promotion)
class PromotionAdmin(admin.ModelAdmin):
    # Dépannage uniquement : l'application des prix passe par le back-office Next.js.
    list_display = ("name", "discount_type", "value", "starts_at", "ends_at", "is_active",
                    "is_applied")
    list_filter = ("is_active", "is_applied")
    search_fields = ("name",)
    inlines = (PromotionProductInline,)
