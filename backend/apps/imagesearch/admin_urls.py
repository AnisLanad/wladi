from django.urls import path

from . import admin_views

urlpatterns = [
    path("image-search/settings", admin_views.ImageSearchSettingsView.as_view(),
         name="admin-image-search-settings"),
    path("image-search/stats", admin_views.ImageSearchStatsView.as_view(),
         name="admin-image-search-stats"),
    path("image-search/reindex", admin_views.ImageSearchReindexView.as_view(),
         name="admin-image-search-reindex"),
]
