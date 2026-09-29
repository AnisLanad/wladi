"""Regles metier des favoris.

Les operations d'ajout / retrait sont **idempotentes** : le client (mise a jour
optimiste cote mobile) peut rejouer un appel sans provoquer d'erreur.
"""
from django.db import IntegrityError, transaction

from apps.catalog.models import Product

from .models import Favorite

# Nombre maximum d'identifiants acceptes par la fusion des favoris invite.
MERGE_LIMIT = 200


def favorite_product_ids(user):
    """Identifiants des produits favoris, pour le champ `is_favorite` du catalogue."""
    if user is None or not user.is_authenticated:
        return set()
    return set(Favorite.objects.filter(user=user).values_list("product_id", flat=True))


def favorite_products(user):
    """Produits publies mis en favori, du plus recent au plus ancien."""
    return (
        Product.objects.published()
        .filter(favorites__user=user)
        .select_related("category", "category__parent", "brand")
        .prefetch_related("images")
        .order_by("-favorites__created_at", "-favorites__id")
    )


def add(user, product):
    """Ajoute le favori. Retourne `True` s'il a ete cree, `False` s'il existait."""
    try:
        with transaction.atomic():
            Favorite.objects.create(user=user, product=product)
    except IntegrityError:
        return False
    return True


def remove(user, product_id):
    """Retire le favori. Retourne `True` si quelque chose a ete supprime."""
    deleted, _ = Favorite.objects.filter(user=user, product_id=product_id).delete()
    return bool(deleted)


def merge(user, product_ids):
    """Fusionne les favoris d'un invite dans son compte a la connexion.

    Ignore silencieusement les produits inconnus ou non publies et les doublons.
    Retourne les identifiants de tous les favoris du compte apres fusion.
    """
    wanted = list(dict.fromkeys(product_ids))[:MERGE_LIMIT]
    existing = favorite_product_ids(user)
    to_create = Product.objects.published().filter(pk__in=wanted).exclude(pk__in=existing)
    Favorite.objects.bulk_create(
        [Favorite(user=user, product=product) for product in to_create],
        ignore_conflicts=True,
    )
    return favorite_product_ids(user)
