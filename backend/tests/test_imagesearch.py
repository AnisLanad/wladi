"""Tests du Module 16 — recherche par image (`apps.imagesearch`), partie 1 : preparation des
photos, client d'embeddings, vecteurs / index, indexation. Aucun appel reseau reel.

La partie 2 (recherche, API publique et admin, commande) est dans `test_imagesearch_api.py`.
"""
import io
import json
import math
from datetime import timedelta

import numpy as np
import pytest
from django.core.cache import cache
from django.core.files.base import ContentFile
from django.utils import timezone
from PIL import Image

from apps.backoffice.models import AdminNotification
from apps.catalog.models import Product, ProductImage
from apps.core.openrouter import OpenRouterError
from apps.imagesearch import images, services, vectors
from apps.imagesearch.embeddings import EmbeddingBatch, EmbeddingClient
from apps.imagesearch.models import ImageSearchLog, ImageSearchSettings, ProductImageEmbedding
from tests.test_catalog import make_category, make_product

PRIMARY = "cohere/embed-5-fast"
FALLBACK = "mongodb/voyage-multimodal-3.5"
DIM = 1024


@pytest.fixture(autouse=True)
def _isolated(settings, tmp_path):
    """Medias dans un dossier temporaire, modeles figes, index numpy en memoire vide."""
    settings.MEDIA_ROOT = tmp_path
    settings.IMAGE_SEARCH_MODEL = PRIMARY
    settings.IMAGE_SEARCH_FALLBACK_MODEL = FALLBACK
    settings.IMAGE_SEARCH_INDEX_BATCH = 16
    vectors.clear_cache()
    yield
    vectors.clear_cache()


# --- helpers -----------------------------------------------------------------------


def image_bytes(size=(120, 80), color=(200, 30, 30), mode="RGB", fmt="JPEG", **save_kwargs):
    buffer = io.BytesIO()
    Image.new(mode, size, color).save(buffer, format=fmt, **save_kwargs)
    return buffer.getvalue()


def noise_png(side=64):
    buffer = io.BytesIO()
    Image.frombytes("RGB", (side, side), np.random.default_rng(1).bytes(side * side * 3)).save(
        buffer, format="PNG")
    return buffer.getvalue()


def unit(i, dim=DIM):
    vector = np.zeros(dim, dtype=np.float32)
    vector[i] = 1.0
    return vector


def mix(i, score, noise_at=900, dim=DIM):
    """Vecteur unitaire dont le produit scalaire avec `unit(i)` vaut `score`."""
    vector = score * unit(i, dim) + math.sqrt(1 - score ** 2) * unit(noise_at, dim)
    return vector.astype(np.float32)


def add_image(product, data=None, position=0, name="photo.jpg"):
    photo = ProductImage(product=product, position=position)
    photo.image.save(name, ContentFile(data or image_bytes()), save=True)
    return photo


def store_vector(photo, vector, model=PRIMARY, source=None):
    dims = vectors.profile_for(model).dimensions
    normalized = vectors.normalize(vector, dims)
    return ProductImageEmbedding.objects.create(
        image=photo, model=model, source=source if source is not None else photo.image.name,
        vector=vectors.to_bytes(normalized), dimensions=int(normalized.size))


def seed_product(name, slot, *, status=Product.Status.PUBLISHED, models=(PRIMARY,),
                 vector=None, category=None):
    """Produit avec une photo indexee (vecteur `unit(slot)` ou `vector`) pour `models`."""
    product = make_product(name, status=status, category=category)
    photo = add_image(product, name=f"{slot}-{product.pk}.jpg")
    for model in models:
        store_vector(photo, unit(slot) if vector is None else vector, model)
    return product, photo


def err(status, model=PRIMARY):
    return OpenRouterError(f"HTTP {status}", status=status, model=model)


class FakeClient:
    """Client d'embeddings factice : une issue par appel (liste de vecteurs ou erreur), puis
    `default` (un vecteur par image) ; `calls` = [(modele, nombre_d_images)]."""

    def __init__(self, *outcomes, default=None, cost=0.0002):
        self.outcomes = list(outcomes)
        self.default = unit(5) if default is None else default
        self.cost = cost
        self.calls = []

    def embed_images(self, model, jpegs):
        self.calls.append((model, len(jpegs)))
        outcome = self.outcomes.pop(0) if self.outcomes else None
        if isinstance(outcome, Exception):
            raise outcome
        if outcome is None:
            outcome = [self.default] * len(jpegs)
        elif isinstance(outcome, np.ndarray):
            outcome = [outcome] * len(jpegs)
        return EmbeddingBatch(vectors=[list(map(float, v)) for v in outcome], cost_usd=self.cost,
                              model=model, provider="p", latency_ms=3)


