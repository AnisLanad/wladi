"""Tests du Module 6 — Settings > Delivery et Settings > Integrations > Yalidine (admin)."""
import json
from urllib import error

import pytest
from django.core.cache import cache

from apps.backoffice.models import AuditLog
from apps.shipping import yalidine
from apps.shipping.models import DeliverySettings, IntegrationSettings

DELIVERY_URL = "/api/admin/settings/delivery"
YAL_URL = "/api/admin/settings/integrations/yalidine"
TEST_URL = YAL_URL + "/test"
SECRET = "TOKEN-SECRET-9876"


class FakeTransport:
    def __init__(self):
        self.responder = lambda *a: (200, {"data": [], "total_data": 0})
        self.calls = []

    def __call__(self, method, url, headers, body, timeout):
        self.calls.append((method, url, headers, body))
        result = self.responder(method, url, headers, body)
        if isinstance(result, Exception):
            raise result
        return result[0], json.dumps(result[1]).encode()


@pytest.fixture
def transport(monkeypatch):
    fake = FakeTransport()
    monkeypatch.setattr(yalidine, "_urllib_transport", fake)
    return fake


@pytest.fixture
def client_user_client(auth_client):
    return auth_client


def _connect(client, api_id="ID-123", token=SECRET):
    return client.patch(YAL_URL, {"api_id": api_id, "api_token": token}, format="json")


# --- Acces --------------------------------------------------------------------------


@pytest.mark.django_db
@pytest.mark.parametrize(
    "method,url",
    [
        ("get", DELIVERY_URL),
        ("patch", DELIVERY_URL),
        ("get", "/api/admin/geo/wilayas"),
        ("get", YAL_URL),
        ("patch", YAL_URL),
        ("delete", YAL_URL),
        ("post", TEST_URL),
    ],
)
def test_admin_endpoints_reject_anonymous_and_clients(api_client, auth_client, method, url):
    assert getattr(api_client, method)(url, {}, format="json").status_code == 401
    assert getattr(auth_client, method)(url, {}, format="json").status_code == 403


# --- Delivery settings ----------------------------------------------------------------


@pytest.mark.django_db
def test_get_delivery_settings_defaults(admin_client):
    body = admin_client.get(DELIVERY_URL).json()
    assert body["home_delivery_fee"] == "600.00"
    assert body["stopdesk_fee"] == "400.00"
    assert body["free_delivery_from"] is None
    assert body["home_delivery_days"] == "2-4"
    assert body["excluded_wilayas"] == []
    assert body["updated_by"] is None
    assert "updated_at" in body


@pytest.mark.django_db
def test_patch_delivery_settings_nominal_with_audit(admin_client):
    response = admin_client.patch(
        DELIVERY_URL,
        {
            "home_delivery_fee": "700",
            "free_delivery_from": "8000",
            "stopdesk_delivery_days": "3",
            "excluded_wilayas": [33, 1],
        },
        format="json",
    )
    assert response.status_code == 200
    body = response.json()
    assert body["home_delivery_fee"] == "700.00"
    assert body["free_delivery_from"] == "8000.00"
    assert body["stopdesk_delivery_days"] == "3"
    assert body["excluded_wilayas"] == [1, 33]
    assert body["updated_by"] == admin_client.user.email
    log = AuditLog.objects.get(action="settings.delivery.update")
    assert log.actor == admin_client.user
    assert log.changes["excluded_wilayas"] == [[], [1, 33]]
    assert "home_delivery_fee" in log.changes


@pytest.mark.django_db
def test_patch_delivery_no_change_no_audit(admin_client):
    response = admin_client.patch(DELIVERY_URL, {"home_delivery_fee": "600"}, format="json")
    assert response.status_code == 200
    assert not AuditLog.objects.filter(action="settings.delivery.update").exists()
    assert response.json()["updated_by"] is None


@pytest.mark.django_db
def test_patch_excluded_wilayas_diff_old_and_new(admin_client):
    admin_client.patch(DELIVERY_URL, {"excluded_wilayas": [1, 2]}, format="json")
    admin_client.patch(DELIVERY_URL, {"excluded_wilayas": [2, 3]}, format="json")
    last = AuditLog.objects.filter(action="settings.delivery.update").order_by("-id").first()
    assert last.changes["excluded_wilayas"] == [[1, 2], [2, 3]]
    assert admin_client.get(DELIVERY_URL).json()["excluded_wilayas"] == [2, 3]


@pytest.mark.django_db
def test_patch_empty_excluded_clears(admin_client):
    admin_client.patch(DELIVERY_URL, {"excluded_wilayas": [1]}, format="json")
    response = admin_client.patch(DELIVERY_URL, {"excluded_wilayas": []}, format="json")
    assert response.json()["excluded_wilayas"] == []


