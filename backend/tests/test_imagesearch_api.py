"""Tests du Module 16 — recherche par image, partie 2 : service de recherche, API publique,
API admin, commande d'indexation. Aucun appel reseau reel (faux clients / faux transports)."""
import io
from datetime import datetime, timedelta, timezone as dt_timezone
from decimal import Decimal

import numpy as np
import pytest
from django.core.cache import cache
from django.core.management import call_command, get_commands
from django.utils import timezone
from PIL import Image
from rest_framework.test import APIClient
from rest_framework_simplejwt.tokens import RefreshToken

from apps.backoffice.models import AdminNotification, AuditLog, StoreSettings
from apps.catalog.models import Product
from apps.core import openrouter
from apps.core.exceptions import ApiError
from apps.core.management.commands.run_scheduler import SCHEDULER_COMMANDS
from apps.imagesearch import services, vectors
from apps.imagesearch.models import ImageSearchLog, ImageSearchSettings, ProductImageEmbedding
from tests.test_catalog import make_category, make_product
from tests.test_imagesearch import (  # noqa: F401  (fixtures autouse reutilisees)
    DIM, FALLBACK, PRIMARY, FakeClient, _isolated, add_image, embedding_transport, err,
    image_bytes, mix, noise_png, seed_product, store_vector, unit,
)

SEARCH_URL = "/api/search/image"
CONFIG_URL = "/api/search/image/config"
ADMIN = "/api/admin/image-search"


def photo(n=0):
    """Photo de requete distincte (le cache de requete est indexe par empreinte de la photo)."""
    return image_bytes(size=(40 + n, 40), color=(n % 255, 10, 10))


def run(user, data=None, **kwargs):
    return services.search(user, data or photo(), **kwargs)


def fail_code(user, client, data=None):
    with pytest.raises(ApiError) as info:
        run(user, data, client=client)
    return info.value


@pytest.fixture
def user(django_user_model):
    return django_user_model.objects.create_user(
        email="client@example.com", password="motdepasse123", is_verified=True)


@pytest.fixture
def catalog():
    """Trois produits publies, vecteurs orthogonaux unit(0..2), modeles principal et repli."""
    return [seed_product(f"Produit {i}", i, models=(PRIMARY, FALLBACK))[0] for i in range(3)]


def upload(data=None, name="photo.jpg"):
    return {"image": _file(photo() if data is None else data, name)}


def _file(data, name):
    from django.core.files.uploadedfile import SimpleUploadedFile
    return SimpleUploadedFile(name, data, content_type="image/jpeg")


# =====================================================================================
# 5. services.search
# =====================================================================================


@pytest.mark.django_db
def test_search_disabled_by_admin_setting(user, catalog):
    ImageSearchSettings.objects.update_or_create(pk=1, defaults={"enabled": False})
    client = FakeClient()

    exc = fail_code(user, client)

    assert (exc.status_code, exc.error_code) == (503, "IMAGE_SEARCH_DISABLED")
    assert client.calls == []


@pytest.mark.django_db
def test_search_disabled_without_api_key(user, catalog, settings):
    settings.OPENROUTER_API_KEY = ""

    assert fail_code(user, FakeClient()).error_code == "IMAGE_SEARCH_DISABLED"


@pytest.mark.django_db
def test_search_not_ready_without_any_index(user):
    client = FakeClient()

    exc = fail_code(user, client)

    assert (exc.status_code, exc.error_code) == (503, "IMAGE_SEARCH_NOT_READY")
    assert client.calls == []
    assert ImageSearchLog.objects.count() == 0


@pytest.mark.django_db
def test_search_returns_published_products_by_similarity(user):
    best, _ = seed_product("Meilleur", 0, vector=mix(0, 0.97))
    second, _ = seed_product("Second", 0, vector=mix(0, 0.90, noise_at=901))
    seed_product("Loin", 1)
    seed_product("Retire", 0, status=Product.Status.DRAFT)  # meme vecteur parfait, depublie
    client = FakeClient(default=unit(0))

    outcome = run(user, client=client)

    assert outcome.match == "similar"
    assert [p.id for p in outcome.products] == [best.id, second.id]
    assert outcome.scores[best.id] > outcome.scores[second.id]
    assert outcome.model == PRIMARY
    assert outcome.cache_hit is False
    assert client.calls == [(PRIMARY, 1)]
    log = ImageSearchLog.objects.get()
    assert (log.user, log.status, log.model) == (user, "succeeded", PRIMARY)
    assert log.results_count == 2
    assert log.counted and not log.cache_hit
    assert log.cost_usd == Decimal("0.0002")
    assert log.latency_ms is not None
    assert log.top_score == pytest.approx(0.97, abs=1e-3)
    assert outcome.quota["used"] == 1


