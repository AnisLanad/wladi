from rest_framework import status
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.throttling import ScopedRateThrottle
from rest_framework.views import APIView

from . import services
from .serializers import TryOnReportSerializer, TryOnRequestSerializer


class TryOnConfigView(APIView):
    """GET /api/tryon/config — public (bouton du panier), quota si connecte."""

    permission_classes = (AllowAny,)

    def get(self, request):
        return Response(services.get_config(request.user, request))


class TryOnCreateView(APIView):
    """POST /api/tryon — 200 si le rendu existe deja, 202 s'il est en cours de generation."""

    throttle_classes = (ScopedRateThrottle,)
    throttle_scope = "tryon"

    def post(self, request):
        serializer = TryOnRequestSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        result, _ = services.request_tryon(
            request.user,
            serializer.validated_data["product_ids"],
            serializer.validated_data["mannequin"],
        )
        payload = services.serialize_result(result, request)
        payload["quota"] = services.user_quota(request.user)
        ready = result.status == result.Status.SUCCEEDED
        return Response(payload, status=status.HTTP_200_OK if ready else status.HTTP_202_ACCEPTED)


class TryOnDetailView(APIView):
    """GET /api/tryon/<id> — etat du rendu (sonde par le mobile), demandeurs uniquement."""

    def get(self, request, pk):
        result = services.get_result_for(request.user, pk)
        return Response(services.serialize_result(result, request))


class TryOnReportView(APIView):
    """POST /api/tryon/<id>/report — signaler une image generee par IA (demandeurs uniquement).
    201 au premier envoi, 200 si le signalement encore ouvert est complete."""

    throttle_classes = (ScopedRateThrottle,)
    throttle_scope = "tryon_report"

    def post(self, request, pk):
        serializer = TryOnReportSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        report, created = services.report_result(request.user, pk, **serializer.validated_data)
        return Response(
            {"reason": report.reason, "comment": report.comment, "reported": True},
            status=status.HTTP_201_CREATED if created else status.HTTP_200_OK,
        )
