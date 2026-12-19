"""Logique metier de l'essayage virtuel (Module 15).

Parcours : `request_tryon` (vue, < 50 ms : validation, cache, quota, budget, ligne
`pending`) -> worker `run_tryon_worker` (`claim_next` + `process` : appel OpenRouter,
10 s en moyenne) -> le mobile interroge `GET /api/tryon/<id>`.

Aucun appel reseau dans le cycle requete / reponse : un fournisseur lent ou bloque
(observe : 240 s) n'occupe jamais un thread gunicorn ni le delai de 60 s de nginx.
"""
import hashlib
import json
import logging
import time
import uuid
from datetime import timedelta
from decimal import Decimal
from zoneinfo import ZoneInfo, ZoneInfoNotFoundError

from django.conf import settings
from django.contrib.auth import get_user_model
from django.core.cache import cache
from django.core.files.base import ContentFile
from django.db import IntegrityError, transaction
from django.db.models import Avg, Count, F, Q, Sum
from django.templatetags.static import static
from django.utils import timezone
from rest_framework import status

from apps.backoffice.models import AdminNotification, StoreSettings
from apps.backoffice.services import diff, log_admin_action, notify_admins
from apps.catalog import tryon as catalog_tryon
from apps.catalog.models import AgeRange, Product, ProductImage, TryOnSlot
from apps.catalog.serializers import file_url
from apps.core.exceptions import ApiError
from apps.kids.models import Child

from . import images, prompts
from .models import TryOnReport, TryOnRequest, TryOnResult, TryOnSettings
from .openrouter import OpenRouterClient, OpenRouterError

logger = logging.getLogger(__name__)

MAX_ITEMS = 4
DEFAULT_MANNEQUIN = AgeRange.KID.value
# Tentatives d'un rendu repris apres un arret du worker (chaque tentative = modele + repli).
MAX_ATTEMPTS = 2
# Un rendu en attente depuis plus longtemps (worker arrete ?) est abandonne a la lecture.
PENDING_TTL = timedelta(minutes=5)
WORKER_ALIVE = timedelta(minutes=2)
CREDITS_CACHE_SECONDS = 300
# Rendu retire par un admin apres signalement : en echec, sans fichier, regenerable.
WITHDRAWN = "TRYON_WITHDRAWN"

# Parametres par modele (valides par le banc d'essai) ; un modele inconnu recoit les
# parametres communs a tous les modeles d'image d'OpenRouter.
MODEL_PARAMS = {
    "black-forest-labs/flux-3-1-image": {
        "resolution": "1K", "aspect_ratio": "3:4", "quality": "low", "output_format": "jpeg",
    },
    "meta/muse-image-2": {"resolution": "1K", "aspect_ratio": "3:4", "output_format": "webp"},
}
DEFAULT_MODEL_PARAMS = {"resolution": "1K", "aspect_ratio": "3:4"}

ERROR_MESSAGES = {
    "TRYON_REJECTED": "Ces photos n'ont pas pu être utilisées pour l'essayage. "
                      "Essayez une autre combinaison.",
    "TRYON_TIMEOUT": "Le rendu a pris trop de temps. Réessayez dans un instant.",
    "TRYON_SOURCE_MISSING": "Une photo d'article est introuvable. Réessayez plus tard.",
    "TRYON_PROVIDER_CREDITS": "L'essayage virtuel est momentanément indisponible.",
    "TRYON_PROVIDER_AUTH": "L'essayage virtuel est momentanément indisponible.",
    "TRYON_PROVIDER_ERROR": "Le rendu n'a pas pu être généré. Réessayez dans un instant.",
    WITHDRAWN: "Cette image a été retirée. Vous pouvez demander un nouveau rendu.",
}
DEFAULT_ERROR_MESSAGE = ERROR_MESSAGES["TRYON_PROVIDER_ERROR"]


# --- Reglages et journee de la boutique ------------------------------------------

def model_params(model):
    return dict(MODEL_PARAMS.get(model, DEFAULT_MODEL_PARAMS))


def models_chain():
    """Modele principal puis repli (autre fournisseur), sans doublon."""
    chain = [settings.TRYON_MODEL]
    if settings.TRYON_FALLBACK_MODEL and settings.TRYON_FALLBACK_MODEL not in chain:
        chain.append(settings.TRYON_FALLBACK_MODEL)
    return [m for m in chain if m]


