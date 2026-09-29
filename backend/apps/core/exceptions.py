"""Format d'erreur unique de l'API : { error: { code, message, details? } }."""
import logging

from django.core.exceptions import PermissionDenied
from django.db import IntegrityError
from django.http import Http404
from rest_framework import status
from rest_framework.exceptions import APIException, Throttled, ValidationError
from rest_framework.response import Response
from rest_framework.views import exception_handler as drf_exception_handler

logger = logging.getLogger(__name__)

# Codes metier exposes au client, par statut HTTP.
STATUS_CODES = {
    status.HTTP_400_BAD_REQUEST: "VALIDATION_ERROR",
    status.HTTP_401_UNAUTHORIZED: "UNAUTHENTICATED",
    status.HTTP_403_FORBIDDEN: "FORBIDDEN",
    status.HTTP_404_NOT_FOUND: "NOT_FOUND",
    status.HTTP_405_METHOD_NOT_ALLOWED: "METHOD_NOT_ALLOWED",
    status.HTTP_409_CONFLICT: "CONFLICT",
    status.HTTP_422_UNPROCESSABLE_ENTITY: "BUSINESS_RULE_ERROR",
    status.HTTP_429_TOO_MANY_REQUESTS: "TOO_MANY_REQUESTS",
    status.HTTP_500_INTERNAL_SERVER_ERROR: "INTERNAL_ERROR",
}


class BusinessError(APIException):
    """Regle metier violee -> 422."""

    status_code = status.HTTP_422_UNPROCESSABLE_ENTITY
    default_detail = "Regle metier non respectee."
    default_code = "BUSINESS_RULE_ERROR"


class ConflictError(APIException):
    """Ressource en conflit (doublon) -> 409."""

    status_code = status.HTTP_409_CONFLICT
    default_detail = "Ressource deja existante."
    default_code = "CONFLICT"


class ApiError(APIException):
    """Erreur portant un code metier precis (ex. `INVALID_CREDENTIALS`).

    `error_code` remplace le code standard deduit du statut HTTP.
    """

    def __init__(self, message, *, status_code, error_code, details=None):
        super().__init__(detail=message)
        self.status_code = status_code
        self.error_code = error_code
        self.details = details


def error_response(code, message, status_code, details=None):
    body = {"error": {"code": code, "message": message}}
    if details:
        body["error"]["details"] = details
    return Response(body, status=status_code)


def api_exception_handler(exc, context):
    if isinstance(exc, IntegrityError):
        exc = ConflictError()
    if isinstance(exc, Http404):
        exc = APIException(detail="Ressource introuvable.")
        exc.status_code = status.HTTP_404_NOT_FOUND
    if isinstance(exc, PermissionDenied):
        exc = APIException(detail="Acces interdit.")
        exc.status_code = status.HTTP_403_FORBIDDEN

    response = drf_exception_handler(exc, context)

    if response is None:
        logger.exception("Erreur inattendue", exc_info=exc)
        return error_response(
            "INTERNAL_ERROR",
            "Une erreur inattendue est survenue.",
            status.HTTP_500_INTERNAL_SERVER_ERROR,
        )

    # On privilegie toujours le code standardise par statut HTTP (STATUS_CODES)
    # plutot que le `default_code` natif de DRF (ex: "not_authenticated",
    # "throttled"), afin que le contrat d'erreur reste homogene quel que soit
    # le type d'exception leve. Seule exception : `ApiError.error_code`.
    code = getattr(exc, "error_code", None) or STATUS_CODES.get(response.status_code)
    if not code:
        code = getattr(exc, "default_code", None) or "ERROR"
    code = str(code).upper()

    if isinstance(exc, ValidationError):
        return error_response(
            "VALIDATION_ERROR",
            "Les donnees envoyees sont invalides.",
            response.status_code,
            details=response.data,
        )

    if isinstance(exc, Throttled):
        wait = f" dans {int(exc.wait)} s" if exc.wait else " plus tard"
        return error_response(code, f"Trop de tentatives. Réessayez{wait}.", response.status_code)

    detail = response.data.get("detail") if isinstance(response.data, dict) else None
    if detail is not None:
        return error_response(
            code, str(detail), response.status_code, details=getattr(exc, "details", None)
        )

    return error_response(
        code,
        STATUS_CODES.get(response.status_code, "Erreur"),
        response.status_code,
        details=response.data,
    )
