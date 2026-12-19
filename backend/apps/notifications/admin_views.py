"""Back-office des notifications : campagnes push, modeles transactionnels, integrations."""
from django.shortcuts import get_object_or_404
from rest_framework import status
from rest_framework.response import Response

from apps.core.admin_api import AdminAPIView, AdminListAPIView
from apps.shipping.models import IntegrationSettings

from . import services
from .models import NotificationTemplate, PushCampaign, TemplateTrigger
from .serializers import (
    AudienceQuerySerializer,
    CampaignSerializer,
    FcmConnectSerializer,
    NotificationTemplateSerializer,
    SmsConnectSerializer,
    SmtpConnectSerializer,
)


# --- Campagnes -----------------------------------------------------------------------

class CampaignListView(AdminListAPIView):
    """GET / POST /api/admin/campaigns (?status=&q=&sort=) — `meta.counts` par statut."""

    serializer_class = CampaignSerializer
    queryset = PushCampaign.objects.select_related("created_by")
    filterset_fields = ("status", "audience")
    search_fields = ("title", "body")
    ordering_fields = ("created_at", "scheduled_at", "sent_at", "recipients_count")
    ordering = ("-created_at",)
    export_filename = "campagnes-push"
    export_fields = (
        ("created_at", "Créée le"),
        ("title", "Titre"),
        ("audience", "Audience"),
        ("status", "Statut"),
        ("scheduled_at", "Programmée le"),
        ("sent_at", "Envoyée le"),
        ("recipients_count", "Destinataires"),
        ("pushed_count", "Push remis"),
    )

    def list(self, request, *args, **kwargs):
        response = super().list(request, *args, **kwargs)
        data = getattr(response, "data", None)
        if isinstance(data, dict) and "meta" in data:
            data["meta"]["counts"] = {
                value: PushCampaign.objects.filter(status=value).count()
                for value in PushCampaign.Status.values
            }
        return response

    def post(self, request):
        serializer = CampaignSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        campaign = services.create_campaign(request.user, serializer.validated_data,
                                            request=request)
        return Response(CampaignSerializer(campaign).data, status=status.HTTP_201_CREATED)