def is_configured():
    return bool(settings.OPENROUTER_API_KEY and settings.TRYON_MODEL)


def is_available(config=None):
    config = config or TryOnSettings.load()
    return config.enabled and is_configured()


def store_timezone():
    try:
        return ZoneInfo(StoreSettings.load().timezone or "Africa/Algiers")
    except (ZoneInfoNotFoundError, ValueError):
        return ZoneInfo("Africa/Algiers")


def day_bounds(now=None):
    """Debut et fin de la journee en cours, dans le fuseau de la boutique."""
    local = (now or timezone.now()).astimezone(store_timezone())
    start = local.replace(hour=0, minute=0, second=0, microsecond=0)
    return start, start + timedelta(days=1)


def estimated_cost():
    return Decimal(str(settings.TRYON_ESTIMATED_COST_USD))


def spent_today(now=None):
    start, _ = day_bounds(now)
    total = TryOnResult.objects.filter(completed_at__gte=start).aggregate(s=Sum("cost_usd"))["s"]
    return total or Decimal("0")


def reserved_cost():
    """Cout estime des rendus deja lances mais pas encore factures."""
    in_flight = TryOnResult.objects.filter(
        status__in=(TryOnResult.Status.PENDING, TryOnResult.Status.PROCESSING)
    ).count()
    return estimated_cost() * in_flight


def budget_allows(config, now=None):
    return spent_today(now) + reserved_cost() + estimated_cost() <= config.daily_budget_usd


def user_quota(user, config=None, now=None):
    config = config or TryOnSettings.load()
    start, end = day_bounds(now)
    used = (
        TryOnRequest.objects.filter(user=user, counted=True, created_at__gte=start)
        .exclude(result__status=TryOnResult.Status.FAILED)
        .count()
    )
    limit = config.daily_user_limit
    return {"limit": limit, "used": used, "remaining": max(limit - used, 0),
            "resets_at": end.isoformat()}


# --- Configuration publique --------------------------------------------------------

def mannequins(request):
    rows = []
    for code, label in AgeRange.choices:
        url = static(f"tryon/mannequins/{code}.jpg")
        rows.append({
            "age_range": code,
            "label": label,
            "image_url": request.build_absolute_uri(url) if request is not None else url,
        })
    return rows


def default_mannequin(user):
    """Tranche d'age du premier enfant du parent (Module 14), sinon 6-9 ans."""
    if getattr(user, "is_authenticated", False):
        child = Child.objects.filter(user=user).order_by("position", "created_at").first()
        if child is not None:
            return child.age_range
    return DEFAULT_MANNEQUIN


def get_config(user, request):
    config = TryOnSettings.load()
    authenticated = getattr(user, "is_authenticated", False)
    return {
        "enabled": is_available(config),
        "max_items": MAX_ITEMS,
        "slots": list(TryOnSlot.values),
        "mannequins": mannequins(request),
        "default_mannequin": default_mannequin(user),
        "quota": user_quota(user, config) if authenticated else None,
    }


# --- Demande d'un client -----------------------------------------------------------

def _unavailable():
    return ApiError("L'essayage virtuel est momentanément indisponible.",
                    status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                    error_code="TRYON_UNAVAILABLE")


def resolve_items(product_ids):
    """Produits publies et essayables -> items tries par ordre d'habillage.

    404 si un produit est inconnu / non publie ; 422 `TRYON_NOT_ELIGIBLE` s'il n'est pas
    essayable ; 422 `TRYON_SLOT_CONFLICT` si deux articles ont le meme type ou si une piece
    unique (robe, pyjama...) est combinee a un haut ou un bas.
    """
    products = {
        p.pk: p
        for p in Product.objects.published().filter(pk__in=product_ids)
        .select_related("category", "category__parent", "tryon_image")
        .prefetch_related("images")
    }
    missing = [str(pid) for pid in product_ids if pid not in products]
    if missing:
        raise ApiError("Article introuvable.", status_code=status.HTTP_404_NOT_FOUND,
                       error_code="NOT_FOUND", details={"product_ids": missing})
    items, not_eligible = [], []
    for pid in product_ids:
        product = products[pid]
        slot = catalog_tryon.effective_slot(product)
        if slot is None:
            not_eligible.append(str(pid))
            continue
        image = catalog_tryon.reference_image(product)
        items.append({"product_id": str(product.pk), "image_id": image.pk,
                      "image_name": image.image.name, "slot": slot, "name": product.name})
    if not_eligible:
        raise ApiError("Ces articles ne peuvent pas être essayés sur le mannequin.",
                       status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
                       error_code="TRYON_NOT_ELIGIBLE", details={"product_ids": not_eligible})
    slots = [item["slot"] for item in items]
    conflicts = {slot for slot in slots if slots.count(slot) > 1}
    separates = {TryOnSlot.TOP.value, TryOnSlot.BOTTOM.value} & set(slots)
    if TryOnSlot.FULL_BODY.value in slots and separates:
        conflicts |= {TryOnSlot.FULL_BODY.value} | separates
    if conflicts:
        raise ApiError(
            "Un seul article par type (haut, bas, robe, veste, chaussures) ; une robe ou un "
            "pyjama ne se combine pas avec un haut ou un bas.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="TRYON_SLOT_CONFLICT", details={"slots": sorted(conflicts)},
        )
    items.sort(key=lambda item: prompts.SLOT_ORDER.index(item["slot"]))
    return items


