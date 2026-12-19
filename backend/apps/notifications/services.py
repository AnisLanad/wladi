"""Regles metier des notifications client (Module 10).

- appareils : enregistrement / suppression des jetons FCM ;
- boite de reception : liste, non lues, marquer comme lu ;
- integrations : Firebase Cloud Messaging (compte de service), serveur email (SMTP)
  et fournisseur SMS optionnel, identifiants chiffres dans `shipping.IntegrationSettings` ;
- transactionnel : a chaque evenement de commande (statut, recu), les modeles actifs
  du declencheur sont rendus dans la langue du client puis envoyes en respectant ses
  preferences (push / SMS) ; la notification est toujours ajoutee a la boite de
  reception de l'app (historique) ;
- campagnes : segmentation de l'audience, envoi immediat ou programme.
"""
import logging
import re
from datetime import timedelta

from django.contrib.auth import get_user_model
from django.core.exceptions import ObjectDoesNotExist
from django.db import transaction
from django.db.models import Q
from django.utils import timezone
from rest_framework import status

from apps.backoffice.services import diff, log_admin_action
from apps.core.exceptions import ApiError
from apps.shipping import crypto
from apps.shipping.models import IntegrationSettings

from . import sms as sms_providers
from . import smtp
from .fcm import FcmClient, FcmError, parse_service_account
from .models import (
    CampaignAudience,
    CampaignLanguage,
    DeviceToken,
    Notification,
    NotificationTemplate,
    NotificationType,
    PushCampaign,
    TemplateChannel,
    TemplateTrigger,
)

logger = logging.getLogger(__name__)
User = get_user_model()

Provider = IntegrationSettings.Provider

# Variables utilisables dans les modeles transactionnels.
TEMPLATE_VARIABLES = ("order_id", "client_name", "tracking_number", "total", "reason")
VARIABLE_RE = re.compile(r"\{(\w+)\}")
ACTIVITY_WINDOW = timedelta(days=30)


def api_error(message, error_code, status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, **details):
    return ApiError(message, status_code=status_code, error_code=error_code,
                    details=details or None)


# --- Appareils -----------------------------------------------------------------------

def register_device(user, *, token, platform):
    """Enregistre (ou reattribue) le jeton FCM de l'appareil courant."""
    device, _ = DeviceToken.objects.update_or_create(
        token=token, defaults={"user": user, "platform": platform}
    )
    return device


def unregister_device(user, token):
    """Supprime le jeton (deconnexion) ; idempotent."""
    return DeviceToken.objects.filter(user=user, token=token).delete()[0]


# --- Boite de reception --------------------------------------------------------------

def inbox(user):
    return Notification.objects.filter(user=user)


def unread_count(user):
    return inbox(user).filter(read_at__isnull=True).count()


def mark_read(user, notification_id):
    notification = inbox(user).filter(pk=notification_id).first()
    if notification is None:
        raise api_error("Notification introuvable.", "NOT_FOUND", status.HTTP_404_NOT_FOUND)
    if notification.read_at is None:
        notification.read_at = timezone.now()
        notification.save(update_fields=["read_at"])
    return notification


def mark_all_read(user):
    return inbox(user).filter(read_at__isnull=True).update(read_at=timezone.now())


# --- Integrations (FCM / SMS) --------------------------------------------------------

def _row(provider):
    row, _ = IntegrationSettings.objects.get_or_create(provider=provider)
    return row


def _credentials(provider):
    row = IntegrationSettings.objects.filter(provider=provider, is_connected=True).first()
    return crypto.decrypt(row.encrypted_credentials) if row is not None else {}


def fcm_client():
    """Client FCM configure, ou `None` si Firebase n'est pas connecte."""
    creds = _credentials(Provider.FCM)
    if not creds:
        return None
    try:
        return FcmClient(creds)
    except ValueError:
        return None


def sms_provider():
    """Adaptateur SMS configure, ou `None` (SMS optionnel)."""
    creds = _credentials(Provider.SMS)
    return sms_providers.build_provider(creds) if creds else None


