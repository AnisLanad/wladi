"""Tests de `GET /api/health` et de la protection par defaut des vues."""
import pytest
from rest_framework import status


@pytest.mark.django_db
def test_health_ok_sans_authentification(api_client):
    response = api_client.get("/api/health")

    assert response.status_code == status.HTTP_200_OK
    assert response.json() == {"status": "ok", "db": "up"}


def test_health_renvoie_503_si_la_base_est_injoignable(api_client, monkeypatch):
    from django.db import connection

    def cursor_en_panne(*args, **kwargs):
        raise Exception("connexion refusee")

    monkeypatch.setattr(connection, "cursor", cursor_en_panne)

    response = api_client.get("/api/health")

    assert response.status_code == status.HTTP_503_SERVICE_UNAVAILABLE
    assert response.json() == {"status": "error", "db": "down"}


@pytest.mark.urls("tests.urls_protected")
@pytest.mark.django_db
def test_vue_sans_permission_explicite_refuse_sans_token(api_client):
    response = api_client.get("/api/protected-ping")

    assert response.status_code == status.HTTP_401_UNAUTHORIZED
    assert response.json()["error"]["code"] == "UNAUTHENTICATED"


@pytest.mark.urls("tests.urls_protected")
@pytest.mark.django_db
def test_vue_sans_permission_explicite_accepte_avec_jwt(auth_client):
    response = auth_client.get("/api/protected-ping")

    assert response.status_code == status.HTTP_200_OK
    assert response.json() == {"ping": "pong"}
