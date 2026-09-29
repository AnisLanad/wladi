"""Regles du carnet d'adresses : une seule adresse par defaut, limite, wilayas livrees."""
from django.db import transaction
from rest_framework import status

from apps.core.exceptions import ApiError
from apps.shipping import services as shipping_services

from .models import Address

MAX_ADDRESSES_PER_USER = 20


def user_addresses(user):
    return Address.objects.filter(user=user).select_related("wilaya", "commune")


def get_address(user, address_id):
    address = user_addresses(user).filter(pk=address_id).first()
    if address is None:
        raise ApiError("Adresse introuvable.", status_code=404, error_code="NOT_FOUND")
    return address


def _check_deliverable(wilaya):
    if not shipping_services.is_delivered(wilaya):
        raise shipping_services.wilaya_not_delivered(wilaya)


def _make_default(address):
    Address.objects.filter(user=address.user_id, is_default=True).exclude(pk=address.pk).update(
        is_default=False
    )
    if not address.is_default:
        address.is_default = True
        address.save(update_fields=["is_default", "updated_at"])


def _promote_latest(user, *, exclude=None):
    """Donne le statut « par defaut » a l'adresse la plus recente restante."""
    candidate = Address.objects.filter(user=user).exclude(pk=exclude).order_by("-created_at").first()
    if candidate is not None:
        _make_default(candidate)
    return candidate


def _lock(user):
    # Serialise les ecritures concurrentes d'un meme client (default unique, limite).
    list(Address.objects.select_for_update().filter(user=user).values_list("pk", flat=True))


@transaction.atomic
def create_address(user, data):
    _lock(user)
    existing = Address.objects.filter(user=user).count()
    if existing >= MAX_ADDRESSES_PER_USER:
        raise ApiError(
            f"Vous ne pouvez pas enregistrer plus de {MAX_ADDRESSES_PER_USER} adresses.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="ADDRESS_LIMIT_REACHED",
            details={"max": MAX_ADDRESSES_PER_USER},
        )
    _check_deliverable(data["wilaya"])
    make_default = data.pop("is_default", False) or existing == 0
    address = Address.objects.create(user=user, **data)
    if make_default:
        _make_default(address)
    return address


@transaction.atomic
def update_address(address, data):
    _lock(address.user_id)
    if "wilaya" in data and data["wilaya"].pk != address.wilaya_id:
        _check_deliverable(data["wilaya"])
    is_default = data.pop("is_default", None)
    for field, value in data.items():
        setattr(address, field, value)
    address.save()
    if is_default is True:
        _make_default(address)
    elif is_default is False and address.is_default:
        # Retirer le statut le transfere a une autre adresse (s'il en existe une).
        other = Address.objects.filter(user=address.user_id).exclude(pk=address.pk).exists()
        if other:
            address.is_default = False
            address.save(update_fields=["is_default", "updated_at"])
            _promote_latest(address.user_id, exclude=address.pk)
    address.refresh_from_db()
    return address


@transaction.atomic
def set_default(address):
    _lock(address.user_id)
    _make_default(address)
    return address


@transaction.atomic
def delete_address(address):
    _lock(address.user_id)
    was_default = address.is_default
    user_id = address.user_id
    address.delete()
    if was_default:
        _promote_latest(user_id)
