from django.urls import path

from . import admin_views as views

urlpatterns = [
    path("geo/wilayas", views.AdminWilayaListView.as_view(), name="admin-geo-wilayas"),
    path("geo/communes", views.AdminCommuneListView.as_view(), name="admin-geo-communes"),
    path(
        "settings/delivery", views.DeliverySettingsView.as_view(), name="admin-settings-delivery"
    ),
    path(
        "settings/integrations/yalidine",
        views.YalidineIntegrationView.as_view(),
        name="admin-integration-yalidine",
    ),
    path(
        "settings/integrations/yalidine/test",
        views.YalidineTestView.as_view(),
        name="admin-integration-yalidine-test",
    ),
]
