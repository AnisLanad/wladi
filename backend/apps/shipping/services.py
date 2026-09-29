"""Logique metier de la livraison : tarifs, devis, integration Yalidine (Module 6)."""
import logging
from decimal import Decimal

from django.core.cache import cache
from django.db import transaction
from django.utils import timezone
from rest_framework import status

from apps.backoffice.models import StoreSettings
from apps.backoffice.services import diff, log_admin_action
from apps.core.exceptions import ApiError

from . import crypto
from .models import DeliveryMode, DeliverySettings, IntegrationSettings, Wilaya
from .yalidine import YalidineClient, YalidineError

logger = logging.getLogger(__name__)

STOPDESKS_CACHE_SECONDS = 60 * 60
STATS_CACHE_SECONDS = 10 * 60
STATS_CACHE_KEY = "shipping:yalidine:stats"


def wilaya_not_delivered(wilaya):
    return ApiError(
        f"La livraison n'est pas disponible pour la wilaya {wilaya.name}.",
        status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
        error_code="WILAYA_NOT_DELIVERED",
        details={"wilaya": wilaya.code},
    )


# --- Tarifs -----------------------------------------------------------------

def excluded_wilaya_codes(delivery=None):
    delivery = delivery or DeliverySettings.load()
    return set(delivery.excluded_wilayas.values_list("code", flat=True))


def is_delivered(wilaya, delivery=None):
    return wilaya.code not in excluded_wilaya_codes(delivery)


def _mode_rate(delivery, wilaya, mode):
    """(frais, delai) d'un mode pour une wilaya, surcharge par wilaya comprise."""
    override = getattr(wilaya, "delivery_rate", None) if wilaya is not None else None
    if mode == DeliveryMode.HOME:
        fee, days = delivery.home_delivery_fee, delivery.home_delivery_days
        if override is not None:
            fee = override.home_delivery_fee if override.home_delivery_fee is not None else fee
            days = override.home_delivery_days or days
    else:
        fee, days = delivery.stopdesk_fee, delivery.stopdesk_delivery_days
        if override is not None:
            fee = override.stopdesk_fee if override.stopdesk_fee is not None else fee
            days = override.stopdesk_delivery_days or days
    return fee, days


def _option(delivery, wilaya, mode, subtotal):
    base_fee, days = _mode_rate(delivery, wilaya, mode)
    threshold = delivery.free_delivery_from
    is_free = subtotal is not None and threshold is not None and subtotal >= threshold
    return {
        "mode": mode,
        "label": DeliveryMode(mode).label,
        "base_fee": base_fee,
        "fee": Decimal("0.00") if is_free else base_fee,
        "is_free": is_free,
        "delivery_days": days,
    }


def quote(wilaya, *, mode=None, subtotal=None):
    """Devis pour une wilaya : un mode precis, ou les deux (`options`).

    422 `WILAYA_NOT_DELIVERED` si la wilaya est exclue.
    """
    delivery = DeliverySettings.load()
    if not is_delivered(wilaya, delivery):
        raise wilaya_not_delivered(wilaya)
    modes = [mode] if mode else [DeliveryMode.HOME, DeliveryMode.STOPDESK]
    options = [_option(delivery, wilaya, m, subtotal) for m in modes]
    result = {
        "wilaya": wilaya,
        "subtotal": subtotal,
        "free_delivery_from": delivery.free_delivery_from,
        "currency": StoreSettings.load().currency,
    }
    if mode:
        result.update(options[0])
    else:
        result["options"] = options
    return result


def shipping_info():
    """Tarifs et delais nationaux (encart du detail produit, sans wilaya)."""
    delivery = DeliverySettings.load()
    return {
        "home": _option(delivery, None, DeliveryMode.HOME, None),
        "stopdesk": _option(delivery, None, DeliveryMode.STOPDESK, None),
        "free_delivery_from": delivery.free_delivery_from,
        "currency": StoreSettings.load().currency,
        "carrier": "Yalidine",
        "excluded_wilayas": sorted(excluded_wilaya_codes(delivery)),
    }


# --- Parametres (admin) ------------------------------------------------------

DELIVERY_FIELDS = (
    "home_delivery_fee",
    "stopdesk_fee",
    "free_delivery_from",
    "home_delivery_days",
    "stopdesk_delivery_days",
)


@transaction.atomic
def update_delivery_settings(actor, data, *, request=None):
    """Met a jour les champs fournis (et la liste des wilayas exclues) + audit."""
    delivery = DeliverySettings.load()
    fields = [f for f in DELIVERY_FIELDS if f in data]
    before = {f: getattr(delivery, f) for f in fields}
    for field in fields:
        setattr(delivery, field, data[field])
    changes = diff(before, {f: getattr(delivery, f) for f in fields})
    if "excluded_wilayas" in data:
        old_codes = sorted(excluded_wilaya_codes(delivery))
        new_codes = sorted({w.code for w in data["excluded_wilayas"]})
        if old_codes != new_codes:
            delivery.excluded_wilayas.set(new_codes)
            changes["excluded_wilayas"] = [old_codes, new_codes]
    if changes:
        delivery.updated_by = actor
        delivery.save()
        log_admin_action(
            actor, "settings.delivery.update", target=delivery, changes=changes, request=request
        )
    return delivery


# --- Integration Yalidine ------------------------------------------------------

