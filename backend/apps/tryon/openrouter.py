"""Client de l'API Images d'OpenRouter (https://openrouter.ai/docs) pour l'essayage virtuel.

`POST /api/v1/images` avec `input_references` (images en data URI base64) ; reponse
`{data: [{b64_json, media_type}], usage: {cost}}`. Seule la bibliotheque standard est
utilisee (urllib) ; les tests remplacent `transport` : aucun appel reseau pendant les tests.
"""
import base64
import binascii
import http.client
import json
import logging
import time
from dataclasses import dataclass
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


@dataclass(frozen=True)
class GeneratedImage:
    data: bytes
    media_type: str
    cost_usd: float
    model: str
    provider: str
    latency_ms: int


def _urllib_transport(method, url, headers, body, timeout):
    req = request.Request(url, data=body, headers=headers, method=method)
    try:
        with request.urlopen(req, timeout=timeout) as response:  # noqa: S310 (URL de config)
            return response.status, response.read(), dict(response.headers)
    except error.HTTPError as exc:
        return exc.code, exc.read(), dict(exc.headers or {})


def data_uri(jpeg_bytes, media_type="image/jpeg"):
    return f"data:{media_type};base64,{base64.b64encode(jpeg_bytes).decode()}"


class OpenRouterClient:
    def __init__(self, api_key=None, *, base_url=None, timeout=None, transport=None):
        self.api_key = api_key if api_key is not None else settings.OPENROUTER_API_KEY
        self.base_url = (base_url or settings.OPENROUTER_API_URL).rstrip("/") + "/"
        self.timeout = timeout or settings.TRYON_TIMEOUT
        self.transport = transport or _urllib_transport

    def generate_image(self, *, model, prompt, images, params=None):
        """Genere une image a partir de `prompt` et des references `images` (octets JPEG).

        Leve `OpenRouterError` ; renvoie un `GeneratedImage` (octets decodes + cout reel).
        """
        payload = {
            "model": model,
            "prompt": prompt,
            "n": 1,
            "input_references": [
                {"type": "image_url", "image_url": {"url": data_uri(image)}} for image in images
            ],
            **(params or {}),
        }
        headers = {
            "Authorization": f"Bearer {self.api_key}",
            "Content-Type": "application/json",
            "Accept": "application/json",
            "X-Title": "Wladi",
        }
        started = time.monotonic()
        try:
            status, raw, response_headers = self.transport(
                "POST", self.base_url + "images", headers, json.dumps(payload).encode(),
                self.timeout,
            )
        # URLError, socket.timeout, connexion refusee, reponse tronquee (IncompleteRead...)
        except (OSError, TimeoutError, http.client.HTTPException) as exc:
            raise OpenRouterError(f"Reseau : {exc}", status=0, model=model) from exc
        latency_ms = int((time.monotonic() - started) * 1000)
        try:
            data = json.loads(raw or b"{}")
        except ValueError:
            data = {}
        if status != 200:
            message = (data.get("error") or {}).get("message") if isinstance(data, dict) else None
            raise OpenRouterError(message or f"HTTP {status}", status=status, model=model)
        items = data.get("data") or []
        encoded = items[0].get("b64_json") if items and isinstance(items[0], dict) else None
        if not encoded:
            # 200 sans image (rare) : traite comme une erreur transitoire du fournisseur.
            raise OpenRouterError("Reponse sans image", status=502, model=model)
        try:
            image_bytes = base64.b64decode(encoded, validate=False)
        except (binascii.Error, ValueError) as exc:
            raise OpenRouterError("Image illisible", status=502, model=model) from exc
        usage = data.get("usage") or {}
        try:
            cost = float(usage.get("cost") or 0)
        except (TypeError, ValueError):
            cost = 0.0
        headers_lower = {str(k).lower(): v for k, v in (response_headers or {}).items()}
        return GeneratedImage(
            data=image_bytes,
            media_type=items[0].get("media_type") or "image/png",
            cost_usd=cost,
            model=model,
            provider=headers_lower.get("x-provider-name", ""),
            latency_ms=latency_ms,
        )

    def credits(self):
        """Credit restant `{total_credits, total_usage}` en USD, ou None (non bloquant)."""
        try:
            status, raw, _ = self.transport(
                "GET", self.base_url + "credits",
                {"Authorization": f"Bearer {self.api_key}", "Accept": "application/json"},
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
