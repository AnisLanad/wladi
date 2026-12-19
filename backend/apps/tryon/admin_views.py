from rest_framework.response import Response

from apps.core.admin_api import AdminAPIView

from . import services
from .serializers import TryOnSettingsSerializer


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
