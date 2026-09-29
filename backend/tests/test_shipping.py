"""Tests du Module 6 — referentiel geo, devis de livraison, stop-desks, Yalidine, crypto."""
import json
from decimal import Decimal
from urllib import error

import pytest

from apps.shipping import crypto, yalidine
from apps.shipping.models import (
    Commune,
    DeliveryService,
    DeliverySettings,
    IntegrationSettings,
    Wilaya,
    WilayaDeliveryRate,
)
from apps.shipping.yalidine import YalidineClient, YalidineError


def _exclude(*codes):
    DeliverySettings.load().excluded_wilayas.set(codes)


# --- Migration de donnees -----------------------------------------------------


@pytest.mark.django_db
def test_seed_geo_and_carrier():
    assert Wilaya.objects.count() == 58
    assert Commune.objects.count() == 1541
    assert DeliveryService.objects.filter(code="yalidine").exists()


# --- /api/geo -----------------------------------------------------------------


@pytest.mark.django_db
def test_wilayas_public_list(api_client):
    response = api_client.get("/api/geo/wilayas")
    assert response.status_code == 200
    body = response.json()
    assert len(body["data"]) == 58
    assert body["meta"]["total"] == 58
    assert all(w["is_delivered"] for w in body["data"])
    assert {"code", "name", "name_ar", "is_delivered"} <= set(body["data"][0])


@pytest.mark.django_db
def test_wilayas_excluded_flag_and_delivered_filter(api_client):
    _exclude(1, 2)
    data = api_client.get("/api/geo/wilayas").json()["data"]
    flags = {w["code"]: w["is_delivered"] for w in data}
    assert flags[1] is False and flags[2] is False and flags[16] is True
    filtered = api_client.get("/api/geo/wilayas?delivered=true").json()["data"]
    assert len(filtered) == 56
    assert {1, 2}.isdisjoint({w["code"] for w in filtered})


@pytest.mark.django_db
def test_communes_by_wilaya_and_search(api_client):
    response = api_client.get("/api/geo/communes?wilaya=16")
    assert response.status_code == 200
    data = response.json()["data"]
    assert data and all(c["wilaya"] == 16 for c in data)
    searched = api_client.get("/api/geo/communes?wilaya=16&q=bab").json()["data"]
    assert searched
    assert all("bab" in c["name"].lower() for c in searched)
    assert len(searched) < len(data)


@pytest.mark.django_db
@pytest.mark.parametrize("query", ["", "?wilaya=999", "?wilaya=abc"])
def test_communes_wilaya_required_and_valid(api_client, query):
    response = api_client.get(f"/api/geo/communes{query}")
    assert response.status_code == 400
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"


# --- /api/shipping/info ---------------------------------------------------------


@pytest.mark.django_db
def test_shipping_info_defaults(api_client):
    response = api_client.get("/api/shipping/info")
    assert response.status_code == 200
    body = response.json()
    assert body["home"]["mode"] == "home"
    assert body["home"]["fee"] == "600.00"
    assert body["home"]["base_fee"] == "600.00"
    assert body["home"]["is_free"] is False
    assert body["home"]["delivery_days"] == "2-4"
    assert body["stopdesk"]["mode"] == "stopdesk"
    assert body["stopdesk"]["fee"] == "400.00"
    assert body["free_delivery_from"] is None
    assert body["currency"]
    assert body["excluded_wilayas"] == []


@pytest.mark.django_db
def test_shipping_info_free_threshold_and_excluded_sorted(api_client):
    delivery = DeliverySettings.load()
    delivery.free_delivery_from = Decimal("5000")
    delivery.save()
    _exclude(30, 5, 12)
    body = api_client.get("/api/shipping/info").json()
    assert body["free_delivery_from"] == "5000.00"
    assert body["excluded_wilayas"] == [5, 12, 30]
    # Pas de sous-total : jamais « offerte » dans l'encart produit.
    assert body["home"]["is_free"] is False


# --- /api/shipping/quote --------------------------------------------------------


@pytest.mark.django_db
def test_quote_without_mode_returns_both_options(api_client):
    response = api_client.get("/api/shipping/quote?wilaya=16")
    assert response.status_code == 200
    body = response.json()
    assert body["wilaya"]["code"] == 16
    assert [o["mode"] for o in body["options"]] == ["home", "stopdesk"]
    assert body["options"][0]["fee"] == "600.00"
    assert "fee" not in body


@pytest.mark.django_db
def test_quote_with_mode_is_flat(api_client):
    body = api_client.get("/api/shipping/quote?wilaya=16&mode=stopdesk&subtotal=1000").json()
    assert body["mode"] == "stopdesk"
    assert body["fee"] == "400.00"
    assert body["subtotal"] == "1000.00"
    assert "options" not in body