def embeddings_response(vectors_list, cost=0.0001):
    return {"data": [{"index": i, "embedding": list(map(float, v))}
                     for i, v in enumerate(vectors_list)], "usage": {"cost": cost}}


def raw_transport(status=200, body=None, headers=None, calls=None):
    """Transport OpenRouter factice `(method, url, headers, body, timeout) -> (status, raw,
    headers)`, comme `_urllib_transport`."""
    def transport(method, url, hdrs, payload, timeout):
        if calls is not None:
            calls.append({"method": method, "url": url, "headers": hdrs,
                          "body": json.loads(payload) if payload else None, "timeout": timeout})
        raw = body if isinstance(body, (bytes, bytearray)) else json.dumps(body or {}).encode()
        return status, raw, headers or {}
    return transport


def embedding_transport(calls=None, status=200, vector=None, cost=0.0001):
    """Transport qui renvoie, pour chaque entree de la requete, `vector` (defaut `unit(5)`)."""
    def transport(method, url, hdrs, payload, timeout):
        body = json.loads(payload) if payload else None
        if calls is not None:
            calls.append({"method": method, "url": url, "body": body})
        if status != 200:
            return status, json.dumps({"error": {"message": f"HTTP {status}"}}).encode(), {}
        count = len(body["input"])
        return 200, json.dumps(embeddings_response(
            [unit(5) if vector is None else vector] * count, cost)).encode(), {}
    return transport


# =====================================================================================
# 1. images.prepare_image / prepare_field
# =====================================================================================


@pytest.mark.parametrize("fmt", ["JPEG", "PNG", "WEBP"])
def test_prepare_image_accepts_jpeg_png_webp_and_outputs_jpeg(fmt):
    out = images.prepare_image(image_bytes(fmt=fmt))

    assert Image.open(io.BytesIO(out)).format == "JPEG"


@pytest.mark.parametrize("fmt", ["GIF", "BMP", "TIFF"])
def test_prepare_image_rejects_other_formats(fmt):
    with pytest.raises(images.ImageError):
        images.prepare_image(image_bytes(fmt=fmt))


@pytest.mark.parametrize("raw", [b"", b"pas une image", b"%PDF-1.4 fake"])
def test_prepare_image_rejects_non_images(raw):
    with pytest.raises(images.ImageError):
        images.prepare_image(raw)


def test_prepare_image_downsizes_to_512_keeping_ratio():
    out = Image.open(io.BytesIO(images.prepare_image(image_bytes(size=(1024, 512)))))

    assert out.size == (512, 256)


def test_prepare_image_does_not_upscale_small_images():
    out = Image.open(io.BytesIO(images.prepare_image(image_bytes(size=(100, 60)))))

    assert out.size == (100, 60)


def test_prepare_image_applies_exif_orientation_and_strips_metadata():
    exif = Image.Exif()
    exif[0x0112] = 6  # rotation 90 deg : une image 100x50 devient 50x100
    exif[0x010F] = "AppareilSecret"
    raw = image_bytes(size=(100, 50), exif=exif.tobytes())
    assert Image.open(io.BytesIO(raw)).getexif()[0x010F] == "AppareilSecret"

    out = images.prepare_image(raw)

    result = Image.open(io.BytesIO(out))
    assert result.size == (50, 100)
    assert len(result.getexif()) == 0
    assert b"AppareilSecret" not in out


@pytest.mark.parametrize("mode", ["RGBA", "LA"])
def test_prepare_image_flattens_transparency_on_white(mode):
    color = (255, 0, 0, 0) if mode == "RGBA" else (0, 0)
    out = Image.open(io.BytesIO(images.prepare_image(image_bytes(mode=mode, color=color,
                                                                 fmt="PNG"))))

    assert out.mode == "RGB"
    assert min(out.getpixel((5, 5))) >= 250