def smtp_credentials():
    """Identifiants SMTP enregistres, ou `{}` (emails via `EMAIL_BACKEND`)."""
    return _credentials(Provider.SMTP)


def _status(row, extra):
    return {
        "provider": row.provider,
        "is_connected": row.is_connected,
        "connected_at": row.connected_at,
        "connected_by": getattr(row.connected_by, "email", None),
        "last_checked_at": row.last_checked_at,
        "last_error": row.last_error,
        **extra,
    }


def fcm_status():
    row = _row(Provider.FCM)
    creds = crypto.decrypt(row.encrypted_credentials) if row.is_connected else {}
    return _status(row, {
        "name": "Firebase Cloud Messaging",
        "project_id": creds.get("project_id", ""),
        "client_email": creds.get("client_email", ""),
        "devices_count": DeviceToken.objects.count(),
    })


def sms_status():
    row = _row(Provider.SMS)
    creds = crypto.decrypt(row.encrypted_credentials) if row.is_connected else {}
    provider_cls = sms_providers.PROVIDERS.get(creds.get("provider", ""))
    public = {}
    if provider_cls is not None:
        public = {
            field: (crypto.mask(creds.get(field, "")) if field in provider_cls.secret_fields
                    else creds.get(field, ""))
            for field in provider_cls.fields
        }
    return _status(row, {
        "name": provider_cls.name if provider_cls else "",
        "sms_provider": creds.get("provider", ""),
        "credentials": public,
        "providers": [
            {"code": code, "name": cls.name, "fields": list(cls.fields)}
            for code, cls in sms_providers.PROVIDERS.items()
        ],
    })


def smtp_status():
    row = _row(Provider.SMTP)
    creds = crypto.decrypt(row.encrypted_credentials) if row.is_connected else {}
    public = {
        field: (crypto.mask(str(creds.get(field, ""))) if field in smtp.SECRET_FIELDS
                else creds.get(field, ""))
        for field in smtp.FIELDS
    }
    return _status(row, {"name": "Email (SMTP)", "credentials": public})


def _integration_error(name, exc):
    if exc.status is not None and exc.status < 500:
        return api_error(f"Identifiants {name} refusés.", "INVALID_CREDENTIALS")
    return api_error(
        f"{name} ne répond pas, réessayez plus tard.", "INTEGRATION_UNAVAILABLE",
        status.HTTP_502_BAD_GATEWAY,
    )


def _record_check(row, error=""):
    row.last_checked_at = timezone.now()
    row.last_error = error[:300]
    row.save(update_fields=["last_checked_at", "last_error", "updated_at"])


def _smtp_error(exc):
    if exc.status == 401:
        return api_error(str(exc), "INVALID_CREDENTIALS")
    if exc.status is not None:
        return api_error(str(exc)[:300], "SMTP_ERROR")
    return api_error(str(exc), "INTEGRATION_UNAVAILABLE", status.HTTP_502_BAD_GATEWAY)


def _test(provider, name, client, *, stored):
    try:
        client.test_connection()
    except smtp.SmtpError as exc:
        if stored:
            _record_check(_row(provider), str(exc))
        raise _smtp_error(exc) from exc
    except (FcmError, sms_providers.SmsError) as exc:
        if stored:
            _record_check(_row(provider), str(exc))
        raise _integration_error(name, exc) from exc
    if stored:
        _record_check(_row(provider))
    return True


def _not_configured(name):
    return api_error(f"Aucun identifiant {name} enregistré.", "INTEGRATION_NOT_CONFIGURED")


def test_fcm():
    client = fcm_client()
    if client is None:
        raise _not_configured("Firebase")
    return _test(Provider.FCM, "Firebase", client, stored=True)


def test_sms():
    provider = sms_provider()
    if provider is None:
        raise _not_configured("SMS")
    return _test(Provider.SMS, provider.name, provider, stored=True)


def _save_connection(actor, provider, creds, public_changes, request):
    row = _row(provider)
    now = timezone.now()
    row.encrypted_credentials = crypto.encrypt(creds)
    row.is_connected = True
    row.connected_at = now
    row.connected_by = actor
    row.last_checked_at = now
    row.last_error = ""
    row.save()
    # Jamais de secret dans le journal.
    log_admin_action(actor, "integration.connect", target=row, changes=public_changes,
                     request=request)
    return row