def cache_key(items, mannequin):
    """Empreinte de tout ce qui change le rendu (le nom du produit n'est qu'un indice)."""
    model = settings.TRYON_MODEL
    payload = {
        "v": prompts.PROMPT_VERSION,
        "model": model,
        "params": model_params(model),
        "mannequin": mannequin,
        "items": [[i["slot"], i["image_id"], i["image_name"]] for i in items],
    }
    return hashlib.sha256(json.dumps(payload, sort_keys=True).encode()).hexdigest()


def _alert_once(key, title, body, ttl):
    """Alerte de la cloche admin, au plus une fois par `ttl` secondes."""
    if cache.add(f"tryon:alert:{key}", 1, ttl):
        notify_admins(AdminNotification.Kind.SYSTEM, title, body=body, link="/settings/tryon")


def _record_hit(user, result, now):
    TryOnResult.objects.filter(pk=result.pk).update(hit_count=F("hit_count") + 1,
                                                    last_used_at=now)
    TryOnRequest.objects.create(user=user, result=result, cache_hit=True, counted=False)


def request_tryon(user, product_ids, mannequin):
    """Rendu demande par `user` -> `(result, created)` ; `created` = generation lancee.

    Rendu deja present ou en cours (meme tenue, meme mannequin) : servi sans cout ni
    decompte du quota. Sinon : quota du client, plafond du jour, puis ligne `pending`.
    """
    config = TryOnSettings.load()
    if not is_available(config):
        raise _unavailable()
    items = resolve_items(product_ids)
    key = cache_key(items, mannequin)
    now = timezone.now()
    with transaction.atomic():
        # Verrou par client : deux demandes simultanees ne depassent pas le quota.
        get_user_model().objects.select_for_update().only("pk").get(pk=user.pk)
        result = TryOnResult.objects.select_for_update().filter(cache_key=key).first()
        if result is not None and result.status != TryOnResult.Status.FAILED:
            _record_hit(user, result, now)
            return result, False

        quota = user_quota(user, config, now)
        if quota["remaining"] <= 0:
            raise ApiError(
                f"Vous avez utilisé vos {quota['limit']} essais du jour. Revenez demain !",
                status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                error_code="TRYON_QUOTA_EXCEEDED", details=quota,
            )
        if budget_allows(config, now):
            return _start_generation(user, result, key, mannequin, items, now)

    # Hors de la transaction : l'exception ci-dessous annulerait la notification admin
    # (alors deja marquee « envoyee » dans le cache).
    _alert_once(f"budget:{day_bounds(now)[0].date()}",
                "Essayage IA : plafond de dépense du jour atteint",
                f"Plafond de {config.daily_budget_usd} $ atteint : les nouvelles "
                "générations reprendront demain (ou augmentez le plafond).", 86400)
    raise ApiError("L'essayage virtuel a atteint sa limite du jour. Réessayez demain.",
                   status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                   error_code="TRYON_BUDGET_EXHAUSTED")


