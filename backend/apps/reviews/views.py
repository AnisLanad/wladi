"""Avis produits cote client (Module 11)."""
from django.db.models import Q
from django.shortcuts import get_object_or_404
from rest_framework import generics, serializers, status
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.catalog.models import Product
from apps.core.pagination import StandardPagination

from . import services
from .models import Review
from .serializers import SORTS, ReviewQuerySerializer, ReviewWriteSerializer, review_data


def _product(product_id):
    return get_object_or_404(Product.objects.published(), pk=product_id)


class _ReviewRowSerializer(serializers.BaseSerializer):
    def to_representation(self, instance):
        return review_data(instance, self.context.get("request"))


class ProductReviewListView(generics.ListAPIView):
    """GET /api/products/<id>/reviews (?sort=newest|oldest|rating_desc|rating_asc
    &rating=1..5&with_photos=true&page=&limit=) — avis approuves, `meta.summary`
    (moyenne + repartition), `meta.mine` (avis du client connecte, tout statut) et
    `meta.can_review`.
    POST /api/products/<id>/reviews — multipart ou JSON (`rating`, `title`,
    `comment`, `order_id?`, `images[]`), reserve aux clients ayant recu le produit."""

    serializer_class = _ReviewRowSerializer
    pagination_class = StandardPagination
    filter_backends = ()

    def get_permissions(self):
        if self.request.method == "GET":
            return [AllowAny()]
        return [IsAuthenticated()]

    def get_queryset(self):
        params = ReviewQuerySerializer(data=self.request.query_params)
        params.is_valid(raise_exception=True)
        query = params.validated_data
        queryset = Review.objects.filter(
            product=self.product, status=Review.Status.APPROVED
        ).select_related("user")
        if query.get("rating"):
            queryset = queryset.filter(rating=query["rating"])
        if query["with_photos"]:
            queryset = queryset.exclude(Q(images=[]) | Q(images__isnull=True))
        return queryset.order_by(*SORTS[query["sort"]])

    def list(self, request, *args, **kwargs):
        self.product = _product(kwargs["product_id"])
        response = super().list(request, *args, **kwargs)
        user = request.user
        mine = (
            Review.objects.filter(user=user, product=self.product).select_related("user").first()
            if user.is_authenticated else None
        )
        response.data["meta"].update({
            "summary": services.rating_summary(self.product),
            "mine": review_data(mine, request, owner=True) if mine else None,
            "can_review": mine is None and services.can_review(user, self.product),
        })
        return response

    def post(self, request, product_id):
        product = _product(product_id)
        serializer = ReviewWriteSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        review = services.create_review(
            request.user, product, data, images=data.get("images") or ()
        )
        return Response(
            review_data(review, request, owner=True), status=status.HTTP_201_CREATED
        )


class ReviewDetailView(APIView):
    """PATCH / DELETE /api/reviews/<id> — avis du client connecte uniquement."""

    def _review(self, request, pk):
        return get_object_or_404(
            Review.objects.select_related("user", "product"), pk=pk, user=request.user
        )

    def get(self, request, pk):
        return Response(review_data(self._review(request, pk), request, owner=True))

    def patch(self, request, pk):
        review = self._review(request, pk)
        serializer = ReviewWriteSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        review = services.update_review(
            review, data, images=data.get("images"), remove_images=data.get("remove_images", False)
        )
        return Response(review_data(review, request, owner=True))

    def delete(self, request, pk):
        services.delete_review(self._review(request, pk))
        return Response(status=status.HTTP_204_NO_CONTENT)
