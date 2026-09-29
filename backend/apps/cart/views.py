"""Panier (Module 5) : panier serveur des connectes, apercu / fusion du panier invite."""
from django.shortcuts import get_object_or_404
from rest_framework import status
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.catalog.models import Product
from apps.catalog.serializers import ProductListSerializer
from apps.catalog.views import public_context

from . import services
from .models import CartItem
from .serializers import (
    AddItemSerializer,
    CouponCodeSerializer,
    GuestCartSerializer,
    RecommendationQuerySerializer,
    SelectAllSerializer,
    UpdateItemSerializer,
    cart_payload,
)


def cart_response(request, status_code=status.HTTP_200_OK):
    lines, summary = services.read_cart(request.user)
    return Response(cart_payload(lines, summary, request), status=status_code)


class CartView(APIView):
    """GET / PATCH (tout cocher / decocher) / DELETE (vider) /api/cart."""

    def get(self, request):
        return cart_response(request)

    def patch(self, request):
        serializer = SelectAllSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.select_all(request.user, serializer.validated_data["selected"])
        return cart_response(request)

    def delete(self, request):
        services.clear(request.user)
        return Response(status=status.HTTP_204_NO_CONTENT)


class CartItemListView(APIView):
    """POST /api/cart/items — ajout (cumule si la ligne existe deja)."""

    def post(self, request):
        serializer = AddItemSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        product = get_object_or_404(
            Product.objects.published().prefetch_related("variants"), pk=data["product_id"]
        )
        variant = services.resolve_variant(product, data.get("variant_id"), data.get("options"))
        services.add_item(request.user, product, variant, data["quantity"])
        return cart_response(request, status.HTTP_201_CREATED)


class CartItemDetailView(APIView):
    """PATCH / DELETE /api/cart/items/<id> — renvoient le panier mis a jour."""

    def get_item(self, request, item_id):
        return get_object_or_404(
            CartItem.objects.select_related("cart", "product", "variant"),
            pk=item_id,
            cart__user=request.user,
        )

    def patch(self, request, item_id):
        item = self.get_item(request, item_id)
        serializer = UpdateItemSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.update_item(item, **serializer.validated_data)
        return cart_response(request)

    def delete(self, request, item_id):
        services.remove_item(self.get_item(request, item_id))
        return cart_response(request)


class CartMergeView(APIView):
    """POST /api/cart/merge — panier invite repris dans le compte a la connexion."""

    def post(self, request):
        serializer = GuestCartSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.merge(request.user, serializer.validated_data["items"])
        return cart_response(request)


class CartPreviewView(APIView):
    """POST /api/cart/preview — evalue un panier invite (prix, stock, totaux) sans le stocker."""

    permission_classes = (AllowAny,)

    def post(self, request):
        serializer = GuestCartSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        lines, summary = services.preview(serializer.validated_data["items"])
        return Response(cart_payload(lines, summary, request))


class CartRecommendationView(APIView):
    """GET /api/cart/recommendations?product_ids= — « You might also like ».

    Connecte et sans `product_ids` : produits du panier serveur.
    """

    permission_classes = (AllowAny,)

    def get(self, request):
        serializer = RecommendationQuerySerializer(data=request.query_params)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        product_ids = data.get("product_ids")
        if "product_ids" not in request.query_params and request.user.is_authenticated:
            product_ids = list(
                services.get_cart(request.user).items.values_list("product_id", flat=True)
            )
        products = services.recommendations(product_ids or [], limit=data["limit"])
        items = ProductListSerializer(products, many=True, context=public_context(request)).data
        return Response({"data": items, "meta": {"total": len(items)}})


class CartCouponView(APIView):
    """POST / DELETE /api/cart/coupon — code promo du panier (Module 12).

    POST : 422 `INVALID_COUPON | COUPON_NOT_STARTED | COUPON_EXPIRED |
    COUPON_MIN_ORDER_NOT_REACHED | COUPON_USAGE_LIMIT_REACHED | COUPON_ALREADY_USED`.
    """

    def post(self, request):
        serializer = CouponCodeSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.apply_coupon(request.user, serializer.validated_data["code"])
        return cart_response(request)

    def delete(self, request):
        services.remove_coupon(request.user)
        return cart_response(request)
