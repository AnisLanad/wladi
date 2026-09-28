from django.urls import path

from . import views

urlpatterns = [
    path("auth/register", views.register, name="auth-register"),
    path("auth/login", views.login, name="auth-login"),
    path("auth/refresh", views.refresh, name="auth-refresh"),
    path("auth/logout", views.logout, name="auth-logout"),
    path("auth/verify-email", views.verify_email, name="auth-verify-email"),
    path("auth/resend-code", views.resend_code, name="auth-resend-code"),
    path("auth/forgot-password", views.forgot_password, name="auth-forgot-password"),
    path("auth/check-reset-code", views.check_reset_code, name="auth-check-reset-code"),
    path("auth/reset-password", views.reset_password, name="auth-reset-password"),
    path("auth/me", views.me, name="auth-me"),
]