@pytest.mark.django_db
def test_search_unpublished_product_does_not_skew_threshold(user):
    seed_product("Retire", 0, status=Product.Status.DRAFT)  # score 1.0 sans effet
    kept, _ = seed_product("Publie", 0, vector=mix(0, 0.6))

    outcome = run(user, client=FakeClient(default=unit(0)))

    assert [p.id for p in outcome.products] == [kept.id]


@pytest.mark.django_db
def test_search_limits_results_to_result_limit(user):
    for i in range(services.RESULT_LIMIT + 5):
        seed_product(f"P{i}", 0)

    outcome = run(user, client=FakeClient(default=unit(0)))

    assert len(outcome.products) == services.RESULT_LIMIT


@pytest.mark.django_db
def test_search_approximate_and_no_match_statuses(user):
    first, _ = seed_product("A", 0)

    approx = run(user, photo(1), client=FakeClient(default=mix(0, 0.36)))
    assert approx.match == "approximate"
    assert [p.id for p in approx.products] == [first.id]
    none = run(user, photo(2), client=FakeClient(default=mix(0, 0.10)))
    assert none.match == "none"
    assert none.products == []

    statuses = list(ImageSearchLog.objects.order_by("id").values_list("status", "results_count",
                                                                      "counted"))
    assert statuses == [("approx", 1, True), ("no_match", 0, True)]
    assert ImageSearchLog.objects.order_by("id").last().top_score == pytest.approx(0.10, abs=1e-3)


@pytest.mark.django_db
def test_search_same_photo_is_cache_hit_not_counted_and_no_network(user, catalog):
    client = FakeClient(default=unit(0))
    first = run(user, client=client)
    second = run(user, client=client)

    assert len(client.calls) == 1
    assert first.cache_hit is False and second.cache_hit is True
    assert [p.id for p in second.products] == [p.id for p in first.products]
    logs = list(ImageSearchLog.objects.order_by("id"))
    assert [(l.counted, l.cache_hit, l.cost_usd) for l in logs] == [
        (True, False, Decimal("0.0002")), (False, True, Decimal("0"))]
    assert second.quota["used"] == 1


@pytest.mark.django_db
def test_search_client_quota_exceeded_returns_429_with_details(user, catalog):
    config = ImageSearchSettings.load()
    config.daily_user_limit = 2
    config.save()
    client = FakeClient(default=unit(0))
    run(user, photo(1), client=client)
    run(user, photo(2), client=client)

    exc = fail_code(user, client, photo(3))

    assert (exc.status_code, exc.error_code) == (429, "IMAGE_SEARCH_QUOTA_EXCEEDED")
    assert exc.details["limit"] == 2
    assert exc.details["used"] == 2
    assert exc.details["remaining"] == 0
    assert "resets_at" in exc.details
    assert len(client.calls) == 2


@pytest.mark.django_db
def test_search_quota_is_per_user(user, django_user_model, catalog):
    other = django_user_model.objects.create_user(email="o@example.com", password="x1234567")
    config = ImageSearchSettings.load()
    config.daily_user_limit = 1
    config.save()
    client = FakeClient(default=unit(0))
    run(user, photo(1), client=client)

    assert run(other, photo(2), client=client).quota["used"] == 1


@pytest.mark.django_db
def test_search_quota_ignores_cache_hits_failures_and_yesterday(user, catalog):
    config = ImageSearchSettings.load()
    config.daily_user_limit = 1
    config.save()
    ImageSearchLog.objects.create(user=user, status="failed", counted=False)
    ImageSearchLog.objects.create(user=user, status="succeeded", cache_hit=True, counted=False)
    old = ImageSearchLog.objects.create(user=user, status="succeeded", counted=True)
    ImageSearchLog.objects.filter(pk=old.pk).update(created_at=timezone.now() - timedelta(days=2))

    assert services.user_quota(user)["used"] == 0
    assert run(user, client=FakeClient(default=unit(0))).quota["used"] == 1


@pytest.mark.django_db
def test_search_global_daily_cap_blocks_paid_searches_and_alerts_once(user, catalog, admin_client):
    config = ImageSearchSettings.load()
    config.daily_search_limit = 1
    config.save()
    client = FakeClient(default=unit(0))
    run(user, photo(1), client=client)

    for n in (2, 3):
        exc = fail_code(user, client, photo(n))
        assert (exc.status_code, exc.error_code) == (503, "IMAGE_SEARCH_BUDGET_EXHAUSTED")
    assert len(client.calls) == 1
    alerts = AdminNotification.objects.filter(recipient=admin_client.user)
    assert alerts.count() == 1
    assert alerts.get().link == services.ADMIN_LINK
    # Une photo deja en cache reste servie, sans etre decomptee.
    assert run(user, photo(1), client=client).cache_hit is True
    assert services.searches_today() == 1