@pytest.mark.django_db
def test_quote_free_delivery_threshold(api_client):
    delivery = DeliverySettings.load()
    delivery.free_delivery_from = Decimal("5000")
    delivery.save()
    below = api_client.get("/api/shipping/quote?wilaya=16&mode=home&subtotal=4999.99").json()
    assert below["is_free"] is False and below["fee"] == "600.00"
    at = api_client.get("/api/shipping/quote?wilaya=16&mode=home&subtotal=5000").json()
    assert at["is_free"] is True
    assert at["fee"] == "0.00"
    assert at["base_fee"] == "600.00"


@pytest.mark.django_db
def test_quote_wilaya_rate_override_partial(api_client):
    WilayaDeliveryRate.objects.create(
        wilaya_id=16, home_delivery_fee=Decimal("800"), stopdesk_delivery_days="1-2"
    )
    body = api_client.get("/api/shipping/quote?wilaya=16").json()
    home, desk = body["options"]
    assert home["fee"] == "800.00" and home["delivery_days"] == "2-4"  # jours nationaux
    assert desk["fee"] == "400.00" and desk["delivery_days"] == "1-2"  # frais nationaux


@pytest.mark.django_db
def test_quote_excluded_wilaya_422(api_client):
    _exclude(16)
    response = api_client.get("/api/shipping/quote?wilaya=16&mode=home")
    assert response.status_code == 422
    error_body = response.json()["error"]
    assert error_body["code"] == "WILAYA_NOT_DELIVERED"
    assert error_body["details"]["wilaya"] == 16


@pytest.mark.django_db
@pytest.mark.parametrize(
    "query",
    ["", "?wilaya=999", "?wilaya=16&mode=drone", "?wilaya=16&subtotal=-1", "?wilaya=16&subtotal=x"],
)
def test_quote_validation(api_client, query):
    response = api_client.get(f"/api/shipping/quote{query}")
    assert response.status_code == 400
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"


# --- Transport Yalidine simule ------------------------------------------------------


class FakeTransport:
    def __init__(self, responder):
        self.responder = responder
        self.calls = []

    def __call__(self, method, url, headers, body, timeout):
        self.calls.append({"method": method, "url": url, "headers": headers, "body": body})
        result = self.responder(method, url, headers, body)
        if isinstance(result, Exception):
            raise result
        status, payload = result
        return status, json.dumps(payload).encode() if not isinstance(payload, bytes) else payload


@pytest.fixture
def yalidine_transport(monkeypatch):
    """Installe un transport controlable ; `t.responder` peut etre remplace dans le test."""
    transport = FakeTransport(lambda *a: (200, {"data": [], "total_data": 0}))
    monkeypatch.setattr(yalidine, "_urllib_transport", transport)
    return transport


def _connect(admin_client, transport=None):
    return admin_client.patch(
        "/api/admin/settings/integrations/yalidine",
        {"api_id": "ID-123", "api_token": "TOKEN-SECRET-9876"},
        format="json",
    )


@pytest.fixture
def connected(admin_client, yalidine_transport):
    assert _connect(admin_client).status_code == 200
    yalidine_transport.calls.clear()
    return yalidine_transport


# --- YalidineClient ------------------------------------------------------------------


def test_client_sends_auth_headers(yalidine_transport):
    client = YalidineClient("my-id", "my-token", base_url="https://api.test/v1")
    assert client.test_connection() is True
    call = yalidine_transport.calls[0]
    assert call["method"] == "GET"
    assert call["url"].startswith("https://api.test/v1/wilayas/")
    assert call["headers"]["X-API-ID"] == "my-id"
    assert call["headers"]["X-API-TOKEN"] == "my-token"


def test_client_auth_error_flag(yalidine_transport):
    yalidine_transport.responder = lambda *a: (401, {})
    with pytest.raises(YalidineError) as exc:
        YalidineClient("a", "b").test_connection()
    assert exc.value.is_auth_error and exc.value.status == 401


def test_client_server_error_not_auth(yalidine_transport):
    yalidine_transport.responder = lambda *a: (500, {})
    with pytest.raises(YalidineError) as exc:
        YalidineClient("a", "b").test_connection()
    assert not exc.value.is_auth_error and exc.value.status == 500


def test_client_network_error(yalidine_transport):
    yalidine_transport.responder = lambda *a: error.URLError("boom")
    with pytest.raises(YalidineError) as exc:
        YalidineClient("a", "b").test_connection()
    assert exc.value.status is None


def test_client_unreadable_response(yalidine_transport):
    yalidine_transport.responder = lambda *a: (200, b"<html>")
    with pytest.raises(YalidineError):
        YalidineClient("a", "b").test_connection()


