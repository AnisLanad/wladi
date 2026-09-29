"""Settings > Delivery et Settings > Integrations > Yalidine (permission IsAdmin)."""
from rest_framework.response import Response

from apps.core.admin_api import AdminAPIView

from . import services
from .models import DeliverySettings, Wilaya
from .serializers import (
    CommuneQuerySerializer,
    CommuneSerializer,
    DeliverySettingsSerializer,
    WilayaSerializer,
    YalidineCredentialsSerializer,
    YalidineStatusSerializer,
    YalidineTestSerializer,
)


class AdminWilayaListView(AdminAPIView):
    """GET /api/admin/geo/wilayas — referentiel pour le selecteur des wilayas exclues."""

    def get(self, request):
        excluded = services.excluded_wilaya_codes()
        data = WilayaSerializer(
            Wilaya.objects.all(), many=True, context={"excluded_codes": excluded}
        ).data
        return Response({"data": data, "meta": {"page": 1, "limit": len(data), "total": len(data)}})


class AdminCommuneListView(AdminAPIView):
    """GET /api/admin/geo/communes?wilaya=16 — changement d'adresse de la file d'appels."""

    def get(self, request):
        query = CommuneQuerySerializer(data=request.query_params)
        query.is_valid(raise_exception=True)
        communes = query.validated_data["wilaya"].communes.all()
        data = CommuneSerializer(communes, many=True).data
        return Response({"data": data, "meta": {"page": 1, "limit": len(data), "total": len(data)}})


def _delivery():
    return DeliverySettings.objects.select_related("updated_by").get(pk=DeliverySettings.load().pk)


class DeliverySettingsView(AdminAPIView):
    """GET / PATCH /api/admin/settings/delivery"""

    def get(self, request):
        return Response(DeliverySettingsSerializer(_delivery()).data)

    def patch(self, request):
        serializer = DeliverySettingsSerializer(_delivery(), data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        services.update_delivery_settings(request.user, serializer.validated_data, request=request)
        return Response(DeliverySettingsSerializer(_delivery()).data)


def _status_response():
    return Response(YalidineStatusSerializer(services.yalidine_status()).data)


class YalidineIntegrationView(AdminAPIView):
    """GET (etat + stats) / PATCH (connexion) / DELETE (deconnexion)
    /api/admin/settings/integrations/yalidine"""

    def get(self, request):
        return _status_response()

    def patch(self, request):
        serializer = YalidineCredentialsSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.connect_yalidine(request.user, **serializer.validated_data, request=request)
        return _status_response()

    def delete(self, request):
        services.disconnect_yalidine(request.user, request=request)
        return _status_response()


class YalidineTestView(AdminAPIView):
    """POST /api/admin/settings/integrations/yalidine/test (identifiants fournis ou enregistres)."""

    def post(self, request):
        serializer = YalidineTestSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.test_yalidine(request.user, **serializer.validated_data, request=request)
        return Response({"ok": True, "message": "Connexion à Yalidine réussie."})
