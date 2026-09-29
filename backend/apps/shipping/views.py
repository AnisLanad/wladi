"""Routes publiques de la livraison : referentiel geographique, tarifs, stop-desks."""
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from . import services
from .models import Wilaya
from .serializers import (
    CommuneQuerySerializer,
    CommuneSerializer,
    QuoteQuerySerializer,
    WilayaQuerySerializer,
    WilayaSerializer,
    info_data,
    quote_data,
)


def list_response(data):
    return Response({"data": data, "meta": {"page": 1, "limit": len(data), "total": len(data)}})


class PublicAPIView(APIView):
    permission_classes = (AllowAny,)


class WilayaListView(PublicAPIView):
    """GET /api/geo/wilayas (?delivered=true : seulement les wilayas livrees)."""

    def get(self, request):
        excluded = services.excluded_wilaya_codes()
        wilayas = Wilaya.objects.all()
        if request.query_params.get("delivered") in {"1", "true"}:
            wilayas = wilayas.exclude(code__in=excluded)
        data = WilayaSerializer(wilayas, many=True, context={"excluded_codes": excluded}).data
        return list_response(data)


class CommuneListView(PublicAPIView):
    """GET /api/geo/communes?wilaya=16 (&q= filtre sur le nom)."""

    def get(self, request):
        query = CommuneQuerySerializer(data=request.query_params)
        query.is_valid(raise_exception=True)
        communes = query.validated_data["wilaya"].communes.all()
        if term := query.validated_data.get("q", "").strip():
            communes = communes.filter(name__icontains=term)
        return list_response(CommuneSerializer(communes, many=True).data)


class ShippingQuoteView(PublicAPIView):
    """GET /api/shipping/quote?wilaya=&mode=home|stopdesk&subtotal=

    Sans `mode` : `options` = les deux modes (ecran « Delivery & Payment »).
    """

    def get(self, request):
        query = QuoteQuerySerializer(data=request.query_params)
        query.is_valid(raise_exception=True)
        params = query.validated_data
        result = services.quote(
            params["wilaya"], mode=params.get("mode"), subtotal=params.get("subtotal")
        )
        return Response(quote_data(result))


class ShippingInfoView(PublicAPIView):
    """GET /api/shipping/info — tarifs et delais nationaux (detail produit)."""

    def get(self, request):
        return Response(info_data(services.shipping_info()))


class StopdeskListView(PublicAPIView):
    """GET /api/shipping/stopdesks?wilaya= — bureaux Yalidine (vide si non connecte)."""

    def get(self, request):
        query = WilayaQuerySerializer(data=request.query_params)
        query.is_valid(raise_exception=True)
        wilaya = query.validated_data["wilaya"]
        if not services.is_delivered(wilaya):
            raise services.wilaya_not_delivered(wilaya)
        result = services.stopdesks(wilaya)
        response = list_response(result["data"])
        response.data["meta"]["available"] = result["available"]
        return response