def test_prepare_image_flattens_palette_transparency():
    palette = Image.new("P", (20, 20), 0)
    palette.putpalette([255, 0, 0] * 256)
    buffer = io.BytesIO()
    palette.save(buffer, format="PNG", transparency=0)

    out = Image.open(io.BytesIO(images.prepare_image(buffer.getvalue())))

    assert min(out.getpixel((5, 5))) >= 250


def test_prepare_image_refuses_images_above_max_pixels(monkeypatch):
    monkeypatch.setattr(images, "MAX_PIXELS", 100)

    with pytest.raises(images.ImageError, match="trop grande"):
        images.prepare_image(image_bytes(size=(20, 20)))


def test_prepare_image_accepts_image_at_max_pixels(monkeypatch):
    monkeypatch.setattr(images, "MAX_PIXELS", 400)

    assert images.prepare_image(image_bytes(size=(20, 20)))


@pytest.mark.django_db
def test_prepare_field_reads_product_photo():
    photo = add_image(make_product("P"), image_bytes(size=(900, 900), fmt="PNG"), name="a.png")

    out = Image.open(io.BytesIO(images.prepare_field(photo.image)))

    assert out.size == (512, 512)


@pytest.mark.django_db
def test_prepare_field_raises_on_empty_or_missing_file():
    product = make_product("P")
    with pytest.raises(images.ImageError):
        images.prepare_field(ProductImage(product=product).image)
    ghost = ProductImage.objects.create(product=product, image="products/inexistant.jpg")
    with pytest.raises(images.ImageError):
        images.prepare_field(ghost.image)


# =====================================================================================
# 2. embeddings.EmbeddingClient
# =====================================================================================


def test_embed_images_payload_and_ordered_parsing():
    calls = []
    body = {"data": [{"index": 1, "embedding": [0.0, 1.0]}, {"index": 0, "embedding": [1.0, 0.0]}],
            "usage": {"cost": 0.0003}}
    client = EmbeddingClient(transport=raw_transport(body=body, calls=calls,
                                                     headers={"X-Provider-Name": "Cohere"}))

    batch = client.embed_images(PRIMARY, [b"first", b"second"])

    request = calls[0]
    assert request["method"] == "POST"
    assert request["url"].endswith("/embeddings")
    assert request["headers"]["Authorization"] == "Bearer test-openrouter-key"
    payload = request["body"]
    assert payload["model"] == PRIMARY
    assert payload["encoding_format"] == "float"
    assert payload["provider"]["data_collection"] == "deny"
    assert len(payload["input"]) == 2
    part = payload["input"][0]["content"][0]
    assert part["type"] == "image_url"
    assert part["image_url"]["url"].startswith("data:image/jpeg;base64,")
    # Reponse desordonnee (index 1 puis 0) : l'ordre des photos est retabli.
    assert batch.vectors == [[1.0, 0.0], [0.0, 1.0]]
    assert batch.cost_usd == pytest.approx(0.0003)
    assert batch.provider == "Cohere"
    assert batch.model == PRIMARY


def test_embed_images_requires_images():
    with pytest.raises(ValueError):
        EmbeddingClient(transport=raw_transport()).embed_images(PRIMARY, [])


@pytest.mark.parametrize("data", [
    [{"index": 0, "embedding": [1.0]}],  # une ligne pour deux photos
    [{"index": 0, "embedding": [1.0]}, {"index": 0, "embedding": [1.0]}],  # index duplique
    [{"index": 0, "embedding": [1.0]}, {"index": 5, "embedding": [1.0]}],  # index hors plage
    [{"index": 0, "embedding": [1.0]}, {"index": 1, "embedding": []}],  # vecteur vide
    [{"index": 0, "embedding": [1.0]}, {"index": 1, "embedding": ["a"]}],  # non numerique
    [{"index": 0, "embedding": [1.0]}, {"index": 1, "embedding": [float("nan")]}],
    [{"index": 0, "embedding": [1.0]}, {"index": 1, "embedding": [float("inf")]}],
    [{"index": 0, "embedding": [1.0]}, "oops"],
    None,
])
def test_embed_images_incomplete_or_corrupt_response_is_502(data):
    client = EmbeddingClient(transport=raw_transport(body={"data": data}))

    with pytest.raises(OpenRouterError) as info:
        client.embed_images(PRIMARY, [b"a", b"b"])

    assert info.value.status == 502
    assert info.value.retryable


