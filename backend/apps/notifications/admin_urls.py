from django.urls import path

from . import admin_views as views

urlpatterns = [
    path("campaigns", views.CampaignListView.as_view(), name="admin-campaigns"),
    path(
        "campaigns/audience-count",
        views.AudienceCountView.as_view(),
        name="admin-campaigns-audience-count",
    ),
    path("campaigns/<int:pk>", views.CampaignDetailView.as_view(), name="admin-campaign-detail"),
    path("campaigns/<int:pk>/send", views.CampaignSendView.as_view(), name="admin-campaign-send"),
    path(
        "campaigns/<int:pk>/cancel",
        views.CampaignCancelView.as_view(),
        name="admin-campaign-cancel",
    ),
    path(
        "campaigns/<int:pk>/preview-count",
        views.CampaignPreviewCountView.as_view(),
        name="admin-campaign-preview-count",
    ),
    path(
        "notification-templates",
        views.TemplateListView.as_view(),
        name="admin-notification-templates",
    ),
    path(
        "notification-templates/<int:pk>",
        views.TemplateDetailView.as_view(),
        name="admin-notification-template-detail",
    ),
    path(
        "settings/integrations/fcm",
        views.FcmIntegrationView.as_view(),
        name="admin-integration-fcm",
    ),
    path(
        "settings/integrations/fcm/test",
        views.FcmTestView.as_view(),
        name="admin-integration-fcm-test",
    ),
    path(
        "settings/integrations/sms",
        views.SmsIntegrationView.as_view(),
        name="admin-integration-sms",
    ),
    path(
        "settings/integrations/sms/test",
        views.SmsTestView.as_view(),
        name="admin-integration-sms-test",
    ),
    path(
        "settings/integrations/smtp",
        views.SmtpIntegrationView.as_view(),
        name="admin-integration-smtp",
    ),
    path(
        "settings/integrations/smtp/test",
        views.SmtpTestView.as_view(),
        name="admin-integration-smtp-test",
    ),
]
