"""Checkout et commandes cote client (Module 7) ; « Mes achats », suivi et reorder (Module 8)."""
from django.db.models import Count, Q
from django.http import FileResponse, Http404
from django.shortcuts import get_object_or_404
from rest_framework import status
from rest_framework.parsers import FormParser, MultiPartParser
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.core.pagination import StandardPagination

from . import services
from .models import Order, OrderStatus
from .serializers import (
    CheckoutSerializer,
    CustomerCancelSerializer,
    PlaceOrderSerializer,
    ReceiptUploadSerializer,
    checkout_payload,
    latest_receipt,
    order_detail_data,
    order_summary_data,
    orders_queryset,
    payment_payload,
)


def get_order(request, pk):
    return get_object_or_404(orders_queryset(), pk=pk, user=request.user)


def order_response(request, pk, status_code=status.HTTP_200_OK):
    return Response(order_detail_data(get_order(request, pk), request), status=status_code)


class PaymentMethodsView(APIView):
    """GET /api/payment-methods — moyens actifs + coordonnees de virement (public)."""

    permission_classes = (AllowAny,)

    def get(self, request):
        return Response(payment_payload())


class CheckoutPreviewView(APIView):
    """POST /api/orders/preview — recap recalcule (totaux, livraison, paiement)."""

    def post(self, request):
        serializer = CheckoutSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        checkout = services.build_checkout(request.user, serializer.validated_data)
        return Response(checkout_payload(checkout, request))


class OrderCreateView(APIView):
    """GET /api/orders (« Mes achats » : ?tab=in_progress|completed|cancelled, ?status=)
    et POST /api/orders (cree la commande a partir du panier)."""

    def get(self, request):
        base = Order.objects.filter(user=request.user)
        queryset = base.prefetch_related("items").order_by("-created_at")
        tab = request.query_params.get("tab")
        if tab in services.CUSTOMER_TABS:
            queryset = queryset.filter(status__in=services.CUSTOMER_TABS[tab])
        status_param = request.query_params.get("status")
        if status_param in OrderStatus.values:
            queryset = queryset.filter(status=status_param)
        paginator = StandardPagination()
        page = paginator.paginate_queryset(queryset, request, view=self)
        response = paginator.get_paginated_response(
            [order_summary_data(order, request) for order in page]
        )
        response.data["meta"]["counts"] = base.aggregate(**{
            name: Count("pk", filter=Q(status__in=statuses))
            for name, statuses in services.CUSTOMER_TABS.items()
        })
        return response

    def post(self, request):
        serializer = PlaceOrderSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        order = services.place_order(request.user, serializer.validated_data, request=request)
        return order_response(request, order.pk, status.HTTP_201_CREATED)


class OrderDetailView(APIView):
    """GET /api/orders/<id> (404 si la commande n'est pas au client)."""

    def get(self, request, pk):
        return order_response(request, pk)


class OrderCancelView(APIView):
    """POST /api/orders/<id>/cancel { reason, note } — `received|confirmed` uniquement."""

    def post(self, request, pk):
        order = get_order(request, pk)
        serializer = CustomerCancelSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.cancel_order(
            order, **serializer.validated_data, actor=request.user, by_customer=True
        )
        return order_response(request, pk)


class OrderReceiptView(APIView):
    """POST /api/orders/<id>/receipt (multipart `file` : JPG / PNG / WebP / PDF <= 5 Mo)."""

    parser_classes = (MultiPartParser, FormParser)

    def post(self, request, pk):
        order = get_order(request, pk)
        serializer = ReceiptUploadSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.submit_receipt(order, serializer.validated_data["file"])
        return order_response(request, pk, status.HTTP_201_CREATED)


def receipt_file_response(receipt):
    try:
        handle = receipt.file.open("rb")
    except FileNotFoundError as exc:
        raise Http404 from exc
    response = FileResponse(handle, content_type=receipt.content_type or None)
    extension = receipt.file.name.rsplit(".", 1)[-1]
    response["Content-Disposition"] = f'inline; filename="recu-{receipt.order.number}.{extension}"'
    response["Cache-Control"] = "private, no-store"
    return response


class OrderReceiptFileView(APIView):
    """GET /api/orders/<id>/receipt/file — dernier recu envoye (jamais servi en public)."""

    def get(self, request, pk):
        order = get_object_or_404(Order.objects.prefetch_related("receipts"), pk=pk,
                                  user=request.user)
        receipt = latest_receipt(order)
        if receipt is None:
            raise Http404
        return receipt_file_response(receipt)


class OrderReorderView(APIView):
    """POST /api/orders/<id>/reorder — remet les articles disponibles dans le panier."""

    def post(self, request, pk):
        order = get_order(request, pk)
        result = services.reorder(request.user, order)
        if not result["added"]:
            raise services.business_error(
                "Aucun article de cette commande n'est disponible actuellement.",
                "NOTHING_TO_REORDER", skipped=result["skipped"],
            )
        return Response(result)
