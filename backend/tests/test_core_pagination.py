"""Tests de `StandardPagination` : { data, meta: { page, limit, total } }."""
from rest_framework.request import Request
from rest_framework.test import APIRequestFactory

from apps.core.pagination import StandardPagination


def _paginate(query_params, dataset=None):
    dataset = dataset if dataset is not None else list(range(1, 51))
    factory = APIRequestFactory()
    django_request = factory.get("/api/fake", query_params)
    request = Request(django_request)
    paginator = StandardPagination()
    page = paginator.paginate_queryset(dataset, request)
    return paginator.get_paginated_response(page)


def test_pagination_valeurs_par_defaut():
    response = _paginate({})

    assert response.data["meta"] == {"page": 1, "limit": 20, "total": 50}
    assert len(response.data["data"]) == 20
    assert response.data["data"] == list(range(1, 21))


def test_pagination_respecte_page_et_limit():
    response = _paginate({"page": "2", "limit": "5"})

    assert response.data["meta"] == {"page": 2, "limit": 5, "total": 50}
    assert response.data["data"] == list(range(6, 11))


def test_pagination_limit_plafonnee_a_100():
    response = _paginate({"limit": "500"}, dataset=list(range(1, 201)))

    assert response.data["meta"]["limit"] == 100
    assert len(response.data["data"]) == 100


def test_pagination_total_reflete_la_taille_du_dataset():
    response = _paginate({"limit": "10"}, dataset=list(range(1, 8)))

    assert response.data["meta"]["total"] == 7
    assert len(response.data["data"]) == 7