@pytest.mark.django_db
def test_free_delivery_from_empty_string_becomes_null(admin_client):
    admin_client.patch(DELIVERY_URL, {"free_delivery_from": "5000"}, format="json")
    response = admin_client.patch(DELIVERY_URL, {"free_delivery_from": ""}, format="json")
    assert response.status_code == 200
    assert response.json()["free_delivery_from"] is None
    response = admin_client.patch(DELIVERY_URL, {"free_delivery_from": "5000"}, format="json")
    response = admin_client.patch(DELIVERY_URL, {"free_delivery_from": None}, format="json")
    assert response.json()["free_delivery_from"] is None


@pytest.mark.django_db
@pytest.mark.parametrize(
    "payload,field",
    [
        ({"home_delivery_fee": "-1"}, "home_delivery_fee"),
        ({"stopdesk_fee": "-0.01"}, "stopdesk_fee"),
        ({"home_delivery_fee": "abc"}, "home_delivery_fee"),
        ({"free_delivery_from": "0"}, "free_delivery_from"),
        ({"free_delivery_from": "-5"}, "free_delivery_from"),
        ({"home_delivery_days": "abc"}, "home_delivery_days"),
        ({"home_delivery_days": "0-3"}, "home_delivery_days"),
        ({"home_delivery_days": "4-2"}, "home_delivery_days"),
        ({"stopdesk_delivery_days": "2-"}, "stopdesk_delivery_days"),
        ({"stopdesk_delivery_days": "100"}, "stopdesk_delivery_days"),
        ({"excluded_wilayas": [999]}, "excluded_wilayas"),
    ],
)
def test_patch_delivery_validation(admin_client, payload, field):
    response = admin_client.patch(DELIVERY_URL, payload, format="json")
    assert response.status_code == 400
    error_body = response.json()["error"]
    assert error_body["code"] == "VALIDATION_ERROR"
    assert field in error_body["details"]
    assert not AuditLog.objects.filter(action="settings.delivery.update").exists()


@pytest.mark.django_db
@pytest.mark.parametrize("days", ["3", "2-4", "1-1", "10-12"])
def test_patch_days_valid_formats(admin_client, days):
    response = admin_client.patch(DELIVERY_URL, {"home_delivery_days": days}, format="json")
    assert response.status_code == 200
    assert response.json()["home_delivery_days"] == days


@pytest.mark.django_db
def test_admin_geo_wilayas(admin_client):
    DeliverySettings.load().excluded_wilayas.set([5])
    body = admin_client.get("/api/admin/geo/wilayas").json()
    assert len(body["data"]) == 58
    assert {w["code"]: w["is_delivered"] for w in body["data"]}[5] is False


# --- Yalidine : etat / connexion ----------------------------------------------------------


@pytest.mark.django_db
def test_yalidine_status_not_connected(admin_client, transport):
    body = admin_client.get(YAL_URL).json()
    assert body["is_connected"] is False
    assert body["api_id"] == "" and body["api_token_masked"] == ""
    assert body["stats"] is None
    assert transport.calls == []


@pytest.mark.django_db
def test_connect_success_encrypts_and_audits(admin_client, transport):
    response = _connect(admin_client)
    assert response.status_code == 200
    body = response.json()
    assert body["is_connected"] is True
    assert body["api_id"] == "ID-123"
    assert body["api_token_masked"] == "•" * 8 + SECRET[-4:]
    assert body["connected_by"] == admin_client.user.email
    assert SECRET not in json.dumps(body)
    # Les identifiants ont ete testes avec les bons en-tetes.
    assert transport.calls[0][2]["X-API-ID"] == "ID-123"
    assert transport.calls[0][2]["X-API-TOKEN"] == SECRET
    row = IntegrationSettings.objects.get(provider="yalidine")
    assert row.is_connected and row.encrypted_credentials
    assert SECRET not in row.encrypted_credentials
    assert "ID-123" not in row.encrypted_credentials
    log = AuditLog.objects.get(action="integration.connect")
    assert SECRET not in json.dumps(log.changes)
    assert log.changes == {"api_id": "ID-123"}


@pytest.mark.django_db
def test_connect_status_includes_stats(admin_client, transport):
    _connect(admin_client)
    cache.clear()  # la reponse de connexion a deja mis les stats en cache
    transport.responder = lambda *a: (200, {"total_data": 4})
    stats = admin_client.get(YAL_URL).json()["stats"]
    assert stats["shipments"] == 4
    assert set(stats) == {"shipments", "delivered", "returned"}


