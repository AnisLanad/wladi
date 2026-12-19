"""Recherche par image (Module 16) : configuration, recherche, indexation, administration.

Parcours d'une recherche : photo preparee (serializer : 512 px, sans metadonnees) -> vecteur
(cache 10 min par photo, sinon OpenRouter) -> similarite avec les photos du catalogue
(`vectors`) -> produits publies les plus ressemblants. Le modele de repli (autre
fournisseur, index distinct) prend le relais si le principal est indisponible.

Garde-fous : interrupteur admin, quota quotidien par client et plafond quotidien global
(recherches payantes seulement : cache et echecs non decomptes), throttle DRF.
"""
import hashlib
import logging
import time
from dataclasses import dataclass
from datetime import timedelta
from decimal import Decimal

from django.conf import settings
from django.core.cache import cache
from django.db.models import Avg, Count, Exists, OuterRef, Q, Sum
from django.utils import timezone
from rest_framework import status

from apps.backoffice.models import AdminNotification
from apps.backoffice.services import diff, log_admin_action, notify_admins, store_timezone
from apps.catalog.models import Product, ProductImage
from apps.core.exceptions import ApiError
from apps.core.openrouter import OpenRouterError, fetch_credits

from . import images, vectors
from .embeddings import EmbeddingClient
from .models import ImageSearchLog, ImageSearchSettings, ProductImageEmbedding

logger = logging.getLogger("lajouzi.imagesearch")

RESULT_LIMIT = 20
MAX_ATTEMPTS = 3
QUERY_CACHE_SECONDS = 600
CREDITS_CACHE_SECONDS = 300
INDEX_LOCK_SECONDS = 600
INDEX_TIMEOUT = 45
ADMIN_LINK = "/settings/image-search"
# Appel abandonne apres delai depasse : facture quand meme par OpenRouter (constat du
# Module 15) ; une photo coute ~0,0001-0,00016 $ selon le modele.
ESTIMATED_CALL_COST = Decimal("0.0002")
# Modele qui vient d'echouer (panne, delai depasse) : essaye en dernier pendant ce delai,
# pour que chaque recherche n'attende pas son timeout avant de basculer sur le repli.
MODEL_COOLDOWN_SECONDS = 60
# Cout indicatif d'une recherche facturee tant qu'aucune n'a ete journalisee (Cohere ~0,0001 $).
DEFAULT_SEARCH_COST = Decimal("0.0001")


# --- Configuration -------------------------------------------------------------------

def is_configured():
    return bool(settings.OPENROUTER_API_KEY and settings.IMAGE_SEARCH_MODEL)


def models_in_use():
    """Modele principal puis modele de repli (s'il est configure et different)."""
    primary = settings.IMAGE_SEARCH_MODEL
    fallback = settings.IMAGE_SEARCH_FALLBACK_MODEL
    if not primary:
        return []
    return [primary] + ([fallback] if fallback and fallback != primary else [])


def day_bounds(now=None):
    """Debut et fin de la journee en cours, dans le fuseau de la boutique."""
    local = (now or timezone.now()).astimezone(store_timezone())
    start = local.replace(hour=0, minute=0, second=0, microsecond=0)
    return start, start + timedelta(days=1)


def user_quota(user, config=None, now=None):
    config = config or ImageSearchSettings.load()
    start, end = day_bounds(now)
    used = ImageSearchLog.objects.filter(user=user, counted=True, created_at__gte=start).count()
    limit = config.daily_user_limit
    return {"limit": limit, "used": used, "remaining": max(limit - used, 0),
            "resets_at": end.isoformat()}


def searches_today(now=None):
    start, _ = day_bounds(now)
    return ImageSearchLog.objects.filter(counted=True, created_at__gte=start).count()


def index_ready(model):
    return vectors.fingerprint(model)[0] > 0


def is_available(config=None):
    """Activee, configuree et au moins un index pret (sinon l'icone est masquee)."""
    config = config or ImageSearchSettings.load()
    return bool(config.enabled and is_configured()
                and any(index_ready(model) for model in models_in_use()))


def public_config(user):
    config = ImageSearchSettings.load()
    enabled = is_available(config)
    return {
        "enabled": enabled,
        "max_upload_mb": settings.IMAGE_SEARCH_MAX_UPLOAD_SIZE // (1024 * 1024),
        "quota": user_quota(user, config) if enabled and user.is_authenticated else None,
    }


# --- Recherche -----------------------------------------------------------------------

