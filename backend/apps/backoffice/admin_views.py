"""Endpoints du socle back-office, montes sous /api/admin/ (permission IsAdmin)."""
from rest_framework import status
from rest_framework.parsers import FormParser, JSONParser, MultiPartParser
from rest_framework.response import Response

from apps.accounts import services as accounts_services
from apps.core.admin_api import AdminAPIView, AdminListAPIView

from . import services
from .models import AdminNotification, AuditLog, StoreSettings
from .serializers import (
    AdminNotificationSerializer,
    AdminPreferencesSerializer,
    AdminProfileSerializer,
    AdminProfileUpdateSerializer,
    AuditLogSerializer,
    ChangePasswordSerializer,
    SessionSerializer,
    StoreSettingsSerializer,
)

UPLOAD_PARSERS = (JSONParser, MultiPartParser, FormParser)


def current_session_id(request):
    token = getattr(request, "auth", None)
    return token.get(accounts_services.SESSION_CLAIM) if token is not None else None


class GeneralSettingsView(AdminAPIView):
    """GET / PATCH /api/admin/settings/general (JSON ou multipart pour le logo)."""

    parser_classes = UPLOAD_PARSERS

    def get(self, request):
        return Response(StoreSettingsSerializer(StoreSettings.load(), context={"request": request}).data)

    def patch(self, request):
        serializer = StoreSettingsSerializer(
            StoreSettings.load(), data=request.data, partial=True, context={"request": request}
        )
        serializer.is_valid(raise_exception=True)
        store = services.update_store_settings(
            request.user, serializer.validated_data, request=request
        )
        return Response(StoreSettingsSerializer(store, context={"request": request}).data)


class AuditLogListView(AdminListAPIView):
    """GET /api/admin/audit-logs (?q=&action=&domain=&actor=&date_from=&date_to=&sort=
    &export=csv) ; `domain` = prefixe d'action (`order` -> `order.*`), dates YYYY-MM-DD
    incluses (fuseau de la boutique)."""

    serializer_class = AuditLogSerializer
    filterset_fields = ("action", "target_type", "target_id", "actor")
    search_fields = ("actor_email", "action", "target_label")
    ordering_fields = ("created_at", "action", "actor_email")
    ordering = ("-created_at",)
    export_filename = "audit-log"
    export_fields = (
        ("created_at", "Date"),
        ("actor_email", "Administrateur"),
        ("action", "Action"),
        ("target_type", "Type de cible"),
        ("target_label", "Cible"),
        ("changes", "Modifications"),
        ("ip_address", "IP"),
    )

    def get_queryset(self):
        params = self.request.query_params
        queryset = AuditLog.objects.all()
        domain = params.get("domain", "").strip()
        if domain:
            queryset = queryset.filter(action__startswith=f"{domain}.")
        start, end = services.day_bounds(params.get("date_from"), params.get("date_to"))
        if start:
            queryset = queryset.filter(created_at__gte=start)
        if end:
            queryset = queryset.filter(created_at__lt=end)
        return queryset


class AuditLogFiltersView(AdminAPIView):
    """GET /api/admin/audit-logs/filters — actions et administrateurs presents au journal."""

    def get(self, request):
        return Response(services.audit_log_filters())


class NotificationListView(AdminListAPIView):
    """GET /api/admin/notifications (?unread=true) — `meta.unread` = nombre de non lues."""

    serializer_class = AdminNotificationSerializer
    filter_backends = ()

    def get_queryset(self):
        queryset = AdminNotification.objects.filter(recipient=self.request.user)
        if self.request.query_params.get("unread") in {"1", "true"}:
            queryset = queryset.filter(read_at__isnull=True)
        return queryset

    def list(self, request, *args, **kwargs):
        response = super().list(request, *args, **kwargs)
        response.data["meta"]["unread"] = services.unread_count(request.user)
        return response


class NotificationReadView(AdminAPIView):
    """POST /api/admin/notifications/<id>/read"""

    def post(self, request, pk):
        notification = services.mark_notification_read(request.user, pk)
        return Response(AdminNotificationSerializer(notification).data)


class NotificationReadAllView(AdminAPIView):
    """POST /api/admin/notifications/read-all"""

    def post(self, request):
        return Response({"updated": services.mark_all_notifications_read(request.user)})


class ProfileView(AdminAPIView):
    """GET / PATCH / DELETE /api/admin/profile"""

    parser_classes = UPLOAD_PARSERS

    def get(self, request):
        return Response(AdminProfileSerializer(request.user).data)

    def patch(self, request):
        serializer = AdminProfileUpdateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = services.update_profile(request.user, serializer.validated_data, request=request)
        return Response(AdminProfileSerializer(user).data)

    def delete(self, request):
        services.delete_account(request.user, request=request)
        return Response(status=status.HTTP_204_NO_CONTENT)


class ChangePasswordView(AdminAPIView):
    """POST /api/admin/profile/password — revoque les autres sessions."""

    def post(self, request):
        serializer = ChangePasswordSerializer(data=request.data, context={"user": request.user})
        serializer.is_valid(raise_exception=True)
        services.change_password(
            request.user,
            **serializer.validated_data,
            current_session_id=current_session_id(request),
            request=request,
        )
        return Response({"message": "Mot de passe modifié."})


class PreferencesView(AdminAPIView):
    """GET / PATCH /api/admin/profile/preferences"""

    def get(self, request):
        return Response(AdminPreferencesSerializer(services.preferences_for(request.user)).data)

    def patch(self, request):
        serializer = AdminPreferencesSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        prefs = services.update_preferences(request.user, serializer.validated_data)
        return Response(AdminPreferencesSerializer(prefs).data)


class SessionListView(AdminAPIView):
    """GET /api/admin/sessions — sessions actives de l'admin connecte."""

    def get(self, request):
        sessions = accounts_services.active_sessions(request.user)
        context = {"current_session_id": current_session_id(request)}
        data = SessionSerializer(sessions, many=True, context=context).data
        return Response({"data": data, "meta": {"page": 1, "limit": len(data), "total": len(data)}})


class SessionDetailView(AdminAPIView):
    """DELETE /api/admin/sessions/<id> — revoque le refresh token de la session."""

    def delete(self, request, pk):
        services.revoke_session(request.user, pk, request=request)
        return Response(status=status.HTTP_204_NO_CONTENT)