@transaction.atomic
def connect_fcm(actor, *, service_account, request=None):
    """Verifie le compte de service aupres de Google puis l'enregistre chiffre."""
    try:
        account = parse_service_account(service_account)
    except ValueError as exc:
        from rest_framework.exceptions import ValidationError

        raise ValidationError({"service_account": [str(exc)]}) from exc
    _test(Provider.FCM, "Firebase", FcmClient(account), stored=False)
    return _save_connection(
        actor, Provider.FCM, account, {"project_id": account["project_id"]}, request
    )


@transaction.atomic
def connect_sms(actor, *, credentials, request=None):
    provider = sms_providers.build_provider(credentials)
    if provider is None:
        from rest_framework.exceptions import ValidationError

        raise ValidationError({"provider": ["Fournisseur ou identifiants incomplets."]})
    _test(Provider.SMS, provider.name, provider, stored=False)
    creds = {"provider": provider.code, **{f: credentials[f] for f in provider.fields}}
    public = {"provider": provider.code, "sender": creds.get("sender", "")}
    return _save_connection(actor, Provider.SMS, creds, public, request)


class _SmtpClient:
    def __init__(self, credentials):
        self.credentials = credentials

    def test_connection(self):
        return smtp.test_connection(self.credentials)


def test_smtp(actor):
    """Verifie la connexion puis envoie un email de test a l'administrateur connecte."""
    from apps.core.emails import send_email

    creds = smtp_credentials()
    if not creds:
        raise _not_configured("SMTP")
    _test(Provider.SMTP, "SMTP", _SmtpClient(creds), stored=True)
    sent = send_email(
        actor.email,
        "Test de l'envoi d'emails",
        "Cet email confirme que le serveur SMTP de la boutique fonctionne.",
    )
    if not sent:
        message = "Connexion SMTP réussie mais l'envoi a échoué (adresse d'expéditeur validée ?)."
        _record_check(_row(Provider.SMTP), message)
        raise api_error(message, "SMTP_ERROR")
    return actor.email


@transaction.atomic
def connect_smtp(actor, *, credentials, request=None):
    """Verifie les identifiants aupres du serveur puis les enregistre chiffres."""
    _test(Provider.SMTP, "SMTP", _SmtpClient(credentials), stored=False)
    public = {f: credentials[f] for f in smtp.FIELDS if f not in smtp.SECRET_FIELDS}
    return _save_connection(actor, Provider.SMTP, credentials, public, request)


@transaction.atomic
def disconnect(actor, provider, *, request=None):
    row = _row(provider)
    was_connected = row.is_connected
    row.encrypted_credentials = ""
    row.is_connected = False
    row.connected_at = None
    row.connected_by = None
    row.last_error = ""
    row.save()
    if was_connected:
        log_admin_action(actor, "integration.disconnect", target=row, request=request)
    return row


# --- Envoi ---------------------------------------------------------------------------

def _preferences(user):
    """Preferences du client, ou `None` (valeurs par defaut du modele)."""
    try:
        return user.preferences
    except ObjectDoesNotExist:
        return None


def user_language(user):
    prefs = _preferences(user)
    return getattr(prefs, "language", "fr") or "fr"


def wants(user, channel):
    """Preference du client pour un canal (defauts : push oui, SMS non)."""
    prefs = _preferences(user)
    if channel == TemplateChannel.PUSH:
        return getattr(prefs, "notify_push", True)
    return getattr(prefs, "notify_sms", False)


def push_to_devices(tokens, *, title, body, data=None, client=None):
    """Envoie a une liste de jetons ; supprime les jetons perimes. Retourne le nombre remis."""
    client = client or fcm_client()
    if client is None:
        return 0
    sent = 0
    stale = []
    for token in tokens:
        try:
            client.send(token, title=title, body=body, data=data)
            sent += 1
        except FcmError as exc:
            if exc.is_stale_token:
                stale.append(token)
                continue
            logger.warning("Envoi FCM impossible : %s", exc)
            if exc.status is None or exc.status in (401, 403):
                break  # FCM injoignable ou compte refuse : inutile d'insister
    if stale:
        DeviceToken.objects.filter(token__in=stale).delete()
    return sent


