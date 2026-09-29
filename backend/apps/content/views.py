"""Endpoints publics : pages de contenu et formulaire « Nous contacter »."""
from rest_framework import status
from rest_framework.decorators import api_view, permission_classes, throttle_classes
from rest_framework.permissions import AllowAny
from rest_framework.response import Response

from apps.accounts.views import public_endpoint

from . import services
from .models import Page
from .serializers import (
    LANGUAGES,
    ContactSerializer,
    PublicPageListSerializer,
    PublicPageSerializer,
)
from .throttles import ContactThrottle


def request_language(request):
    """`?lang=fr|en`, sinon l'en-tete Accept-Language, sinon le francais."""
    lang = (request.query_params.get("lang") or "").lower()[:2]
    if lang not in LANGUAGES:
        lang = request.META.get("HTTP_ACCEPT_LANGUAGE", "").lower()[:2]
    return lang if lang in LANGUAGES else "fr"


@api_view(["GET"])
@public_endpoint()
def page_list(request):
    """GET /api/content — pages publiees (menu Aide de l'app)."""
    pages = Page.objects.filter(is_published=True)
    data = PublicPageListSerializer(
        pages, many=True, context={"language": request_language(request)}
    ).data
    return Response({"data": data, "meta": {"page": 1, "limit": len(data), "total": len(data)}})


@api_view(["GET"])
@public_endpoint()
def page_detail(request, slug):
    """GET /api/content/<slug>?lang= — CGU, confidentialite, FAQ, a propos..."""
    page = services.published_page(slug)
    return Response(
        PublicPageSerializer(page, context={"language": request_language(request)}).data
    )


@api_view(["POST"])
@permission_classes([AllowAny])
@throttle_classes([ContactThrottle])
def contact(request):
    """POST /api/support/contact — client connecte ou invite (nom + email requis)."""
    serializer = ContactSerializer(data=request.data, context={"user": request.user})
    serializer.is_valid(raise_exception=True)
    ticket = services.create_ticket(request.user, serializer.validated_data)
    return Response(
        {"id": ticket.pk, "message": "Message envoyé. Nous vous répondrons rapidement."},
        status=status.HTTP_201_CREATED,
    )
