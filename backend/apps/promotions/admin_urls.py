from django.urls import path

from . import admin_views as views

urlpatterns = [
    path("coupons", views.AdminCouponListView.as_view(), name="admin-coupons"),
    path("coupons/<int:pk>", views.AdminCouponDetailView.as_view(), name="admin-coupon-detail"),
    path(
        "coupons/<int:pk>/redemptions",
        views.AdminCouponRedemptionListView.as_view(),
        name="admin-coupon-redemptions",
    ),
    path("promotions", views.AdminPromotionListView.as_view(), name="admin-promotions"),
    path(
        "promotions/<int:pk>",
        views.AdminPromotionDetailView.as_view(),
        name="admin-promotion-detail",
    ),
]
