from rest_framework.response import Response

from apps.core.admin_api import AdminAPIView

from . import services
from .serializers import ImageSearchSettingsSerializer, ReindexSerializer


class ImageSearchSettingsView(AdminAPIView):
    """GET / PATCH /api/admin/image-search/settings — Parametres > Recherche par image."""

    def get(self, request):
        return Response(services.settings_payload())

    def patch(self, request):
        serializer = ImageSearchSettingsSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        config = services.update_settings(serializer.validated_data, actor=request.user,
                                          request=request)
        return Response(services.settings_payload(config))


class ImageSearchStatsView(AdminAPIView):
    """GET /api/admin/image-search/stats — activite, couts, etat de l'index, credit."""

    def get(self, request):
        return Response(services.stats())


class ImageSearchReindexView(AdminAPIView):
    """POST /api/admin/image-search/reindex — remet les photos (ou les echecs) en file."""

    def post(self, request):
        serializer = ReindexSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        reset = services.reindex(failed_only=serializer.validated_data["failed_only"],
                                 actor=request.user, request=request)
        return Response({"reset": reset, "index": [services.index_status(model)
                                                   for model in services.models_in_use()]})