def _start_generation(user, result, key, mannequin, items, now):
    """Ligne `pending` (nouvelle ou echec relance) + demande decomptee ; dans la transaction
    et sous le verrou client de `request_tryon`."""
    if result is None:
        try:
            with transaction.atomic():
                result = TryOnResult.objects.create(
                    cache_key=key, mannequin=mannequin, items=items,
                    prompt_version=prompts.PROMPT_VERSION, last_used_at=now,
                )
        except IntegrityError:
            # Meme tenue demandee au meme instant par un autre client : on la partage.
            result = TryOnResult.objects.select_for_update().get(cache_key=key)
            _record_hit(user, result, now)
            return result, False
    else:
        # Echec ou image retiree : nouvelle tentative. Les demandes precedentes, rendues au
        # quota par l'echec, ne doivent pas y revenir quand le rendu repasse `pending`.
        TryOnRequest.objects.filter(result=result, counted=True).update(counted=False)
        result.status = TryOnResult.Status.PENDING
        result.error_code = ""
        result.attempts = 0
        result.started_at = None
        result.completed_at = None
        result.items = items
        result.last_used_at = now
        result.save(update_fields=["status", "error_code", "attempts", "started_at",
                                   "completed_at", "items", "last_used_at", "updated_at"])
    TryOnRequest.objects.create(user=user, result=result, cache_hit=False, counted=True)
    return result, True


def expire_if_stuck(result, now=None):
    """Rendu en attente depuis trop longtemps (worker arrete) : echec, quota rendu."""
    now = now or timezone.now()
    queued_at = result.last_used_at or result.created_at
    if result.status == TryOnResult.Status.PENDING and queued_at < now - PENDING_TTL:
        result.status = TryOnResult.Status.FAILED
        result.error_code = "TRYON_TIMEOUT"
        result.completed_at = now
        result.save(update_fields=["status", "error_code", "completed_at", "updated_at"])
    return result


def get_result_for(user, pk):
    """Rendu lisible par `user` (il l'a demande), sinon 404."""
    if not TryOnRequest.objects.filter(user=user, result_id=pk).exists():
        raise ApiError("Rendu introuvable.", status_code=status.HTTP_404_NOT_FOUND,
                       error_code="NOT_FOUND")
    return expire_if_stuck(TryOnResult.objects.get(pk=pk))


def is_reported(result, user):
    """Le client a un signalement en attente de traitement sur ce rendu."""
    return TryOnReport.objects.filter(result=result, user=user,
                                      status=TryOnReport.Status.OPEN).exists()


def serialize_result(result, request):
    failed = result.status == TryOnResult.Status.FAILED
    return {
        "id": str(result.pk),
        "status": result.status,
        "image_url": (file_url(result.image, request)
                      if result.status == TryOnResult.Status.SUCCEEDED else None),
        "mannequin": result.mannequin,
        "items": [{"product_id": i["product_id"], "name": i["name"], "slot": i["slot"]}
                  for i in result.items],
        "reported": (result.status == TryOnResult.Status.SUCCEEDED
                     and is_reported(result, request.user)),
        "error": ({"code": result.error_code or "TRYON_PROVIDER_ERROR",
                   "message": ERROR_MESSAGES.get(result.error_code, DEFAULT_ERROR_MESSAGE)}
                  if failed else None),
        "created_at": result.created_at.isoformat(),
        "completed_at": result.completed_at.isoformat() if result.completed_at else None,
    }


# --- Signalements ------------------------------------------------------------------

def _render_label(result):
    return ", ".join(item["name"] for item in result.items) or "Rendu"


@transaction.atomic
def report_result(user, pk, *, reason, comment=""):
    """Signale un rendu deja obtenu par `user` -> `(signalement, cree)`.

    Un signalement encore ouvert est complete (motif, commentaire) plutot que duplique ;
    les admins ne sont alertes qu'a sa creation.
    """
    result = get_result_for(user, pk)
    # Verrou : pas de signalement sur une image retiree au meme instant par un admin, ni de
    # doublon en cas de double envoi.
    result = TryOnResult.objects.select_for_update().get(pk=result.pk)
    if result.status != TryOnResult.Status.SUCCEEDED:
        raise ApiError("Cette image n'est plus disponible.",
                       status_code=status.HTTP_409_CONFLICT,
                       error_code="TRYON_NOT_REPORTABLE")
    report, created = TryOnReport.objects.update_or_create(
        user=user, result=result, status=TryOnReport.Status.OPEN,
        defaults={"reason": reason, "comment": comment.strip()},
    )
    if created:
        notify_admins(
            AdminNotification.Kind.SYSTEM, "Essayage IA : image signalée",
            body=f"{report.get_reason_display()} — {_render_label(result)}"[:200],
            link="/settings/tryon",
        )
    return report, created