@pytest.mark.parametrize("status,retryable,auth,credit,rejected", [
    (401, False, True, False, False),
    (403, False, True, False, False),
    (402, False, False, True, False),
    (400, False, False, False, True),
    (413, False, False, False, True),
    (422, False, False, False, True),
    (429, True, False, False, False),
    (500, True, False, False, False),
    (503, True, False, False, False),
])
def test_embed_images_http_error_classification(status, retryable, auth, credit, rejected):
    client = EmbeddingClient(transport=raw_transport(
        status=status, body={"error": {"message": "boom"}}))

    with pytest.raises(OpenRouterError) as info:
        client.embed_images(PRIMARY, [b"a"])

    exc = info.value
    assert exc.status == status
    assert str(exc) == "boom"
    assert (exc.retryable, exc.is_auth_error, exc.is_credit_error, exc.is_rejected) == (
        retryable, auth, credit, rejected)


def test_embed_images_network_error_is_status_zero_and_retryable():
    def broken(*args):
        raise OSError("connexion refusee")

    with pytest.raises(OpenRouterError) as info:
        EmbeddingClient(transport=broken).embed_images(PRIMARY, [b"a"])

    assert info.value.status == 0
    assert info.value.retryable


def test_embed_images_default_transport_is_the_patched_one(monkeypatch):
    """Sans transport injecte, le client passe par `_urllib_transport` (bloque en test)."""
    with pytest.raises(AssertionError, match="interdit"):
        EmbeddingClient().embed_images(PRIMARY, [b"a"])


# =====================================================================================
# 3. vectors
# =====================================================================================


def test_normalize_truncates_matryoshka_and_renormalizes():
    out = vectors.normalize([3.0, 4.0, 100.0, 100.0], 2)

    assert out.dtype == np.float32
    assert out.tolist() == pytest.approx([0.6, 0.8])
    assert float(np.linalg.norm(out)) == pytest.approx(1.0)


def test_normalize_without_dimensions_keeps_all():
    out = vectors.normalize([1.0, 2.0, 2.0])

    assert out.size == 3
    assert float(np.linalg.norm(out)) == pytest.approx(1.0)


@pytest.mark.parametrize("values,dims", [([], None), ([0.0, 0.0], None), ([1.0, 2.0], 4),
                                         ([[1.0, 2.0]], None)])
def test_normalize_rejects_unusable_vectors(values, dims):
    with pytest.raises(ValueError):
        vectors.normalize(values, dims)


def test_bytes_round_trip():
    original = vectors.normalize([0.1, -0.2, 0.7, 0.3])

    restored = vectors.from_bytes(vectors.to_bytes(original))

    assert restored.dtype == np.float32
    assert np.array_equal(restored, original)
    assert vectors.from_bytes(memoryview(vectors.to_bytes(original))).tolist() == original.tolist()


def test_profiles():
    assert vectors.profile_for(PRIMARY).dimensions == 1024
    assert vectors.profile_for(PRIMARY).suggest_score == 0.33
    assert vectors.profile_for(FALLBACK).dimensions is None
    assert vectors.profile_for(FALLBACK).suggest_score is None
    assert vectors.profile_for("autre/modele") is vectors.DEFAULT_PROFILE


def _index(rows, owners, dim=3):
    """Index a la main : `rows` = vecteurs des photos, `owners` = produit de chaque photo."""
    ids = list(dict.fromkeys(owners))
    return vectors.CatalogIndex(
        fingerprint=(len(rows), None, None), product_ids=ids,
        codes=np.asarray([ids.index(o) for o in owners], dtype=np.int64),
        matrix=np.vstack([vectors.normalize(r) for r in rows]).astype(np.float32))


def _row(score, dim=3):
    """Vecteur dont le produit scalaire avec (1, 0, 0) vaut `score`."""
    return [score, math.sqrt(1 - score ** 2), 0.0]


PROFILE = vectors.ModelProfile(dimensions=None, min_score=0.4, margin=0.15, suggest_score=0.33)
QUERY = np.asarray([1.0, 0.0, 0.0], dtype=np.float32)


