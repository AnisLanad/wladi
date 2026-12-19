"""Primitives communes des appels OpenRouter (https://openrouter.ai/docs).

Utilisees par l'essayage virtuel (`apps.tryon.openrouter`, API Images) et la recherche par
image (`apps.imagesearch.embeddings`, API Embeddings). Seule la bibliotheque standard est
utilisee (urllib). Le transport par defaut est resolu a chaque appel (`default_transport`) :
les tests remplacent `_urllib_transport` ici et aucun client ne peut joindre le reseau.
"""
import base64
import http.client
import json
import logging
import time
from urllib import error, request

from django.conf import settings

logger = logging.getLogger(__name__)

# Statuts HTTP transitoires (0 = reseau / delai depasse) : on peut retenter ou basculer
# sur le modele de repli.
RETRYABLE_STATUSES = {0, 408, 409, 425, 429, 500, 502, 503, 504, 520, 522, 524, 529}


class OpenRouterError(Exception):
    """Echec d'un appel. `status` = code HTTP (0 : reseau / timeout)."""

    def __init__(self, message, *, status=0, model=""):
        super().__init__(message)
        self.status = status
        self.model = model

    @property
    def retryable(self):
        return self.status in RETRYABLE_STATUSES

    @property
    def is_auth_error(self):
        return self.status in (401, 403)

    @property
    def is_credit_error(self):
        return self.status == 402

    @property
    def is_rejected(self):
        """Requete refusee par le modele (filtre de securite, parametre invalide...)."""
        return self.status in (400, 413, 422)


def _urllib_transport(method, url, headers, body, timeout):
    req = request.Request(url, data=body, headers=headers, method=method)
    try:
        with request.urlopen(req, timeout=timeout) as response:  # noqa: S310 (URL de config)
            return response.status, response.read(), dict(response.headers)
    except error.HTTPError as exc:
        return exc.code, exc.read(), dict(exc.headers or {})


def default_transport(method, url, headers, body, timeout):
    """Transport reel, resolu a l'appel (cf. docstring du module)."""
    return _urllib_transport(method, url, headers, body, timeout)


def data_uri(image_bytes, media_type="image/jpeg"):
    return f"data:{media_type};base64,{base64.b64encode(image_bytes).decode()}"


def base_url(url=None):
    return (url or settings.OPENROUTER_API_URL).rstrip("/") + "/"


def post_json(path, payload, *, api_key, timeout, transport=None, url=None, model=""):
    """POST JSON -> `(data, headers_minuscules, latence_ms)` ; leve `OpenRouterError`.

    Statut != 200 -> `OpenRouterError(status=...)` avec le message du fournisseur ; erreur
    reseau, delai depasse ou reponse tronquee -> statut 0 (reessayable).
    """
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
        "Accept": "application/json",
        "X-Title": "Wladi",
    }
    started = time.monotonic()
    try:
        status, raw, response_headers = (transport or default_transport)(
            "POST", base_url(url) + path, headers, json.dumps(payload).encode(), timeout,
        )
    # URLError, socket.timeout, connexion refusee, reponse tronquee (IncompleteRead...)
    except (OSError, TimeoutError, http.client.HTTPException) as exc:
        raise OpenRouterError(f"Reseau : {exc}", status=0, model=model) from exc
    latency_ms = int((time.monotonic() - started) * 1000)
    try:
        data = json.loads(raw or b"{}")
    except ValueError:
        data = {}
    if not isinstance(data, dict):
        data = {}
    if status != 200:
        message = (data.get("error") or {}).get("message") if isinstance(data.get("error"), dict) else None
        raise OpenRouterError(message or f"HTTP {status}", status=status, model=model)
    lowered = {str(k).lower(): v for k, v in (response_headers or {}).items()}
    return data, lowered, latency_ms


def usage_cost(data):
    """Cout reel de l'appel (`usage.cost`, USD) ; 0 si absent ou illisible."""
    try:
        return float((data.get("usage") or {}).get("cost") or 0)
    except (TypeError, ValueError, AttributeError):
        return 0.0


def fetch_credits(*, api_key, transport=None, url=None):
    """Credit restant `{total_credits, total_usage}` en USD, ou None (non bloquant)."""
    try:
        status, raw, _ = (transport or default_transport)(
            "GET", base_url(url) + "credits",
            {"Authorization": f"Bearer {api_key}", "Accept": "application/json"},
            None, 10,
        )
        if status != 200:
            return None
        data = json.loads(raw).get("data") or {}
        return {"total_credits": float(data.get("total_credits") or 0),
                "total_usage": float(data.get("total_usage") or 0)}
    except (OSError, TimeoutError, http.client.HTTPException, ValueError, TypeError,
            AttributeError):
        logger.warning("OpenRouter : credit illisible")
        return None
