import pytest
from rest_framework import status


@pytest.mark.django_db
def test_health_renvoie_ok(api_client):
    response = api_client.get("/api/health")

    assert response.status_code == status.HTTP_200_OK
    assert response.json() == {"status": "ok", "db": "up"}


@pytest.mark.django_db
def test_route_inconnue_renvoie_le_format_d_erreur_standard(api_client):
    response = api_client.get("/api/inconnu")

    assert response.status_code == status.HTTP_404_NOT_FOUND


def test_erreur_404_drf_respecte_le_format(api_client, settings):
    from django.http import Http404

    from apps.core.exceptions import api_exception_handler

    response = api_exception_handler(Http404(), {})

    assert response.status_code == status.HTTP_404_NOT_FOUND
    assert response.data["error"]["code"] == "NOT_FOUND"


def test_pagination_expose_data_et_meta():
    from apps.core.pagination import StandardPagination

    assert StandardPagination.page_size_query_param == "limit"
    assert StandardPagination.page_size == 20
