from django.urls import path

from . import admin_views as views

urlpatterns = [
    path("settings/general", views.GeneralSettingsView.as_view(), name="admin-settings-general"),
    path("audit-logs", views.AuditLogListView.as_view(), name="admin-audit-logs"),
    path(
        "audit-logs/filters", views.AuditLogFiltersView.as_view(), name="admin-audit-log-filters"
    ),
    path("notifications", views.NotificationListView.as_view(), name="admin-notifications"),
    path(
        "notifications/read-all",
        views.NotificationReadAllView.as_view(),
        name="admin-notifications-read-all",
    ),
    path(
        "notifications/<int:pk>/read",
        views.NotificationReadView.as_view(),
        name="admin-notification-read",
    ),
    path("profile", views.ProfileView.as_view(), name="admin-profile"),
    path("profile/password", views.ChangePasswordView.as_view(), name="admin-profile-password"),
    path(
        "profile/preferences", views.PreferencesView.as_view(), name="admin-profile-preferences"
    ),
    path("sessions", views.SessionListView.as_view(), name="admin-sessions"),
    path("sessions/<uuid:pk>", views.SessionDetailView.as_view(), name="admin-session-detail"),
]
