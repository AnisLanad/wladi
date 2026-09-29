from django.urls import path

from . import admin_views as views

urlpatterns = [
    path("pages", views.PageListView.as_view(), name="admin-pages"),
    path("pages/<int:pk>", views.PageDetailView.as_view(), name="admin-page-detail"),
    path("support", views.SupportTicketListView.as_view(), name="admin-support"),
    path("support/<int:pk>", views.SupportTicketDetailView.as_view(), name="admin-support-detail"),
]
