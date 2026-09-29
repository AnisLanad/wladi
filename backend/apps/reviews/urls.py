from django.urls import path

from . import views

urlpatterns = [
    path(
        "products/<uuid:product_id>/reviews",
        views.ProductReviewListView.as_view(),
        name="product-reviews",
    ),
    path("reviews/<int:pk>", views.ReviewDetailView.as_view(), name="review-detail"),
]
