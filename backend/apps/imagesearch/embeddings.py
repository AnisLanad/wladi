"""Client de l'API Embeddings d'OpenRouter pour la recherche par image.

`POST /api/v1/embeddings`, une entree `{content: [{type: image_url, image_url: {url}}]}` par
photo (data URI JPEG), plusieurs photos par appel (indexation par lots). Routage limite aux
fournisseurs qui ne collectent pas les donnees (`provider.data_collection = deny`) : les
photos des clients ne servent pas a entrainer de modele. Reponse
`{data: [{index, embedding}], usage: {cost}}`.
"""
import math
from dataclasses import dataclass

from django.conf import settings

from apps.core.openrouter import OpenRouterError, data_uri, post_json, usage_cost


@dataclass(frozen=True)
class EmbeddingBatch:
    vectors: list  # listes de floats, dans l'ordre des images envoyees
    cost_usd: float
    model: str
    provider: str
    latency_ms: int


class EmbeddingClient:
    def __init__(self, api_key=None, *, base_url=None, timeout=None, transport=None):
        self.api_key = api_key if api_key is not None else settings.OPENROUTER_API_KEY
        self.base_url = base_url
        self.timeout = timeout or settings.IMAGE_SEARCH_TIMEOUT
        self.transport = transport

    def embed_images(self, model, images):
        """Vecteurs des `images` (octets JPEG) -> `EmbeddingBatch` ; leve `OpenRouterError`."""
        if not images:
            raise ValueError("Aucune image a vectoriser")
        payload = {
            "model": model,
            "input": [
                {"content": [{"type": "image_url", "image_url": {"url": data_uri(image)}}]}
                for image in images
            ],
            "encoding_format": "float",
            "provider": {"data_collection": "deny"},
        }
        data, headers, latency_ms = post_json(
            "embeddings", payload, api_key=self.api_key, timeout=self.timeout,
            transport=self.transport, url=self.base_url, model=model,
        )
        rows = data.get("data")
        vectors = _parse_rows(rows, len(images))
        if vectors is None:
            # 200 mais reponse incomplete ou corrompue : erreur transitoire du fournisseur.
            raise OpenRouterError("Reponse d'embeddings incomplete", status=502, model=model)
        return EmbeddingBatch(
            vectors=vectors,
            cost_usd=usage_cost(data),
            model=model,
            provider=headers.get("x-provider-name", ""),
            latency_ms=latency_ms,
        )


def _parse_rows(rows, expected):
    """Vecteurs tries par `index` ; None si la reponse ne correspond pas a la demande."""
    if not isinstance(rows, list) or len(rows) != expected:
        return None
    ordered = [None] * expected
    for position, row in enumerate(rows):
        if not isinstance(row, dict):
            return None
        index = row.get("index", position)
        embedding = row.get("embedding")
        if (not isinstance(index, int) or not 0 <= index < expected or ordered[index] is not None
                or not isinstance(embedding, list) or not embedding):
            return None
        if not all(isinstance(x, (int, float)) and not isinstance(x, bool) and math.isfinite(x)
                   for x in embedding):
            return None
        ordered[index] = embedding
    return ordered