@dataclass
class SearchOutcome:
    products: list  # produits publies, du plus ressemblant au moins ressemblant
    scores: dict  # product_id -> score
    match: str  # similar | approximate | none (cf. vectors.rank)
    model: str
    cache_hit: bool
    quota: dict


def search(user, photo, *, client=None, now=None):
    """Produits ressemblant a `photo` (JPEG prepare par le serializer) -> `SearchOutcome`.

    Leve `ApiError` : 503 desactivee / plafond du jour / index en preparation / service
    indisponible, 429 quota du client atteint, 422 photo refusee par le modele.
    """
    config = ImageSearchSettings.load()
    if not config.enabled or not is_configured():
        raise ApiError("La recherche par image est momentanément indisponible.",
                       status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                       error_code="IMAGE_SEARCH_DISABLED")
    now = now or timezone.now()
    quota = user_quota(user, config, now)
    if quota["remaining"] <= 0:
        raise ApiError(
            f"Vous avez atteint la limite de {quota['limit']} recherches par image "
            "aujourd'hui. Réessayez demain.",
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            error_code="IMAGE_SEARCH_QUOTA_EXCEEDED", details=quota,
        )

    client = client or EmbeddingClient()
    digest = hashlib.sha256(photo).hexdigest()
    started = time.monotonic()
    spent = Decimal("0")
    last_error = None
    tried = None
    for model in _models_by_health():
        index = vectors.load_index(model)
        if index.size == 0:
            continue
        tried = model
        profile = vectors.profile_for(model)
        try:
            query, cost, cache_hit = _query_vector(client, model, profile, digest, photo,
                                                   config, now)
        except OpenRouterError as exc:
            last_error = exc
            if exc.status == 0:
                spent += ESTIMATED_CALL_COST
            if exc.retryable:
                cache.set(_cooldown_key(model), True, MODEL_COOLDOWN_SECONDS)
            _provider_alert(exc)
            logger.warning("Recherche par image : %s indisponible (%s)", model, exc)
            if exc.is_auth_error or exc.is_credit_error:
                break  # meme cle pour tous les modeles : inutile d'essayer le repli
            continue
        spent += cost
        ranking = vectors.rank(index, query, profile, RESULT_LIMIT * 2)
        products = _published_in_order([pid for pid, _ in ranking.items])[:RESULT_LIMIT]
        match = ranking.match if products else vectors.MATCH_NONE
        ImageSearchLog.objects.create(
            user=user, model=model, status=LOG_STATUS[match], results_count=len(products),
            # Meilleur score brut, meme sous le seuil : sert a recalibrer.
            top_score=round(ranking.top_score, 4) if ranking.top_score is not None else None,
            cost_usd=spent, latency_ms=_elapsed_ms(started), cache_hit=cache_hit,
            counted=not cache_hit,
        )
        return SearchOutcome(products=products, scores=dict(ranking.items), match=match,
                             model=model, cache_hit=cache_hit,
                             quota=user_quota(user, config, now))

    if tried is None:
        raise ApiError("La recherche par image se prépare : réessayez dans quelques minutes.",
                       status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                       error_code="IMAGE_SEARCH_NOT_READY")
    error_code = ("IMAGE_SEARCH_REJECTED" if last_error is not None and last_error.is_rejected
                  else "IMAGE_SEARCH_UNAVAILABLE")
    ImageSearchLog.objects.create(
        user=user, model=tried, status=ImageSearchLog.Status.FAILED, cost_usd=spent,
        latency_ms=_elapsed_ms(started), error_code=error_code,
    )
    if error_code == "IMAGE_SEARCH_REJECTED":
        raise ApiError("Cette photo n'a pas pu être analysée. Essayez avec une autre photo.",
                       status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, error_code=error_code)
    raise ApiError("La recherche par image est momentanément indisponible. "
                   "Réessayez dans quelques instants.",
                   status_code=status.HTTP_503_SERVICE_UNAVAILABLE, error_code=error_code)


def _cooldown_key(model):
    return f"imagesearch:cooldown:{model}"


def _models_by_health():
    """Modeles dans l'ordre de preference, ceux en echec recent relegues en fin de liste."""
    models = models_in_use()
    cooling = cache.get_many([_cooldown_key(model) for model in models])
    return sorted(models, key=lambda model: _cooldown_key(model) in cooling)  # tri stable


LOG_STATUS = {
    vectors.MATCH_SIMILAR: ImageSearchLog.Status.SUCCEEDED,
    vectors.MATCH_APPROXIMATE: ImageSearchLog.Status.APPROXIMATE,
    vectors.MATCH_NONE: ImageSearchLog.Status.NO_MATCH,
}