@transaction.atomic
def moderate_report(report, decision, *, actor, request=None):
    """Garde ou retire l'image signalee ; la decision vaut pour tous ses signalements ouverts.

    Retirer = fichier supprime et rendu en echec `TRYON_WITHDRAWN` : plus servi a aucun
    client (le cache est partage), et la meme tenue peut etre generee a nouveau.
    """
    result = TryOnResult.objects.select_for_update().get(pk=report.result_id)
    report.refresh_from_db()
    if report.status != TryOnReport.Status.OPEN:
        raise ApiError("Ce signalement a déjà été traité.",
                       status_code=status.HTTP_409_CONFLICT,
                       error_code="TRYON_REPORT_RESOLVED")
    now = timezone.now()
    if decision == TryOnReport.Status.WITHDRAWN:
        _withdraw(result)
    resolved = result.reports.filter(status=TryOnReport.Status.OPEN).update(
        status=decision, resolved_at=now, resolved_by=actor, updated_at=now)
    log_admin_action(actor, f"tryon.report.{decision}", target=result,
                     changes={"reports": resolved, "reason": report.reason}, request=request)
    report.refresh_from_db()
    return report


def _withdraw(result):
    if result.status != TryOnResult.Status.SUCCEEDED:
        return
    storage, name = result.image.storage, result.image.name
    result.image = ""
    result.status = TryOnResult.Status.FAILED
    result.error_code = WITHDRAWN
    result.save(update_fields=["image", "status", "error_code", "updated_at"])
    if name:
        transaction.on_commit(lambda: storage.delete(name))


# --- Worker ------------------------------------------------------------------------

def claim_next():
    """Reserve le plus ancien rendu `pending` (plusieurs workers possibles : SKIP LOCKED)."""
    with transaction.atomic():
        result = (
            TryOnResult.objects.select_for_update(skip_locked=True)
            .filter(status=TryOnResult.Status.PENDING)
            .order_by("created_at")
            .first()
        )
        if result is None:
            return None
        result.status = TryOnResult.Status.PROCESSING
        result.started_at = timezone.now()
        result.attempts += 1
        result.save(update_fields=["status", "started_at", "attempts", "updated_at"])
        return result


def _error_code(exc):
    if exc is None:
        return "TRYON_PROVIDER_ERROR"
    if exc.is_credit_error:
        return "TRYON_PROVIDER_CREDITS"
    if exc.is_auth_error:
        return "TRYON_PROVIDER_AUTH"
    if exc.status == 0 or exc.status in (408, 524):
        return "TRYON_TIMEOUT"
    if exc.is_rejected:
        return "TRYON_REJECTED"
    return "TRYON_PROVIDER_ERROR"


def _alert_provider(exc):
    if exc.is_credit_error:
        _alert_once("credits", "Essayage IA : crédit OpenRouter épuisé",
                    "Rechargez le crédit sur openrouter.ai : les rendus échouent en attendant.",
                    3600)
    elif exc.is_auth_error:
        _alert_once("auth", "Essayage IA : clé OpenRouter refusée",
                    "Vérifiez OPENROUTER_API_KEY dans le fichier .env du serveur.", 3600)


def _references(result):
    """Mannequin puis photos des articles, dans l'ordre du prompt."""
    refs = [images.mannequin_reference(result.mannequin)]
    by_id = ProductImage.objects.in_bulk([item["image_id"] for item in result.items])
    for item in result.items:
        image = by_id.get(item["image_id"])
        if image is None:
            raise images.ImageError(f"Photo {item['image_id']} supprimee")
        refs.append(images.prepare_field(image.image))
    return refs


def _finish_failed(result, code, cost, started):
    result.status = TryOnResult.Status.FAILED
    result.error_code = code
    result.cost_usd = cost
    result.latency_ms = int((time.monotonic() - started) * 1000)
    result.completed_at = timezone.now()
    result.save(update_fields=["status", "error_code", "cost_usd", "latency_ms", "completed_at",
                               "updated_at"])
    return result


