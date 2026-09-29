"""Back-office des codes promo et des promotions produit (Module 12). Permission IsAdmin."""
from django.db.models import Count, Q, Sum
from django.shortcuts import get_object_or_404
from django.utils import timezone
from rest_framework import serializers, status
from rest_framework.response import Response

from apps.core.admin_api import AdminAPIView, TabbedListAPIView
from apps.core.pagination import StandardPagination

from . import services
from .models import Coupon, CouponRedemption, Promotion
from .serializers import (
    CouponInputSerializer,
    PromotionInputSerializer,
    coupon_row,
    promotion_row,
    redemption_row,
)

NOT_CANCELLED = ~Q(redemptions__order__status=services.CANCELLED)


def period_tabs(now=None):
    """Onglets communs : actifs, planifies, termines, desactives (calcules a `now`)."""
    now = now or timezone.now()
    started = Q(starts_at__isnull=True) | Q(starts_at__lte=now)
    not_ended = Q(ends_at__isnull=True) | Q(ends_at__gt=now)
    return {
        "all": Q(),
        "active": Q(is_active=True) & started & not_ended,
        "scheduled": Q(is_active=True, starts_at__gt=now),
        "expired": Q(is_active=True, ends_at__lte=now),
        "inactive": Q(is_active=False),
    }


class _CouponRow(serializers.BaseSerializer):
    def to_representation(self, instance):
        return coupon_row(instance)


class _PromotionRow(serializers.BaseSerializer):
    def to_representation(self, instance):
        return promotion_row(instance, self.context.get("request"))


def coupons_queryset():
    return Coupon.objects.annotate(
        uses_count=Count("redemptions", filter=NOT_CANCELLED, distinct=True),
        discount_sum=Sum("redemptions__amount", filter=NOT_CANCELLED),
    )


class AdminCouponListView(TabbedListAPIView):
    """GET /api/admin/coupons (?tab=all|active|scheduled|expired|inactive&q=&type=&sort=
    &export=csv) ; POST cree un code."""

    serializer_class = _CouponRow
    SORTS = {"created_at": "created_at", "code": "code", "ends_at": "ends_at",
             "uses": "uses_count", "value": "value"}
    export_filename = "codes-promo"
    export_fields = (
        ("code", "Code"),
        ("name", "Nom"),
        ("get_type_display", "Type"),
        ("value", "Valeur"),
        ("min_order_amount", "Minimum"),
        ("uses_count", "Utilisations"),
        ("max_uses", "Max"),
        ("max_uses_per_user", "Max par client"),
        ("discount_sum", "Remises accordées"),
        ("starts_at", "Début"),
        ("ends_at", "Fin"),
        (lambda c: c.status_at().label, "Statut"),
        ("is_public", "Public"),
    )

    @property
    def TABS(self):  # noqa: N802 — attendu par TabbedListAPIView, calcule a la requete
        return period_tabs()

    def base_queryset(self):
        queryset = coupons_queryset()
        params = self.request.query_params
        if params.get("type") in Coupon.Type.values:
            queryset = queryset.filter(type=params["type"])
        q = (params.get("q") or "").strip()
        if q:
            queryset = queryset.filter(
                Q(code__icontains=q) | Q(name__icontains=q) | Q(description__icontains=q)
            )
        return queryset

    def post(self, request):
        serializer = CouponInputSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        coupon = services.create_coupon(request.user, serializer.validated_data, request=request)
        return Response(coupon_detail(coupon), status=status.HTTP_201_CREATED)


def coupon_detail(coupon):
    coupon = coupons_queryset().get(pk=coupon.pk)
    recent = coupon.redemptions.select_related("order", "user")[:10]
    return {
        **coupon_row(coupon),
        "stats": services.coupon_stats(coupon),
        "recent_redemptions": [redemption_row(r) for r in recent],
    }


class AdminCouponDetailView(AdminAPIView):
    """GET / PATCH / DELETE /api/admin/coupons/<id> (GET : statistiques d'utilisation)."""

    def get(self, request, pk):
        return Response(coupon_detail(get_object_or_404(Coupon, pk=pk)))

    def patch(self, request, pk):
        coupon = get_object_or_404(Coupon, pk=pk)
        serializer = CouponInputSerializer(coupon, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        services.update_coupon(coupon, request.user, serializer.validated_data, request=request)
        return Response(coupon_detail(coupon))

    def delete(self, request, pk):
        services.delete_coupon(get_object_or_404(Coupon, pk=pk), request.user, request=request)
        return Response(status=status.HTTP_204_NO_CONTENT)


class AdminCouponRedemptionListView(AdminAPIView):
    """GET /api/admin/coupons/<id>/redemptions (pagine) — historique des utilisations."""

    def get(self, request, pk):
        coupon = get_object_or_404(Coupon, pk=pk)
        queryset = CouponRedemption.objects.filter(coupon=coupon).select_related("order", "user")
        paginator = StandardPagination()
        page = paginator.paginate_queryset(queryset, request, view=self)
        return paginator.get_paginated_response([redemption_row(r) for r in page])


def promotions_queryset():
    return Promotion.objects.annotate(product_count=Count("items"))


class AdminPromotionListView(TabbedListAPIView):
    """GET /api/admin/promotions (?tab=all|active|scheduled|expired|inactive&q=&sort=
    &export=csv) ; POST cree une promotion (appliquee aussitot si elle a commence)."""

    serializer_class = _PromotionRow
    default_sort = "-starts_at"
    SORTS = {"starts_at": "starts_at", "ends_at": "ends_at", "name": "name",
             "value": "value", "created_at": "created_at", "products": "product_count"}
    export_filename = "promotions"
    export_fields = (
        ("name", "Nom"),
        ("get_discount_type_display", "Type"),
        ("value", "Valeur"),
        ("product_count", "Produits"),
        ("starts_at", "Début"),
        ("ends_at", "Fin"),
        (lambda p: p.status_at().label, "Statut"),
    )

    @property
    def TABS(self):  # noqa: N802
        return period_tabs()

    def base_queryset(self):
        queryset = promotions_queryset()
        q = (self.request.query_params.get("q") or "").strip()
        if q:
            queryset = queryset.filter(
                Q(name__icontains=q) | Q(description__icontains=q)
                | Q(items__product__name__icontains=q)
            ).distinct()
        return queryset

    def post(self, request):
        serializer = PromotionInputSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = dict(serializer.validated_data)
        products = data.pop("products")
        data.pop("product_ids", None)
        promotion = services.save_promotion(request.user, data, products, request=request)
        return Response(promotion_row(promotion, request, with_items=True),
                        status=status.HTTP_201_CREATED)


class AdminPromotionDetailView(AdminAPIView):
    """GET / PATCH / DELETE /api/admin/promotions/<id> (les prix d'origine sont restaures
    a la suppression)."""

    def get(self, request, pk):
        return Response(promotion_row(get_object_or_404(Promotion, pk=pk), request,
                                      with_items=True))

    def patch(self, request, pk):
        promotion = get_object_or_404(Promotion, pk=pk)
        serializer = PromotionInputSerializer(promotion, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        data = dict(serializer.validated_data)
        products = data.pop("products", None)
        data.pop("product_ids", None)
        promotion = services.save_promotion(
            request.user, data, products, instance=promotion, request=request
        )
        promotion.refresh_from_db()
        return Response(promotion_row(promotion, request, with_items=True))

    def delete(self, request, pk):
        services.delete_promotion(get_object_or_404(Promotion, pk=pk), request.user,
                                  request=request)
        return Response(status=status.HTTP_204_NO_CONTENT)
