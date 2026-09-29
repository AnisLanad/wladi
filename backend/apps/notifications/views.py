"""Endpoints client : appareils (jetons FCM) et boite de reception."""
from rest_framework import generics, status
from rest_framework.decorators import api_view
from rest_framework.response import Response

from . import services
from .serializers import DeviceSerializer, NotificationSerializer


@api_view(["POST"])
def register_device(request):
    """POST /api/devices {token, platform} — appele a chaque demarrage / rafraichissement."""
    serializer = DeviceSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    device = services.register_device(request.user, **serializer.validated_data)
    return Response(
        {"token": device.token, "platform": device.platform}, status=status.HTTP_201_CREATED
    )


@api_view(["DELETE"])
def unregister_device(request, token):
    """DELETE /api/devices/<token> — a la deconnexion (idempotent)."""
    services.unregister_device(request.user, token)
    return Response(status=status.HTTP_204_NO_CONTENT)


class NotificationListView(generics.ListAPIView):
    """GET /api/notifications (?unread=true) — `meta.unread`."""

    serializer_class = NotificationSerializer
    filter_backends = ()

    def get_queryset(self):
        queryset = services.inbox(self.request.user)
        if self.request.query_params.get("unread") in {"1", "true"}:
            queryset = queryset.filter(read_at__isnull=True)
        return queryset

    def list(self, request, *args, **kwargs):
        response = super().list(request, *args, **kwargs)
        response.data["meta"]["unread"] = services.unread_count(request.user)
        return response


@api_view(["POST"])
def mark_read(request, pk):
    """POST /api/notifications/<id>/read"""
    return Response(NotificationSerializer(services.mark_read(request.user, pk)).data)


@api_view(["POST"])
def mark_all_read(request):
    """POST /api/notifications/read-all"""
    return Response({"updated": services.mark_all_read(request.user)})


@api_view(["GET"])
def unread_count(request):
    """GET /api/notifications/unread-count (badge de la cloche)."""
    return Response({"unread": services.unread_count(request.user)})
