from django.urls import path

from apps.core.admin_api import admin_public

from . import admin_views, views

# refresh / logout / me : routes communes du Module 1 (/api/auth/*).
urlpatterns = [
    path("auth/login", admin_public(views.admin_login), name="admin-auth-login"),
    # Clients (Module 13).
    path("users", admin_views.AdminCustomerListView.as_view(), name="admin-users"),
    path("users/<uuid:pk>", admin_views.AdminCustomerDetailView.as_view(), name="admin-user-detail"),
    path(
        "users/<uuid:pk>/orders",
        admin_views.AdminCustomerOrdersView.as_view(),
        name="admin-user-orders",
    ),
    path(
        "users/<uuid:pk>/deactivate",
        admin_views.AdminCustomerDeactivateView.as_view(),
        name="admin-user-deactivate",
    ),
    path(
        "users/<uuid:pk>/activate",
        admin_views.AdminCustomerActivateView.as_view(),
        name="admin-user-activate",
    ),
]
