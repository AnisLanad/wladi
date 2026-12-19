from django.urls import path

from . import admin_views

urlpatterns = [
    path("tryon/settings", admin_views.TryOnSettingsView.as_view(), name="admin-tryon-settings"),
    path("tryon/stats", admin_views.TryOnStatsView.as_view(), name="admin-tryon-stats"),
]
