"""Moderation des avis produits (Module 11). Permission IsAdmin."""
import uuid

from django.db.models import Q
from django.shortcuts import get_object_or_404
from rest_framework import serializers, status
from rest_framework.response import Response

from apps.core.admin_api import AdminAPIView, TabbedListAPIView

from . import services
from .models import Review
from .serializers import RejectReviewSerializer, admin_review_row

REVIEW_TABS = {
    "all": Q(),
    "pending": Q(status=Review.Status.PENDING),
    "approved": Q(status=Review.Status.APPROVED),
    "rejected": Q(status=Review.Status.REJECTED),
}


def reviews_queryset():
    return Review.objects.select_related(
        "product", "user", "order", "moderated_by"
    ).prefetch_related("product__images")


class _RowSerializer(serializers.BaseSerializer):
    def to_representation(self, instance):
        return admin_review_row(instance, self.context.get("request"))


class AdminReviewListView(TabbedListAPIView):
    """GET /api/admin/reviews (?tab=all|pending|approved|rejected&q=&rating=&product=
    &sort=&export=csv)"""

    serializer_class = _RowSerializer
    TABS = REVIEW_TABS
    SORTS = {
        "created_at": "created_at", "rating": "rating", "product": "product__name",
        "customer": "user__last_name", "status": "status",
    }
    export_filename = "avis"
    export_fields = (
        ("created_at", "Date"),
        ("product.name", "Produit"),
        (lambda r: " ".join(p for p in (r.user.first_name, r.user.last_name) if p), "Client"),
        ("user.email", "Email"),
        (lambda r: r.order.number if r.order_id else "", "Commande"),
        ("rating", "Note"),
        ("title", "Titre"),
        ("comment", "Commentaire"),
        ("get_status_display", "Statut"),
        ("rejection_reason", "Motif du refus"),
        ("moderated_at", "Modéré le"),
    )

    def base_queryset(self):
        queryset = reviews_queryset()
        params = self.request.query_params
        if params.get("rating", "") in {"1", "2", "3", "4", "5"}:
            queryset = queryset.filter(rating=int(params["rating"]))
        if params.get("product"):
            queryset = (
                queryset.filter(product_id=params["product"]) if _is_uuid(params["product"])
                else queryset.none()
            )
        q = (params.get("q") or "").strip()
        if q:
            queryset = queryset.filter(
                Q(product__name__icontains=q) | Q(user__email__icontains=q)
                | Q(user__first_name__icontains=q) | Q(user__last_name__icontains=q)
                | Q(title__icontains=q) | Q(comment__icontains=q)
                | Q(order__number__icontains=q)
            )
        return queryset


def _is_uuid(value):
    try:
        uuid.UUID(str(value))
    except ValueError:
        return False
    return True


def _review(pk):
    return get_object_or_404(reviews_queryset(), pk=pk)


class AdminReviewDetailView(AdminAPIView):
    """GET / DELETE /api/admin/reviews/<id>"""

    def get(self, request, pk):
        return Response(admin_review_row(_review(pk), request))

    def delete(self, request, pk):
        services.delete_review(_review(pk), actor=request.user, request=request)
        return Response(status=status.HTTP_204_NO_CONTENT)


class AdminReviewApproveView(AdminAPIView):
    """POST /api/admin/reviews/<id>/approve"""

    def post(self, request, pk):
        services.moderate(
            _review(pk), Review.Status.APPROVED, actor=request.user, request=request
        )
        return Response(admin_review_row(_review(pk), request))


class AdminReviewRejectView(AdminAPIView):
    """POST /api/admin/reviews/<id>/reject { reason? }"""

    def post(self, request, pk):
        serializer = RejectReviewSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.moderate(
            _review(pk), Review.Status.REJECTED, actor=request.user,
            reason=serializer.validated_data["reason"].strip(), request=request,
        )
        return Response(admin_review_row(_review(pk), request))
