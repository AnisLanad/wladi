from django.urls import path

from . import views

urlpatterns = [
    path("cart", views.CartView.as_view(), name="cart"),
    path("cart/items", views.CartItemListView.as_view(), name="cart-items"),
    path("cart/items/<uuid:item_id>", views.CartItemDetailView.as_view(), name="cart-item"),
    path("cart/coupon", views.CartCouponView.as_view(), name="cart-coupon"),
    path("cart/merge", views.CartMergeView.as_view(), name="cart-merge"),
    path("cart/preview", views.CartPreviewView.as_view(), name="cart-preview"),
    path(
        "cart/recommendations",
        views.CartRecommendationView.as_view(),
        name="cart-recommendations",
    ),
]
