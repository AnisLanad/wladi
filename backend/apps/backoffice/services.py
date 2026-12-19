"""Logique metier du socle back-office."""
from datetime import date, datetime, time, timedelta
from zoneinfo import ZoneInfo, ZoneInfoNotFoundError

from django.contrib.auth import get_user_model
from django.core.files.storage import default_storage
from django.db import transaction
from django.db.models import Q
from django.utils import timezone
from rest_framework import status

from apps.accounts import services as accounts_services
from apps.core.exceptions import ApiError

from .models import AdminNotification, AdminPreferences, AuditLog, StoreSettings

User = get_user_model()


# --- Journal d'audit -------------------------------------------------------

def _client_ip(request):
    if request is None:
        return None
    forwarded = request.META.get("HTTP_X_FORWARDED_FOR", "")
    return (forwarded.split(",")[0].strip() or request.META.get("REMOTE_ADDR")) or None


def _json_safe(value):
    if value is None or isinstance(value, (bool, int, float, str)):
        return value
    if hasattr(value, "name"):  # FieldFile
        return value.name or None
    return str(value)


def diff(before, after):
    """`{champ: [avant, apres]}` pour les champs modifies."""
    return {
        field: [_json_safe(before.get(field)), _json_safe(value)]
        for field, value in after.items()
        if _json_safe(before.get(field)) != _json_safe(value)
    }


def log_admin_action(actor, action, *, target=None, changes=None, request=None):
    """Journalise une action d'administration.

    `action` suit la convention `<domaine>.<verbe>` (ex. `settings.update`,
    `order.confirm`) ; `target` est l'instance modifiee (facultatif) ;
    `changes` un dict libre, typiquement produit par `diff()`.
    """
    return AuditLog.objects.create(
        actor=actor if getattr(actor, "pk", None) else None,
        actor_email=getattr(actor, "email", "") or "",
        action=action,
        target_type=target._meta.label_lower if target is not None else "",
        target_id=str(target.pk) if target is not None else "",
        target_label=str(target)[:200] if target is not None else "",
        changes=changes or {},
        ip_address=_client_ip(request),
    )


def store_timezone():
    """Fuseau de la boutique (Parametres > General), Africa/Algiers si absent ou invalide."""
    try:
        return ZoneInfo(StoreSettings.load().timezone or "Africa/Algiers")
    except (ZoneInfoNotFoundError, ValueError):
        return ZoneInfo("Africa/Algiers")


def day_bounds(date_from, date_to):
    """`[debut du jour date_from, lendemain de date_to[` dans le fuseau de la boutique ;
    une date absente ou invalide donne `None`."""
    tz = store_timezone()

    def parse(value, shift=0):
        try:
            day = date.fromisoformat(value or "")
        except ValueError:
            return None
        return datetime.combine(day + timedelta(days=shift), time.min, tzinfo=tz)

    return parse(date_from), parse(date_to, shift=1)


def audit_log_filters():
    """Valeurs des filtres du journal : actions distinctes et auteurs."""
    actions = sorted(set(AuditLog.objects.values_list("action", flat=True)))
    actors = (
        AuditLog.objects.exclude(actor__isnull=True)
        .values("actor", "actor_email")
        .distinct()
        .order_by("actor_email")
    )
    return {
        "actions": actions,
        "domains": sorted({action.split(".", 1)[0] for action in actions}),
        "actors": [{"id": str(a["actor"]), "email": a["actor_email"]} for a in actors],
    }


# --- Parametres boutique ---------------------------------------------------

def _snapshot(instance, fields):
    return {field: getattr(instance, field) for field in fields}


@transaction.atomic
def update_store_settings(actor, data, *, request=None):
    """Met a jour les parametres (champs de `data` uniquement) et journalise le diff.

    `logo` : fichier image pour le remplacer, `None` pour le supprimer.
    """
    store = StoreSettings.load()
    before = _snapshot(store, data.keys())
    old_logo = store.logo.name if "logo" in data else None
    for field, value in data.items():
        setattr(store, field, value if value is not None else "")
    store.save()
    changes = diff(before, _snapshot(store, data.keys()))
    if old_logo and old_logo != store.logo.name:
        transaction.on_commit(lambda: default_storage.delete(old_logo))
    if changes:
        log_admin_action(actor, "settings.update", target=store, changes=changes, request=request)
    return store


# --- Notifications de la cloche --------------------------------------------

