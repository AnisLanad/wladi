"""Tests de la personnalisation du back-office Django admin."""
import pytest
from django.contrib import admin


def test_site_header_personnalise():
    assert admin.site.site_header == "Lajouzi — Administration"


@pytest.mark.django_db
def test_page_de_connexion_admin_repond_200(client):
    response = client.get("/admin/login/", HTTP_HOST="localhost")

    assert response.status_code == 200