@pytest.mark.django_db
@pytest.mark.parametrize("status", [503, 500, 0, 422])
def test_search_falls_back_to_secondary_model(user, catalog, status):
    client = FakeClient(err(status), unit(0))

    outcome = run(user, client=client)

    assert [m for m, _ in client.calls] == [PRIMARY, FALLBACK]
    assert outcome.model == FALLBACK
    assert outcome.products
    log = ImageSearchLog.objects.get()
    assert (log.model, log.status, log.counted) == (FALLBACK, "succeeded", True)
    if status == 0:  # delai depasse : appel facture, cout estime
        assert log.cost_usd == services.ESTIMATED_CALL_COST + Decimal("0.0002")


@pytest.mark.django_db
@pytest.mark.parametrize("status,fragment", [(401, "clé"), (402, "crédit")])
def test_search_no_fallback_on_auth_or_credit_error(user, catalog, admin_client, status, fragment):
    client = FakeClient(err(status), unit(0))

    exc = fail_code(user, client)

    assert (exc.status_code, exc.error_code) == (503, "IMAGE_SEARCH_UNAVAILABLE")
    assert len(client.calls) == 1
    assert fragment in AdminNotification.objects.get(recipient=admin_client.user).title
    log = ImageSearchLog.objects.get()
    assert (log.status, log.counted, log.error_code) == ("failed", False, "IMAGE_SEARCH_UNAVAILABLE")


@pytest.mark.django_db
def test_search_all_models_unavailable_logs_uncounted_failure(user, catalog):
    client = FakeClient(err(0), err(0))

    exc = fail_code(user, client)

    assert (exc.status_code, exc.error_code) == (503, "IMAGE_SEARCH_UNAVAILABLE")
    log = ImageSearchLog.objects.get()
    assert (log.status, log.counted, log.results_count) == ("failed", False, 0)
    assert log.cost_usd == services.ESTIMATED_CALL_COST * 2
    assert services.user_quota(user)["used"] == 0


@pytest.mark.django_db
def test_search_rejected_photo_is_422(user, catalog):
    exc = fail_code(user, FakeClient(err(422), err(400)))

    assert (exc.status_code, exc.error_code) == (422, "IMAGE_SEARCH_REJECTED")
    assert ImageSearchLog.objects.get().error_code == "IMAGE_SEARCH_REJECTED"


@pytest.mark.django_db
def test_search_unusable_vector_counts_as_provider_failure(user, catalog):
    client = FakeClient([[0.0] * DIM], unit(0))

    outcome = run(user, client=client)

    assert outcome.model == FALLBACK  # vecteur nul du principal -> 502 -> repli


@pytest.mark.django_db
def test_search_skips_model_without_index(user):
    seed_product("A", 0, models=(FALLBACK,))
    client = FakeClient(default=unit(0))

    outcome = run(user, client=client)

    assert outcome.model == FALLBACK
    assert client.calls == [(FALLBACK, 1)]


@pytest.mark.django_db
def test_search_day_is_computed_in_store_timezone(user):
    store = StoreSettings.load()
    store.timezone = "Africa/Algiers"  # UTC+1
    store.save()
    now = datetime(2026, 12, 19, 0, 30, tzinfo=dt_timezone.utc)  # 01h30 locale
    start, end = services.day_bounds(now)
    assert start.astimezone(dt_timezone.utc) == datetime(2026, 12, 18, 23, 0, tzinfo=dt_timezone.utc)
    assert end - start == timedelta(days=1)

    inside = ImageSearchLog.objects.create(user=user, status="succeeded", counted=True)
    outside = ImageSearchLog.objects.create(user=user, status="succeeded", counted=True)
    ImageSearchLog.objects.filter(pk=inside.pk).update(
        created_at=datetime(2026, 12, 18, 23, 30, tzinfo=dt_timezone.utc))
    ImageSearchLog.objects.filter(pk=outside.pk).update(
        created_at=datetime(2026, 12, 18, 22, 30, tzinfo=dt_timezone.utc))

    assert services.user_quota(user, now=now)["used"] == 1
    assert services.searches_today(now) == 1


# =====================================================================================
# 6. API publique
# =====================================================================================


