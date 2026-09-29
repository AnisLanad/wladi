"""Tests du Module 6 — carnet d'adresses (/api/addresses)."""
import uuid

import pytest
from django.db import IntegrityError, transaction

from apps.addresses.models import Address
from apps.addresses.services import MAX_ADDRESSES_PER_USER
from apps.shipping.models import Commune, DeliverySettings

URL = "/api/addresses"


def _commune(wilaya=16):
    return Commune.objects.filter(wilaya_id=wilaya).order_by("id").first()


def _payload(**overrides):
    data = {
        "first_name": "Amine",
        "last_name": "Benali",
        "phone": "0550 12 34 56",
        "wilaya": 16,
        "commune": _commune(16).id,
        "postcode": "16000",
        "street": "12 rue Didouche Mourad",
    }
    data.update(overrides)
    return data


def _create(client, **overrides):
    return client.post(URL, _payload(**overrides), format="json")


@pytest.fixture
def other_client(db, django_user_model):
    from rest_framework.test import APIClient
    from rest_framework_simplejwt.tokens import RefreshToken

    user = django_user_model.objects.create_user(
        email="other@example.com", password="motdepasse123", is_verified=True
    )
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {RefreshToken.for_user(user).access_token}")
    client.user = user
    return client


# --- Auth ---------------------------------------------------------------------------


@pytest.mark.django_db
@pytest.mark.parametrize("method", ["get", "post"])
def test_list_requires_auth(api_client, method):
    assert getattr(api_client, method)(URL, {}, format="json").status_code == 401


@pytest.mark.django_db
def test_detail_requires_auth(api_client):
    pk = uuid.uuid4()
    assert api_client.get(f"{URL}/{pk}").status_code == 401
    assert api_client.post(f"{URL}/{pk}/default").status_code == 401


# --- Creation -------------------------------------------------------------------------


@pytest.mark.django_db
def test_create_nominal(auth_client):
    response = _create(auth_client)
    assert response.status_code == 201
    body = response.json()
    assert body["full_name"] == "Amine Benali"
    assert body["phone"] == "+213550123456"
    assert body["country"] == "DZ"
    assert body["wilaya"]["code"] == 16
    assert body["commune"]["id"] == _commune(16).id
    assert body["is_deliverable"] is True
    assert body["is_default"] is True  # premiere adresse
    assert Address.objects.filter(user=auth_client.user).count() == 1


@pytest.mark.django_db
@pytest.mark.parametrize(
    "raw", ["0550 12 34 56", "+213 550 12 34 56", "213550123456", "0550123456", "0550.12.34.56"]
)
def test_phone_normalization(auth_client, raw):
    response = _create(auth_client, phone=raw)
    assert response.status_code == 201
    assert response.json()["phone"] == "+213550123456"


@pytest.mark.django_db
@pytest.mark.parametrize("raw", ["", "abc", "0850123456", "055012345", "+33612345678", "05501234567"])
def test_phone_invalid(auth_client, raw):
    response = _create(auth_client, phone=raw)
    assert response.status_code == 400
    assert "phone" in response.json()["error"]["details"]


@pytest.mark.django_db
@pytest.mark.parametrize(
    "overrides,field",
    [
        ({"first_name": ""}, "first_name"),
        ({"last_name": ""}, "last_name"),
        ({"street": ""}, "street"),
        ({"street": "   "}, "street"),
        ({"postcode": "1600"}, "postcode"),
        ({"postcode": "160000"}, "postcode"),
        ({"postcode": "16a00"}, "postcode"),
        ({"wilaya": 999}, "wilaya"),
        ({"commune": 99999999}, "commune"),
    ],
)
def test_create_validation(auth_client, overrides, field):
    response = _create(auth_client, **overrides)
    assert response.status_code == 400
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"
    assert field in response.json()["error"]["details"]
    assert Address.objects.count() == 0


@pytest.mark.django_db
def test_create_missing_fields(auth_client):
    response = auth_client.post(URL, {}, format="json")
    assert response.status_code == 400
    details = response.json()["error"]["details"]
    assert {"first_name", "last_name", "phone", "wilaya", "commune", "postcode", "street"} <= set(
        details
    )


@pytest.mark.django_db
def test_commune_must_belong_to_wilaya(auth_client):
    response = _create(auth_client, wilaya=31, commune=_commune(16).id)
    assert response.status_code == 400
    assert "commune" in response.json()["error"]["details"]


@pytest.mark.django_db
def test_create_excluded_wilaya_422(auth_client):
    DeliverySettings.load().excluded_wilayas.set([16])
    response = _create(auth_client)
    assert response.status_code == 422
    assert response.json()["error"]["code"] == "WILAYA_NOT_DELIVERED"
    assert Address.objects.count() == 0


