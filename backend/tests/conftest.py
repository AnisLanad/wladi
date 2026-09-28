import pytest
from django.core.cache import cache
from rest_framework.test import APIClient


@pytest.fixture(autouse=True)
def _clear_cache():
    """Remet a zero les compteurs de throttling entre deux tests."""
    cache.clear()
    yield
    cache.clear()


@pytest.fixture
def api_client():
    return APIClient()


@pytest.fixture
def auth_client(db, django_user_model):
    """Client authentifie via JWT, pour les tests des modules proteges."""
    from rest_framework_simplejwt.tokens import RefreshToken

    user = django_user_model.objects.create_user(
        email="tester@example.com", password="motdepasse123", is_verified=True
    )
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {RefreshToken.for_user(user).access_token}")
    client.user = user
    return client


@pytest.fixture
def admin_client(db, django_user_model):
    """Client authentifie via JWT pour un administrateur (role=admin), avec sa session d'appareil."""
    from apps.accounts import services as accounts_services

    user = django_user_model.objects.create_user(
        email="admin-tester@example.com",
        password="motdepasse123",
        is_verified=True,
        is_staff=True,
    )
    session_payload = accounts_services.session_for(user)
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {session_payload['access']}")
    client.user = user
    client.refresh_token = session_payload["refresh"]
    return client
