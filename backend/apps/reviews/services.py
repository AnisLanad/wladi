"""Regles metier des avis produits (Module 11).

- Un client ne peut noter qu'un produit qu'il a recu (commande `delivered`
  contenant le produit), une seule fois (unique user + produit) ; il peut modifier
  ou supprimer son avis.
- Les avis sont moderes : un avis cree ou modifie repasse `pending` (sauf
  `REVIEWS_AUTO_APPROVE`) ; seuls les avis `approved` sont publics et comptent dans
  `Product.rating_avg` / `rating_count`.
"""
import uuid
from decimal import ROUND_HALF_UP, Decimal
from pathlib import Path

from django.conf import settings
from django.core.files.storage import default_storage
from django.db import IntegrityError, transaction
from django.db.models import Avg, Count
from django.utils import timezone
from rest_framework import status

from apps.backoffice.services import log_admin_action, notify_admins
from apps.catalog.models import Product
from apps.core.exceptions import ApiError
from apps.orders.models import Order, OrderStatus

from .models import Review

Status = Review.Status


def _error(message, code, http_status=status.HTTP_422_UNPROCESSABLE_ENTITY):
    return ApiError(message, status_code=http_status, error_code=code)


# --- Lecture -------------------------------------------------------------------------

def author_name(user):
    """Nom abrege affiche sur les avis (« Amira K. ») ; « Client » si compte anonymise."""
    first = (user.first_name or "").strip()
    last = (user.last_name or "").strip()
    if not first:
        return "Client"
    return f"{first} {last[0].upper()}." if last else first


def image_urls(review, request=None):
    urls = []
    for name in review.images or []:
        url = default_storage.url(name)
        urls.append(request.build_absolute_uri(url) if request is not None else url)
    return urls


def rating_summary(product):
    """Moyenne, nombre et repartition (1 a 5 etoiles) des avis approuves."""
    rows = (
        Review.objects.filter(product=product, status=Status.APPROVED)
        .values("rating").annotate(n=Count("pk"))
    )
    distribution = {str(star): 0 for star in range(1, 6)}
    for row in rows:
        distribution[str(row["rating"])] = row["n"]
    count = sum(distribution.values())
    total = sum(int(star) * n for star, n in distribution.items())
    average = (Decimal(total) / count).quantize(Decimal("0.01"), ROUND_HALF_UP) if count else 0
    return {"average": float(average), "count": count, "distribution": distribution}


def delivered_order_for(user, product_id):
    """Derniere commande livree de l'utilisateur contenant le produit (ou `None`)."""
    return (
        Order.objects.filter(
            user=user, status=OrderStatus.DELIVERED, items__product_id=product_id
        ).order_by("-delivered_at", "-created_at").first()
    )


def can_review(user, product):
    """Le client peut rediger un avis : produit recu et pas encore note."""
    if user is None or not user.is_authenticated:
        return False
    if Review.objects.filter(user=user, product=product).exists():
        return False
    return delivered_order_for(user, product.pk) is not None


def statuses_by_product(user, product_ids):
    """`{str(product_id): status}` des avis de l'utilisateur (commande livree)."""
    ids = [pk for pk in product_ids if pk]
    if not ids:
        return {}
    rows = Review.objects.filter(user=user, product_id__in=ids).values_list("product_id", "status")
    return {str(product_id): review_status for product_id, review_status in rows}


# --- Note moyenne du produit ---------------------------------------------------------

def recompute_rating(product_id):
    """Recalcule `rating_avg` / `rating_count` a partir des seuls avis approuves."""
    stats = Review.objects.filter(product_id=product_id, status=Status.APPROVED).aggregate(
        avg=Avg("rating"), count=Count("pk")
    )
    average = Decimal(str(stats["avg"] or 0)).quantize(Decimal("0.01"), ROUND_HALF_UP)
    Product.objects.filter(pk=product_id).update(
        rating_avg=average, rating_count=stats["count"]
    )


# --- Photos --------------------------------------------------------------------------

def _save_images(user, images):
    names = []
    for image in images:
        extension = Path(image.name).suffix.lower() or ".jpg"
        names.append(
            default_storage.save(f"reviews/{user.pk}-{uuid.uuid4().hex[:10]}{extension}", image)
        )
    return names


def _delete_files_on_commit(names):
    names = list(names)
    if names:
        transaction.on_commit(lambda: [default_storage.delete(name) for name in names])


def _initial_status():
    return Status.APPROVED if settings.REVIEWS_AUTO_APPROVE else Status.PENDING