def _query_vector(client, model, profile, digest, photo, config, now):
    """Vecteur de la photo -> `(vecteur, cout, hit_de_cache)` ; leve OpenRouterError."""
    key = f"imagesearch:query:{model}:{profile.dimensions}:{digest}"
    cached = cache.get(key)
    if cached is not None:
        return vectors.from_bytes(cached), Decimal("0"), True
    if searches_today(now) >= config.daily_search_limit:
        _alert_once(f"budget:{day_bounds(now)[0].date()}",
                    "Recherche par image : plafond du jour atteint",
                    f"{config.daily_search_limit} recherches aujourd'hui : la recherche par "
                    "image est suspendue jusqu'à demain (Paramètres › Recherche par image).",
                    86400)
        raise ApiError("La recherche par image a atteint sa limite du jour. Réessayez demain.",
                       status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                       error_code="IMAGE_SEARCH_BUDGET_EXHAUSTED")
    batch = client.embed_images(model, [photo])
    try:
        query = vectors.normalize(batch.vectors[0], profile.dimensions)
    except ValueError as exc:
        raise OpenRouterError(f"Vecteur inexploitable : {exc}", status=502, model=model) from exc
    cache.set(key, vectors.to_bytes(query), QUERY_CACHE_SECONDS)
    return query, Decimal(str(batch.cost_usd)), False


def _published_in_order(product_ids):
    found = {
        product.id: product
        for product in Product.objects.published()
        .filter(id__in=product_ids)
        .select_related("category", "category__parent", "brand")
        .prefetch_related("images")
    }
    return [found[product_id] for product_id in product_ids if product_id in found]


def _elapsed_ms(started):
    return int((time.monotonic() - started) * 1000)


def _alert_once(key, title, body, ttl):
    """Alerte de la cloche admin, au plus une fois par `ttl` secondes."""
    if cache.add(f"imagesearch:alert:{key}", 1, ttl):
        notify_admins(AdminNotification.Kind.SYSTEM, title, body=body, link=ADMIN_LINK)


def _provider_alert(exc):
    if exc.is_credit_error:
        _alert_once("credit", "Recherche par image : crédit OpenRouter épuisé",
                    "Rechargez le crédit sur openrouter.ai : la recherche par image et "
                    "l'indexation échouent en attendant.", 3600)
    elif exc.is_auth_error:
        _alert_once("auth", "Recherche par image : clé OpenRouter refusée",
                    "Vérifiez OPENROUTER_API_KEY dans la configuration du serveur.", 3600)


# --- Indexation (commande `index_product_images`, lancee chaque minute) ---------------

def _annotated_images(model, profile):
    """Photos de produits publies, avec `done` (vecteur a jour pour `model`) et `abandoned`
    (echecs repetes sur ce fichier : plus retentee tant que la photo ne change pas)."""
    up_to_date = ProductImageEmbedding.objects.filter(
        image=OuterRef("pk"), model=model, source=OuterRef("image"),
    ).filter(
        Q(vector__isnull=False, dimensions=profile.dimensions or 0)
        if profile.dimensions else Q(vector__isnull=False)
    )
    given_up = ProductImageEmbedding.objects.filter(
        image=OuterRef("pk"), model=model, source=OuterRef("image"), vector__isnull=True,
        attempts__gte=MAX_ATTEMPTS,
    )
    return (
        ProductImage.objects.filter(product__status=Product.Status.PUBLISHED)
        .exclude(image="")
        .annotate(done=Exists(up_to_date), abandoned=Exists(given_up))
    )


def _pending_images(model, profile):
    return (_annotated_images(model, profile).filter(done=False, abandoned=False)
            .order_by("product__created_at", "position", "id"))


def _save_vector(image, model, vector, cost):
    ProductImageEmbedding.objects.update_or_create(
        image=image, model=model,
        defaults={"source": image.image.name, "vector": vectors.to_bytes(vector),
                  "dimensions": int(vector.size), "attempts": 0, "error_code": "",
                  "cost_usd": Decimal(str(round(cost, 6)))},
    )


def _save_failure(image, model, error_code):
    row = ProductImageEmbedding.objects.filter(image=image, model=model).first()
    same_file = row is not None and row.source == image.image.name
    ProductImageEmbedding.objects.update_or_create(
        image=image, model=model,
        defaults={"source": image.image.name, "vector": None, "dimensions": 0,
                  "attempts": (row.attempts if same_file else 0) + 1,
                  "error_code": error_code[:40]},
    )


