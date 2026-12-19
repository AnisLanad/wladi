from rest_framework.parsers import FormParser, MultiPartParser
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.throttling import ScopedRateThrottle
from rest_framework.views import APIView

from apps.catalog.serializers import CategoryRefSerializer, ProductListSerializer
from apps.catalog.views import public_context

from . import services
from .serializers import ImageSearchSerializer


class ImageSearchConfigView(APIView):
    """GET /api/search/image/config — public (icone de la barre de recherche), quota si
    connecte."""

    permission_classes = (AllowAny,)

    def get(self, request):
        return Response(services.public_config(request.user))


class ImageSearchView(APIView):
    """POST /api/search/image — produits ressemblant a la photo (comptes connectes)."""

    parser_classes = (MultiPartParser, FormParser)
    throttle_classes = (ScopedRateThrottle,)
    throttle_scope = "image_search"

    def post(self, request):
        serializer = ImageSearchSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        outcome = services.search(request.user, serializer.validated_data["image"])
        context = public_context(request)
        best = outcome.products[0] if outcome.products else None
        return Response({
            "data": ProductListSerializer(outcome.products, many=True, context=context).data,
            "meta": {
                "page": 1,
                "limit": services.RESULT_LIMIT,
                "total": len(outcome.products),
                # similar : articles ressemblants ; approximate : rien d'assez ressemblant,
                # les plus proches du catalogue ; none : aucun resultat.
                "match": outcome.match,
                # Categorie du produit le plus ressemblant : lien « Voir plus dans ... ».
                "category": (CategoryRefSerializer(best.category, context=context).data
                             if best is not None else None),
                "quota": outcome.quota,
            },
        })
