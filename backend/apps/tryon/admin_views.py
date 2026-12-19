from django.db.models import Q
from django.shortcuts import get_object_or_404
from rest_framework import serializers
from rest_framework.response import Response

from apps.core.admin_api import AdminAPIView, TabbedListAPIView

from . import services
from .models import TryOnReport
from .serializers import (
    TryOnReportDecisionSerializer,
    TryOnSettingsSerializer,
    admin_report_row,
)


class TryOnSettingsView(AdminAPIView):
    """GET / PATCH /api/admin/tryon/settings — Parametres > Essayage IA."""

    def get(self, request):
        return Response(services.settings_payload())

    def patch(self, request):
        serializer = TryOnSettingsSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        config = services.update_settings(serializer.validated_data, actor=request.user,
                                          request=request)
        return Response(services.settings_payload(config))


class TryOnStatsView(AdminAPIView):
    """GET /api/admin/tryon/stats — activite, couts, credit restant, derniers rendus."""

    def get(self, request):
        return Response(services.stats(request))


def reports_queryset():
    return TryOnReport.objects.select_related("result", "user", "resolved_by")


class _ReportRowSerializer(serializers.BaseSerializer):
    def to_representation(self, instance):
        return admin_report_row(instance, self.context.get("request"))


class TryOnReportListView(TabbedListAPIView):
    """GET /api/admin/tryon/reports (?tab=open|handled|all&q=&sort=&export=csv) — images IA
    signalees par les clients."""

    serializer_class = _ReportRowSerializer
    TABS = {
        "all": Q(),
        "open": Q(status=TryOnReport.Status.OPEN),
        "handled": ~Q(status=TryOnReport.Status.OPEN),
    }
    SORTS = {"created_at": "created_at", "reason": "reason", "status": "status"}
    export_filename = "signalements-essayage"
    export_fields = (
        ("created_at", "Date"),
        ("get_reason_display", "Motif"),
        ("comment", "Commentaire"),
        ("user.email", "Client"),
        (lambda r: ", ".join(i["name"] for i in r.result.items), "Articles"),
        ("result.mannequin", "Mannequin"),
        ("get_status_display", "Statut"),
        ("resolved_at", "Traité le"),
        ("resolved_by.email", "Traité par"),
    )

    def base_queryset(self):
        queryset = reports_queryset()
        q = (self.request.query_params.get("q") or "").strip()
        if q:
            queryset = queryset.filter(
                Q(comment__icontains=q) | Q(user__email__icontains=q)
                | Q(user__first_name__icontains=q) | Q(user__last_name__icontains=q)
            )
        return queryset


class TryOnReportDetailView(AdminAPIView):
    """PATCH /api/admin/tryon/reports/<id> { status: kept | withdrawn }."""

    def patch(self, request, pk):
        report = get_object_or_404(reports_queryset(), pk=pk)
        serializer = TryOnReportDecisionSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.moderate_report(report, serializer.validated_data["status"],
                                 actor=request.user, request=request)
        return Response(admin_report_row(get_object_or_404(reports_queryset(), pk=pk), request))