@pytest.mark.django_db
def test_status_stats_unavailable_when_carrier_down(admin_client, transport):
    _connect(admin_client)
    cache.clear()
    transport.responder = lambda *a: (500, {})
    body = admin_client.get(YAL_URL).json()
    assert body["is_connected"] is True and body["stats"] is None


@pytest.mark.django_db
@pytest.mark.parametrize("status_code", [401, 403])
def test_connect_invalid_credentials_422(admin_client, transport, status_code):
    transport.responder = lambda *a: (status_code, {})
    response = _connect(admin_client)
    assert response.status_code == 422
    assert response.json()["error"]["code"] == "INVALID_CREDENTIALS"
    assert not IntegrationSettings.objects.filter(is_connected=True).exists()
    assert not AuditLog.objects.filter(action="integration.connect").exists()


@pytest.mark.django_db
@pytest.mark.parametrize("failure", [(503, {}), error.URLError("down")])
def test_connect_carrier_unavailable_502(admin_client, transport, failure):
    transport.responder = lambda *a: failure
    response = _connect(admin_client)
    assert response.status_code == 502
    assert response.json()["error"]["code"] == "CARRIER_UNAVAILABLE"
    assert not IntegrationSettings.objects.filter(is_connected=True).exists()


@pytest.mark.django_db
@pytest.mark.parametrize("payload", [{}, {"api_id": "x"}, {"api_token": "x"}, {"api_id": "", "api_token": "y"}])
def test_connect_validation(admin_client, transport, payload):
    response = admin_client.patch(YAL_URL, payload, format="json")
    assert response.status_code == 400
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"
    assert transport.calls == []


@pytest.mark.django_db
def test_disconnect(admin_client, transport):
    _connect(admin_client)
    response = admin_client.delete(YAL_URL)
    assert response.status_code == 200
    assert response.json()["is_connected"] is False
    row = IntegrationSettings.objects.get(provider="yalidine")
    assert row.encrypted_credentials == "" and not row.is_connected
    assert AuditLog.objects.filter(action="integration.disconnect").count() == 1


@pytest.mark.django_db
def test_disconnect_when_not_connected_no_audit(admin_client, transport):
    assert admin_client.delete(YAL_URL).status_code == 200
    assert not AuditLog.objects.filter(action="integration.disconnect").exists()


# --- Yalidine : test de connexion --------------------------------------------------------------


@pytest.mark.django_db
def test_test_endpoint_without_credentials_422(admin_client, transport):
    response = admin_client.post(TEST_URL, {}, format="json")
    assert response.status_code == 422
    assert response.json()["error"]["code"] == "INTEGRATION_NOT_CONFIGURED"


@pytest.mark.django_db
def test_test_endpoint_saved_credentials_updates_row(admin_client, transport):
    _connect(admin_client)
    row = IntegrationSettings.objects.get(provider="yalidine")
    row.last_checked_at = None
    row.save()
    response = admin_client.post(TEST_URL, {}, format="json")
    assert response.status_code == 200
    assert response.json()["ok"] is True
    row.refresh_from_db()
    assert row.last_checked_at is not None and row.last_error == ""


@pytest.mark.django_db
def test_test_endpoint_saved_credentials_failure_records_error(admin_client, transport):
    _connect(admin_client)
    transport.responder = lambda *a: (401, {})
    response = admin_client.post(TEST_URL, {}, format="json")
    assert response.status_code == 422
    assert response.json()["error"]["code"] == "INVALID_CREDENTIALS"
    row = IntegrationSettings.objects.get(provider="yalidine")
    assert row.last_error and row.last_checked_at is not None


@pytest.mark.django_db
def test_test_endpoint_with_supplied_credentials(admin_client, transport):
    response = admin_client.post(TEST_URL, {"api_id": "A", "api_token": "B"}, format="json")
    assert response.status_code == 200
    assert transport.calls[0][2]["X-API-ID"] == "A"
    # Ne modifie pas l'integration enregistree.
    row = IntegrationSettings.objects.filter(provider="yalidine").first()
    assert row is None or row.last_checked_at is None


@pytest.mark.django_db
def test_test_endpoint_supplied_credentials_rejected(admin_client, transport):
    transport.responder = lambda *a: (403, {})
    response = admin_client.post(TEST_URL, {"api_id": "A", "api_token": "B"}, format="json")
    assert response.status_code == 422


@pytest.mark.django_db
@pytest.mark.parametrize("payload", [{"api_id": "A"}, {"api_token": "B"}])
def test_test_endpoint_only_one_credential_400(admin_client, transport, payload):
    response = admin_client.post(TEST_URL, payload, format="json")
    assert response.status_code == 400
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"