@pytest.fixture
def transport(monkeypatch):
    """Installe un faux transport OpenRouter (renvoie `unit(0)` par defaut) ; liste d'appels."""
    calls = []

    def install(**kwargs):
        monkeypatch.setattr(openrouter, "_urllib_transport",
                            embedding_transport(calls=calls, **kwargs))
        return calls

    install(vector=unit(0))
    install.calls = calls
    return install


@pytest.mark.django_db
def test_config_guest_enabled_without_quota(api_client, catalog):
    response = api_client.get(CONFIG_URL)

    assert response.status_code == 200
    assert response.json() == {"enabled": True, "max_upload_mb": 8, "quota": None}


@pytest.mark.django_db
def test_config_authenticated_has_quota(auth_client, catalog):
    body = auth_client.get(CONFIG_URL).json()

    assert body["enabled"] is True
    assert body["quota"]["limit"] == 30
    assert body["quota"]["used"] == 0
    assert body["quota"]["remaining"] == 30


@pytest.mark.django_db
def test_config_disabled_cases(auth_client, catalog, settings):
    config = ImageSearchSettings.load()
    config.enabled = False
    config.save()
    assert auth_client.get(CONFIG_URL).json()["enabled"] is False
    assert auth_client.get(CONFIG_URL).json()["quota"] is None
    config.enabled = True
    config.save()
    settings.OPENROUTER_API_KEY = ""
    assert auth_client.get(CONFIG_URL).json()["enabled"] is False


@pytest.mark.django_db
def test_config_disabled_without_index(api_client):
    assert api_client.get(CONFIG_URL).json()["enabled"] is False


@pytest.mark.django_db
def test_search_post_requires_authentication(api_client):
    assert api_client.post(SEARCH_URL).status_code == 401
    assert api_client.post(SEARCH_URL, upload(), format="multipart").status_code == 401


@pytest.mark.django_db
def test_search_post_validation_errors(auth_client, catalog, settings, transport):
    missing = auth_client.post(SEARCH_URL, {}, format="multipart")
    assert missing.status_code == 400
    assert missing.json()["error"]["code"] == "VALIDATION_ERROR"
    assert "image" in missing.json()["error"]["details"]

    garbage = auth_client.post(SEARCH_URL, upload(b"pas une image"), format="multipart")
    assert garbage.status_code == 400
    assert "image" in garbage.json()["error"]["details"]

    empty = auth_client.post(SEARCH_URL, upload(b""), format="multipart")
    assert empty.status_code == 400

    gif = auth_client.post(SEARCH_URL, upload(image_bytes(fmt="GIF")), format="multipart")
    assert gif.status_code == 400

    settings.IMAGE_SEARCH_MAX_UPLOAD_SIZE = 1000
    big = auth_client.post(SEARCH_URL, upload(noise_png()), format="multipart")
    assert big.status_code == 400
    assert "image" in big.json()["error"]["details"]
    assert transport.calls == []


@pytest.mark.django_db
def test_search_post_success_shape(auth_client, transport):
    category = make_category("Garcons")
    top, _ = seed_product("Top", 0, vector=mix(0, 0.99), category=category)
    seed_product("Autre", 1)

    response = auth_client.post(SEARCH_URL, upload(), format="multipart")

    assert response.status_code == 200
    body = response.json()
    assert [card["id"] for card in body["data"]] == [str(top.id)] or \
        [card["id"] for card in body["data"]] == [top.id]
    meta = body["meta"]
    assert (meta["page"], meta["limit"], meta["total"], meta["match"]) == (
        1, services.RESULT_LIMIT, 1, "similar")
    assert meta["category"]["id"] in (category.id, str(category.id))
    assert meta["quota"]["used"] == 1 and meta["quota"]["remaining"] == 29
    sent = transport.calls[0]["body"]
    assert sent["model"] == PRIMARY
    assert sent["provider"]["data_collection"] == "deny"
    assert ImageSearchLog.objects.get().user == auth_client.user


@pytest.mark.django_db
def test_search_post_no_match_has_empty_data_and_no_category(auth_client, transport, catalog):
    transport(vector=unit(900))

    body = auth_client.post(SEARCH_URL, upload(), format="multipart").json()

    assert body["data"] == []
    assert body["meta"]["match"] == "none"
    assert body["meta"]["category"] is None


@pytest.mark.django_db
def test_search_post_quota_exceeded_429(auth_client, catalog, transport):
    config = ImageSearchSettings.load()
    config.daily_user_limit = 1
    config.save()
    assert auth_client.post(SEARCH_URL, upload(photo(1)), format="multipart").status_code == 200

    response = auth_client.post(SEARCH_URL, upload(photo(2)), format="multipart")

    assert response.status_code == 429
    error = response.json()["error"]
    assert error["code"] == "IMAGE_SEARCH_QUOTA_EXCEEDED"
    assert error["details"]["limit"] == 1 and error["details"]["remaining"] == 0


