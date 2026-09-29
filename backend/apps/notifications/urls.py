from django.urls import path

from . import views

urlpatterns = [
    path("devices", views.register_device, name="devices"),
    # Un jeton FCM peut contenir « : » : pas de convertisseur `slug`.
    path("devices/<path:token>", views.unregister_device, name="device-detail"),
    path("notifications", views.NotificationListView.as_view(), name="notifications"),
    path("notifications/read-all", views.mark_all_read, name="notifications-read-all"),
    path("notifications/unread-count", views.unread_count, name="notifications-unread-count"),
    path("notifications/<int:pk>/read", views.mark_read, name="notification-read"),
]
