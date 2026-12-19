from django.urls import path

from . import admin_views

urlpatterns = [
    path("tryon/settings", admin_views.TryOnSettingsView.as_view(), name="admin-tryon-settings"),
    path("tryon/stats", admin_views.TryOnStatsView.as_view(), name="admin-tryon-stats"),
    path("tryon/reports", admin_views.TryOnReportListView.as_view(), name="admin-tryon-reports"),
    path("tryon/reports/<int:pk>", admin_views.TryOnReportDetailView.as_view(),
         name="admin-tryon-report"),
]