def _notify_pending(review):
    if review.status != Status.PENDING:
        return
    product_name = review.product.name
    transaction.on_commit(lambda: notify_admins(
        "system",
        "Nouvel avis à modérer",
        body=f"{product_name} · {review.rating}/5",
        link=f"/reviews?tab=pending&review={review.pk}",
    ))


# --- Client --------------------------------------------------------------------------

@transaction.atomic
def create_review(user, product, data, images=()):
    """Cree l'avis ; 409 `ALREADY_REVIEWED`, 422 `NOT_PURCHASED`."""
    if Review.objects.filter(user=user, product=product).exists():
        raise _error(
            "Vous avez déjà donné votre avis sur ce produit.", "ALREADY_REVIEWED",
            status.HTTP_409_CONFLICT,
        )
    order_id = data.get("order_id")
    orders = Order.objects.filter(
        user=user, status=OrderStatus.DELIVERED, items__product_id=product.pk
    )
    order = (
        orders.filter(pk=order_id).first() if order_id
        else orders.order_by("-delivered_at", "-created_at").first()
    )
    if order is None:
        raise _error(
            "Vous pourrez donner votre avis une fois ce produit reçu.", "NOT_PURCHASED"
        )
    names = _save_images(user, images)
    try:
        with transaction.atomic():
            review = Review.objects.create(
                product=product, user=user, order=order, rating=data["rating"],
                title=data.get("title", ""), comment=data.get("comment", ""),
                images=names, status=_initial_status(),
            )
    except IntegrityError:
        # Double envoi simultane : le premier l'emporte.
        _delete_files_on_commit(names)
        raise _error(
            "Vous avez déjà donné votre avis sur ce produit.", "ALREADY_REVIEWED",
            status.HTTP_409_CONFLICT,
        ) from None
    if review.status == Status.APPROVED:
        recompute_rating(product.pk)
    _notify_pending(review)
    return review


@transaction.atomic
def update_review(review, data, images=None, *, remove_images=False):
    """Modifie l'avis du client : il repasse en moderation (et sort de la moyenne).

    `images` (liste non vide) remplace toutes les photos ; `remove_images` les retire.
    """
    was_approved = review.status == Status.APPROVED
    for field in ("rating", "title", "comment"):
        if field in data:
            setattr(review, field, data[field])
    old = list(review.images or [])
    if images:
        review.images = _save_images(review.user, images)
        _delete_files_on_commit(old)
    elif remove_images:
        review.images = []
        _delete_files_on_commit(old)
    review.status = _initial_status()
    review.rejection_reason = ""
    review.moderated_by = None
    review.moderated_at = None
    review.save()
    if was_approved or review.status == Status.APPROVED:
        recompute_rating(review.product_id)
    _notify_pending(review)
    return review


@transaction.atomic
def delete_review(review, *, actor=None, request=None):
    """Suppression par le client (ou par un admin : `actor`, journalisee)."""
    product_id = review.product_id
    was_approved = review.status == Status.APPROVED
    _delete_files_on_commit(review.images or [])
    if actor is not None:
        log_admin_action(
            actor, "review.delete", target=review, request=request,
            changes={"rating": review.rating, "status": review.status},
        )
    review.delete()
    if was_approved:
        recompute_rating(product_id)


# --- Moderation (admin) --------------------------------------------------------------

@transaction.atomic
def moderate(review, new_status, *, actor, reason="", request=None):
    """Approuve / refuse un avis ; 422 `ALREADY_MODERATED` si deja dans cet etat."""
    review = Review.objects.select_for_update().get(pk=review.pk)
    if review.status == new_status:
        label = "approuvé" if new_status == Status.APPROVED else "refusé"
        raise _error(f"Cet avis est déjà {label}.", "ALREADY_MODERATED")
    previous = review.status
    review.status = new_status
    review.rejection_reason = reason if new_status == Status.REJECTED else ""
    review.moderated_by = actor
    review.moderated_at = timezone.now()
    review.save(update_fields=[
        "status", "rejection_reason", "moderated_by", "moderated_at", "updated_at"
    ])
    if Status.APPROVED in (previous, new_status):
        recompute_rating(review.product_id)
    verb = "approve" if new_status == Status.APPROVED else "reject"
    changes = {"status": [previous, new_status]}
    if reason:
        changes["reason"] = reason
    log_admin_action(actor, f"review.{verb}", target=review, changes=changes, request=request)
    return review