def _yalidine_row():
    row, _ = IntegrationSettings.objects.get_or_create(
        provider=IntegrationSettings.Provider.YALIDINE
    )
    return row


def _carrier_error(exc):
    if exc.is_auth_error:
        return ApiError(
            "Identifiants Yalidine refusés.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="INVALID_CREDENTIALS",
        )
    return ApiError(
        "Yalidine ne répond pas, réessayez plus tard.",
        status_code=status.HTTP_502_BAD_GATEWAY,
        error_code="CARRIER_UNAVAILABLE",
    )


def yalidine_client(row=None):
    """Client Yalidine configure, ou `None` si l'integration n'est pas connectee."""
    row = row or IntegrationSettings.objects.filter(
        provider=IntegrationSettings.Provider.YALIDINE, is_connected=True
    ).first()
    if row is None or not row.is_connected:
        return None
    creds = crypto.decrypt(row.encrypted_credentials)
    if not creds.get("api_id") or not creds.get("api_token"):
        return None
    return YalidineClient(creds["api_id"], creds["api_token"])


def yalidine_status(*, with_stats=True):
    """Etat affiche dans Settings > Integrations (secret masque, stats du mois)."""
    row = _yalidine_row()
    creds = crypto.decrypt(row.encrypted_credentials)
    stats = None
    client = yalidine_client(row)
    if with_stats and client is not None:
        stats = cache.get(STATS_CACHE_KEY)
        if stats is None:
            try:
                stats = client.monthly_stats()
                cache.set(STATS_CACHE_KEY, stats, STATS_CACHE_SECONDS)
            except YalidineError as exc:
                logger.warning("Statistiques Yalidine indisponibles : %s", exc)
    return {
        "provider": row.provider,
        "name": "Yalidine Express",
        "is_connected": row.is_connected,
        "api_id": creds.get("api_id", "") if row.is_connected else "",
        "api_token_masked": crypto.mask(creds.get("api_token", "")) if row.is_connected else "",
        "connected_at": row.connected_at,
        "connected_by": getattr(row.connected_by, "email", None),
        "last_checked_at": row.last_checked_at,
        "last_error": row.last_error,
        "stats": stats,
    }


def test_yalidine(actor=None, *, api_id=None, api_token=None, request=None):
    """Teste des identifiants fournis, ou ceux enregistres ; met a jour le statut."""
    row = _yalidine_row()
    if api_id and api_token:
        client = YalidineClient(api_id, api_token)
    else:
        client = yalidine_client(row)
        if client is None:
            raise ApiError(
                "Aucun identifiant Yalidine enregistré.",
                status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
                error_code="INTEGRATION_NOT_CONFIGURED",
            )
    try:
        client.test_connection()
    except YalidineError as exc:
        if not (api_id and api_token):
            row.last_checked_at = timezone.now()
            row.last_error = str(exc)[:300]
            row.save(update_fields=["last_checked_at", "last_error", "updated_at"])
        raise _carrier_error(exc) from exc
    if not (api_id and api_token):
        row.last_checked_at = timezone.now()
        row.last_error = ""
        row.save(update_fields=["last_checked_at", "last_error", "updated_at"])
    return True


@transaction.atomic
def connect_yalidine(actor, *, api_id, api_token, request=None):
    """Verifie les identifiants aupres de Yalidine puis les enregistre chiffres."""
    test_yalidine(api_id=api_id, api_token=api_token)
    row = _yalidine_row()
    now = timezone.now()
    row.encrypted_credentials = crypto.encrypt({"api_id": api_id, "api_token": api_token})
    row.is_connected = True
    row.connected_at = now
    row.connected_by = actor
    row.last_checked_at = now
    row.last_error = ""
    row.save()
    cache.delete(STATS_CACHE_KEY)
    # Jamais le secret dans le journal : seulement l'identifiant public.
    log_admin_action(
        actor, "integration.connect", target=row, changes={"api_id": api_id}, request=request
    )
    return row


@transaction.atomic
def disconnect_yalidine(actor, *, request=None):
    row = _yalidine_row()
    was_connected = row.is_connected
    row.encrypted_credentials = ""
    row.is_connected = False
    row.connected_at = None
    row.connected_by = None
    row.last_error = ""
    row.save()
    cache.delete(STATS_CACHE_KEY)
    if was_connected:
        log_admin_action(actor, "integration.disconnect", target=row, request=request)
    return row


def stopdesks(wilaya):
    """Bureaux Yalidine d'une wilaya (cache 1 h) ; liste vide si non connecte / erreur."""
    client = yalidine_client()
    if client is None:
        return {"available": False, "data": []}
    key = f"shipping:yalidine:stopdesks:{wilaya.code}"
    cached = cache.get(key)
    if cached is not None:
        return {"available": True, "data": cached}
    try:
        desks = client.stopdesks(wilaya.code)
    except YalidineError as exc:
        logger.warning("Stop-desks Yalidine indisponibles (%s) : %s", wilaya.code, exc)
        return {"available": False, "data": []}
    cache.set(key, desks, STOPDESKS_CACHE_SECONDS)
    return {"available": True, "data": desks}


def get_wilaya(code):
    wilaya = Wilaya.objects.select_related("delivery_rate").filter(pk=code).first()
    if wilaya is None:
        raise ApiError("Wilaya introuvable.", status_code=404, error_code="NOT_FOUND")
    return wilaya