@pytest.mark.django_db
def test_search_post_provider_errors(auth_client, catalog, transport):
    transport(status=422)
    rejected = auth_client.post(SEARCH_URL, upload(photo(1)), format="multipart")
    assert rejected.status_code == 422
    assert rejected.json()["error"]["code"] == "IMAGE_SEARCH_REJECTED"

    transport(status=503)
    down = auth_client.post(SEARCH_URL, upload(photo(2)), format="multipart")
    assert down.status_code == 503
    assert down.json()["error"]["code"] == "IMAGE_SEARCH_UNAVAILABLE"


@pytest.mark.django_db
def test_search_post_when_disabled_503(auth_client, catalog):
    config = ImageSearchSettings.load()
    config.enabled = False
    config.save()

    response = auth_client.post(SEARCH_URL, upload(), format="multipart")

    assert response.status_code == 503
    assert response.json()["error"]["code"] == "IMAGE_SEARCH_DISABLED"


@pytest.mark.django_db
def test_search_post_is_throttled(auth_client):
    statuses = [auth_client.post(SEARCH_URL, {}, format="multipart").status_code
                for _ in range(11)]

    assert statuses[:10] == [400] * 10
    assert statuses[10] == 429
    response = auth_client.post(SEARCH_URL, {}, format="multipart")
    assert response.json()["error"]["code"] == "TOO_MANY_REQUESTS"


# =====================================================================================
# 7. API admin
# =====================================================================================

ADMIN_ROUTES = [("get", "/settings"), ("patch", "/settings"), ("get", "/stats"),
                ("post", "/reindex")]


@pytest.mark.django_db
@pytest.mark.parametrize("method,path", ADMIN_ROUTES)
def test_admin_routes_reject_guest_and_non_admin(api_client, auth_client, method, path):
    assert getattr(api_client, method)(ADMIN + path, {}, format="json").status_code == 401
    assert getattr(auth_client, method)(ADMIN + path, {}, format="json").status_code == 403


@pytest.mark.django_db
def test_admin_get_settings(admin_client, catalog):
    body = admin_client.get(f"{ADMIN}/settings").json()

    assert body["enabled"] is True
    assert body["daily_user_limit"] == 30
    assert body["daily_search_limit"] == 1000
    assert body["configured"] is True
    assert body["available"] is True
    assert body["models"] == [PRIMARY, FALLBACK]
    assert body["indexed_at"] is None
    assert body["searches_today"] == 0


@pytest.mark.django_db
def test_admin_settings_not_available_without_index_or_key(admin_client, settings):
    assert admin_client.get(f"{ADMIN}/settings").json()["available"] is False
    settings.OPENROUTER_API_KEY = ""
    body = admin_client.get(f"{ADMIN}/settings").json()
    assert body["configured"] is False


@pytest.mark.django_db
def test_admin_patch_settings_and_audit(admin_client):
    response = admin_client.patch(f"{ADMIN}/settings", {"daily_user_limit": 5, "enabled": False},
                                  format="json")

    assert response.status_code == 200
    assert response.json()["daily_user_limit"] == 5
    assert response.json()["enabled"] is False
    config = ImageSearchSettings.load()
    assert (config.daily_user_limit, config.enabled, config.daily_search_limit) == (5, False, 1000)
    log = AuditLog.objects.get(action="imagesearch.settings.update")
    assert log.actor == admin_client.user
    assert set(log.changes) == {"daily_user_limit", "enabled"}


@pytest.mark.django_db
def test_admin_patch_without_change_writes_no_audit(admin_client):
    response = admin_client.patch(f"{ADMIN}/settings", {"daily_user_limit": 30}, format="json")

    assert response.status_code == 200
    assert not AuditLog.objects.filter(action="imagesearch.settings.update").exists()


@pytest.mark.django_db
@pytest.mark.parametrize("payload,field", [
    ({"daily_user_limit": 0}, "daily_user_limit"),
    ({"daily_user_limit": 501}, "daily_user_limit"),
    ({"daily_search_limit": 0}, "daily_search_limit"),
    ({"daily_search_limit": 100_001}, "daily_search_limit"),
    ({"daily_user_limit": "abc"}, "daily_user_limit"),
    ({"enabled": "peut-etre"}, "enabled"),
])
def test_admin_patch_rejects_out_of_range(admin_client, payload, field):
    response = admin_client.patch(f"{ADMIN}/settings", payload, format="json")

    assert response.status_code == 400
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"
    assert field in response.json()["error"]["details"]