@pytest.mark.django_db
def test_address_limit(auth_client):
    for _ in range(MAX_ADDRESSES_PER_USER):
        assert _create(auth_client).status_code == 201
    response = _create(auth_client)
    assert response.status_code == 422
    assert response.json()["error"]["code"] == "ADDRESS_LIMIT_REACHED"
    assert Address.objects.filter(user=auth_client.user).count() == MAX_ADDRESSES_PER_USER


@pytest.mark.django_db
def test_limit_is_per_user(auth_client, other_client):
    for _ in range(MAX_ADDRESSES_PER_USER):
        _create(auth_client)
    assert _create(other_client).status_code == 201


# --- Adresse par defaut ------------------------------------------------------------------


@pytest.mark.django_db
def test_second_address_not_default(auth_client):
    _create(auth_client)
    second = _create(auth_client, street="Autre rue").json()
    assert second["is_default"] is False


@pytest.mark.django_db
def test_create_with_is_default_takes_over(auth_client):
    first = _create(auth_client).json()
    second = _create(auth_client, is_default=True).json()
    assert second["is_default"] is True
    assert Address.objects.get(pk=first["id"]).is_default is False
    assert Address.objects.filter(user=auth_client.user, is_default=True).count() == 1


@pytest.mark.django_db
def test_db_constraint_single_default(auth_client):
    _create(auth_client)
    with pytest.raises(IntegrityError), transaction.atomic():
        Address.objects.create(
            user=auth_client.user,
            first_name="a",
            last_name="b",
            phone="+213550123456",
            wilaya_id=16,
            commune=_commune(16),
            postcode="16000",
            street="x",
            is_default=True,
        )


@pytest.mark.django_db
def test_list_default_first_and_scoped(auth_client, other_client):
    _create(auth_client, street="A")
    _create(auth_client, street="B")
    third = _create(auth_client, street="C", is_default=True).json()
    _create(other_client, street="Z")
    response = auth_client.get(URL)
    assert response.status_code == 200
    body = response.json()
    assert body["meta"]["total"] == 3
    assert body["data"][0]["id"] == third["id"]
    assert {a["street"] for a in body["data"]} == {"A", "B", "C"}


@pytest.mark.django_db
def test_list_empty(auth_client):
    body = auth_client.get(URL).json()
    assert body["data"] == [] and body["meta"]["total"] == 0


@pytest.mark.django_db
def test_set_default_endpoint(auth_client):
    first = _create(auth_client).json()
    second = _create(auth_client).json()
    response = auth_client.post(f"{URL}/{second['id']}/default")
    assert response.status_code == 200
    assert response.json()["is_default"] is True
    assert Address.objects.get(pk=first["id"]).is_default is False
    assert Address.objects.filter(user=auth_client.user, is_default=True).count() == 1


# --- Detail / PATCH / DELETE --------------------------------------------------------------


@pytest.mark.django_db
def test_get_detail(auth_client):
    created = _create(auth_client).json()
    response = auth_client.get(f"{URL}/{created['id']}")
    assert response.status_code == 200
    assert response.json()["id"] == created["id"]


@pytest.mark.django_db
def test_other_user_address_is_404(auth_client, other_client):
    mine = _create(auth_client).json()
    for call in (
        lambda: other_client.get(f"{URL}/{mine['id']}"),
        lambda: other_client.patch(f"{URL}/{mine['id']}", {"street": "hack"}, format="json"),
        lambda: other_client.delete(f"{URL}/{mine['id']}"),
        lambda: other_client.post(f"{URL}/{mine['id']}/default"),
    ):
        response = call()
        assert response.status_code == 404
        assert response.json()["error"]["code"] == "NOT_FOUND"
    assert Address.objects.get(pk=mine["id"]).street != "hack"


@pytest.mark.django_db
def test_unknown_uuid_404(auth_client):
    assert auth_client.get(f"{URL}/{uuid.uuid4()}").status_code == 404


@pytest.mark.django_db
def test_patch_fields(auth_client):
    created = _create(auth_client).json()
    response = auth_client.patch(
        f"{URL}/{created['id']}", {"street": "Nouvelle rue", "phone": "0770000000"}, format="json"
    )
    assert response.status_code == 200
    body = response.json()
    assert body["street"] == "Nouvelle rue"
    assert body["phone"] == "+213770000000"
    assert body["first_name"] == "Amine"