def test_rank_product_score_is_best_of_its_photos():
    index = _index([_row(0.2), _row(0.98), _row(0.1)], [10, 10, 20])

    ranking = vectors.rank(index, QUERY, PROFILE, 20)

    assert ranking.match == vectors.MATCH_SIMILAR
    assert [pid for pid, _ in ranking.items] == [10]
    assert ranking.items[0][1] == pytest.approx(0.98, abs=1e-5)
    assert ranking.top_score == pytest.approx(0.98, abs=1e-5)


def test_rank_keeps_products_within_margin_of_best_in_similarity_order():
    index = _index([_row(0.90), _row(0.97), _row(0.70), _row(0.60)], [1, 2, 3, 4])

    ranking = vectors.rank(index, QUERY, PROFILE, 20)

    # floor = max(0.4, 0.97 - 0.15) = 0.82 : seuls 2 (0.97) et 1 (0.90) restent.
    assert [pid for pid, _ in ranking.items] == [2, 1]


def test_rank_min_score_threshold():
    index = _index([_row(0.45), _row(0.39)], [1, 2])

    ranking = vectors.rank(index, QUERY, PROFILE, 20)

    assert ranking.match == vectors.MATCH_SIMILAR
    assert [pid for pid, _ in ranking.items] == [1]


def test_rank_limit_caps_items():
    index = _index([_row(0.99), _row(0.98), _row(0.97)], [1, 2, 3])

    assert len(vectors.rank(index, QUERY, PROFILE, 2).items) == 2


def test_rank_approximate_tier_when_nothing_reaches_min_score():
    index = _index([_row(0.36), _row(0.34), _row(0.2)], [1, 2, 3])

    ranking = vectors.rank(index, QUERY, PROFILE, 20)

    assert ranking.match == vectors.MATCH_APPROXIMATE
    assert [pid for pid, _ in ranking.items] == [1, 2]
    assert ranking.top_score == pytest.approx(0.36, abs=1e-5)


def test_rank_none_when_below_suggest_score_keeps_top_score():
    ranking = vectors.rank(_index([_row(0.2)], [1]), QUERY, PROFILE, 20)

    assert ranking.match == vectors.MATCH_NONE
    assert ranking.items == []
    assert ranking.top_score == pytest.approx(0.2, abs=1e-5)


def test_rank_without_suggest_tier_gives_none():
    profile = vectors.ModelProfile(dimensions=None, min_score=0.45, margin=0.15)

    ranking = vectors.rank(_index([_row(0.40)], [1]), QUERY, profile, 20)

    assert ranking.match == vectors.MATCH_NONE
    assert ranking.items == []


def test_rank_empty_index_or_dimension_mismatch():
    empty = vectors.CatalogIndex(fingerprint=(0, None, None), product_ids=[],
                                 codes=np.asarray([], dtype=np.int64),
                                 matrix=np.zeros((0, 0), dtype=np.float32))
    assert vectors.rank(empty, QUERY, PROFILE, 20).top_score is None
    assert vectors.rank(empty, QUERY, PROFILE, 20).match == vectors.MATCH_NONE
    wrong = vectors.rank(_index([_row(0.9)], [1]), np.ones(5, dtype=np.float32), PROFILE, 20)
    assert wrong.match == vectors.MATCH_NONE
    assert wrong.items == []


@pytest.mark.django_db
def test_load_index_contains_only_published_products():
    published, _ = seed_product("Publie", 0)
    seed_product("Brouillon", 1, status=Product.Status.DRAFT)
    seed_product("Archive", 2, status=Product.Status.ARCHIVED)

    index = vectors.load_index(PRIMARY)

    assert index.product_ids == [published.id]
    assert index.size == 1


@pytest.mark.django_db
def test_load_index_groups_photos_by_product():
    product = make_product("Deux photos")
    store_vector(add_image(product, name="a.jpg"), unit(0))
    store_vector(add_image(product, position=1, name="b.jpg"), unit(1))

    index = vectors.load_index(PRIMARY)

    assert index.product_ids == [product.id]
    assert index.size == 2
    assert index.codes.tolist() == [0, 0]


@pytest.mark.django_db
def test_load_index_ignores_rows_without_vector_and_other_models():
    product = make_product("P")
    photo = add_image(product)
    ProductImageEmbedding.objects.create(image=photo, model=PRIMARY, source=photo.image.name,
                                         vector=None, attempts=1)
    store_vector(photo, unit(0, 16), model=FALLBACK)

    assert vectors.load_index(PRIMARY).size == 0
    assert vectors.load_index(FALLBACK).size == 1