@pytest.mark.django_db
@pytest.mark.parametrize("payload", [{"daily_user_limit": 1}, {"daily_user_limit": 500},
                                     {"daily_search_limit": 1}, {"daily_search_limit": 100_000}])
def test_admin_patch_accepts_boundaries(admin_client, payload):
    assert admin_client.patch(f"{ADMIN}/settings", payload, format="json").status_code == 200


@pytest.mark.django_db
def test_admin_patch_empty_body_is_400(admin_client):
    response = admin_client.patch(f"{ADMIN}/settings", {}, format="json")

    assert response.status_code == 400
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
def test_admin_stats(admin_client, user, django_user_model, monkeypatch):
    other = django_user_model.objects.create_user(email="b@example.com", password="x1234567")
    product, image = seed_product("A", 0)
    ProductImageEmbedding.objects.update(cost_usd=Decimal("0.001"))
    ghost = add_image(make_product("B"), name="b.jpg")  # en attente
    broken = add_image(make_product("C"), name="c.jpg")  # abandonnee
    ProductImageEmbedding.objects.create(image=broken, model=PRIMARY, source=broken.image.name,
                                         vector=None, attempts=services.MAX_ATTEMPTS)
    ImageSearchLog.objects.create(user=user, status="succeeded", counted=True, latency_ms=100,
                                  cost_usd=Decimal("0.0002"))
    ImageSearchLog.objects.create(user=user, status="succeeded", cache_hit=True, latency_ms=300)
    ImageSearchLog.objects.create(user=other, status="approx", counted=True, latency_ms=200,
                                  cost_usd=Decimal("0.0002"))
    ImageSearchLog.objects.create(user=other, status="no_match", counted=True, latency_ms=0)
    ImageSearchLog.objects.create(user=other, status="failed", latency_ms=9000)
    old = ImageSearchLog.objects.create(user=user, status="succeeded", counted=True)
    ImageSearchLog.objects.filter(pk=old.pk).update(created_at=timezone.now() - timedelta(days=10))
    monkeypatch.setattr(services, "fetch_credits",
                        lambda **kw: {"total_credits": 10.0, "total_usage": 2.5})

    body = admin_client.get(f"{ADMIN}/stats").json()

    today = body["today"]
    assert today["searches"] == 5
    assert today["paid"] == 3
    assert today["cache_hits"] == 1
    assert today["approximate"] == 1
    assert today["no_match"] == 1
    assert today["failed"] == 1
    assert today["users"] == 2
    assert today["cost_usd"] == pytest.approx(0.0004)
    assert today["index_cost_usd"] == pytest.approx(0.001)
    assert today["avg_latency_ms"] == 150  # (100 + 300 + 200 + 0) / 4 : echec exclu
    assert body["last_30_days"]["searches"] == 6
    assert set(today) == {"searches", "paid", "cache_hits", "approximate", "no_match", "failed",
                          "users", "cost_usd", "index_cost_usd", "avg_latency_ms"}
    index = {row["model"]: row for row in body["index"]}
    assert set(index) == {PRIMARY, FALLBACK}
    assert index[PRIMARY] == {"model": PRIMARY, "total": 3, "indexed": 1, "pending": 1,
                              "failed": 1}
    assert index[FALLBACK]["indexed"] == 0 and index[FALLBACK]["pending"] == 3
    assert body["credits"]["remaining"] == 7.5


@pytest.mark.django_db
def test_admin_stats_empty_and_credits_unknown(admin_client, monkeypatch, settings):
    monkeypatch.setattr(services, "fetch_credits", lambda **kw: None)

    body = admin_client.get(f"{ADMIN}/stats").json()

    assert body["today"]["searches"] == 0
    assert body["today"]["avg_latency_ms"] is None
    assert body["credits"] is None
    settings.OPENROUTER_API_KEY = ""
    assert admin_client.get(f"{ADMIN}/stats").json()["credits"] is None


@pytest.mark.django_db
def test_admin_stats_credits_via_transport_are_cached(admin_client, monkeypatch):
    calls = []

    def transport(method, url, headers, body, timeout):
        calls.append(url)
        return 200, b'{"data": {"total_credits": 5, "total_usage": 1}}', {}

    monkeypatch.setattr(openrouter, "_urllib_transport", transport)

    first = admin_client.get(f"{ADMIN}/stats").json()["credits"]
    second = admin_client.get(f"{ADMIN}/stats").json()["credits"]

    assert first["remaining"] == second["remaining"] == 4.0
    assert len(calls) == 1 and calls[0].endswith("/credits")