def process(result, client=None):
    """Genere le rendu reserve par `claim_next` : modele principal, puis repli.

    Les erreurs transitoires ou un refus du modele principal basculent sur le modele de
    repli (autre fournisseur) ; une cle refusee ou un credit epuise arretent tout et
    alertent les admins. Le cout reel (`usage.cost`) est cumule, meme en cas d'echec.
    """
    client = client or OpenRouterClient()
    started = time.monotonic()
    cost = Decimal("0")
    try:
        refs = _references(result)
    except images.ImageError as exc:
        logger.warning("Essayage %s : photo illisible (%s)", result.pk, exc)
        return _finish_failed(result, "TRYON_SOURCE_MISSING", cost, started)

    prompt = prompts.build_prompt(result.items)
    last_error = None
    for model in models_chain():
        try:
            generated = client.generate_image(model=model, prompt=prompt, images=refs,
                                              params=model_params(model))
        except OpenRouterError as exc:
            last_error = exc
            logger.warning("Essayage %s : %s a echoue (HTTP %s) : %s", result.pk, model,
                           exc.status, exc)
            if exc.status == 0:
                # Delai depasse : le fournisseur peut facturer un rendu jamais recu (constate
                # sur le banc d'essai) -> cout estime compte dans le plafond du jour.
                cost += estimated_cost()
            if exc.is_auth_error or exc.is_credit_error:
                _alert_provider(exc)
                break
            continue
        cost += Decimal(str(round(generated.cost_usd, 6)))
        try:
            content, extension = images.encode_result(generated.data)
        except images.ImageError as exc:
            last_error = OpenRouterError(f"Image illisible : {exc}", status=502, model=model)
            logger.warning("Essayage %s : image de %s illisible", result.pk, model)
            continue
        # Nom unique : un rendu refait apres retrait ne reprend pas l'URL de l'image retiree,
        # encore presente dans le cache des telephones.
        name = f"{result.cache_key[:2]}/{result.cache_key}-{uuid.uuid4().hex[:8]}.{extension}"
        result.image.save(name, ContentFile(content), save=False)
        result.status = TryOnResult.Status.SUCCEEDED
        result.model = model
        result.error_code = ""
        result.cost_usd = cost
        result.latency_ms = int((time.monotonic() - started) * 1000)
        result.completed_at = timezone.now()
        result.save(update_fields=["image", "status", "model", "error_code", "cost_usd",
                                   "latency_ms", "completed_at", "updated_at"])
        logger.info("Essayage %s : rendu par %s en %s ms pour %s $", result.pk, model,
                    result.latency_ms, cost)
        return result
    return _finish_failed(result, _error_code(last_error), cost, started)


def stale_after():
    """Delai au-dela duquel un rendu `processing` est considere comme abandonne."""
    return timedelta(seconds=settings.TRYON_TIMEOUT * max(len(models_chain()), 1) + 60)


def recover_stale(now=None):
    """Rendus bloques en `processing` (worker tue) : remis en file, ou echec apres
    `MAX_ATTEMPTS`. Renvoie `(remis en file, echoues)`."""
    now = now or timezone.now()
    stale = TryOnResult.objects.filter(status=TryOnResult.Status.PROCESSING,
                                       started_at__lt=now - stale_after())
    requeued = stale.filter(attempts__lt=MAX_ATTEMPTS).update(
        status=TryOnResult.Status.PENDING, started_at=None, updated_at=now)
    failed = stale.update(status=TryOnResult.Status.FAILED, error_code="TRYON_TIMEOUT",
                          completed_at=now, updated_at=now)
    return requeued, failed


def cleanup(now=None, batch=500):
    """Supprime les rendus inutilises depuis `TRYON_RETENTION_DAYS` et les vieux echecs.

    Un rendu signale reste jusqu'a la decision d'un admin ; retire, il suit la duree normale
    (historique de moderation).
    """
    now = now or timezone.now()
    unused = now - timedelta(days=settings.TRYON_RETENTION_DAYS)
    old = TryOnResult.objects.filter(
        Q(last_used_at__lt=unused) | Q(last_used_at__isnull=True, created_at__lt=unused)
        | (Q(status=TryOnResult.Status.FAILED, completed_at__lt=now - timedelta(days=7))
           & ~Q(error_code=WITHDRAWN))
    ).exclude(status__in=(TryOnResult.Status.PENDING, TryOnResult.Status.PROCESSING)).exclude(
        pk__in=TryOnReport.objects.filter(status=TryOnReport.Status.OPEN).values("result_id"))
    deleted = 0
    for result in old.only("pk", "image")[:batch]:
        if result.image:
            result.image.delete(save=False)
        result.delete()
        deleted += 1
    return deleted


def heartbeat(now=None):
    TryOnSettings.load()
    TryOnSettings.objects.filter(pk=TryOnSettings.SINGLETON_PK).update(
        worker_seen_at=now or timezone.now())