@pytest.mark.django_db
def test_load_index_skips_vectors_of_a_different_width():
    one, photo_one = seed_product("A", 0)
    two = make_product("B")
    narrow = add_image(two, name="b.jpg")
    ProductImageEmbedding.objects.create(
        image=narrow, model=PRIMARY, source=narrow.image.name,
        vector=vectors.to_bytes(unit(0, 16)), dimensions=16)

    assert vectors.load_index(PRIMARY).product_ids == [one.id]


@pytest.mark.django_db
def test_fingerprint_changes_when_vector_added_or_product_unpublished():
    product, _ = seed_product("A", 0)
    before = vectors.fingerprint(PRIMARY)
    assert before[0] == 1

    seed_product("B", 1)
    after_add = vectors.fingerprint(PRIMARY)
    assert after_add != before
    assert after_add[0] == 2

    product.status = Product.Status.DRAFT
    product.save()
    after_unpublish = vectors.fingerprint(PRIMARY)
    assert after_unpublish != after_add
    assert after_unpublish[0] == 1


@pytest.mark.django_db
def test_load_index_rebuilds_only_when_fingerprint_changes(monkeypatch):
    seed_product("A", 0)
    builds = []
    original = vectors._build
    monkeypatch.setattr(vectors, "_build", lambda model, fp: builds.append(model) or original(model, fp))

    first = vectors.load_index(PRIMARY)
    second = vectors.load_index(PRIMARY)
    assert second is first
    assert len(builds) == 1

    seed_product("B", 1)
    third = vectors.load_index(PRIMARY)
    assert third is not first
    assert third.size == 2
    assert len(builds) == 2


@pytest.mark.django_db
def test_clear_cache_forces_rebuild(monkeypatch):
    seed_product("A", 0)
    first = vectors.load_index(PRIMARY)

    vectors.clear_cache()

    assert vectors.load_index(PRIMARY) is not first


# =====================================================================================
# 4. services.index_pending / cleanup
# =====================================================================================


@pytest.fixture
def primary_only(settings):
    settings.IMAGE_SEARCH_FALLBACK_MODEL = ""


@pytest.fixture
def admin_user(admin_client):
    return admin_client.user


@pytest.mark.django_db
def test_index_pending_only_indexes_published_images_without_current_vector(primary_only):
    todo = make_product("A publier")
    add_image(todo, name="t1.jpg")
    add_image(todo, position=1, name="t2.jpg")
    draft = make_product("Brouillon", status=Product.Status.DRAFT)
    add_image(draft, name="d.jpg")
    done = make_product("Deja fait")
    done_photo = add_image(done, name="done.jpg")
    store_vector(done_photo, unit(3))
    client = FakeClient()

    summary = services.index_pending(client=client)

    assert summary == {PRIMARY: 2}
    assert client.calls == [(PRIMARY, 2)]
    assert ProductImageEmbedding.objects.count() == 3
    assert not ProductImageEmbedding.objects.filter(image__product=draft).exists()
    row = ProductImageEmbedding.objects.get(image=todo.images.first())
    assert row.dimensions == DIM
    assert row.attempts == 0
    assert row.error_code == ""
    assert row.source == todo.images.first().image.name
    assert row.cost_usd > 0
    assert ImageSearchSettings.load().indexed_at is not None


@pytest.mark.django_db
def test_index_pending_second_pass_makes_no_network_call(primary_only):
    add_image(make_product("A"))
    client = FakeClient()
    services.index_pending(client=client)
    assert len(client.calls) == 1

    summary = services.index_pending(client=client)

    assert summary == {PRIMARY: 0}
    assert len(client.calls) == 1


@pytest.mark.django_db
def test_index_pending_respects_batch_size_and_max_batches(primary_only, settings):
    settings.IMAGE_SEARCH_INDEX_BATCH = 2
    product = make_product("A")
    for i in range(5):
        add_image(product, position=i, name=f"p{i}.jpg")
    client = FakeClient()

    services.index_pending(client=client, max_batches=1)
    assert client.calls == [(PRIMARY, 2)]
    assert ProductImageEmbedding.objects.count() == 2

    services.index_pending(client=client)
    assert client.calls == [(PRIMARY, 2), (PRIMARY, 2), (PRIMARY, 1)]
    assert ProductImageEmbedding.objects.filter(vector__isnull=False).count() == 5


