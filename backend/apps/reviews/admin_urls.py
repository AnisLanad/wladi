from django.urls import path

from . import admin_views as views

urlpatterns = [
    path("reviews", views.AdminReviewListView.as_view(), name="admin-reviews"),
    path("reviews/<int:pk>", views.AdminReviewDetailView.as_view(), name="admin-review-detail"),
    path(
        "reviews/<int:pk>/approve",
        views.AdminReviewApproveView.as_view(),
        name="admin-review-approve",
    ),
    path(
        "reviews/<int:pk>/reject",
        views.AdminReviewRejectView.as_view(),
        name="admin-review-reject",
    ),
]
