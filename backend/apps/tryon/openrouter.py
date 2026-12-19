"""Client de l'API Images d'OpenRouter (https://openrouter.ai/docs) pour l'essayage virtuel.

`POST /api/v1/images` avec `input_references` (images en data URI base64) ; reponse
`{data: [{b64_json, media_type}], usage: {cost}}`. Transport, erreurs et credit : primitives
communes de `apps.core.openrouter` (les tests y bloquent le reseau).
"""
import base64
import binascii
import logging
from dataclasses import dataclass

from django.conf import settings

from apps.core.openrouter import (  # noqa: F401 - reexportes pour l'essayage
    RETRYABLE_STATUSES,
    OpenRouterError,
    data_uri,
    fetch_credits,
    post_json,
    usage_cost,
)

logger = logging.getLogger(__name__)


@dataclass(frozen=True)
class GeneratedImage:
    data: bytes
    media_type: str
    cost_usd: float
    model: str
    provider: str
    latency_ms: int


class OpenRouterClient:
    def __init__(self, api_key=None, *, base_url=None, timeout=None, transport=None):
        self.api_key = api_key if api_key is not None else settings.OPENROUTER_API_KEY
        self.base_url = base_url
        self.timeout = timeout or settings.TRYON_TIMEOUT
        self.transport = transport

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
        data, headers, latency_ms = post_json(
            "images", payload, api_key=self.api_key, timeout=self.timeout,
            transport=self.transport, url=self.base_url, model=model,
        )
        items = data.get("data") or []
        encoded = items[0].get("b64_json") if items and isinstance(items[0], dict) else None
        if not encoded:
            # 200 sans image (rare) : traite comme une erreur transitoire du fournisseur.
            raise OpenRouterError("Reponse sans image", status=502, model=model)
        try:
            image_bytes = base64.b64decode(encoded, validate=False)
        except (binascii.Error, ValueError) as exc:
            raise OpenRouterError("Image illisible", status=502, model=model) from exc
        return GeneratedImage(
            data=image_bytes,
            media_type=items[0].get("media_type") or "image/png",
            cost_usd=usage_cost(data),
            model=model,
            provider=headers.get("x-provider-name", ""),
            latency_ms=latency_ms,
        )

    def credits(self):
        """Credit restant `{total_credits, total_usage}` en USD, ou None (non bloquant)."""
        return fetch_credits(api_key=self.api_key, transport=self.transport, url=self.base_url)
