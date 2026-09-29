"""Promotions publiques (Module 12) : ecran « Offres » de l'app."""
from django.db.models import Count, Q
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.catalog.serializers import ProductListSerializer
from apps.catalog.views import public_context, published_products

from . import services
from .serializers import public_coupon

PREVIEW_PRODUCTS = 10


class PromotionListView(APIView):
    """GET /api/promotions — promotions en cours (avec un apercu de leurs produits) et
    codes promo publics. Liste complete des produits : `GET /api/products?promotion=<id>`.
    """

    permission_classes = (AllowAny,)

    def get(self, request):
        context = public_context(request)
        promotions = services.running_promotions().annotate(
            product_count=Count("items", filter=Q(items__product__status="published"))
        ).filter(product_count__gt=0).order_by("ends_at")
        data = []
        for promotion in promotions:
            products = published_products().filter(promotion_items__promotion=promotion)
            products = products.order_by("-sold_count", "-created_at")[:PREVIEW_PRODUCTS]
            data.append({
                "id": promotion.pk,
                "name": promotion.name,
                "description": promotion.description,
                "discount_type": promotion.discount_type,
                "value": f"{promotion.value:.2f}",
                "label": services.discount_label(promotion),
                "starts_at": promotion.starts_at,
                "ends_at": promotion.ends_at,
                "product_count": promotion.product_count,
                "products": ProductListSerializer(products, many=True, context=context).data,
            })
        coupons = [public_coupon(c) for c in services.public_coupons()]
        return Response({
            "data": data,
            "coupons": coupons,
            "meta": {"total": len(data), "coupons": len(coupons)},
        })