@pytest.mark.django_db
def test_patch_validation(auth_client):
    created = _create(auth_client).json()
    assert (
        auth_client.patch(f"{URL}/{created['id']}", {"phone": "1"}, format="json").status_code
        == 400
    )
    assert (
        auth_client.patch(f"{URL}/{created['id']}", {"postcode": "12"}, format="json").status_code
        == 400
    )


@pytest.mark.django_db
def test_patch_wilaya_requires_matching_commune(auth_client):
    created = _create(auth_client).json()
    response = auth_client.patch(f"{URL}/{created['id']}", {"wilaya": 31}, format="json")
    assert response.status_code == 400
    assert "commune" in response.json()["error"]["details"]
    ok = auth_client.patch(
        f"{URL}/{created['id']}", {"wilaya": 31, "commune": _commune(31).id}, format="json"
    )
    assert ok.status_code == 200
    assert ok.json()["wilaya"]["code"] == 31


@pytest.mark.django_db
def test_patch_to_excluded_wilaya_422(auth_client):
    created = _create(auth_client).json()
    DeliverySettings.load().excluded_wilayas.set([31])
    response = auth_client.patch(
        f"{URL}/{created['id']}", {"wilaya": 31, "commune": _commune(31).id}, format="json"
    )
    assert response.status_code == 422
    assert response.json()["error"]["code"] == "WILAYA_NOT_DELIVERED"
    assert Address.objects.get(pk=created["id"]).wilaya_id == 16


@pytest.mark.django_db
def test_patch_other_fields_allowed_when_wilaya_now_excluded(auth_client):
    created = _create(auth_client).json()
    DeliverySettings.load().excluded_wilayas.set([16])
    response = auth_client.patch(f"{URL}/{created['id']}", {"street": "Autre"}, format="json")
    assert response.status_code == 200
    assert response.json()["is_deliverable"] is False


@pytest.mark.django_db
def test_existing_address_becomes_not_deliverable(auth_client):
    created = _create(auth_client).json()
    DeliverySettings.load().excluded_wilayas.set([16])
    assert auth_client.get(f"{URL}/{created['id']}").json()["is_deliverable"] is False
    assert auth_client.get(URL).json()["data"][0]["is_deliverable"] is False


@pytest.mark.django_db
def test_patch_is_default_true(auth_client):
    first = _create(auth_client).json()
    second = _create(auth_client).json()
    response = auth_client.patch(f"{URL}/{second['id']}", {"is_default": True}, format="json")
    assert response.json()["is_default"] is True
    assert Address.objects.get(pk=first["id"]).is_default is False


@pytest.mark.django_db
def test_patch_default_false_transfers_to_latest(auth_client):
    first = _create(auth_client).json()  # defaut
    second = _create(auth_client).json()
    third = _create(auth_client).json()  # la plus recente
    response = auth_client.patch(f"{URL}/{first['id']}", {"is_default": False}, format="json")
    assert response.status_code == 200
    assert response.json()["is_default"] is False
    assert Address.objects.get(pk=third["id"]).is_default is True
    assert Address.objects.get(pk=second["id"]).is_default is False
    assert Address.objects.filter(user=auth_client.user, is_default=True).count() == 1


@pytest.mark.django_db
def test_patch_default_false_on_only_address_stays_default(auth_client):
    only = _create(auth_client).json()
    response = auth_client.patch(f"{URL}/{only['id']}", {"is_default": False}, format="json")
    assert response.status_code == 200
    assert response.json()["is_default"] is True


@pytest.mark.django_db
def test_delete_non_default(auth_client):
    first = _create(auth_client).json()
    second = _create(auth_client).json()
    response = auth_client.delete(f"{URL}/{second['id']}")
    assert response.status_code == 204
    assert not Address.objects.filter(pk=second["id"]).exists()
    assert Address.objects.get(pk=first["id"]).is_default is True


@pytest.mark.django_db
def test_delete_default_promotes_latest(auth_client):
    first = _create(auth_client).json()  # defaut
    _create(auth_client)
    third = _create(auth_client).json()  # la plus recente
    assert auth_client.delete(f"{URL}/{first['id']}").status_code == 204
    assert Address.objects.get(pk=third["id"]).is_default is True
    assert Address.objects.filter(user=auth_client.user, is_default=True).count() == 1


@pytest.mark.django_db
def test_delete_last_address(auth_client):
    only = _create(auth_client).json()
    assert auth_client.delete(f"{URL}/{only['id']}").status_code == 204
    assert auth_client.get(URL).json()["data"] == []
    # La suivante redevient la valeur par defaut.
    assert _create(auth_client).json()["is_default"] is True