class IndexingStopped(Exception):
    """Cle refusee ou credit epuise : plus aucun appel ce cycle-ci."""


def _embed_and_save(client, model, profile, batch):
    """Vectorise `batch` [(image, jpeg)] ; isole une photo refusee en reessayant une a une."""
    try:
        result = client.embed_images(model, [jpeg for _, jpeg in batch])
    except OpenRouterError as exc:
        _provider_alert(exc)
        if exc.is_auth_error or exc.is_credit_error:
            raise IndexingStopped(str(exc)) from exc
        if exc.is_rejected and len(batch) > 1:
            return sum(_embed_and_save(client, model, profile, [item]) for item in batch)
        if exc.is_rejected:
            _save_failure(batch[0][0], model, "IMAGE_REJECTED")
            return 0
        raise  # transitoire : on reessaiera au prochain cycle
    share = result.cost_usd / len(batch)
    saved = 0
    for (image, _), values in zip(batch, result.vectors):
        try:
            vector = vectors.normalize(values, profile.dimensions)
        except ValueError:
            _save_failure(image, model, "INVALID_VECTOR")
            continue
        _save_vector(image, model, vector, share)
        saved += 1
    return saved


def index_pending(*, max_batches=None, client=None, now=None):
    """Indexe les photos en attente -> `{modele: nb_indexees}` (ou `{"skipped": raison}`).

    `max_batches` lots de `IMAGE_SEARCH_INDEX_BATCH` photos par modele et par passage (None :
    tout). Un verrou de cache evite deux indexations simultanees.
    """
    if not is_configured():
        return {"skipped": "not_configured"}
    if not cache.add("imagesearch:index-lock", 1, INDEX_LOCK_SECONDS):
        return {"skipped": "locked"}
    # Lots de 16 photos : plus long qu'une recherche (une photo), hors requete client.
    client = client or EmbeddingClient(timeout=max(settings.IMAGE_SEARCH_TIMEOUT, INDEX_TIMEOUT))
    size = max(settings.IMAGE_SEARCH_INDEX_BATCH, 1)
    summary = {}
    try:
        for model in models_in_use():
            profile = vectors.profile_for(model)
            summary[model] = 0
            batches = 0
            # Une photo en echec n'est retentee qu'au passage suivant (pas 3 fois d'affilee).
            seen = set()
            while max_batches is None or batches < max_batches:
                chunk = list(_pending_images(model, profile).exclude(pk__in=seen)[:size])
                if not chunk:
                    break
                batches += 1
                seen.update(image.pk for image in chunk)
                prepared = []
                for image in chunk:
                    try:
                        prepared.append((image, images.prepare_field(image.image)))
                    except images.ImageError:
                        _save_failure(image, model, "IMAGE_UNREADABLE")
                if not prepared:
                    continue
                try:
                    summary[model] += _embed_and_save(client, model, profile, prepared)
                except OpenRouterError as exc:
                    logger.warning("Indexation %s interrompue (%s), reprise au prochain passage",
                                   model, exc)
                    break
        ImageSearchSettings.load()
        ImageSearchSettings.objects.filter(pk=ImageSearchSettings.SINGLETON_PK).update(
            indexed_at=now or timezone.now())
    except IndexingStopped as exc:
        logger.error("Indexation de la recherche par image arretee : %s", exc)
        summary["stopped"] = str(exc)
    finally:
        cache.delete("imagesearch:index-lock")
    return summary


def cleanup(now=None):
    """Purge du journal au-dela de `IMAGE_SEARCH_RETENTION_DAYS` jours."""
    limit = (now or timezone.now()) - timedelta(days=settings.IMAGE_SEARCH_RETENTION_DAYS)
    deleted, _ = ImageSearchLog.objects.filter(created_at__lt=limit).delete()
    return deleted


# --- Administration ------------------------------------------------------------------

SETTINGS_FIELDS = ("enabled", "daily_user_limit", "daily_search_limit")


def settings_payload(config=None):
    config = config or ImageSearchSettings.load()
    return {
        **{field: getattr(config, field) for field in SETTINGS_FIELDS},
        "configured": is_configured(),
        "available": is_available(config),
        "models": models_in_use(),
        "indexed_at": config.indexed_at.isoformat() if config.indexed_at else None,
        "searches_today": searches_today(),
        "estimated_cost_usd": str(estimated_search_cost()),
    }


