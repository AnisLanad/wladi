"""Vecteurs, index en memoire et classement de la recherche par image.

Le catalogue (quelques centaines a quelques milliers de photos) tient dans une matrice
numpy par modele : produit scalaire de vecteurs normalises = similarite cosinus, en ~1 ms
pour 10 000 photos. Chaque processus garde sa matrice et la reconstruit des que l'index
change en base (empreinte : nombre de vecteurs + derniere mise a jour), sans extension
Postgres (pgvector) ni service supplementaire.
"""
import threading
from dataclasses import dataclass

import numpy as np
from django.db.models import Count, Max

from apps.catalog.models import Product

from .models import ProductImageEmbedding


@dataclass(frozen=True)
class ModelProfile:
    # Dimensions conservees (troncature « Matryoshka » + renormalisation) ; None = toutes.
    dimensions: int | None
    # Score minimal d'un produit, et ecart maximal avec le meilleur produit de la recherche.
    min_score: float
    margin: float
    # Rien au-dessus de `min_score` : les produits au-dessus de ce score sont proposes comme
    # « les plus proches » (resultat approximatif annonce comme tel) ; None = pas de 2e niveau.
    suggest_score: float | None = None


# Calibrage : banc d'essai et test de bout en bout du 2026-12-19 (catalogue de demo enfants,
# cf. PROGRESS.md, Module 16). Cohere embed-5-fast : photos sans rapport <= 0,365, photos
# pertinentes a 0,63 en mediane (0,35-0,38 pour les plus difficiles, d'ou le 2e niveau a
# 0,33) ; 1024 dimensions donnent les memes resultats que 2048. Voyage (repli) : une photo
# sans rapport atteint 0,43, pas de 2e niveau.
MODEL_PROFILES = {
    "cohere/embed-5-fast": ModelProfile(dimensions=1024, min_score=0.40, margin=0.15,
                                        suggest_score=0.33),
    "cohere/embed-5-pro": ModelProfile(dimensions=1024, min_score=0.40, margin=0.15,
                                       suggest_score=0.33),
    "mongodb/voyage-multimodal-3.5": ModelProfile(dimensions=None, min_score=0.45, margin=0.15),
}
# Modele non calibre : seuil prudent (mieux vaut « aucun resultat » que du hors-sujet).
DEFAULT_PROFILE = ModelProfile(dimensions=None, min_score=0.45, margin=0.15)


def profile_for(model):
    return MODEL_PROFILES.get(model, DEFAULT_PROFILE)


def normalize(values, dimensions=None):
    """Vecteur float32 normalise (tronque a `dimensions`) ; ValueError si inexploitable."""
    vector = np.asarray(values, dtype=np.float32)
    if vector.ndim != 1 or not vector.size:
        raise ValueError("Vecteur vide")
    if dimensions:
        if vector.size < dimensions:
            raise ValueError(f"Vecteur de {vector.size} dimensions, {dimensions} attendues")
        vector = vector[:dimensions]
    norm = float(np.linalg.norm(vector))
    if not np.isfinite(norm) or norm == 0:
        raise ValueError("Vecteur nul")
    return vector / norm


def to_bytes(vector):
    return np.asarray(vector, dtype="<f4").tobytes()


def from_bytes(raw):
    return np.frombuffer(bytes(raw), dtype="<f4")


@dataclass(frozen=True)
class CatalogIndex:
    fingerprint: tuple
    product_ids: list  # identifiant produit de chaque ligne de `codes`
    codes: np.ndarray  # numero du produit de chaque photo (lignes de la matrice)
    matrix: np.ndarray  # photos x dimensions, float32 normalise

    @property
    def size(self):
        return int(self.matrix.shape[0])


_lock = threading.Lock()
_indexes = {}


def _ready_vectors(model):
    """Vecteurs des photos de produits **publies** : un produit retire ne peut pas remonter
    (ni fausser le seuil relatif calcule sur le meilleur score)."""
    return ProductImageEmbedding.objects.filter(
        model=model, vector__isnull=False, image__product__status=Product.Status.PUBLISHED,
    )


def fingerprint(model):
    """Change des qu'un vecteur ou un produit indexe change (publication, retrait...)."""
    agg = _ready_vectors(model).aggregate(
        n=Count("id"), last=Max("updated_at"), product_last=Max("image__product__updated_at"),
    )
    return (agg["n"], agg["last"], agg["product_last"])


def load_index(model):
    """Matrice du modele, reconstruite seulement si l'index a change en base."""
    current = fingerprint(model)
    cached = _indexes.get(model)
    if cached is not None and cached.fingerprint == current:
        return cached
    with _lock:
        cached = _indexes.get(model)
        if cached is not None and cached.fingerprint == current:
            return cached
        index = _build(model, current)
        _indexes[model] = index
        return index


def _build(model, current):
    rows = _ready_vectors(model).values_list("image__product_id", "vector")
    product_ids, positions, vectors = [], {}, []
    codes = []
    width = None
    for product_id, raw in rows.iterator(chunk_size=500):
        vector = from_bytes(raw)
        if width is None:
            width = vector.size
        if vector.size != width or not vector.size:
            continue  # vecteur d'une ancienne configuration : sera reindexe
        if product_id not in positions:
            positions[product_id] = len(product_ids)
            product_ids.append(product_id)
        codes.append(positions[product_id])
        vectors.append(vector)
    matrix = np.vstack(vectors) if vectors else np.zeros((0, 0), dtype=np.float32)
    return CatalogIndex(fingerprint=current, product_ids=product_ids,
                        codes=np.asarray(codes, dtype=np.int64), matrix=matrix)


def clear_cache():
    with _lock:
        _indexes.clear()


MATCH_SIMILAR = "similar"
MATCH_APPROXIMATE = "approximate"
MATCH_NONE = "none"


@dataclass(frozen=True)
class Ranking:
    items: list  # [(product_id, score)] du plus au moins ressemblant
    top_score: float | None  # meilleur score brut (meme sous le seuil) ; None : index vide
    match: str  # similar | approximate | none


def rank(index, query, profile, limit):
    """Produits les plus ressemblants a `query` -> `Ranking`.

    Score d'un produit = meilleure similarite parmi ses photos. On garde ceux qui passent le
    seuil du modele et restent a moins de `margin` du meilleur (`similar`) ; a defaut, ceux
    qui passent `suggest_score` (`approximate`) ; sinon aucun (`none`).
    """
    if index.size == 0 or query.size != index.matrix.shape[1]:
        return Ranking(items=[], top_score=None, match=MATCH_NONE)
    scores = index.matrix @ query
    best = np.full(len(index.product_ids), -1.0, dtype=np.float32)
    np.maximum.at(best, index.codes, scores)
    order = np.argsort(-best, kind="stable")
    top = float(best[order[0]])
    if top >= profile.min_score:
        match, floor = MATCH_SIMILAR, max(profile.min_score, top - profile.margin)
    elif profile.suggest_score is not None and top >= profile.suggest_score:
        match, floor = MATCH_APPROXIMATE, max(profile.suggest_score, top - profile.margin)
    else:
        return Ranking(items=[], top_score=top, match=MATCH_NONE)
    items = []
    for position in order:
        score = float(best[position])
        if score < floor or len(items) >= limit:
            break
        items.append((index.product_ids[position], score))
    return Ranking(items=items, top_score=top, match=match)