@pytest.mark.django_db
def test_admin_reindex_failed_only_deletes_only_rows_without_vector(admin_client):
    _, good = seed_product("A", 0)
    bad = add_image(make_product("B"), name="b.jpg")
    ProductImageEmbedding.objects.create(image=bad, model=PRIMARY, source=bad.image.name,
                                         vector=None, attempts=3, error_code="IMAGE_REJECTED")

    response = admin_client.post(f"{ADMIN}/reindex", {"failed_only": True}, format="json")

    assert response.status_code == 200
    assert response.json()["reset"] == 1
    assert ProductImageEmbedding.objects.count() == 1
    assert ProductImageEmbedding.objects.get().image == good
    assert {row["model"] for row in response.json()["index"]} == {PRIMARY, FALLBACK}
    log = AuditLog.objects.get(action="imagesearch.reindex")
    assert log.changes == {"failed_only": True, "reset": 1}
    # La photo en echec est de nouveau en file.
    assert services.index_status(PRIMARY)["pending"] == 1


@pytest.mark.django_db
def test_admin_reindex_all_keeps_vectors_and_search_keeps_working(
        admin_client, auth_client, transport, settings):
    settings.IMAGE_SEARCH_FALLBACK_MODEL = ""
    product, _ = seed_product("A", 0)
    seed_product("B", 1)

    response = admin_client.post(f"{ADMIN}/reindex", {"failed_only": False}, format="json")

    assert response.status_code == 200
    assert response.json()["reset"] == 2
    assert ProductImageEmbedding.objects.filter(vector__isnull=False).count() == 2
    assert set(ProductImageEmbedding.objects.values_list("source", flat=True)) == {""}
    status = response.json()["index"][0]
    assert (status["indexed"], status["pending"]) == (0, 2)
    # Pendant la reconstruction, la recherche sert encore les anciens vecteurs.
    assert services.is_available() is True
    found = auth_client.post(SEARCH_URL, upload(), format="multipart")
    assert found.status_code == 200
    assert len(found.json()["data"]) == 1
    # Le prochain cycle remplace les vecteurs et rend les sources.
    assert services.index_pending(client=FakeClient(default=unit(0))) == {PRIMARY: 2}
    assert "" not in set(ProductImageEmbedding.objects.values_list("source", flat=True))
    assert services.index_status(PRIMARY)["pending"] == 0
    assert AuditLog.objects.get(action="imagesearch.reindex").changes["failed_only"] is False


@pytest.mark.django_db
def test_admin_reindex_defaults_to_full(admin_client):
    seed_product("A", 0)

    response = admin_client.post(f"{ADMIN}/reindex", {}, format="json")

    assert response.json()["reset"] == 1
    assert AuditLog.objects.get(action="imagesearch.reindex").changes["failed_only"] is False


# =====================================================================================
# 8. Commande index_product_images, scheduler, verrou
# =====================================================================================


def test_command_registered_in_scheduler():
    assert "index_product_images" in SCHEDULER_COMMANDS
    assert "index_product_images" in get_commands()


@pytest.fixture
def six_photos(settings):
    settings.IMAGE_SEARCH_FALLBACK_MODEL = ""
    settings.IMAGE_SEARCH_INDEX_BATCH = 1
    product = make_product("A")
    for i in range(6):
        add_image(product, position=i, name=f"p{i}.jpg")


@pytest.mark.django_db
def test_command_default_limits_batches_per_run_and_all_processes_queue(six_photos, monkeypatch):
    calls = []
    monkeypatch.setattr(openrouter, "_urllib_transport", embedding_transport(calls=calls))
    out = io.StringIO()

    call_command("index_product_images", stdout=out)
    assert len(calls) == 4  # MAX_BATCHES_PER_RUN lots de 1 photo
    assert ProductImageEmbedding.objects.filter(vector__isnull=False).count() == 4
    assert "Recherche par image" in out.getvalue()

    call_command("index_product_images", "--all", stdout=io.StringIO())
    assert len(calls) == 6
    assert ProductImageEmbedding.objects.filter(vector__isnull=False).count() == 6


@pytest.mark.django_db
def test_command_with_nothing_to_do_is_silent_and_makes_no_call(monkeypatch):
    calls = []
    monkeypatch.setattr(openrouter, "_urllib_transport", embedding_transport(calls=calls))
    out = io.StringIO()

    call_command("index_product_images", stdout=out)

    assert calls == []
    assert out.getvalue() == ""


