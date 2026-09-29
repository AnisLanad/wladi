from django.urls import path

from . import admin_views as views

urlpatterns = [
    path("dashboard", views.DashboardView.as_view(), name="admin-dashboard"),
    path("stats", views.StatsView.as_view(), name="admin-stats"),
]