@pytest.mark.django_db
def test_index_pending_indexes_primary_and_fallback_models():
    add_image(make_product("A"))
    client = FakeClient()

    summary = services.index_pending(client=client)

    assert summary == {PRIMARY: 1, FALLBACK: 1}
    assert [model for model, _ in client.calls] == [PRIMARY, FALLBACK]
    assert set(ProductImageEmbedding.objects.values_list("model", flat=True)) == {PRIMARY, FALLBACK}
    assert vectors.fingerprint(PRIMARY)[0] == 1
    assert vectors.fingerprint(FALLBACK)[0] == 1


@pytest.mark.django_db
def test_index_pending_reindexes_image_whose_file_changed(primary_only):
    photo = add_image(make_product("A"), name="old.jpg")
    client = FakeClient()
    services.index_pending(client=client)
    old_source = ProductImageEmbedding.objects.get().source

    photo.image.save("new.jpg", ContentFile(image_bytes(color=(0, 255, 0))), save=True)
    summary = services.index_pending(client=client)

    assert summary == {PRIMARY: 1}
    assert len(client.calls) == 2
    row = ProductImageEmbedding.objects.get()
    assert row.source == photo.image.name != old_source


@pytest.mark.django_db
def test_index_pending_reindexes_when_dimensions_change(primary_only):
    photo = add_image(make_product("A"))
    store_vector(photo, unit(0))
    ProductImageEmbedding.objects.update(dimensions=512)
    client = FakeClient()

    assert services.index_pending(client=client) == {PRIMARY: 1}
    assert ProductImageEmbedding.objects.get().dimensions == DIM


@pytest.mark.django_db
def test_index_pending_rejected_photo_is_isolated_and_retried_one_by_one(primary_only):
    product = make_product("A")
    for i in range(3):
        add_image(product, position=i, name=f"p{i}.jpg")
    # lot de 3 refuse, puis une a une : ok, refusee, ok
    client = FakeClient(err(422), [unit(1)], err(422), [unit(2)])

    summary = services.index_pending(client=client)

    assert [n for _, n in client.calls] == [3, 1, 1, 1]
    assert summary == {PRIMARY: 2}
    failed = ProductImageEmbedding.objects.get(vector__isnull=True)
    assert failed.error_code == "IMAGE_REJECTED"
    assert failed.attempts == 1
    assert ProductImageEmbedding.objects.filter(vector__isnull=False).count() == 2


@pytest.mark.django_db
def test_index_pending_single_rejected_photo_recorded_as_failure(primary_only):
    add_image(make_product("A"))

    services.index_pending(client=FakeClient(err(400)))

    row = ProductImageEmbedding.objects.get()
    assert row.vector is None
    assert (row.error_code, row.attempts) == ("IMAGE_REJECTED", 1)


@pytest.mark.django_db
def test_index_pending_gives_up_after_max_attempts_and_one_try_per_pass(primary_only, settings):
    settings.IMAGE_SEARCH_INDEX_BATCH = 1
    photo = add_image(make_product("A"), name="bad.jpg")
    other = add_image(make_product("B"), name="ok.jpg")
    client = FakeClient()

    for expected_attempts in range(1, services.MAX_ATTEMPTS + 1):
        client.outcomes = [err(422), [unit(1)]][: 2 if expected_attempts == 1 else 1]
        client.calls.clear()
        services.index_pending(client=client)
        # un seul essai par photo et par passage, meme avec des lots de 1
        assert [n for _, n in client.calls][: 1] == [1]
        assert ProductImageEmbedding.objects.get(image=photo).attempts == expected_attempts
        if expected_attempts == 1:
            assert len(client.calls) == 2  # photo refusee + photo B
            assert ProductImageEmbedding.objects.get(image=other).vector is not None
        else:
            assert len(client.calls) == 1

    client.calls.clear()
    client.outcomes = []
    assert services.index_pending(client=client) == {PRIMARY: 0}
    assert client.calls == []

    # La photo change : le compteur repart de zero.
    photo.image.save("fixed.jpg", ContentFile(image_bytes(color=(1, 2, 3))), save=True)
    assert services.index_pending(client=client) == {PRIMARY: 1}
    row = ProductImageEmbedding.objects.get(image=photo)
    assert row.vector is not None
    assert row.attempts == 0


