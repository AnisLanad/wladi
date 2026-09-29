"""Dashboard (Overview) et statistiques du back-office (Module 13). Permission IsAdmin."""
from rest_framework.response import Response

from apps.core.admin_api import AdminAPIView

from . import services
from .serializers import DashboardQuerySerializer, StatsQuerySerializer


class DashboardView(AdminAPIView):
    """GET /api/admin/dashboard?period=week|month|custom&from=&to=

    KPIs de la periode (et deltas vs periode precedente), 6 dernieres commandes,
    alertes en attente.
    """

    def get(self, request):
        serializer = DashboardQuerySerializer(data=request.query_params)
        serializer.is_valid(raise_exception=True)
        params = serializer.validated_data
        period = services.resolve_period(
            params["period"], params.get("date_from"), params.get("date_to")
        )
        return Response(services.dashboard(period))


class StatsView(AdminAPIView):
    """GET /api/admin/stats?from=YYYY-MM-DD&to=YYYY-MM-DD (defaut : 30 derniers jours)."""

    def get(self, request):
        serializer = StatsQuerySerializer(data=request.query_params)
        serializer.is_valid(raise_exception=True)
        params = serializer.validated_data
        return Response(services.stats(params["date_from"], params["date_to"]))
