"""Back-office : pages de contenu et messages de support (montes sous /api/admin/)."""
from django.shortcuts import get_object_or_404
from rest_framework import status
from rest_framework.response import Response

from apps.core.admin_api import AdminAPIView, AdminListAPIView

from . import services
from .models import Page, SupportTicket
from .serializers import (
    AdminPageSerializer,
    AdminSupportTicketSerializer,
    AdminSupportTicketUpdateSerializer,
)


class PageListView(AdminListAPIView):
    """GET / POST /api/admin/pages (?q=&sort=&is_published=)."""

    serializer_class = AdminPageSerializer
    queryset = Page.objects.all()
    filterset_fields = ("is_published", "is_system")
    search_fields = ("slug", "title_fr", "title_en")
    ordering_fields = ("position", "slug", "title_fr", "updated_at")
    ordering = ("position", "slug")

    def post(self, request):
        serializer = AdminPageSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        page = services.create_page(request.user, serializer.validated_data, request=request)
        return Response(AdminPageSerializer(page).data, status=status.HTTP_201_CREATED)


class PageDetailView(AdminAPIView):
    """GET / PATCH / DELETE /api/admin/pages/<id> (pages systeme non supprimables)."""

    def get(self, request, pk):
        return Response(AdminPageSerializer(get_object_or_404(Page, pk=pk)).data)

    def patch(self, request, pk):
        page = get_object_or_404(Page, pk=pk)
        serializer = AdminPageSerializer(page, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        page = services.update_page(request.user, page, serializer.validated_data, request=request)
        return Response(AdminPageSerializer(page).data)

    def delete(self, request, pk):
        services.delete_page(request.user, get_object_or_404(Page, pk=pk), request=request)
        return Response(status=status.HTTP_204_NO_CONTENT)


class SupportTicketListView(AdminListAPIView):
    """GET /api/admin/support (?status=open|resolved&q=&sort=&export=csv) — `meta.counts`."""

    serializer_class = AdminSupportTicketSerializer
    queryset = SupportTicket.objects.select_related("resolved_by")
    filterset_fields = ("status", "subject")
    search_fields = ("name", "email", "phone", "order_number", "message")
    ordering_fields = ("created_at", "status", "name")
    ordering = ("-created_at",)
    export_filename = "support"
    export_fields = (
        ("created_at", "Date"),
        ("name", "Nom"),
        ("email", "Email"),
        ("phone", "Téléphone"),
        ("subject", "Sujet"),
        ("order_number", "Commande"),
        ("message", "Message"),
        ("status", "Statut"),
    )

    def list(self, request, *args, **kwargs):
        response = super().list(request, *args, **kwargs)
        # L'export CSV renvoie une reponse en streaming (sans `data`).
        data = getattr(response, "data", None)
        if isinstance(data, dict) and "meta" in data:
            data["meta"]["counts"] = {
                value: SupportTicket.objects.filter(status=value).count()
                for value in SupportTicket.Status.values
            }
        return response


class SupportTicketDetailView(AdminAPIView):
    """GET / PATCH /api/admin/support/<id> (statut ouvert / traite, note interne)."""

    def get(self, request, pk):
        return Response(AdminSupportTicketSerializer(get_object_or_404(SupportTicket, pk=pk)).data)

    def patch(self, request, pk):
        ticket = get_object_or_404(SupportTicket, pk=pk)
        serializer = AdminSupportTicketUpdateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        ticket = services.update_ticket(
            request.user, ticket, serializer.validated_data, request=request
        )
        return Response(AdminSupportTicketSerializer(ticket).data)
