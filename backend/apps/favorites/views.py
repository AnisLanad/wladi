"""Favoris de l'utilisateur connecte (Module 4)."""
from django.shortcuts import get_object_or_404
from rest_framework import generics, status
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.catalog.models import Product
from apps.catalog.serializers import ProductListSerializer

from . import services
from .serializers import FavoriteMergeSerializer


class FavoriteListView(generics.ListAPIView):
    """GET /api/favorites — produits favoris pagines (carte produit du catalogue)."""

    serializer_class = ProductListSerializer
    filter_backends = ()

    def get_queryset(self):
        return services.favorite_products(self.request.user)

    def get_serializer_context(self):
        return {
            **super().get_serializer_context(),
            "favorite_ids": services.favorite_product_ids(self.request.user),
        }


class FavoriteIdsView(APIView):
    """GET /api/favorites/ids — set d'identifiants, pour l'etat local du mobile."""

    def get(self, request):
        ids = services.favorite_product_ids(request.user)
        return Response({"product_ids": sorted(str(pk) for pk in ids)})


class FavoriteDetailView(APIView):
    """POST / DELETE /api/favorites/<product_id> — idempotents."""

    def post(self, request, product_id):
        product = get_object_or_404(Product.objects.published(), pk=product_id)
        created = services.add(request.user, product)
        return Response(
            {"product_id": str(product.id), "is_favorite": True},
            status=status.HTTP_201_CREATED if created else status.HTTP_200_OK,
        )

    def delete(self, request, product_id):
        services.remove(request.user, product_id)
        return Response(status=status.HTTP_204_NO_CONTENT)


class FavoriteMergeView(APIView):
    """POST /api/favorites/merge — favoris locaux de l'invite repris dans le compte."""

    def post(self, request):
        serializer = FavoriteMergeSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        ids = services.merge(request.user, serializer.validated_data["product_ids"])
        return Response({"product_ids": sorted(str(pk) for pk in ids)})
