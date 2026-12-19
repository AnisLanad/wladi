"""Regles des profils enfants et de la personnalisation de l'accueil (Module 14)."""
from django.db import transaction
from django.db.models import Q

from apps.catalog.models import Audience, Category, Product
from rest_framework import status

from apps.core.exceptions import ApiError

from .models import MAX_CHILDREN, Child, Interest


def children_of(user):
    return Child.objects.filter(user=user)


def add_child(user, data):
    if children_of(user).count() >= MAX_CHILDREN:
        raise ApiError(
            f"{MAX_CHILDREN} enfants au maximum.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="TOO_MANY_CHILDREN",
        )
    position = children_of(user).count()
    return Child.objects.create(user=user, position=position, **data)


@transaction.atomic
def replace_children(user, items):
    children_of(user).delete()
    return [
        Child.objects.create(user=user, position=i, **item) for i, item in enumerate(items)
    ]


def user_interests(user):
    return Interest.objects.filter(users=user, is_active=True)


@transaction.atomic
def set_interests(user, slugs):
    user.interests.set(Interest.objects.filter(slug__in=slugs, is_active=True))
    return user_interests(user)


def _interest_category_ids(user):
    slugs = [s for s in user_interests(user).values_list("category_slug", flat=True) if s]
    if not slugs:
        return set()
    roots = Category.objects.filter(slug__in=slugs, is_active=True)
    return set(roots.values_list("pk", flat=True)) | set(
        Category.objects.filter(parent__in=roots, is_active=True).values_list("pk", flat=True)
    )


def recommended_products(user, limit=10):
    """Produits publies adaptes aux enfants et aux centres d'interet de l'utilisateur.

    - tranches d'age : celles des enfants (un produit sans tranche convient a tous) ;
    - public : mixte + genres des enfants ;
    - categories : celles des centres d'interet (sous-categories incluses).
    Renvoie `None` quand l'utilisateur n'a renseigne ni enfant ni centre d'interet.
    """
    if not user or not user.is_authenticated:
        return None
    kids = list(children_of(user).values_list("age_range", "gender"))
    category_ids = _interest_category_ids(user)
    if not kids and not category_ids:
        return None

    qs = Product.objects.published()
    if kids:
        ages = sorted({age for age, _ in kids})
        audiences = {Audience.UNISEX, *(gender for _, gender in kids)}
        qs = qs.filter(Q(age_ranges__overlap=ages) | Q(age_ranges=[])).filter(
            audience__in=audiences
        )
    if category_ids:
        qs = qs.filter(category_id__in=category_ids)
    return qs.order_by("-sold_count", "-rating_avg", "-published_at")[:limit]