class CampaignDetailView(AdminAPIView):
    """GET / PATCH / DELETE /api/admin/campaigns/<id> (modifiable tant que non envoyee)."""

    def get(self, request, pk):
        return Response(CampaignSerializer(get_object_or_404(PushCampaign, pk=pk)).data)

    def patch(self, request, pk):
        campaign = get_object_or_404(PushCampaign, pk=pk)
        serializer = CampaignSerializer(campaign, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        campaign = services.update_campaign(request.user, campaign, serializer.validated_data,
                                            request=request)
        return Response(CampaignSerializer(campaign).data)

    def delete(self, request, pk):
        services.delete_campaign(request.user, get_object_or_404(PushCampaign, pk=pk),
                                 request=request)
        return Response(status=status.HTTP_204_NO_CONTENT)


class CampaignSendView(AdminAPIView):
    """POST /api/admin/campaigns/<id>/send — envoi immediat."""

    def post(self, request, pk):
        campaign = services.send_campaign(
            get_object_or_404(PushCampaign, pk=pk), actor=request.user, request=request
        )
        return Response(CampaignSerializer(campaign).data)


class CampaignCancelView(AdminAPIView):
    """POST /api/admin/campaigns/<id>/cancel — annule une campagne programmee."""

    def post(self, request, pk):
        campaign = services.cancel_campaign(
            request.user, get_object_or_404(PushCampaign, pk=pk), request=request
        )
        return Response(CampaignSerializer(campaign).data)


class CampaignPreviewCountView(AdminAPIView):
    """GET /api/admin/campaigns/<id>/preview-count"""

    def get(self, request, pk):
        campaign = get_object_or_404(PushCampaign, pk=pk)
        return Response(services.estimate(campaign.audience, campaign.audience_params,
                                          campaign.language))


class AudienceCountView(AdminAPIView):
    """GET /api/admin/campaigns/audience-count?audience=&wilayas=&categories=&language=

    Estimation affichee pendant la saisie (« Estimate: 12,480 users »).
    """

    def get(self, request):
        serializer = AudienceQuerySerializer(data=request.query_params)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        return Response(services.estimate(data["audience"], serializer.params(),
                                          data["language"]))


# --- Modeles transactionnels ---------------------------------------------------------

class TemplateListView(AdminListAPIView):
    """GET / POST /api/admin/notification-templates (?channel=&trigger=&is_active=)

    `meta.variables` : variables utilisables ; `meta.triggers` : evenements.
    """

    serializer_class = NotificationTemplateSerializer
    queryset = NotificationTemplate.objects.select_related("updated_by")
    filterset_fields = ("channel", "trigger", "is_active")
    search_fields = ("message_fr", "message_en", "title_fr", "title_en")
    ordering_fields = ("trigger", "channel", "updated_at")
    ordering = ("channel", "id")

    def list(self, request, *args, **kwargs):
        response = super().list(request, *args, **kwargs)
        data = getattr(response, "data", None)
        if isinstance(data, dict) and "meta" in data:
            data["meta"]["variables"] = list(services.TEMPLATE_VARIABLES)
            data["meta"]["triggers"] = [
                {"value": value, "label": label} for value, label in TemplateTrigger.choices
            ]
        return response

    def post(self, request):
        serializer = NotificationTemplateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        template = services.create_template(request.user, serializer.validated_data,
                                            request=request)
        return Response(NotificationTemplateSerializer(template).data,
                        status=status.HTTP_201_CREATED)


class TemplateDetailView(AdminAPIView):
    """GET / PATCH / DELETE /api/admin/notification-templates/<id> (toggle : `is_active`)."""

    def get(self, request, pk):
        return Response(
            NotificationTemplateSerializer(get_object_or_404(NotificationTemplate, pk=pk)).data
        )

    def patch(self, request, pk):
        template = get_object_or_404(NotificationTemplate, pk=pk)
        serializer = NotificationTemplateSerializer(template, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        template = services.update_template(request.user, template, serializer.validated_data,
                                            request=request)
        return Response(NotificationTemplateSerializer(template).data)

    def delete(self, request, pk):
        services.delete_template(request.user, get_object_or_404(NotificationTemplate, pk=pk),
                                 request=request)
        return Response(status=status.HTTP_204_NO_CONTENT)


# --- Integrations --------------------------------------------------------------------

class FcmIntegrationView(AdminAPIView):
    """GET / PATCH (connexion) / DELETE (deconnexion) /api/admin/settings/integrations/fcm"""

    def get(self, request):
        return Response(services.fcm_status())

    def patch(self, request):
        serializer = FcmConnectSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.connect_fcm(request.user, request=request, **serializer.validated_data)
        return Response(services.fcm_status())

    def delete(self, request):
        services.disconnect(request.user, IntegrationSettings.Provider.FCM, request=request)
        return Response(services.fcm_status())


class FcmTestView(AdminAPIView):
    """POST /api/admin/settings/integrations/fcm/test"""

    def post(self, request):
        services.test_fcm()
        return Response({"ok": True, **services.fcm_status()})


class SmsIntegrationView(AdminAPIView):
    """GET / PATCH / DELETE /api/admin/settings/integrations/sms"""

    def get(self, request):
        return Response(services.sms_status())

    def patch(self, request):
        serializer = SmsConnectSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.connect_sms(request.user, credentials=serializer.validated_data,
                             request=request)
        return Response(services.sms_status())

    def delete(self, request):
        services.disconnect(request.user, IntegrationSettings.Provider.SMS, request=request)
        return Response(services.sms_status())


class SmsTestView(AdminAPIView):
    """POST /api/admin/settings/integrations/sms/test"""

    def post(self, request):
        services.test_sms()
        return Response({"ok": True, **services.sms_status()})


class SmtpIntegrationView(AdminAPIView):
    """GET / PATCH (connexion) / DELETE /api/admin/settings/integrations/smtp"""

    def get(self, request):
        return Response(services.smtp_status())

    def patch(self, request):
        serializer = SmtpConnectSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.connect_smtp(request.user, credentials=serializer.validated_data,
                              request=request)
        return Response(services.smtp_status())

    def delete(self, request):
        services.disconnect(request.user, IntegrationSettings.Provider.SMTP, request=request)
        return Response(services.smtp_status())


class SmtpTestView(AdminAPIView):
    """POST /api/admin/settings/integrations/smtp/test : email de test a l'admin connecte."""

    def post(self, request):
        sent_to = services.test_smtp(request.user)
        return Response({"ok": True, "sent_to": sent_to, **services.smtp_status()})
