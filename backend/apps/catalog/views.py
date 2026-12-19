"""Endpoints publics du catalogue (accessibles sans compte : mode invite)."""
from django.db.models import Prefetch
from django.shortcuts import get_object_or_404
from rest_framework import generics, status
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.core.exceptions import ApiError
from apps.favorites.services import favorite_product_ids
from apps.kids.services import recommended_products

from . import services
from .filters import filter_products
from .models import Brand, Category, Product, PromoStrip
from .serializers import (
    BannerSerializer,
    BrandSerializer,
    CategoryRefSerializer,
    CategoryTreeSerializer,
    ProductDetailSerializer,
    ProductListSerializer,
    ProductQuerySerializer,
    PromoStripSerializer,
)

SUGGESTION_LIMIT = 8


def published_products():
    return Product.objects.published().select_related(
        "category", "category__parent", "brand"
    ).prefetch_related("images")


def public_context(request):
    """Contexte des serializers publics : URL absolues + favoris de l'utilisateur."""
    return {"request": request, "favorite_ids": favorite_product_ids(request.user)}


def active_promo_strip():
    return PromoStrip.objects.filter(is_active=True).first()


class PublicMixin:
    # Pas d'auth requise ; un Bearer valide identifie l'utilisateur (`is_favorite`).
    permission_classes = (AllowAny,)
    filter_backends = ()

    def get_serializer_context(self):
        return public_context(self.request)


class ProductListView(PublicMixin, generics.ListAPIView):
    """GET /api/products — produits publies, filtres, tri, recherche (`?q=`)."""

    serializer_class = ProductListSerializer

    def query_params(self):
        serializer = ProductQuerySerializer(data=self.request.query_params)
        serializer.is_valid(raise_exception=True)
        return serializer.validated_data

    def base_queryset(self):
        return published_products()

    def get_queryset(self):
        return filter_products(self.base_queryset(), self.query_params())


class CategoryProductListView(ProductListView):
    """GET /api/categories/<slug>/products — memes filtres que /api/products."""

    def base_queryset(self):
        category = get_object_or_404(Category, slug=self.kwargs["slug"], is_active=True)
        return published_products().filter(
            category_id__in=services.category_and_descendants(category)
        )


class ProductFiltersView(PublicMixin, APIView):
    """GET /api/products/filters?category=&q= — facettes du tiroir Filtres."""

    def get(self, request):
        serializer = ProductQuerySerializer(data=request.query_params)
        serializer.is_valid(raise_exception=True)
        params = {k: serializer.validated_data.get(k) for k in ("category", "q")}
        queryset = filter_products(Product.objects.published(), params)
        return Response(services.facets(Product.objects.filter(pk__in=queryset.values("pk"))))


class ProductDetailView(PublicMixin, APIView):
    """GET /api/products/<slug> — detail + images, attributs, variantes, similaires."""

    def get(self, request, slug):
        product = get_object_or_404(
            published_products().prefetch_related("attributes", "variants"), slug=slug
        )
        return Response(
            ProductDetailSerializer(product, context=public_context(request)).data
        )


class CategoryTreeView(PublicMixin, APIView):
    """GET /api/categories — arbre a 2 niveaux + bandeau promo de l'ecran Categories."""

    def get(self, request):
        roots = Category.objects.filter(parent__isnull=True, is_active=True).prefetch_related(
            Prefetch("children", queryset=Category.objects.select_related("parent"))
        )
        data = CategoryTreeSerializer(roots, many=True, context={"request": request}).data
        promo = active_promo_strip()
        return Response({
            "data": data,
            "meta": {"total": len(data)},
            "promo_strip": PromoStripSerializer(promo).data if promo else None,
        })


class BrandListView(PublicMixin, APIView):
    """GET /api/brands — marques actives ayant au moins un produit publie."""

    def get(self, request):
        brands = Brand.objects.filter(
            is_active=True, products__status=Product.Status.PUBLISHED
        ).distinct()
        data = BrandSerializer(brands, many=True, context={"request": request}).data
        return Response({"data": data, "meta": {"total": len(data)}})


class SearchSuggestionView(PublicMixin, APIView):
    """GET /api/search?q= — suggestions (produits + categories) de l'ecran Recherche."""

    def get(self, request):
        q = request.query_params.get("q", "").strip()[:100]
        if not q:
            return Response({"products": [], "categories": []})
        products = filter_products(published_products(), {"q": q})[:SUGGESTION_LIMIT]
        categories = Category.objects.filter(is_active=True, name__icontains=q).select_related(
            "parent"
        )[:5]
        context = public_context(request)
        return Response({
            "products": ProductListSerializer(products, many=True, context=context).data,
            "categories": CategoryRefSerializer(categories, many=True, context=context).data,
        })


class ImageSearchView(PublicMixin, APIView):
    """POST /api/search/image — phase 2 (prestataire a choisir)."""

    def post(self, request):
        raise ApiError(
            "La recherche par image sera bientôt disponible.",
            status_code=status.HTTP_501_NOT_IMPLEMENTED,
            error_code="NOT_IMPLEMENTED",
        )


class HomeView(PublicMixin, APIView):
    """GET /api/home?tab=all|<slug categorie racine>

    Le flux « Discover » se charge ensuite via `GET /api/products?category=<tab>&sort=popular`.
    """

    def get(self, request):
        tab = request.query_params.get("tab", "all")
        payload = services.home_payload(tab)
        context = public_context(request)

        def products(items):
            return ProductListSerializer(items, many=True, context=context).data

        promo = active_promo_strip()
        return Response({
            "tabs": [{"slug": "all", "name": "Tout"}]
            + [{"slug": c.slug, "name": c.name} for c in payload["tabs"]],
            "banners": BannerSerializer(payload["banners"], many=True, context=context).data,
            "promo_strip": PromoStripSerializer(promo).data if promo else None,
            "categories": CategoryRefSerializer(
                payload["categories"].select_related("parent"), many=True, context=context
            ).data,
            "new_products": products(payload["new_products"]),
            "daily_deals": products(payload["daily_deals"]),
            "best_sellers": products(payload["best_sellers"]),
            # Module 14 : selection d'apres les enfants / centres d'interet du parent connecte
            # (absente pour un invite ou un profil vide).
            "for_you": self._for_you(request, tab, products),
        })

    @staticmethod
    def _for_you(request, tab, products):
        if tab and tab != "all":
            return None
        items = recommended_products(request.user)
        return products(items) if items else None