def push_to_user(user, *, title, body, data=None):
    if not wants(user, TemplateChannel.PUSH):
        return 0
    tokens = list(DeviceToken.objects.filter(user=user).values_list("token", flat=True))
    return push_to_devices(tokens, title=title, body=body, data=data) if tokens else 0


def notify_user(user, *, type, title, body="", data=None, push=True):
    """Ajoute une notification a la boite de reception et l'envoie en push (preferences)."""
    notification = Notification.objects.create(
        user=user, type=type, title=title[:120], body=body[:500], data=data or {}
    )
    if push:
        payload = {**(data or {}), "notification_id": notification.pk}
        try:
            push_to_user(user, title=title, body=body, data=payload)
        except Exception:  # jamais d'echec metier a cause du push
            logger.exception("Push impossible pour %s", user.pk)
    return notification


# --- Modeles transactionnels ---------------------------------------------------------

def unknown_variables(text):
    return sorted({name for name in VARIABLE_RE.findall(text or "")} - set(TEMPLATE_VARIABLES))


def render(text, context):
    """Remplace `{variable}` ; une variable inconnue reste telle quelle."""
    return VARIABLE_RE.sub(
        lambda match: str(context.get(match.group(1), match.group(0))), text or ""
    )


def localized(template, language):
    if language == "en" and template.message_en:
        return (template.title_en or template.title_fr), template.message_en
    return template.title_fr, template.message_fr


def order_context(order):
    from apps.orders import services as order_services

    receipt = order.receipts.order_by("-submitted_at").first()
    reason = ""
    if order.status == "cancelled":
        reason = " — ".join(
            part for part in (order_services.cancel_reason_label(order.cancel_reason),
                              order.cancel_note) if part
        )
    elif receipt is not None and receipt.rejection_reason:
        reason = receipt.rejection_reason
    first_name = (order.shipping or {}).get("first_name") or order.user.first_name
    return {
        "order_id": order.number,
        "client_name": first_name or order.customer_name,
        "tracking_number": order.tracking_number or "",
        "total": f"{order.total:.2f} {order.currency}",
        "reason": reason,
    }


def order_deep_link(order):
    return {"type": NotificationType.ORDER, "order_id": str(order.pk)}


def notify_order_event(order_id, trigger):
    """Envoie les modeles actifs du declencheur pour une commande (appele apres commit)."""
    from apps.orders.models import Order

    try:
        order = Order.objects.select_related("user").get(pk=order_id)
        user = order.user
        if not user.is_active or user.deleted_at is not None:
            return 0
        templates = NotificationTemplate.objects.filter(trigger=trigger, is_active=True)
        if not templates:
            return 0
        context = order_context(order)
        language = user_language(user)
        sent = 0
        for template in templates:
            title, message = localized(template, language)
            title, message = render(title, context), render(message, context)
            if template.channel == TemplateChannel.PUSH:
                notify_user(
                    user, type=NotificationType.ORDER,
                    title=title or TemplateTrigger(trigger).label, body=message,
                    data=order_deep_link(order),
                )
                sent += 1
            elif template.channel == TemplateChannel.SMS:
                phone = order.customer_phone or user.phone
                provider = sms_provider() if wants(user, TemplateChannel.SMS) and phone else None
                if provider is not None:
                    try:
                        provider.send(phone, message)
                        sent += 1
                    except sms_providers.SmsError as exc:
                        logger.warning("SMS non envoye (%s) : %s", order.number, exc)
        return sent
    except Exception:  # une notification ne doit jamais casser le flux de commande
        logger.exception("Notification %s impossible pour la commande %s", trigger, order_id)
        return 0


def on_order_event(order, trigger):
    """A appeler dans une transaction : l'envoi a lieu apres le commit."""
    order_id = order.pk
    transaction.on_commit(lambda: notify_order_event(order_id, trigger))