# --- Administration ----------------------------------------------------------------

SETTINGS_FIELDS = ("enabled", "daily_user_limit", "daily_budget_usd")


def settings_payload(config=None):
    config = config or TryOnSettings.load()
    now = timezone.now()
    return {
        "enabled": config.enabled,
        "daily_user_limit": config.daily_user_limit,
        "daily_budget_usd": f"{config.daily_budget_usd:.2f}",
        "configured": is_configured(),
        "available": is_available(config),
        "model": settings.TRYON_MODEL,
        "fallback_model": settings.TRYON_FALLBACK_MODEL,
        "estimated_cost_usd": f"{estimated_cost():.4f}",
        "worker_alive": bool(config.worker_seen_at and config.worker_seen_at > now - WORKER_ALIVE),
        "worker_seen_at": config.worker_seen_at.isoformat() if config.worker_seen_at else None,
    }


def update_settings(data, *, actor, request=None):
    config = TryOnSettings.load()
    before = {field: getattr(config, field) for field in SETTINGS_FIELDS}
    for field, value in data.items():
        setattr(config, field, value)
    config.save()
    changes = diff(before, {field: getattr(config, field) for field in SETTINGS_FIELDS})
    if changes:
        log_admin_action(actor, "tryon.settings.update", target=config, changes=changes,
                         request=request)
    return config


def openrouter_credits():
    """Credit OpenRouter restant (USD), mis en cache 5 min ; None si inconnu."""
    if not is_configured():
        return None
    cached = cache.get("tryon:credits")
    if cached is not None:
        return cached
    credits = OpenRouterClient().credits()
    if credits is not None:
        credits["remaining"] = round(credits["total_credits"] - credits["total_usage"], 4)
        cache.set("tryon:credits", credits, CREDITS_CACHE_SECONDS)
    return credits


def _period_stats(since):
    requests = TryOnRequest.objects.filter(created_at__gte=since).aggregate(
        requests=Count("pk"),
        cache_hits=Count("pk", filter=Q(cache_hit=True)),
        users=Count("user", distinct=True),
    )
    # Un rendu retire apres signalement a bien ete genere : ce n'est pas un echec.
    withdrawn = Q(error_code=WITHDRAWN)
    results = TryOnResult.objects.filter(completed_at__gte=since).aggregate(
        generations=Count("pk", filter=Q(status=TryOnResult.Status.SUCCEEDED) | withdrawn),
        failures=Count("pk", filter=Q(status=TryOnResult.Status.FAILED) & ~withdrawn),
        cost=Sum("cost_usd"),
        latency=Avg("latency_ms", filter=Q(status=TryOnResult.Status.SUCCEEDED)),
    )
    total = requests["requests"]
    return {
        "requests": total,
        "cache_hits": requests["cache_hits"],
        "cache_hit_rate": round(requests["cache_hits"] / total, 3) if total else 0,
        "users": requests["users"],
        "generations": results["generations"],
        "failures": results["failures"],
        "cost_usd": f"{(results['cost'] or Decimal('0')):.4f}",
        "avg_latency_ms": int(results["latency"]) if results["latency"] else None,
    }


def stats(request, *, recent=12):
    start, _ = day_bounds()
    config = TryOnSettings.load()
    latest = (TryOnResult.objects.filter(status=TryOnResult.Status.SUCCEEDED)
              .order_by("-completed_at")[:recent])
    return {
        "today": _period_stats(start),
        "last_30_days": _period_stats(start - timedelta(days=29)),
        "spent_today_usd": f"{spent_today():.4f}",
        "daily_budget_usd": f"{config.daily_budget_usd:.2f}",
        "in_progress": TryOnResult.objects.filter(
            status__in=(TryOnResult.Status.PENDING, TryOnResult.Status.PROCESSING)).count(),
        "credits": openrouter_credits(),
        "recent": [
            {
                "id": str(r.pk),
                "image_url": file_url(r.image, request),
                "mannequin": r.mannequin,
                "items": [{"name": i["name"], "slot": i["slot"]} for i in r.items],
                "model": r.model,
                "cost_usd": f"{r.cost_usd:.4f}",
                "latency_ms": r.latency_ms,
                "hit_count": r.hit_count,
                "completed_at": r.completed_at.isoformat() if r.completed_at else None,
            }
            for r in latest
        ],
    }