def test_client_stopdesks_mapping(yalidine_transport):
    yalidine_transport.responder = lambda *a: (
        200,
        {"data": [{"center_id": 161601, "name": "Alger Centre", "address": "1 rue X",
                   "commune_name": "Alger"}]},
    )
    desks = YalidineClient("a", "b").stopdesks(16)
    assert desks == [
        {"id": 161601, "name": "Alger Centre", "address": "1 rue X", "commune": "Alger"}
    ]
    assert "wilaya_id=16" in yalidine_transport.calls[0]["url"]


def test_client_create_parcel_success(yalidine_transport):
    yalidine_transport.responder = lambda *a: (
        200, {"42": {"success": True, "tracking": "yal-1", "label": "http://l"}}
    )
    result = YalidineClient("a", "b").create_parcel({"order_id": 42})
    assert result == {"tracking": "yal-1", "label": "http://l"}
    call = yalidine_transport.calls[0]
    assert call["method"] == "POST"
    assert json.loads(call["body"]) == [{"order_id": 42}]
    assert call["headers"]["Content-Type"] == "application/json"


def test_client_create_parcel_failure(yalidine_transport):
    yalidine_transport.responder = lambda *a: (
        200, {"42": {"success": False, "message": "Adresse invalide"}}
    )
    with pytest.raises(YalidineError, match="Adresse invalide"):
        YalidineClient("a", "b").create_parcel({"order_id": 42})


def test_client_parcel_status(yalidine_transport):
    yalidine_transport.responder = lambda *a: (200, {"data": [{"last_status": "Livré"}]})
    assert YalidineClient("a", "b").parcel_status("yal-1") == "Livré"
    yalidine_transport.responder = lambda *a: (200, {"data": []})
    assert YalidineClient("a", "b").parcel_status("yal-1") is None


def test_client_monthly_stats_uses_total_data(yalidine_transport):
    def responder(method, url, headers, body):
        if "last_status=Livr" in url:
            return 200, {"total_data": 7}
        if "last_status=Retourn" in url or "last_status=Retour" in url:
            return 200, {"total_data": 1}
        return 200, {"total_data": 20}

    yalidine_transport.responder = responder
    from datetime import date

    stats = YalidineClient("a", "b").monthly_stats(today=date(2026, 3, 15))
    assert stats["shipments"] == 20
    assert stats["delivered"] == 7
    assert stats["returned"] == 3  # 3 statuts de retour x 1
    assert "date_creation=2026-03-01%2C2026-03-15" in yalidine_transport.calls[0]["url"]


# --- crypto ------------------------------------------------------------------------------


def test_crypto_roundtrip():
    token = crypto.encrypt({"api_id": "x", "api_token": "secret"})
    assert "secret" not in token
    assert crypto.decrypt(token) == {"api_id": "x", "api_token": "secret"}


def test_crypto_invalid_token_gives_empty():
    assert crypto.decrypt("pas-un-jeton") == {}
    assert crypto.decrypt("") == {}


def test_crypto_mask():
    assert crypto.mask("abcdefgh1234") == "•" * 8 + "1234"
    assert crypto.mask("abc") == "•" * 8
    assert crypto.mask("") == ""


# --- Stop-desks (public) ------------------------------------------------------------------


@pytest.mark.django_db
def test_stopdesks_not_connected(api_client):
    response = api_client.get("/api/shipping/stopdesks?wilaya=16")
    assert response.status_code == 200
    body = response.json()
    assert body["data"] == []
    assert body["meta"]["available"] is False


@pytest.mark.django_db
def test_stopdesks_connected_and_cached(api_client, connected):
    connected.responder = lambda *a: (
        200,
        {"data": [{"center_id": 1, "name": "B1", "address": "a", "commune_name": "c"}]},
    )
    first = api_client.get("/api/shipping/stopdesks?wilaya=16").json()
    assert first["meta"]["available"] is True
    assert first["data"] == [{"id": 1, "name": "B1", "address": "a", "commune": "c"}]
    api_client.get("/api/shipping/stopdesks?wilaya=16")
    assert len(connected.calls) == 1  # 2e appel servi par le cache


@pytest.mark.django_db
def test_stopdesks_carrier_error_unavailable(api_client, connected):
    connected.responder = lambda *a: (500, {})
    body = api_client.get("/api/shipping/stopdesks?wilaya=16").json()
    assert body["data"] == [] and body["meta"]["available"] is False


@pytest.mark.django_db
def test_stopdesks_excluded_wilaya_422(api_client):
    _exclude(16)
    response = api_client.get("/api/shipping/stopdesks?wilaya=16")
    assert response.status_code == 422
    assert response.json()["error"]["code"] == "WILAYA_NOT_DELIVERED"


@pytest.mark.django_db
def test_stopdesks_wilaya_validation(api_client):
    assert api_client.get("/api/shipping/stopdesks").status_code == 400
    assert api_client.get("/api/shipping/stopdesks?wilaya=999").status_code == 400