def _check_template_text(data):
    errors = {}
    for field in ("title_fr", "title_en", "message_fr", "message_en"):
        unknown = unknown_variables(data.get(field, ""))
        if unknown:
            errors[field] = [f"Variable(s) inconnue(s) : {', '.join('{' + v + '}' for v in unknown)}."]
    if errors:
        from rest_framework.exceptions import ValidationError

        raise ValidationError(errors)


TEMPLATE_FIELDS = ("title_fr", "title_en", "message_fr", "message_en", "is_active")


@transaction.atomic
def create_template(actor, data, *, request=None):
    _check_template_text(data)
    if NotificationTemplate.objects.filter(
        trigger=data["trigger"], channel=data.get("channel", TemplateChannel.PUSH)
    ).exists():
        raise api_error(
            "Un modèle existe déjà pour cet événement et ce canal.", "TEMPLATE_EXISTS",
            status.HTTP_409_CONFLICT,
        )
    template = NotificationTemplate.objects.create(updated_by=actor, **data)
    log_admin_action(actor, "notification_template.create", target=template, request=request)
    return template


@transaction.atomic
def update_template(actor, template, data, *, request=None):
    _check_template_text(data)
    before = {field: getattr(template, field) for field in data}
    for field, value in data.items():
        setattr(template, field, value)
    template.updated_by = actor
    template.save()
    changes = diff(before, {field: getattr(template, field) for field in data})
    if changes:
        log_admin_action(actor, "notification_template.update", target=template,
                         changes=changes, request=request)
    return template


@transaction.atomic
def delete_template(actor, template, *, request=None):
    log_admin_action(actor, "notification_template.delete", target=template, request=request)
    template.delete()


# --- Campagnes -----------------------------------------------------------------------

def _int_list(values):
    result = []
    for value in values or []:
        try:
            result.append(int(value))
        except (TypeError, ValueError):
            continue
    return result


def audience_users(audience, params=None, language=CampaignLanguage.ALL, now=None):
    """Clients actifs ciblés par une campagne, ayant accepté les notifications push."""
    from apps.catalog.models import Category

    now = now or timezone.now()
    params = params or {}
    users = User.objects.filter(
        role=User.Role.CUSTOMER, is_active=True, is_staff=False, deleted_at__isnull=True
    ).exclude(preferences__notify_push=False)
    if language == CampaignLanguage.EN:
        users = users.filter(preferences__language="en")
    elif language == CampaignLanguage.FR:
        # Sans preferences enregistrees, la langue est le francais.
        users = users.exclude(preferences__language="en")

    since = now - ACTIVITY_WINDOW
    active = Q(last_login__gte=since) | Q(device_sessions__last_seen_at__gte=since)
    if audience == CampaignAudience.BY_WILAYA:
        codes = _int_list(params.get("wilayas"))
        users = users.filter(Q(addresses__wilaya_id__in=codes) | Q(orders__wilaya_code__in=codes))
    elif audience == CampaignAudience.BY_CATEGORY_INTEREST:
        ids = _int_list(params.get("categories"))
        ids += list(Category.objects.filter(parent_id__in=ids).values_list("pk", flat=True))
        users = users.filter(
            Q(favorites__product__category_id__in=ids)
            | Q(orders__items__product__category_id__in=ids)
        )
    elif audience == CampaignAudience.ACTIVE_30D:
        users = users.filter(active)
    elif audience == CampaignAudience.INACTIVE_30D:
        users = users.exclude(pk__in=User.objects.filter(active).values("pk"))
    elif audience == CampaignAudience.NEW_30D:
        users = users.filter(created_at__gte=since)
    return users.distinct()


def estimate(audience, params=None, language=CampaignLanguage.ALL):
    users = audience_users(audience, params, language)
    return {
        "recipients": users.count(),
        "devices": DeviceToken.objects.filter(user__in=users.values("pk")).count(),
        "push_enabled": fcm_client() is not None,
    }


EDITABLE = (PushCampaign.Status.DRAFT, PushCampaign.Status.SCHEDULED)