@pytest.mark.django_db
def test_index_pending_unreadable_file_fails_without_network_call(primary_only):
    add_image(make_product("A"), data=b"ce n'est pas une image", name="x.jpg")
    client = FakeClient()

    summary = services.index_pending(client=client)

    assert client.calls == []
    assert summary == {PRIMARY: 0}
    row = ProductImageEmbedding.objects.get()
    assert (row.error_code, row.attempts, row.vector) == ("IMAGE_UNREADABLE", 1, None)


@pytest.mark.django_db
def test_index_pending_unusable_vector_recorded_as_failure(primary_only):
    add_image(make_product("A"))

    summary = services.index_pending(client=FakeClient([[0.0] * DIM]))

    assert summary == {PRIMARY: 0}
    assert ProductImageEmbedding.objects.get().error_code == "INVALID_VECTOR"


@pytest.mark.django_db
def test_index_pending_transient_error_stops_model_and_is_retried_next_pass(primary_only):
    add_image(make_product("A"))
    client = FakeClient(err(503))

    summary = services.index_pending(client=client)

    assert summary == {PRIMARY: 0}
    assert ProductImageEmbedding.objects.count() == 0  # pas d'echec enregistre
    assert services.index_pending(client=client) == {PRIMARY: 1}


@pytest.mark.django_db
@pytest.mark.parametrize("status,fragment", [(401, "clé"), (402, "crédit")])
def test_index_pending_auth_or_credit_error_stops_cycle_and_alerts_once(
        admin_user, status, fragment):
    add_image(make_product("A"))
    client = FakeClient(err(status))

    summary = services.index_pending(client=client)

    assert "stopped" in summary
    assert FALLBACK not in summary  # le cycle s'arrete : le modele de repli n'est pas tente
    assert len(client.calls) == 1
    assert cache.get("imagesearch:index-lock") is None  # verrou libere
    alerts = AdminNotification.objects.filter(recipient=admin_user)
    assert alerts.count() == 1
    assert fragment in alerts.get().title
    assert alerts.get().link == services.ADMIN_LINK

    services.index_pending(client=FakeClient(err(status)))
    assert AdminNotification.objects.filter(recipient=admin_user).count() == 1  # dedupliquee


@pytest.mark.django_db
def test_index_pending_skipped_when_locked_or_not_configured(settings):
    add_image(make_product("A"))
    client = FakeClient()

    cache.set("imagesearch:index-lock", 1, 60)
    assert services.index_pending(client=client) == {"skipped": "locked"}
    cache.delete("imagesearch:index-lock")
    settings.OPENROUTER_API_KEY = ""
    assert services.index_pending(client=client) == {"skipped": "not_configured"}
    settings.OPENROUTER_API_KEY = "k"
    settings.IMAGE_SEARCH_MODEL = ""
    assert services.index_pending(client=client) == {"skipped": "not_configured"}
    assert client.calls == []


@pytest.mark.django_db
def test_index_pending_releases_lock(primary_only):
    services.index_pending(client=FakeClient())

    assert cache.get("imagesearch:index-lock") is None


@pytest.mark.django_db
def test_index_pending_uses_injected_now_for_indexed_at(primary_only):
    moment = timezone.now() - timedelta(days=3)

    services.index_pending(client=FakeClient(), now=moment)

    assert ImageSearchSettings.load().indexed_at == moment


@pytest.mark.django_db
def test_cleanup_purges_logs_older_than_retention(settings):
    settings.IMAGE_SEARCH_RETENTION_DAYS = 30
    old = ImageSearchLog.objects.create(status="succeeded")
    recent = ImageSearchLog.objects.create(status="succeeded")
    edge = ImageSearchLog.objects.create(status="succeeded")
    ImageSearchLog.objects.filter(pk=old.pk).update(created_at=timezone.now() - timedelta(days=31))
    ImageSearchLog.objects.filter(pk=edge.pk).update(created_at=timezone.now() - timedelta(days=29))

    assert services.cleanup() == 1
    assert set(ImageSearchLog.objects.values_list("pk", flat=True)) == {recent.pk, edge.pk}