def estimated_search_cost(now=None):
    """Cout moyen d'une recherche facturee sur 30 jours (USD), ou l'estimation par defaut."""
    since = day_bounds(now)[0] - timedelta(days=29)
    average = ImageSearchLog.objects.filter(
        counted=True, cost_usd__gt=0, created_at__gte=since,
    ).aggregate(avg=Avg("cost_usd"))["avg"]
    return (average or DEFAULT_SEARCH_COST).quantize(Decimal("0.000001"))


def update_settings(data, *, actor, request=None):
    config = ImageSearchSettings.load()
    before = {field: getattr(config, field) for field in SETTINGS_FIELDS}
    for field, value in data.items():
        setattr(config, field, value)
    config.save()
    changes = diff(before, {field: getattr(config, field) for field in SETTINGS_FIELDS})
    if changes:
        log_admin_action(actor, "imagesearch.settings.update", target=config, changes=changes,
                         request=request)
    return config


def reindex(*, failed_only, actor, request=None):
    """Remet les photos en file : les echecs (retentes des le prochain cycle) ou toutes.

    Une reindexation complete ne supprime pas les vecteurs : ils sont marques perimes
    (`source` vide) et continuent de servir la recherche jusqu'a leur remplacement, pour
    que la fonction reste disponible pendant la reconstruction. (Un changement de modele
    ou de photo est de toute facon detecte et reindexe sans cette action.)
    """
    if failed_only:
        count, _ = ProductImageEmbedding.objects.filter(vector__isnull=True).delete()
    else:
        count = ProductImageEmbedding.objects.exclude(source="").update(source="")
    log_admin_action(actor, "imagesearch.reindex", target=ImageSearchSettings.load(),
                     changes={"failed_only": failed_only, "reset": count}, request=request)
    return count


def index_status(model):
    profile = vectors.profile_for(model)
    counts = _annotated_images(model, profile).aggregate(
        total=Count("id"),
        indexed=Count("id", filter=Q(done=True)),
        failed=Count("id", filter=Q(done=False, abandoned=True)),
    )
    pending = counts["total"] - counts["indexed"] - counts["failed"]
    return {"model": model, "total": counts["total"], "indexed": counts["indexed"],
            "pending": pending, "failed": counts["failed"]}


def _period_stats(since):
    logs = ImageSearchLog.objects.filter(created_at__gte=since)
    agg = logs.aggregate(
        searches=Count("id"),
        paid=Count("id", filter=Q(counted=True)),
        cache_hits=Count("id", filter=Q(cache_hit=True)),
        approximate=Count("id", filter=Q(status=ImageSearchLog.Status.APPROXIMATE)),
        no_match=Count("id", filter=Q(status=ImageSearchLog.Status.NO_MATCH)),
        failed=Count("id", filter=Q(status=ImageSearchLog.Status.FAILED)),
        users=Count("user", distinct=True),
        cost=Sum("cost_usd"),
        latency=Avg("latency_ms", filter=~Q(status=ImageSearchLog.Status.FAILED)),
    )
    index_cost = ProductImageEmbedding.objects.filter(updated_at__gte=since).aggregate(
        s=Sum("cost_usd"))["s"] or Decimal("0")
    return {
        "searches": agg["searches"],
        "paid": agg["paid"],
        "cache_hits": agg["cache_hits"],
        "approximate": agg["approximate"],
        "no_match": agg["no_match"],
        "failed": agg["failed"],
        "users": agg["users"],
        "cost_usd": float(agg["cost"] or 0),
        "index_cost_usd": float(index_cost),
        "avg_latency_ms": round(agg["latency"]) if agg["latency"] is not None else None,
    }


def openrouter_credits():
    """Credit OpenRouter restant (USD), mis en cache 5 min ; None si inconnu."""
    if not is_configured():
        return None
    cached = cache.get("imagesearch:credits")
    if cached is not None:
        return cached
    credits = fetch_credits(api_key=settings.OPENROUTER_API_KEY)
    if credits is not None:
        credits["remaining"] = round(credits["total_credits"] - credits["total_usage"], 4)
        cache.set("imagesearch:credits", credits, CREDITS_CACHE_SECONDS)
    return credits


def stats():
    today, _ = day_bounds()
    return {
        "today": _period_stats(today),
        "last_30_days": _period_stats(today - timedelta(days=29)),
        "index": [index_status(model) for model in models_in_use()],
        "credits": openrouter_credits(),
    }
