"""Tests du Module 15 — essayage virtuel IA (`apps.tryon`) : client OpenRouter, images,
services (demande, worker), vues client et admin. Aucun appel reseau reel."""
import base64
import io
import json
import logging
from datetime import timedelta
from decimal import Decimal

import pytest
from django.core.files.base import ContentFile
from django.core.management import call_command
from django.db import OperationalError
from django.utils import timezone
from PIL import Image
from rest_framework.test import APIClient
from rest_framework_simplejwt.tokens import RefreshToken

from apps.backoffice.models import AdminNotification, AuditLog, StoreSettings
from apps.kids.models import Child
from apps.tryon import images, openrouter, prompts, services
from apps.tryon.models import TryOnRequest, TryOnResult, TryOnSettings
from apps.tryon.openrouter import OpenRouterClient, OpenRouterError
from tests.test_catalog import make_category, make_product


@pytest.fixture(autouse=True)
def _media_tmp(settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path


# --- helpers -----------------------------------------------------------------------


def png_bytes(size=(300, 400), color=(200, 30, 30), mode="RGB", fmt="PNG"):
    buffer = io.BytesIO()
    Image.new(mode, size, color).save(buffer, format=fmt)
    return buffer.getvalue()


def fake_transport(status=200, body=None, headers=None, calls=None):
    """Transport OpenRouter factice ; `calls` collecte les requetes."""
    if body is None:
        body = {"data": [{"b64_json": base64.b64encode(png_bytes((600, 800))).decode(),
                          "media_type": "image/png"}], "usage": {"cost": 0.0123}}

    def transport(method, url, hdrs, payload, timeout):
        if calls is not None:
            calls.append({"method": method, "url": url, "headers": hdrs,
                          "body": json.loads(payload) if payload else None, "timeout": timeout})
        raw = body if isinstance(body, (bytes, bytearray)) else json.dumps(body).encode()
        return status, raw, headers or {}

    return transport


class FakeClient:
    """Client factice pour `services.process` : une reponse (image ou erreur) par appel."""

    def __init__(self, *outcomes):
        self.outcomes = list(outcomes)
        self.calls = []

    def generate_image(self, *, model, prompt, images, params=None):
        self.calls.append({"model": model, "prompt": prompt, "images": images, "params": params})
        outcome = self.outcomes.pop(0)
        if isinstance(outcome, Exception):
            raise outcome
        return outcome


def generated(cost=0.02, model="m", data=None):
    return openrouter.GeneratedImage(data=data or png_bytes((600, 800)), media_type="image/png",
                                     cost_usd=cost, model=model, provider="p", latency_ms=5)


def err(status, model="m"):
    return OpenRouterError(f"HTTP {status}", status=status, model=model)


def make_user(django_user_model, email):
    return django_user_model.objects.create_user(email=email, password="motdepasse123",
                                                 is_verified=True)


def client_for(user):
    client = APIClient()
    client.credentials(
        HTTP_AUTHORIZATION=f"Bearer {RefreshToken.for_user(user).access_token}")
    client.user = user
    return client


@pytest.fixture
def user(db, django_user_model):
    return make_user(django_user_model, "essayeur@example.com")


@pytest.fixture
def other_client(db, django_user_model):
    return client_for(make_user(django_user_model, "autre@example.com"))


def top(name="T-shirt"):
    return make_product(name, with_image=True)


def bottom(name="Jean slim"):
    return make_product(name, with_image=True)


def ids(*products):
    return [p.pk for p in products]


def create(user, *products, mannequin="6-9"):
    return services.request_tryon(user, ids(*products), mannequin)


# --- OpenRouterClient ---------------------------------------------------------------


def test_client_sends_expected_body():
    calls = []
    client = OpenRouterClient("secret", base_url="https://x.invalid/api/v1",
                              transport=fake_transport(calls=calls, headers={
                                  "X-Provider-Name": "Acme"}))
    out = client.generate_image(model="vendor/model", prompt="hello", images=[b"abc", b"def"],
                                params={"resolution": "1K", "quality": "low"})
    call = calls[0]
    assert call["method"] == "POST"
    assert call["url"] == "https://x.invalid/api/v1/images"
    assert call["headers"]["Authorization"] == "Bearer secret"
    body = call["body"]
    assert body["model"] == "vendor/model"
    assert body["prompt"] == "hello"
    assert body["n"] == 1
    assert body["resolution"] == "1K" and body["quality"] == "low"
    refs = [r["image_url"]["url"] for r in body["input_references"]]
    assert refs == ["data:image/jpeg;base64," + base64.b64encode(b"abc").decode(),
                    "data:image/jpeg;base64," + base64.b64encode(b"def").decode()]
    assert out.cost_usd == pytest.approx(0.0123)
    assert out.model == "vendor/model"
    assert out.provider == "Acme"
    assert out.media_type == "image/png"
    assert Image.open(io.BytesIO(out.data)).size == (600, 800)


def test_client_default_key_and_timeout_from_settings(settings):
    settings.TRYON_TIMEOUT = 33
    calls = []
    client = OpenRouterClient(transport=fake_transport(calls=calls))
    client.generate_image(model="m", prompt="p", images=[])
    assert calls[0]["headers"]["Authorization"] == "Bearer test-openrouter-key"
    assert calls[0]["timeout"] == 33


@pytest.mark.parametrize("status", [0, 408, 429, 500, 502, 503, 504, 524, 529])
def test_error_retryable(status):
    assert OpenRouterError("x", status=status).retryable


@pytest.mark.parametrize("status", [400, 401, 402, 403, 404, 413, 422])
def test_error_not_retryable(status):
    assert not OpenRouterError("x", status=status).retryable


def test_error_classification():
    assert OpenRouterError("x", status=401).is_auth_error
    assert OpenRouterError("x", status=403).is_auth_error
    assert not OpenRouterError("x", status=402).is_auth_error
    assert OpenRouterError("x", status=402).is_credit_error
    for status in (400, 413, 422):
        assert OpenRouterError("x", status=status).is_rejected
    assert not OpenRouterError("x", status=500).is_rejected


def test_client_http_error_maps_status_and_message():
    client = OpenRouterClient(transport=fake_transport(
        status=429, body={"error": {"message": "slow down"}}))
    with pytest.raises(OpenRouterError) as exc:
        client.generate_image(model="m", prompt="p", images=[])
    assert exc.value.status == 429 and exc.value.retryable
    assert "slow down" in str(exc.value)
    assert exc.value.model == "m"


def test_client_non_json_error_body():
    client = OpenRouterClient(transport=fake_transport(status=502, body=b"<html>bad</html>"))
    with pytest.raises(OpenRouterError) as exc:
        client.generate_image(model="m", prompt="p", images=[])
    assert exc.value.status == 502 and "HTTP 502" in str(exc.value)


def test_client_network_error_is_status_zero():
    def boom(*args):
        raise TimeoutError("timed out")

    client = OpenRouterClient(transport=boom)
    with pytest.raises(OpenRouterError) as exc:
        client.generate_image(model="m", prompt="p", images=[])
    assert exc.value.status == 0 and exc.value.retryable


def test_client_truncated_response_is_network_error():
    """Reponse tronquee / ligne de statut invalide (http.client.HTTPException, hors OSError)."""
    import http.client

    def truncated(*args):
        raise http.client.IncompleteRead(b"partial")

    with pytest.raises(OpenRouterError) as exc:
        OpenRouterClient(transport=truncated).generate_image(model="m", prompt="p", images=[])
    assert exc.value.status == 0 and exc.value.retryable
    assert OpenRouterClient(transport=truncated).credits() is None


def test_client_200_without_image_is_502():
    client = OpenRouterClient(transport=fake_transport(body={"data": [], "usage": {"cost": 1}}))
    with pytest.raises(OpenRouterError) as exc:
        client.generate_image(model="m", prompt="p", images=[])
    assert exc.value.status == 502 and exc.value.retryable


def test_client_missing_cost_defaults_to_zero():
    body = {"data": [{"b64_json": base64.b64encode(b"x").decode()}]}
    out = OpenRouterClient(transport=fake_transport(body=body)).generate_image(
        model="m", prompt="p", images=[])
    assert out.cost_usd == 0.0
    assert out.media_type == "image/png"


def test_client_credits():
    calls = []
    client = OpenRouterClient(transport=fake_transport(
        body={"data": {"total_credits": 10, "total_usage": 2.5}}, calls=calls))
    assert client.credits() == {"total_credits": 10.0, "total_usage": 2.5}
    assert calls[0]["method"] == "GET" and calls[0]["url"].endswith("/credits")


def test_client_credits_none_on_error():
    assert OpenRouterClient(transport=fake_transport(status=500, body={})).credits() is None

    def boom(*args):
        raise OSError("down")

    assert OpenRouterClient(transport=boom).credits() is None
    assert OpenRouterClient(transport=fake_transport(body=b"nope")).credits() is None


def test_default_transport_is_blocked_in_tests():
    with pytest.raises(AssertionError):
        OpenRouterClient().generate_image(model="m", prompt="p", images=[])


# --- images ------------------------------------------------------------------------


def test_prepare_reference_downsizes_to_1024():
    out = images.prepare_reference(png_bytes((3000, 2000)))
    image = Image.open(io.BytesIO(out))
    assert image.format == "JPEG"
    assert max(image.size) == 1024


def test_prepare_reference_upscales_tiny_image_to_min_side():
    out = images.prepare_reference(png_bytes((100, 200)))
    assert min(Image.open(io.BytesIO(out)).size) == images.REFERENCE_MIN_SIDE


def test_prepare_reference_flattens_rgba_on_white():
    out = images.prepare_reference(png_bytes((300, 300), color=(0, 0, 0, 0), mode="RGBA"))
    image = Image.open(io.BytesIO(out))
    assert image.mode == "RGB"
    r, g, b = image.getpixel((150, 150))
    assert min(r, g, b) >= 250


def test_prepare_reference_applies_exif_orientation():
    image = Image.new("RGB", (300, 500), (10, 10, 10))
    exif = Image.Exif()
    exif[0x0112] = 6  # rotation 90
    buffer = io.BytesIO()
    image.save(buffer, format="JPEG", exif=exif)
    out = Image.open(io.BytesIO(images.prepare_reference(buffer.getvalue())))
    assert out.size == (500, 300)


def test_prepare_reference_invalid_raises():
    with pytest.raises(images.ImageError):
        images.prepare_reference(b"not an image")


def test_prepare_field_empty_raises():
    with pytest.raises(images.ImageError):
        images.prepare_field(None)


def test_mannequin_reference_for_each_age_range():
    for code in ("0-2", "3-5", "6-9", "10-13", "14-18"):
        assert images.mannequin_reference(code)
    with pytest.raises(images.ImageError):
        images.mannequin_reference("99-99")


def test_encode_result_webp_and_resize():
    data, ext = images.encode_result(png_bytes((2400, 1800)))
    assert ext == "webp"
    image = Image.open(io.BytesIO(data))
    assert image.format == "WEBP" and max(image.size) == images.RESULT_MAX_SIDE


def test_encode_result_invalid_raises():
    with pytest.raises(images.ImageError):
        images.encode_result(b"junk")


# --- prompts -----------------------------------------------------------------------


def test_build_prompt_orders_references_and_mentions_slots():
    prompt = prompts.build_prompt([{"name": "Robe rouge", "slot": "full_body"},
                                   {"name": "Baskets", "slot": "shoes"}])
    assert prompt.startswith("Image 1 is a child-size retail display mannequin.")
    assert 'Image 2 shows the shop product "Robe rouge".' in prompt
    assert 'Image 3 shows the shop product "Baskets".' in prompt
    assert prompt.index("image 2") < prompt.index("image 3")
    assert "one-piece garment" in prompt and "on the feet" in prompt


def test_build_prompt_cleans_label():
    prompt = prompts.build_prompt([{"name": 'Veste "cool"\nnoire', "slot": "outerwear"}])
    assert '"cool"' not in prompt
    assert "Veste cool noire" in prompt
    assert prompts.clean_label("") == "garment"
    assert len(prompts.clean_label("x" * 200)) == prompts.NAME_MAX_LENGTH


def test_prompt_version_is_in_cache_key(db):
    p = top()
    items = services.resolve_items(ids(p))
    key1 = services.cache_key(items, "6-9")
    assert services.cache_key(items, "3-5") != key1
    original = prompts.PROMPT_VERSION
    try:
        prompts.PROMPT_VERSION = "999"
        assert services.cache_key(items, "6-9") != key1
    finally:
        prompts.PROMPT_VERSION = original


def test_slot_order_is_dressing_order(db):
    shoes = make_product("Baskets", with_image=True)
    veste = make_product("Veste", with_image=True)
    haut = make_product("T-shirt", with_image=True)
    bas = make_product("Jean", with_image=True)
    items = services.resolve_items(ids(shoes, veste, haut, bas))
    assert [i["slot"] for i in items] == ["top", "bottom", "outerwear", "shoes"]


# --- request_tryon -----------------------------------------------------------------


@pytest.mark.django_db
def test_request_unavailable_when_disabled(user):
    p = top()
    config = TryOnSettings.load()
    config.enabled = False
    config.save()
    with pytest.raises(services.ApiError) as exc:
        create(user, p)
    assert exc.value.status_code == 503 and exc.value.error_code == "TRYON_UNAVAILABLE"


@pytest.mark.django_db
def test_request_unavailable_without_key(user, settings):
    p = top()
    settings.OPENROUTER_API_KEY = ""
    with pytest.raises(services.ApiError) as exc:
        create(user, p)
    assert exc.value.status_code == 503 and exc.value.error_code == "TRYON_UNAVAILABLE"
    assert TryOnResult.objects.count() == 0


@pytest.mark.django_db
def test_request_unknown_or_unpublished_product_404(user):
    import uuid

    draft = make_product("Brouillon", status="draft", with_image=True)
    for pid in (uuid.uuid4(), draft.pk):
        with pytest.raises(services.ApiError) as exc:
            services.request_tryon(user, [pid], "6-9")
        assert exc.value.status_code == 404


@pytest.mark.django_db
def test_request_not_eligible_422(user):
    p = make_product("Écharpe", with_image=True)
    with pytest.raises(services.ApiError) as exc:
        create(user, p)
    assert exc.value.status_code == 422 and exc.value.error_code == "TRYON_NOT_ELIGIBLE"
    assert exc.value.details == {"product_ids": [str(p.pk)]}


@pytest.mark.django_db
def test_request_slot_conflict_two_tops(user):
    with pytest.raises(services.ApiError) as exc:
        create(user, top("T-shirt"), top("Chemise"))
    assert exc.value.status_code == 422 and exc.value.error_code == "TRYON_SLOT_CONFLICT"
    assert exc.value.details == {"slots": ["top"]}


@pytest.mark.django_db
def test_request_slot_conflict_dress_with_bottom(user):
    dress = make_product("Robe", with_image=True)
    with pytest.raises(services.ApiError) as exc:
        create(user, dress, bottom())
    assert exc.value.error_code == "TRYON_SLOT_CONFLICT"
    assert set(exc.value.details["slots"]) == {"full_body", "bottom"}


@pytest.mark.django_db
def test_request_dress_with_outerwear_and_shoes_ok(user):
    dress = make_product("Robe", with_image=True)
    veste = make_product("Veste", with_image=True)
    shoes = make_product("Baskets", with_image=True)
    result, created = create(user, dress, veste, shoes)
    assert created and [i["slot"] for i in result.items] == ["full_body", "outerwear", "shoes"]


@pytest.mark.django_db
def test_request_creates_pending_result_and_counted_request(user):
    result, created = create(user, top(), bottom())
    assert created is True
    assert result.status == TryOnResult.Status.PENDING
    assert result.mannequin == "6-9"
    assert result.prompt_version == prompts.PROMPT_VERSION
    req = TryOnRequest.objects.get()
    assert req.user == user and req.result == result
    assert req.counted is True and req.cache_hit is False


@pytest.mark.django_db
def test_request_same_outfit_served_without_counting(user, django_user_model):
    p1, p2 = top(), bottom()
    result, _ = create(user, p1, p2)
    result.status = TryOnResult.Status.SUCCEEDED
    result.save()
    second = make_user(django_user_model, "second@example.com")
    again, created = create(second, p2, p1)  # ordre different : meme cle
    assert created is False and again.pk == result.pk
    again.refresh_from_db()
    assert again.hit_count == 1 and again.last_used_at is not None
    hit = TryOnRequest.objects.get(user=second)
    assert hit.cache_hit is True and hit.counted is False
    assert services.user_quota(second)["used"] == 0
    assert TryOnResult.objects.count() == 1


@pytest.mark.django_db
def test_request_same_user_repeat_not_counted_twice(user):
    p = top()
    create(user, p)
    create(user, p)
    assert services.user_quota(user)["used"] == 1


@pytest.mark.django_db
def test_request_different_mannequin_is_different_result(user):
    p = top()
    a, _ = create(user, p, mannequin="6-9")
    b, _ = create(user, p, mannequin="3-5")
    assert a.pk != b.pk


@pytest.mark.django_db
def test_request_failed_result_is_relaunched(user):
    p = top()
    result, _ = create(user, p)
    result.status = TryOnResult.Status.FAILED
    result.error_code = "TRYON_TIMEOUT"
    result.attempts = 2
    result.save()
    again, created = create(user, p)
    assert created is True and again.pk == result.pk
    again.refresh_from_db()
    assert again.status == TryOnResult.Status.PENDING
    assert again.error_code == "" and again.attempts == 0
    # Deux demandes, mais seule celle en cours est decomptee.
    assert TryOnRequest.objects.count() == 2
    assert TryOnRequest.objects.filter(counted=True).count() == 1
    assert services.user_quota(user)["used"] == 1


@pytest.mark.django_db
def test_quota_exceeded_429_with_details(user):
    config = TryOnSettings.load()
    config.daily_user_limit = 2
    config.save()
    create(user, top("T-shirt"))
    create(user, bottom("Jean"))
    with pytest.raises(services.ApiError) as exc:
        create(user, make_product("Veste", with_image=True))
    assert exc.value.status_code == 429 and exc.value.error_code == "TRYON_QUOTA_EXCEEDED"
    assert exc.value.details["limit"] == 2
    assert exc.value.details["used"] == 2
    assert exc.value.details["remaining"] == 0
    assert "resets_at" in exc.value.details
    assert TryOnResult.objects.count() == 2


@pytest.mark.django_db
def test_quota_cache_hit_allowed_when_quota_exhausted(user, django_user_model):
    config = TryOnSettings.load()
    config.daily_user_limit = 1
    config.save()
    p = top()
    other = make_user(django_user_model, "o@example.com")
    result, _ = create(other, p)
    result.status = TryOnResult.Status.SUCCEEDED
    result.save()
    create(user, bottom())  # consomme le quota de `user`
    again, created = create(user, p)
    assert created is False and again.pk == result.pk


@pytest.mark.django_db
def test_failed_generations_do_not_count_in_quota(user):
    config = TryOnSettings.load()
    config.daily_user_limit = 1
    config.save()
    p = top()
    result, _ = create(user, p)
    assert services.user_quota(user)["remaining"] == 0
    result.status = TryOnResult.Status.FAILED
    result.save()
    assert services.user_quota(user)["used"] == 0
    assert services.user_quota(user)["remaining"] == 1
    again, created = create(user, p)
    assert created is True


@pytest.mark.django_db
def test_quota_day_uses_store_timezone(user):
    store = StoreSettings.load()
    store.timezone = "Pacific/Auckland"  # UTC+12/13
    store.save()
    now = timezone.now()
    start, end = services.day_bounds(now)
    assert end - start == timedelta(days=1)
    assert start.utcoffset() != timedelta(0)
    assert str(start.tzinfo) == "Pacific/Auckland"
    p = top()
    result, _ = create(user, p)
    # Demande faite avant le debut de la journee locale : ne compte plus.
    TryOnRequest.objects.update(created_at=start - timedelta(minutes=1))
    assert services.user_quota(user, now=now)["used"] == 0
    TryOnRequest.objects.update(created_at=start + timedelta(minutes=1))
    assert services.user_quota(user, now=now)["used"] == 1


@pytest.mark.django_db
def test_day_bounds_invalid_timezone_falls_back():
    store = StoreSettings.load()
    store.timezone = "Mars/Olympus"
    store.save()
    assert str(services.store_timezone()) == "Africa/Algiers"


@pytest.mark.django_db
def test_budget_exhausted_by_spend(user):
    config = TryOnSettings.load()
    config.daily_budget_usd = Decimal("0.50")
    config.save()
    old = TryOnResult.objects.create(cache_key="a" * 64, status="succeeded", mannequin="6-9",
                                     prompt_version="1", cost_usd=Decimal("0.495"),
                                     completed_at=timezone.now())
    assert old
    with pytest.raises(services.ApiError) as exc:
        create(user, top())
    assert exc.value.status_code == 503 and exc.value.error_code == "TRYON_BUDGET_EXHAUSTED"
    assert TryOnRequest.objects.count() == 0


@pytest.mark.django_db
def test_budget_counts_in_flight_reservations(user, django_user_model, settings):
    settings.TRYON_ESTIMATED_COST_USD = 0.10
    config = TryOnSettings.load()
    config.daily_budget_usd = Decimal("0.15")
    config.save()
    create(user, top("T-shirt"))      # 0 + 0 + 0.10 estime <= 0.15 : accepte
    u2 = make_user(django_user_model, "u2@example.com")
    with pytest.raises(services.ApiError) as exc:
        create(u2, bottom("Jean"))     # 0.10 reserve + 0.10 estime > 0.15
    assert exc.value.error_code == "TRYON_BUDGET_EXHAUSTED"


@pytest.mark.django_db
def test_budget_exhausted_alerts_admins_once(user, admin_client, django_user_model):
    config = TryOnSettings.load()
    config.daily_budget_usd = Decimal("0.01")
    config.save()
    TryOnResult.objects.create(cache_key="b" * 64, status="succeeded", mannequin="6-9",
                               prompt_version="1", cost_usd=Decimal("0.01"),
                               completed_at=timezone.now())
    for _ in range(2):
        with pytest.raises(services.ApiError):
            create(user, top())
    assert AdminNotification.objects.filter(recipient=admin_client.user).count() == 1


@pytest.mark.django_db
def test_budget_ignores_yesterdays_spend(user):
    config = TryOnSettings.load()
    config.daily_budget_usd = Decimal("0.50")
    config.save()
    TryOnResult.objects.create(cache_key="c" * 64, status="succeeded", mannequin="6-9",
                               prompt_version="1", cost_usd=Decimal("5"),
                               completed_at=timezone.now() - timedelta(days=2))
    result, created = create(user, top())
    assert created


# --- process -----------------------------------------------------------------------


def pending_result(user, *products, mannequin="6-9"):
    result, _ = create(user, *(products or (top(),)), mannequin=mannequin)
    return services.claim_next() or result


@pytest.mark.django_db
def test_claim_next_oldest_first_and_marks_processing(user, django_user_model):
    a, _ = create(user, top("T-shirt"))
    u2 = make_user(django_user_model, "u2@example.com")
    b, _ = create(u2, bottom("Jean"))
    claimed = services.claim_next()
    assert claimed.pk == a.pk
    assert claimed.status == TryOnResult.Status.PROCESSING
    assert claimed.attempts == 1 and claimed.started_at is not None
    assert services.claim_next().pk == b.pk
    assert services.claim_next() is None


@pytest.mark.django_db
def test_process_success(user):
    result = pending_result(user)
    client = FakeClient(generated(cost=0.0234, model="black-forest-labs/flux-3-1-image"))
    out = services.process(result, client=client)
    out.refresh_from_db()
    assert out.status == TryOnResult.Status.SUCCEEDED
    assert out.image and out.image.name.endswith(".webp")
    assert out.cost_usd == Decimal("0.0234")
    assert out.model == "black-forest-labs/flux-3-1-image"
    assert out.latency_ms is not None and out.completed_at is not None
    assert out.error_code == ""
    call = client.calls[0]
    assert call["model"] == "black-forest-labs/flux-3-1-image"
    assert len(call["images"]) == 2  # mannequin + 1 article
    assert call["params"]["aspect_ratio"] == "3:4"
    assert "Image 2 shows" in call["prompt"]


@pytest.mark.django_db
@pytest.mark.parametrize("status", [429, 500, 524, 0])
def test_process_falls_back_after_retryable_error(user, status, settings):
    result = pending_result(user)
    client = FakeClient(err(status), generated(cost=0.03, model="meta/muse-image-2"))
    out = services.process(result, client=client)
    assert out.status == TryOnResult.Status.SUCCEEDED
    assert out.model == settings.TRYON_FALLBACK_MODEL
    assert [c["model"] for c in client.calls] == [settings.TRYON_MODEL,
                                                  settings.TRYON_FALLBACK_MODEL]
    expected = Decimal("0.03") + (services.estimated_cost() if status == 0 else 0)
    assert out.cost_usd == expected


@pytest.mark.django_db
def test_process_falls_back_after_rejection(user):
    result = pending_result(user)
    out = services.process(result, client=FakeClient(err(422), generated()))
    assert out.status == TryOnResult.Status.SUCCEEDED
    assert out.model == "meta/muse-image-2"


@pytest.mark.django_db
def test_process_falls_back_after_unreadable_image(user):
    result = pending_result(user)
    out = services.process(result, client=FakeClient(generated(data=b"junk"), generated()))
    assert out.status == TryOnResult.Status.SUCCEEDED
    assert out.model == "meta/muse-image-2"


@pytest.mark.django_db
def test_process_both_models_fail_marks_failed(user):
    result = pending_result(user)
    out = services.process(result, client=FakeClient(err(500), err(503)))
    assert out.status == TryOnResult.Status.FAILED
    assert out.error_code == "TRYON_PROVIDER_ERROR"
    assert not out.image


@pytest.mark.django_db
def test_process_rejected_error_code(user):
    result = pending_result(user)
    out = services.process(result, client=FakeClient(err(422), err(400)))
    assert out.error_code == "TRYON_REJECTED"


@pytest.mark.django_db
@pytest.mark.parametrize("status,code", [(401, "TRYON_PROVIDER_AUTH"),
                                         (402, "TRYON_PROVIDER_CREDITS")])
def test_process_auth_or_credit_error_stops_and_alerts(user, admin_client, status, code):
    result = pending_result(user)
    client = FakeClient(err(status))
    out = services.process(result, client=client)
    assert out.status == TryOnResult.Status.FAILED and out.error_code == code
    assert len(client.calls) == 1  # pas de repli
    notif = AdminNotification.objects.get(recipient=admin_client.user)
    assert "OpenRouter" in notif.title and notif.link == "/settings/tryon"


@pytest.mark.django_db
def test_process_auth_alert_throttled(user, admin_client, django_user_model):
    for i in range(2):
        u = make_user(django_user_model, f"x{i}@example.com")
        result = pending_result(u, top(f"T-shirt {i}") if i == 0 else bottom("Jean"))
        services.process(result, client=FakeClient(err(401)))
    assert AdminNotification.objects.filter(recipient=admin_client.user).count() == 1


@pytest.mark.django_db
def test_process_timeouts_count_estimated_cost(user):
    result = pending_result(user)
    out = services.process(result, client=FakeClient(err(0), err(0)))
    assert out.status == TryOnResult.Status.FAILED
    assert out.error_code == "TRYON_TIMEOUT"
    assert out.cost_usd == services.estimated_cost() * 2


@pytest.mark.django_db
def test_process_missing_source_photo(user):
    p = top()
    result = pending_result(user, p)
    p.images.all().delete()
    client = FakeClient()
    out = services.process(result, client=client)
    assert out.status == TryOnResult.Status.FAILED
    assert out.error_code == "TRYON_SOURCE_MISSING"
    assert client.calls == []


@pytest.mark.django_db
def test_process_without_fallback_model(user, settings):
    settings.TRYON_FALLBACK_MODEL = ""
    result = pending_result(user)
    client = FakeClient(err(500))
    out = services.process(result, client=client)
    assert out.status == TryOnResult.Status.FAILED and len(client.calls) == 1


@pytest.mark.django_db
def test_process_uses_injected_transport_via_real_client(user, monkeypatch):
    calls = []
    transport = fake_transport(calls=calls)
    monkeypatch.setattr(services, "OpenRouterClient",
                        lambda: OpenRouterClient("k", transport=transport))
    result = pending_result(user)
    out = services.process(result)
    assert out.status == TryOnResult.Status.SUCCEEDED
    assert calls[0]["body"]["model"] == "black-forest-labs/flux-3-1-image"
    assert len(calls[0]["body"]["input_references"]) == 2


# --- expiration / reprise / purge / battement ---------------------------------------


@pytest.mark.django_db
def test_expire_if_stuck(user):
    result, _ = create(user, top())
    services.expire_if_stuck(result, now=timezone.now() + timedelta(minutes=1))
    result.refresh_from_db()
    assert result.status == TryOnResult.Status.PENDING
    services.expire_if_stuck(result, now=timezone.now() + timedelta(minutes=6))
    result.refresh_from_db()
    assert result.status == TryOnResult.Status.FAILED
    assert result.error_code == "TRYON_TIMEOUT" and result.completed_at


@pytest.mark.django_db
def test_expire_if_stuck_ignores_processing(user):
    result = pending_result(user)
    services.expire_if_stuck(result, now=timezone.now() + timedelta(hours=1))
    result.refresh_from_db()
    assert result.status == TryOnResult.Status.PROCESSING


@pytest.mark.django_db
def test_recover_stale_requeues_then_fails(user):
    result = pending_result(user)
    later = timezone.now() + services.stale_after() + timedelta(seconds=5)
    assert services.recover_stale(now=timezone.now()) == (0, 0)
    assert services.recover_stale(now=later) == (1, 0)
    result.refresh_from_db()
    assert result.status == TryOnResult.Status.PENDING and result.started_at is None
    result = services.claim_next()
    assert result.attempts == 2
    requeued, failed = services.recover_stale(now=later + services.stale_after())
    result.refresh_from_db()
    assert requeued == 0 and failed >= 1
    assert result.status == TryOnResult.Status.FAILED
    assert result.error_code == "TRYON_TIMEOUT"


@pytest.mark.django_db
def test_cleanup_retention(user, settings):
    settings.TRYON_RETENTION_DAYS = 30
    now = timezone.now()
    old = TryOnResult.objects.create(cache_key="d" * 64, status="succeeded", mannequin="6-9",
                                     prompt_version="1", last_used_at=now - timedelta(days=31))
    old.image.save("old.webp", ContentFile(b"x"), save=True)
    path = old.image.path
    fresh = TryOnResult.objects.create(cache_key="e" * 64, status="succeeded", mannequin="6-9",
                                       prompt_version="1", last_used_at=now - timedelta(days=1))
    pending = TryOnResult.objects.create(cache_key="f" * 64, status="pending", mannequin="6-9",
                                         prompt_version="1", last_used_at=now - timedelta(days=100))
    old_failed = TryOnResult.objects.create(cache_key="9" * 64, status="failed", mannequin="6-9",
                                            prompt_version="1", last_used_at=now,
                                            completed_at=now - timedelta(days=8))
    assert services.cleanup(now=now) == 2
    remaining = set(TryOnResult.objects.values_list("pk", flat=True))
    assert remaining == {fresh.pk, pending.pk}
    import os
    assert not os.path.exists(path)
    assert old_failed.pk not in remaining


@pytest.mark.django_db
def test_heartbeat_sets_worker_seen():
    assert TryOnSettings.load().worker_seen_at is None
    now = timezone.now()
    services.heartbeat(now)
    assert TryOnSettings.load().worker_seen_at == now


# --- commande worker -----------------------------------------------------------------


@pytest.mark.django_db
def test_worker_once_processes_queue(user, django_user_model, monkeypatch):
    create(user, top("T-shirt"))
    create(make_user(django_user_model, "u2@example.com"), bottom("Jean"))
    seen = []

    def fake_process(result, client=None):
        seen.append(result.pk)
        result.status = TryOnResult.Status.SUCCEEDED
        result.save(update_fields=["status"])
        return result

    monkeypatch.setattr(services, "process", fake_process)
    call_command("run_tryon_worker", "--once")
    assert len(seen) == 2
    assert not TryOnResult.objects.exclude(status="succeeded").exists()
    assert TryOnSettings.load().worker_seen_at is not None


@pytest.mark.django_db
def test_worker_once_marks_failed_on_unexpected_exception(user, monkeypatch):
    result, _ = create(user, top())

    def boom(result, client=None):
        raise RuntimeError("boom")

    monkeypatch.setattr(services, "process", boom)
    call_command("run_tryon_worker", "--once")
    result.refresh_from_db()
    assert result.status == TryOnResult.Status.FAILED
    assert result.error_code == "TRYON_PROVIDER_ERROR"


@pytest.mark.django_db
def test_worker_once_with_fake_openrouter_transport(user, monkeypatch):
    result, _ = create(user, top())
    monkeypatch.setattr(services, "OpenRouterClient",
                        lambda: OpenRouterClient("k", transport=fake_transport()))
    call_command("run_tryon_worker", "--once")
    result.refresh_from_db()
    assert result.status == TryOnResult.Status.SUCCEEDED and result.image


def _db_down():
    raise OperationalError("connection refused")


@pytest.mark.django_db
def test_worker_db_outage_logs_one_traceback_then_backs_off(caplog):
    """Base coupee : une seule trace complete, puis une ligne par tentative,
    espacees de 1, 2, 4... s (plafond), et retour a la normale journalise."""
    from apps.tryon.management.commands.run_tryon_worker import MAX_BACKOFF_SECONDS, Command

    cmd = Command()
    cmd._failures = 0
    delays = []
    with caplog.at_level(logging.INFO, logger="lajouzi.tryon"):
        for _ in range(8):
            assert cmd._safe(_db_down, "reservation") is None
            delays.append(cmd.backoff_seconds())
        records = [r for r in caplog.records if r.name == "lajouzi.tryon"]
        assert len(records) == 8
        assert sum(r.exc_info is not None for r in records) == 1
        assert "8 echecs de suite" in records[-1].getMessage()
        assert cmd._safe(lambda: "ok", "reservation") == "ok"
    assert delays == [1, 2, 4, 8, 16, 30, 30, 30] and MAX_BACKOFF_SECONDS == 30
    assert cmd._failures == 0 and cmd.backoff_seconds() == 0
    assert "de nouveau joignable apres 8 echec(s)" in caplog.text


@pytest.mark.django_db
def test_worker_loop_waits_backoff_while_db_is_down(monkeypatch):
    """La boucle du worker attend `backoff_seconds` (et non `--poll`) quand la
    reservation echoue : pas d'une tentative par seconde pendant une coupure."""
    import signal
    import threading
    from types import SimpleNamespace

    from apps.tryon.management.commands import run_tryon_worker as worker

    waits = []

    class FakeStop:
        """`threading.Event` qui note les attentes sans dormir et arrete au 5e tour."""

        def __init__(self):
            self.stopped = False

        def is_set(self):
            return self.stopped

        def set(self):
            self.stopped = True

        def wait(self, timeout=None):
            waits.append(timeout)
            self.stopped = len(waits) >= 5
            return self.stopped

    monkeypatch.setattr(worker, "threading", SimpleNamespace(
        Event=FakeStop, BoundedSemaphore=threading.BoundedSemaphore))
    monkeypatch.setattr(signal, "signal", lambda *args: None)  # garder le SIGINT de pytest
    monkeypatch.setattr(services, "claim_next", _db_down)
    monkeypatch.setattr(services, "heartbeat", lambda: None)
    monkeypatch.setattr(services, "recover_stale", lambda: (0, 0))
    monkeypatch.setattr(services, "cleanup", lambda: None)
    call_command("run_tryon_worker", "--poll", "0.01")
    assert waits == [1, 2, 4, 8, 16]


# --- vues client -----------------------------------------------------------------------


@pytest.mark.django_db
def test_config_guest(api_client):
    r = api_client.get("/api/tryon/config")
    assert r.status_code == 200
    body = r.json()
    assert body["enabled"] is True and body["quota"] is None
    assert body["max_items"] == 4
    assert body["default_mannequin"] == "6-9"
    assert body["slots"] == ["top", "bottom", "full_body", "outerwear", "shoes"]
    assert [m["age_range"] for m in body["mannequins"]] == ["0-2", "3-5", "6-9", "10-13", "14-18"]
    assert all(m["image_url"].endswith(f"{m['age_range']}.jpg") for m in body["mannequins"])


@pytest.mark.django_db
def test_config_authenticated_has_quota_and_child_mannequin(auth_client):
    Child.objects.create(user=auth_client.user, gender="girl", age_range="3-5", position=0)
    Child.objects.create(user=auth_client.user, gender="boy", age_range="14-18", position=1)
    body = auth_client.get("/api/tryon/config").json()
    assert body["default_mannequin"] == "3-5"
    assert body["quota"]["limit"] == 5 and body["quota"]["used"] == 0
    assert body["quota"]["remaining"] == 5


@pytest.mark.django_db
def test_config_disabled(api_client):
    config = TryOnSettings.load()
    config.enabled = False
    config.save()
    assert api_client.get("/api/tryon/config").json()["enabled"] is False


@pytest.mark.django_db
def test_config_disabled_without_key(api_client, settings):
    settings.OPENROUTER_API_KEY = ""
    assert api_client.get("/api/tryon/config").json()["enabled"] is False


def post(client, product_ids, mannequin="6-9"):
    return client.post("/api/tryon", {"product_ids": [str(i) for i in product_ids],
                                      "mannequin": mannequin}, format="json")


@pytest.mark.django_db
def test_create_requires_auth(api_client):
    assert post(api_client, [top().pk]).status_code == 401


@pytest.mark.django_db
@pytest.mark.parametrize("body", [
    {"product_ids": [], "mannequin": "6-9"},
    {"mannequin": "6-9"},
    {"product_ids": ["not-a-uuid"], "mannequin": "6-9"},
    {"product_ids": ["00000000-0000-0000-0000-000000000001"], "mannequin": "1-2"},
    {"product_ids": ["00000000-0000-0000-0000-000000000001"]},
])
def test_create_validation_400(auth_client, body):
    r = auth_client.post("/api/tryon", body, format="json")
    assert r.status_code == 400
    assert r.json()["error"]["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
def test_create_duplicate_400(auth_client):
    p = top()
    r = post(auth_client, [p.pk, p.pk])
    assert r.status_code == 400
    assert "product_ids" in r.json()["error"]["details"]


@pytest.mark.django_db
def test_create_more_than_four_400(auth_client):
    ps = [make_product(f"P{i}", with_image=True) for i in range(5)]
    r = post(auth_client, [p.pk for p in ps])
    assert r.status_code == 400


@pytest.mark.django_db
def test_create_202_pending_with_quota(auth_client):
    p = top()
    r = post(auth_client, [p.pk])
    assert r.status_code == 202, r.content
    body = r.json()
    assert body["status"] == "pending" and body["image_url"] is None and body["error"] is None
    assert body["mannequin"] == "6-9"
    assert body["items"] == [{"product_id": str(p.pk), "name": "T-shirt", "slot": "top"}]
    assert body["quota"]["used"] == 1 and body["quota"]["remaining"] == 4


@pytest.mark.django_db
def test_create_200_when_cached(auth_client, other_client):
    p = top()
    first = post(auth_client, [p.pk])
    result = TryOnResult.objects.get(pk=first.json()["id"])
    services.process(result, client=FakeClient(generated()))
    r = post(other_client, [p.pk])
    assert r.status_code == 200
    body = r.json()
    assert body["status"] == "succeeded" and body["image_url"]
    assert body["quota"]["used"] == 0


@pytest.mark.django_db
def test_create_business_errors(auth_client, settings):
    ok = top()
    assert post(auth_client, [make_product("Écharpe", with_image=True).pk]).status_code == 422
    assert post(auth_client, [ok.pk, top("Chemise").pk]).json()["error"]["code"] == \
        "TRYON_SLOT_CONFLICT"
    settings.OPENROUTER_API_KEY = ""
    r = post(auth_client, [ok.pk])
    assert r.status_code == 503 and r.json()["error"]["code"] == "TRYON_UNAVAILABLE"


@pytest.mark.django_db
def test_create_quota_429_exposes_details(auth_client):
    config = TryOnSettings.load()
    config.daily_user_limit = 1
    config.save()
    assert post(auth_client, [top().pk]).status_code == 202
    r = post(auth_client, [bottom().pk])
    assert r.status_code == 429
    error = r.json()["error"]
    assert error["code"] == "TRYON_QUOTA_EXCEEDED"
    assert error["details"]["limit"] == 1 and error["details"]["remaining"] == 0


@pytest.mark.django_db
def test_create_budget_503(auth_client):
    config = TryOnSettings.load()
    config.daily_budget_usd = Decimal("0.01")
    config.save()
    r = post(auth_client, [top().pk])
    assert r.status_code == 503
    assert r.json()["error"]["code"] == "TRYON_BUDGET_EXHAUSTED"


@pytest.mark.django_db
def test_detail_flow_and_privacy(auth_client, other_client, api_client):
    p = top()
    created = post(auth_client, [p.pk]).json()
    url = f"/api/tryon/{created['id']}"
    assert api_client.get(url).status_code == 401
    assert other_client.get(url).status_code == 404
    r = auth_client.get(url)
    assert r.status_code == 200 and r.json()["status"] == "pending"
    result = TryOnResult.objects.get(pk=created["id"])
    services.process(result, client=FakeClient(generated()))
    r = auth_client.get(url).json()
    assert r["status"] == "succeeded" and r["image_url"].startswith("http")
    assert r["completed_at"]


@pytest.mark.django_db
def test_detail_failed_has_error_message(auth_client):
    created = post(auth_client, [top().pk]).json()
    result = TryOnResult.objects.get(pk=created["id"])
    result.status = "failed"
    result.error_code = "TRYON_REJECTED"
    result.save()
    body = auth_client.get(f"/api/tryon/{created['id']}").json()
    assert body["status"] == "failed" and body["image_url"] is None
    assert body["error"]["code"] == "TRYON_REJECTED" and body["error"]["message"]


@pytest.mark.django_db
def test_detail_stuck_pending_expires(auth_client):
    created = post(auth_client, [top().pk]).json()
    TryOnResult.objects.filter(pk=created["id"]).update(
        last_used_at=timezone.now() - timedelta(minutes=10))
    body = auth_client.get(f"/api/tryon/{created['id']}").json()
    assert body["status"] == "failed" and body["error"]["code"] == "TRYON_TIMEOUT"


@pytest.mark.django_db
def test_detail_unknown_404(auth_client):
    import uuid

    assert auth_client.get(f"/api/tryon/{uuid.uuid4()}").status_code == 404


@pytest.mark.django_db
def test_detail_visible_to_cache_hit_requester(auth_client, other_client):
    p = top()
    created = post(auth_client, [p.pk]).json()
    post(other_client, [p.pk])  # partage le rendu en cours
    assert other_client.get(f"/api/tryon/{created['id']}").status_code == 200


# --- admin -----------------------------------------------------------------------------

SETTINGS_URL = "/api/admin/tryon/settings"
STATS_URL = "/api/admin/tryon/stats"


@pytest.mark.django_db
@pytest.mark.parametrize("url", [SETTINGS_URL, STATS_URL])
def test_admin_auth(api_client, auth_client, admin_client, url, monkeypatch):
    monkeypatch.setattr(services, "openrouter_credits", lambda: None)
    assert api_client.get(url).status_code == 401
    assert auth_client.get(url).status_code == 403
    assert admin_client.get(url).status_code == 200
    assert auth_client.patch(SETTINGS_URL, {"enabled": False}, format="json").status_code == 403


@pytest.mark.django_db
def test_admin_settings_get_shape(admin_client):
    body = admin_client.get(SETTINGS_URL).json()
    assert body["enabled"] is True and body["daily_user_limit"] == 5
    assert body["daily_budget_usd"] == "1.00"
    assert body["configured"] is True and body["available"] is True
    assert body["model"] == "black-forest-labs/flux-3-1-image"
    assert body["fallback_model"] == "meta/muse-image-2"
    assert body["worker_alive"] is False and body["worker_seen_at"] is None
    assert "estimated_cost_usd" in body


@pytest.mark.django_db
def test_admin_settings_not_configured(admin_client, settings):
    settings.OPENROUTER_API_KEY = ""
    body = admin_client.get(SETTINGS_URL).json()
    assert body["configured"] is False and body["available"] is False


@pytest.mark.django_db
def test_admin_settings_worker_alive(admin_client):
    services.heartbeat()
    assert admin_client.get(SETTINGS_URL).json()["worker_alive"] is True
    TryOnSettings.objects.update(worker_seen_at=timezone.now() - timedelta(minutes=5))
    assert admin_client.get(SETTINGS_URL).json()["worker_alive"] is False


@pytest.mark.django_db
def test_admin_settings_patch_and_audit(admin_client):
    r = admin_client.patch(SETTINGS_URL, {"enabled": False, "daily_user_limit": 10,
                                          "daily_budget_usd": "2.5"}, format="json")
    assert r.status_code == 200, r.content
    body = r.json()
    assert body["enabled"] is False and body["daily_user_limit"] == 10
    assert body["daily_budget_usd"] == "2.50" and body["available"] is False
    config = TryOnSettings.load()
    assert config.daily_user_limit == 10 and config.daily_budget_usd == Decimal("2.50")
    log = AuditLog.objects.get(action="tryon.settings.update")
    assert log.actor == admin_client.user and log.changes


@pytest.mark.django_db
def test_admin_settings_patch_without_change_no_audit(admin_client):
    r = admin_client.patch(SETTINGS_URL, {"daily_user_limit": 5}, format="json")
    assert r.status_code == 200
    assert not AuditLog.objects.filter(action="tryon.settings.update").exists()


@pytest.mark.django_db
@pytest.mark.parametrize("body,field", [
    ({"daily_user_limit": 0}, "daily_user_limit"),
    ({"daily_user_limit": 101}, "daily_user_limit"),
    ({"daily_user_limit": "abc"}, "daily_user_limit"),
    ({"daily_budget_usd": "0"}, "daily_budget_usd"),
    ({"daily_budget_usd": "0.00"}, "daily_budget_usd"),
    ({"daily_budget_usd": "1000.01"}, "daily_budget_usd"),
    ({"daily_budget_usd": "1.234"}, "daily_budget_usd"),
    ({"enabled": "maybe"}, "enabled"),
])
def test_admin_settings_patch_validation(admin_client, body, field):
    r = admin_client.patch(SETTINGS_URL, body, format="json")
    assert r.status_code == 400
    assert r.json()["error"]["code"] == "VALIDATION_ERROR"
    assert field in r.json()["error"]["details"]
    assert TryOnSettings.load().daily_user_limit == 5


@pytest.mark.django_db
def test_admin_settings_patch_limits_accepted(admin_client):
    assert admin_client.patch(SETTINGS_URL, {"daily_user_limit": 1,
                                             "daily_budget_usd": "0.01"},
                              format="json").status_code == 200
    assert admin_client.patch(SETTINGS_URL, {"daily_user_limit": 100,
                                             "daily_budget_usd": "1000"},
                              format="json").status_code == 200


@pytest.mark.django_db
def test_admin_settings_patch_empty_400(admin_client):
    assert admin_client.patch(SETTINGS_URL, {}, format="json").status_code == 400


@pytest.mark.django_db
def test_admin_stats_shape_and_values(admin_client, user):
    shirt = top()
    result = pending_result(user, shirt)
    services.process(result, client=FakeClient(generated(cost=0.02)))
    create(user, bottom())  # une demande en cours
    create(user, shirt)     # meme tenue : cache hit
    from django.core.cache import cache
    cache.set("tryon:credits", {"total_credits": 10.0, "total_usage": 4.0, "remaining": 6.0})
    body = admin_client.get(STATS_URL).json()
    assert set(body) == {"today", "last_30_days", "spent_today_usd", "daily_budget_usd",
                         "in_progress", "credits", "recent"}
    today = body["today"]
    assert set(today) == {"requests", "cache_hits", "cache_hit_rate", "users", "generations",
                          "failures", "cost_usd", "avg_latency_ms"}
    assert today["requests"] == 3 and today["cache_hits"] == 1
    assert today["generations"] == 1 and today["users"] == 1
    assert today["cost_usd"] == "0.0200"
    assert body["spent_today_usd"] == "0.0200"
    assert body["daily_budget_usd"] == "1.00"
    assert body["in_progress"] == 1
    assert body["credits"]["remaining"] == 6.0
    assert len(body["recent"]) == 1
    row = body["recent"][0]
    assert row["cost_usd"] == "0.0200" and row["hit_count"] == 1
    assert row["items"] == [{"name": "T-shirt", "slot": "top"}]
    assert row["image_url"]


@pytest.mark.django_db
def test_admin_stats_credits_from_fake_client(admin_client, monkeypatch):
    calls = []
    monkeypatch.setattr(services, "OpenRouterClient", lambda: OpenRouterClient(
        "k", transport=fake_transport(body={"data": {"total_credits": 5, "total_usage": 1.25}},
                                      calls=calls)))
    body = admin_client.get(STATS_URL).json()
    assert body["credits"] == {"total_credits": 5.0, "total_usage": 1.25, "remaining": 3.75}
    admin_client.get(STATS_URL)  # deuxieme appel : cache
    assert len(calls) == 1


@pytest.mark.django_db
def test_admin_stats_credits_null_when_unconfigured(admin_client, settings):
    settings.OPENROUTER_API_KEY = ""
    assert admin_client.get(STATS_URL).json()["credits"] is None


@pytest.mark.django_db
def test_admin_stats_empty(admin_client):
    from django.core.cache import cache
    cache.set("tryon:credits", {"remaining": 1})
    body = admin_client.get(STATS_URL).json()
    assert body["today"]["requests"] == 0 and body["today"]["cache_hit_rate"] == 0
    assert body["today"]["avg_latency_ms"] is None
    assert body["recent"] == []
