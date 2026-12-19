from django.urls import path

from . import views

urlpatterns = [
    path("auth/register", views.register, name="auth-register"),
    path("auth/login", views.login, name="auth-login"),
    path("auth/google", views.google_login, name="auth-google"),
    path("auth/refresh", views.refresh, name="auth-refresh"),
    path("auth/logout", views.logout, name="auth-logout"),
    path("auth/verify-email", views.verify_email, name="auth-verify-email"),
    path("auth/resend-code", views.resend_code, name="auth-resend-code"),
    path("auth/forgot-password", views.forgot_password, name="auth-forgot-password"),
    path("auth/check-reset-code", views.check_reset_code, name="auth-check-reset-code"),
    path("auth/reset-password", views.reset_password, name="auth-reset-password"),
    path("auth/me", views.me, name="auth-me"),
    path("users/me", views.UserMeView.as_view(), name="users-me"),
    path("users/me/avatar", views.UserAvatarView.as_view(), name="users-me-avatar"),
    path("users/me/change-password", views.change_password, name="users-me-change-password"),
    path("users/me/preferences", views.UserPreferencesView.as_view(), name="users-me-preferences"),
    path("users/me/summary", views.summary, name="users-me-summary"),
]
