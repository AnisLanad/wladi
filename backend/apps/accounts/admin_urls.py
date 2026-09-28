from django.urls import path

from apps.core.admin_api import admin_public

from . import views

# refresh / logout / me : routes communes du Module 1 (/api/auth/*).
urlpatterns = [
    path("auth/login", admin_public(views.admin_login), name="admin-auth-login"),
]