@pytest.mark.django_db
def test_command_respects_lock(six_photos, monkeypatch):
    calls = []
    monkeypatch.setattr(openrouter, "_urllib_transport", embedding_transport(calls=calls))
    cache.set("imagesearch:index-lock", 1, 60)

    call_command("index_product_images", stdout=io.StringIO())

    assert calls == []
    assert ProductImageEmbedding.objects.count() == 0


@pytest.mark.django_db
def test_command_purges_old_logs_once_a_day(settings, monkeypatch):
    settings.IMAGE_SEARCH_RETENTION_DAYS = 30
    monkeypatch.setattr(openrouter, "_urllib_transport", embedding_transport())

    def old_log():
        log = ImageSearchLog.objects.create(status="succeeded")
        ImageSearchLog.objects.filter(pk=log.pk).update(
            created_at=timezone.now() - timedelta(days=45))
        return log

    old_log()
    call_command("index_product_images", stdout=io.StringIO())
    assert ImageSearchLog.objects.count() == 0

    old_log()
    call_command("index_product_images", stdout=io.StringIO())
    assert ImageSearchLog.objects.count() == 1  # deja purge aujourd'hui : pas de 2e passage


@pytest.mark.django_db
def test_command_reports_when_cycle_stopped(six_photos, monkeypatch, admin_client):
    monkeypatch.setattr(openrouter, "_urllib_transport", embedding_transport(status=402))
    out = io.StringIO()

    call_command("index_product_images", stdout=out)

    assert "stopped" in out.getvalue()
    assert AdminNotification.objects.filter(recipient=admin_client.user).count() == 1


# =====================================================================================
# Revue finale : modele en panne relegue, cout estime, delai de l'indexation
# =====================================================================================


@pytest.mark.django_db
def test_search_failing_primary_is_tried_last_during_cooldown(user, catalog):
    client = FakeClient(err(503), unit(0), unit(1))

    run(user, photo(1), client=client)
    second = run(user, photo(2), client=client)

    # 2e recherche : le repli d'abord, sans attendre une nouvelle panne du principal.
    assert [m for m, _ in client.calls] == [PRIMARY, FALLBACK, FALLBACK]
    assert second.model == FALLBACK

    cache.delete(services._cooldown_key(PRIMARY))  # fin du delai
    run(user, photo(3), client=client)
    assert client.calls[-1][0] == PRIMARY


@pytest.mark.django_db
def test_search_cooldown_still_tries_the_cooling_model_last(user, catalog):
    cache.set(services._cooldown_key(FALLBACK), True, 60)
    client = FakeClient(err(503), unit(0))

    outcome = run(user, client=client)

    assert [m for m, _ in client.calls] == [PRIMARY, FALLBACK]
    assert outcome.model == FALLBACK


@pytest.mark.django_db
@pytest.mark.parametrize("status", [422, 401])
def test_search_non_retryable_error_does_not_start_cooldown(user, catalog, status):
    with pytest.raises(ApiError):
        run(user, client=FakeClient(err(status), err(status)))

    assert cache.get(services._cooldown_key(PRIMARY)) is None


@pytest.mark.django_db
def test_admin_settings_estimated_cost_default_then_observed_average(admin_client, user):
    assert admin_client.get(f"{ADMIN}/settings").json()["estimated_cost_usd"] == "0.000100"

    for cost in ("0.000120", "0.000080", "0.000160"):
        ImageSearchLog.objects.create(user=user, model=PRIMARY, status="succeeded",
                                      cost_usd=Decimal(cost), counted=True)
    # Ni les hits de cache (gratuits) ni les recherches non decomptees ne faussent la moyenne.
    ImageSearchLog.objects.create(user=user, model=PRIMARY, status="succeeded",
                                  cost_usd=Decimal("0"), counted=False, cache_hit=True)
    ImageSearchLog.objects.create(user=user, model=PRIMARY, status="failed",
                                  cost_usd=Decimal("0.0004"), counted=False)

    assert admin_client.get(f"{ADMIN}/settings").json()["estimated_cost_usd"] == "0.000120"


@pytest.mark.django_db
def test_index_pending_uses_longer_timeout_than_search(monkeypatch, settings):
    settings.IMAGE_SEARCH_TIMEOUT = 8
    built = {}

    class Spy(FakeClient):
        def __init__(self, *args, timeout=None, **kwargs):
            super().__init__()
            built["timeout"] = timeout

    monkeypatch.setattr(services, "EmbeddingClient", Spy)
    services.index_pending()

    assert built["timeout"] == services.INDEX_TIMEOUT > settings.IMAGE_SEARCH_TIMEOUT