def _check_editable(campaign):
    if campaign.status not in EDITABLE:
        raise api_error(
            "Cette campagne a déjà été envoyée ou annulée.", "CAMPAIGN_NOT_EDITABLE",
            status.HTTP_409_CONFLICT, status=campaign.status,
        )


def _apply_schedule(campaign):
    campaign.status = (
        PushCampaign.Status.SCHEDULED if campaign.scheduled_at else PushCampaign.Status.DRAFT
    )


@transaction.atomic
def create_campaign(actor, data, *, request=None):
    campaign = PushCampaign(created_by=actor, **data)
    _apply_schedule(campaign)
    campaign.save()
    log_admin_action(actor, "campaign.create", target=campaign, request=request)
    return campaign


@transaction.atomic
def update_campaign(actor, campaign, data, *, request=None):
    campaign = PushCampaign.objects.select_for_update().get(pk=campaign.pk)
    _check_editable(campaign)
    before = {field: getattr(campaign, field) for field in data}
    for field, value in data.items():
        setattr(campaign, field, value)
    _apply_schedule(campaign)
    campaign.save()
    changes = diff(before, {field: getattr(campaign, field) for field in data})
    if changes:
        log_admin_action(actor, "campaign.update", target=campaign, changes=changes,
                         request=request)
    return campaign


@transaction.atomic
def cancel_campaign(actor, campaign, *, request=None):
    campaign = PushCampaign.objects.select_for_update().get(pk=campaign.pk)
    _check_editable(campaign)
    campaign.status = PushCampaign.Status.CANCELLED
    campaign.save(update_fields=["status", "updated_at"])
    log_admin_action(actor, "campaign.cancel", target=campaign, request=request)
    return campaign


@transaction.atomic
def delete_campaign(actor, campaign, *, request=None):
    if campaign.status == PushCampaign.Status.SENT:
        raise api_error(
            "Une campagne envoyée ne peut pas être supprimée.", "CAMPAIGN_NOT_EDITABLE",
            status.HTTP_409_CONFLICT, status=campaign.status,
        )
    log_admin_action(actor, "campaign.delete", target=campaign, request=request)
    campaign.delete()


def send_campaign(campaign, *, actor=None, request=None, now=None):
    """Envoie la campagne : boite de reception de chaque destinataire + push FCM.

    L'envoi est synchrone (a deporter dans une file si l'audience depasse
    quelques milliers d'appareils).
    """
    now = now or timezone.now()
    with transaction.atomic():
        campaign = PushCampaign.objects.select_for_update().get(pk=campaign.pk)
        _check_editable(campaign)
        users = list(audience_users(campaign.audience, campaign.audience_params,
                                    campaign.language, now=now).values_list("pk", flat=True))
        data = {"type": NotificationType.PROMO, "campaign_id": campaign.pk}
        Notification.objects.bulk_create(
            Notification(user_id=user_id, type=NotificationType.PROMO, title=campaign.title,
                         body=campaign.body, data=data, campaign=campaign)
            for user_id in users
        )
        campaign.status = PushCampaign.Status.SENT
        campaign.sent_at = now
        campaign.recipients_count = len(users)
        campaign.save(update_fields=["status", "sent_at", "recipients_count", "updated_at"])
        if actor is not None:
            log_admin_action(actor, "campaign.send", target=campaign,
                             changes={"recipients": len(users)}, request=request)
    tokens = list(
        DeviceToken.objects.filter(user_id__in=users).values_list("token", flat=True)
    )
    pushed = push_to_devices(tokens, title=campaign.title, body=campaign.body, data=data)
    PushCampaign.objects.filter(pk=campaign.pk).update(pushed_count=pushed)
    campaign.pushed_count = pushed
    return campaign


def send_due_campaigns(now=None):
    """Tache periodique : envoie les campagnes programmees arrivees a echeance."""
    now = now or timezone.now()
    due = PushCampaign.objects.filter(
        status=PushCampaign.Status.SCHEDULED, scheduled_at__lte=now
    ).values_list("pk", flat=True)
    sent = 0
    for pk in list(due):
        try:
            send_campaign(PushCampaign(pk=pk), now=now)
            sent += 1
        except ApiError:
            continue  # envoyee / annulee entre-temps
    return sent
