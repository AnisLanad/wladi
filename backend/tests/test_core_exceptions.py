"""Tests du format d'erreur unique : { error: { code, message, details? } }.

`apps.core.exceptions.api_exception_handler` est teste directement, en
appelant le handler avec l'exception et un contexte vide, ce qui evite de
devoir brancher une vue reelle pour chaque cas.
"""
import pytest
from django.core.exceptions import PermissionDenied as DjangoPermissionDenied
from django.db import IntegrityError
from django.http import Http404
from rest_framework import status
from rest_framework.exceptions import NotAuthenticated, Throttled, ValidationError

from apps.core.exceptions import BusinessError, ConflictError, api_exception_handler


def test_validation_error_renvoie_400_avec_details_par_champ():
    exc = ValidationError({"email": ["Ce champ est requis."]})

    response = api_exception_handler(exc, {})

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert response.data["error"]["code"] == "VALIDATION_ERROR"
    assert response.data["error"]["message"]
    assert response.data["error"]["details"] == {"email": ["Ce champ est requis."]}


def test_not_authenticated_renvoie_401():
    response = api_exception_handler(NotAuthenticated(), {})

    assert response.status_code == status.HTTP_401_UNAUTHORIZED
    assert response.data["error"]["code"] == "UNAUTHENTICATED"


def test_permission_denied_django_renvoie_403():
    response = api_exception_handler(DjangoPermissionDenied(), {})

    assert response.status_code == status.HTTP_403_FORBIDDEN
    assert response.data["error"]["code"] == "FORBIDDEN"


def test_http404_renvoie_404():
    response = api_exception_handler(Http404(), {})

    assert response.status_code == status.HTTP_404_NOT_FOUND
    assert response.data["error"]["code"] == "NOT_FOUND"


def test_business_error_renvoie_422():
    response = api_exception_handler(BusinessError(), {})

    assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    assert response.data["error"]["code"] == "BUSINESS_RULE_ERROR"


def test_conflict_error_renvoie_409():
    response = api_exception_handler(ConflictError(), {})

    assert response.status_code == status.HTTP_409_CONFLICT
    assert response.data["error"]["code"] == "CONFLICT"


def test_integrity_error_est_converti_en_conflit_409():
    response = api_exception_handler(IntegrityError("duplicate key value"), {})

    assert response.status_code == status.HTTP_409_CONFLICT
    assert response.data["error"]["code"] == "CONFLICT"


def test_throttled_renvoie_429():
    response = api_exception_handler(Throttled(wait=12), {})

    assert response.status_code == status.HTTP_429_TOO_MANY_REQUESTS
    assert response.data["error"]["code"] == "TOO_MANY_REQUESTS"


def test_exception_inattendue_renvoie_500_sans_stacktrace():
    response = api_exception_handler(Exception("boom, secret trace"), {})

    assert response.status_code == status.HTTP_500_INTERNAL_SERVER_ERROR
    assert response.data == {
        "error": {
            "code": "INTERNAL_ERROR",
            "message": "Une erreur inattendue est survenue.",
        }
    }
    # Aucune fuite du message d'exception original dans le corps de reponse.
    body_text = str(response.data)
    assert "boom" not in body_text
    assert "secret trace" not in body_text