def admins():
    return User.objects.filter(Q(role=User.Role.ADMIN) | Q(is_staff=True), is_active=True)


def preferences_for(user):
    prefs, _ = AdminPreferences.objects.get_or_create(user=user)
    return prefs


def notify_admins(kind, title, *, body="", link=""):
    """Cree une alerte pour chaque admin actif qui l'accepte (preferences).

    Point d'entree des modules metier (nouvelle commande, recu, stock...).
    """
    field = AdminPreferences.KIND_FIELDS.get(kind)
    recipients = admins()
    if field:
        # Sans ligne de preferences, les defauts sont a True.
        recipients = recipients.exclude(**{f"admin_preferences__{field}": False})
    return AdminNotification.objects.bulk_create(
        AdminNotification(recipient=user, kind=kind, title=title, body=body, link=link)
        for user in recipients
    )


def unread_count(user):
    return AdminNotification.objects.filter(recipient=user, read_at__isnull=True).count()


def mark_notification_read(user, notification_id):
    notification = AdminNotification.objects.filter(recipient=user, pk=notification_id).first()
    if notification is None:
        raise ApiError("Notification introuvable.", status_code=404, error_code="NOT_FOUND")
    if notification.read_at is None:
        notification.read_at = timezone.now()
        notification.save(update_fields=["read_at"])
    return notification


def mark_all_notifications_read(user):
    return AdminNotification.objects.filter(recipient=user, read_at__isnull=True).update(
        read_at=timezone.now()
    )


# --- Profil de l'administrateur ---------------------------------------------

def _save_avatar(user, image, request):
    return accounts_services.save_avatar(user, image, request)


@transaction.atomic
def update_profile(user, data, *, request=None):
    """Met a jour nom, prenom, telephone et avatar (`avatar` fichier, ou None pour le retirer)."""
    phone = data.get("phone")
    if phone and User.objects.filter(phone=phone).exclude(pk=user.pk).exists():
        raise ApiError(
            "Un compte existe déjà avec ce numéro de téléphone.",
            status_code=status.HTTP_409_CONFLICT,
            error_code="PHONE_TAKEN",
        )
    fields = [f for f in ("first_name", "last_name", "phone") if f in data]
    before = _snapshot(user, fields + ["avatar_url"])
    for field in fields:
        setattr(user, field, data[field] or ("" if field != "phone" else None))
    if "avatar" in data:
        user.avatar_url = _save_avatar(user, data["avatar"], request) if data["avatar"] else ""
        fields.append("avatar_url")
    user.save(update_fields=[*fields, "updated_at"])
    changes = diff(before, _snapshot(user, fields))
    if changes:
        log_admin_action(user, "profile.update", target=user, changes=changes, request=request)
    return user


def change_password(user, *, current_password, new_password, current_session_id=None, request=None):
    """Change le mot de passe et revoque toutes les autres sessions de l'admin."""
    if not user.check_password(current_password):
        raise ApiError(
            "Le mot de passe actuel est incorrect.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="INVALID_PASSWORD",
        )
    with transaction.atomic():
        user.set_password(new_password)
        user.save(update_fields=["password", "updated_at"])
        others = accounts_services.active_sessions(user).exclude(pk=current_session_id)
        for session in others:
            accounts_services.revoke_session(session)
        log_admin_action(user, "profile.password_change", target=user, request=request)


def update_preferences(user, data):
    prefs = preferences_for(user)
    for field, value in data.items():
        setattr(prefs, field, value)
    prefs.save()
    return prefs


def revoke_session(user, session_id, *, request=None):
    session = accounts_services.active_sessions(user).filter(pk=session_id).first()
    if session is None:
        raise ApiError("Session introuvable.", status_code=404, error_code="NOT_FOUND")
    accounts_services.revoke_session(session)
    log_admin_action(
        user, "session.revoke", target=session, changes={"user_agent": session.user_agent},
        request=request,
    )


@transaction.atomic
def delete_account(user, *, request=None):
    """Desactive le compte admin courant ; interdit s'il s'agit du dernier admin actif."""
    if not admins().exclude(pk=user.pk).exists():
        raise ApiError(
            "Impossible de supprimer le dernier compte administrateur.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="LAST_ADMIN",
        )
    user.is_active = False
    user.save(update_fields=["is_active", "updated_at"])
    accounts_services.revoke_all_sessions(user)
    log_admin_action(user, "account.delete", target=user, request=request)
