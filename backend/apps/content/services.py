"""Logique metier des pages de contenu et du support client."""
from django.db import transaction
from django.utils import timezone
from rest_framework import status

from apps.backoffice.models import AdminNotification
from apps.backoffice.services import diff, log_admin_action, notify_admins
from apps.core.exceptions import ApiError

from .models import Page, SupportTicket


def published_page(slug):
    page = Page.objects.filter(slug=slug, is_published=True).first()
    if page is None:
        raise ApiError("Page introuvable.", status_code=404, error_code="NOT_FOUND")
    return page


# --- Back-office : pages ---------------------------------------------------

@transaction.atomic
def create_page(actor, data, *, request=None):
    page = Page.objects.create(**data)
    log_admin_action(actor, "page.create", target=page, request=request)
    return page


@transaction.atomic
def update_page(actor, page, data, *, request=None):
    before = {field: getattr(page, field) for field in data}
    for field, value in data.items():
        setattr(page, field, value)
    page.save()
    changes = diff(before, {field: getattr(page, field) for field in data})
    if changes:
        log_admin_action(actor, "page.update", target=page, changes=changes, request=request)
    return page


@transaction.atomic
def delete_page(actor, page, *, request=None):
    if page.is_system:
        raise ApiError(
            "Cette page est utilisée par l'application et ne peut pas être supprimée. "
            "Vous pouvez la dépublier.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="SYSTEM_PAGE",
        )
    log_admin_action(actor, "page.delete", target=page, request=request)
    page.delete()


# --- Support ---------------------------------------------------------------

@transaction.atomic
def create_ticket(user, data):
    """Enregistre un message « Nous contacter » et alerte les administrateurs."""
    authenticated = user is not None and user.is_authenticated
    ticket = SupportTicket.objects.create(
        user=user if authenticated else None,
        name=(data.get("name") or "").strip() or (user.full_name if authenticated else "")
        or (user.email if authenticated else ""),
        email=data.get("email") or (user.email if authenticated else ""),
        phone=data.get("phone") or ((user.phone or "") if authenticated else ""),
        subject=data["subject"],
        order_number=(data.get("order_number") or "").strip().upper(),
        message=data["message"].strip(),
    )
    notify_admins(
        AdminNotification.Kind.SYSTEM,
        f"Nouveau message client : {ticket.get_subject_display()}",
        body=f"{ticket.name} — {ticket.message[:120]}",
        link=f"/help/support?ticket={ticket.pk}",
    )
    return ticket


@transaction.atomic
def update_ticket(actor, ticket, data, *, request=None):
    before = {"status": ticket.status, "admin_note": ticket.admin_note}
    if "admin_note" in data:
        ticket.admin_note = data["admin_note"]
    new_status = data.get("status")
    if new_status and new_status != ticket.status:
        ticket.status = new_status
        resolved = new_status == SupportTicket.Status.RESOLVED
        ticket.resolved_at = timezone.now() if resolved else None
        ticket.resolved_by = actor if resolved else None
    ticket.save()
    changes = diff(before, {"status": ticket.status, "admin_note": ticket.admin_note})
    if changes:
        log_admin_action(actor, "support.update", target=ticket, changes=changes, request=request)
    return ticket
