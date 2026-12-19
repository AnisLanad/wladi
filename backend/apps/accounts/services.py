"""Logique metier de l'authentification."""
import hashlib
import hmac
import math
import secrets
import uuid
from datetime import timedelta
from pathlib import Path

from django.conf import settings
from django.contrib.auth import authenticate
from django.contrib.auth.models import update_last_login
from django.core.files.storage import default_storage
from django.db import transaction
from django.db.models import Count, DecimalField, Max, OuterRef, Q, Subquery, Sum, Value
from django.db.models.functions import Coalesce
from django.utils import timezone
from rest_framework import status
from rest_framework.exceptions import AuthenticationFailed
from rest_framework_simplejwt.exceptions import TokenError
from rest_framework_simplejwt.token_blacklist.models import BlacklistedToken, OutstandingToken
from rest_framework_simplejwt.tokens import RefreshToken

from apps.core.emails import send_email
from apps.core.exceptions import ApiError

from . import firebase_tokens
from .models import DeviceSession, OtpCode, SocialAccount, User, UserPreferences

OTP_LENGTH = 6
OTP_TTL = timedelta(minutes=10)
OTP_MAX_ATTEMPTS = 5
# Delai minimal entre deux envois de code pour un meme compte.
OTP_RESEND_COOLDOWN = timedelta(seconds=60)

EMAIL_SUBJECTS = {
    OtpCode.Purpose.VERIFY: "Wladi — votre code de vérification",
    OtpCode.Purpose.RESET: "Wladi — réinitialisation de votre mot de passe",
}


# --- OTP -------------------------------------------------------------------

def _hash_code(code):
    return hmac.new(settings.SECRET_KEY.encode(), code.encode(), hashlib.sha256).hexdigest()


def _latest_code(user, purpose):
    return (
        OtpCode.objects.filter(user=user, purpose=purpose, consumed_at__isnull=True)
        .order_by("-created_at")
        .first()
    )


def resend_wait_seconds(user, purpose):
    """Secondes restantes avant de pouvoir renvoyer un code (0 si possible)."""
    last = OtpCode.objects.filter(user=user, purpose=purpose).order_by("-created_at").first()
    if last is None:
        return 0
    remaining = (last.created_at + OTP_RESEND_COOLDOWN - timezone.now()).total_seconds()
    return max(0, math.ceil(remaining))


def issue_otp(user, purpose):
    """Invalide les codes precedents, cree un code et l'envoie par email."""
    code = f"{secrets.randbelow(10**OTP_LENGTH):0{OTP_LENGTH}d}"
    now = timezone.now()
    OtpCode.objects.filter(user=user, purpose=purpose, consumed_at__isnull=True).update(
        consumed_at=now
    )
    OtpCode.objects.create(
        user=user, purpose=purpose, code_hash=_hash_code(code), expires_at=now + OTP_TTL
    )
    minutes = int(OTP_TTL.total_seconds() // 60)
    send_email(
        user.email,
        EMAIL_SUBJECTS[purpose],
        f"Bonjour {user.first_name or ''},\n\n"
        f"Votre code : {code}\n\nIl expire dans {minutes} minutes. "
        "Si vous n'êtes pas à l'origine de cette demande, ignorez cet email.",
    )
    return code


def check_otp(email, purpose, code, *, consume):
    """Valide un code ; leve une `ApiError` 422 sinon. Retourne l'utilisateur."""
    invalid = ApiError(
        "Code invalide.", status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, error_code="INVALID_CODE"
    )
    user = User.objects.filter(email__iexact=email, is_active=True).first()
    otp = _latest_code(user, purpose) if user else None
    if otp is None:
        raise invalid
    if otp.is_expired:
        raise ApiError(
            "Ce code a expiré. Demandez-en un nouveau.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="CODE_EXPIRED",
        )
    if otp.attempts >= OTP_MAX_ATTEMPTS:
        raise ApiError(
            "Trop de tentatives. Demandez un nouveau code.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="TOO_MANY_ATTEMPTS",
        )
    if not hmac.compare_digest(otp.code_hash, _hash_code(code)):
        OtpCode.objects.filter(pk=otp.pk).update(attempts=otp.attempts + 1)
        raise invalid
    if consume:
        otp.consumed_at = timezone.now()
        otp.save(update_fields=["consumed_at"])
    return user


# --- Jetons ----------------------------------------------------------------

SESSION_CLAIM = "sid"


def _client_ip(request):
    forwarded = request.META.get("HTTP_X_FORWARDED_FOR", "")
    return (forwarded.split(",")[0].strip() or request.META.get("REMOTE_ADDR")) or None


def session_for(user, request=None):
    """Ouvre une session d'appareil, emet une paire de jetons et retourne le payload."""
    from .serializers import UserSerializer

    refresh = RefreshToken.for_user(user)
    session = DeviceSession.objects.create(
        user=user,
        user_agent=(request.META.get("HTTP_USER_AGENT", "") if request else "")[:300],
        ip_address=_client_ip(request) if request else None,
        current_jti=refresh["jti"],
        expires_at=timezone.now() + refresh.lifetime,
    )
    refresh[SESSION_CLAIM] = str(session.id)
    update_last_login(None, user)
    return {
        "access": str(refresh.access_token),
        "refresh": str(refresh),
        "user": UserSerializer(user).data,
    }


def session_expired():
    return ApiError(
        "Session expirée. Reconnectez-vous.",
        status_code=status.HTTP_401_UNAUTHORIZED,
        error_code="SESSION_REVOKED",
    )


def rotate_refresh(token):
    """Rotation d'un refresh token (l'ancien est blackliste) ; suit la session d'appareil."""
    from rest_framework_simplejwt.serializers import TokenRefreshSerializer

    try:
        sid = RefreshToken(token).get(SESSION_CLAIM)
    except TokenError:
        sid = None
    session = DeviceSession.objects.filter(pk=sid).first() if sid else None
    if session is not None and session.revoked_at is not None:
        raise session_expired()

    serializer = TokenRefreshSerializer(data={"refresh": token})
    try:
        serializer.is_valid(raise_exception=True)
    except (TokenError, AuthenticationFailed) as exc:
        raise ApiError(
            "Jeton invalide ou expiré.",
            status_code=status.HTTP_401_UNAUTHORIZED,
            error_code="UNAUTHENTICATED",
        ) from exc
    data = serializer.validated_data
    if session is not None:
        new_refresh = RefreshToken(data["refresh"], verify=False)
        session.current_jti = new_refresh["jti"]
        session.expires_at = timezone.now() + new_refresh.lifetime
        session.last_seen_at = timezone.now()
        session.save(update_fields=["current_jti", "expires_at", "last_seen_at"])
    return data


def _blacklist_jti(jti):
    outstanding = OutstandingToken.objects.filter(jti=jti).first()
    if outstanding is not None:
        BlacklistedToken.objects.get_or_create(token=outstanding)


def revoke_session(session):
    """Revoque une session d'appareil (refresh token courant blackliste). Idempotent."""
    if session.revoked_at is None:
        session.revoked_at = timezone.now()
        session.save(update_fields=["revoked_at"])
    _blacklist_jti(session.current_jti)


def active_sessions(user):
    return DeviceSession.objects.filter(
        user=user, revoked_at__isnull=True, expires_at__gt=timezone.now()
    )


def revoke_refresh(token):
    """Revoque un refresh token ; idempotent (jeton invalide ou deja revoque ignore)."""
    try:
        refresh = RefreshToken(token)
    except TokenError:
        return
    sid = refresh.get(SESSION_CLAIM)
    session = DeviceSession.objects.filter(pk=sid).first() if sid else None
    if session is not None:
        revoke_session(session)
    try:
        refresh.blacklist()
    except TokenError:
        pass


def revoke_all_sessions(user):
    DeviceSession.objects.filter(user=user, revoked_at__isnull=True).update(
        revoked_at=timezone.now()
    )
    for outstanding in OutstandingToken.objects.filter(user=user):
        BlacklistedToken.objects.get_or_create(token=outstanding)


# --- Cas d'usage -----------------------------------------------------------

@transaction.atomic
def register(*, email, password, first_name, last_name, phone=None):
    if User.objects.filter(email__iexact=email).exists():
        raise ApiError(
            "Un compte existe déjà avec cet email.",
            status_code=status.HTTP_409_CONFLICT,
            error_code="EMAIL_TAKEN",
        )
    if phone and User.objects.filter(phone=phone).exists():
        raise ApiError(
            "Un compte existe déjà avec ce numéro de téléphone.",
            status_code=status.HTTP_409_CONFLICT,
            error_code="PHONE_TAKEN",
        )
    user = User.objects.create_user(
        email=email, password=password, first_name=first_name, last_name=last_name, phone=phone
    )
    issue_otp(user, OtpCode.Purpose.VERIFY)
    return user


def is_admin(user):
    """Meme regle que `apps.core.permissions.IsAdmin`."""
    return bool(user.is_staff or user.role == User.Role.ADMIN)


def authenticate_user(request, *, email, password, admin_only=False):
    user = authenticate(request, email=email.lower(), password=password)
    if user is None:
        disabled = User.objects.filter(email=email.lower(), is_active=False).first()
        if disabled is not None and disabled.deleted_at is None and disabled.check_password(
            password
        ):
            raise ApiError(
                "Ce compte a été désactivé. Contactez le support.",
                status_code=status.HTTP_403_FORBIDDEN,
                error_code="ACCOUNT_DISABLED",
            )
        raise ApiError(
            "Email ou mot de passe incorrect.",
            status_code=status.HTTP_401_UNAUTHORIZED,
            error_code="INVALID_CREDENTIALS",
        )
    if admin_only and not is_admin(user):
        raise ApiError(
            "Accès réservé aux administrateurs.",
            status_code=status.HTTP_403_FORBIDDEN,
            error_code="ADMIN_ONLY",
        )
    if not user.is_verified:
        if resend_wait_seconds(user, OtpCode.Purpose.VERIFY) == 0:
            issue_otp(user, OtpCode.Purpose.VERIFY)
        raise ApiError(
            "Votre email n'est pas encore vérifié. Un code vous a été envoyé.",
            status_code=status.HTTP_403_FORBIDDEN,
            error_code="EMAIL_NOT_VERIFIED",
        )
    return user


def login(request, *, email, password):
    return session_for(authenticate_user(request, email=email, password=password), request)


def admin_login(request, *, email, password):
    """Connexion au back-office : refuse les comptes non administrateurs (403 ADMIN_ONLY)."""
    user = authenticate_user(request, email=email, password=password, admin_only=True)
    return session_for(user, request)


# --- Connexion sociale (Google, via Firebase Authentication) -----------------

GOOGLE_FIREBASE_PROVIDER = "google.com"


def _split_name(full_name):
    parts = (full_name or "").split()
    if not parts:
        return "", ""
    return parts[0][:100], " ".join(parts[1:])[:100]


def _google_identity(id_token):
    """Identite Google `(uid, email, claims)` portee par un jeton Firebase verifie."""
    invalid = ApiError(
        "Connexion avec Google refusée. Réessayez.",
        status_code=status.HTTP_401_UNAUTHORIZED,
        error_code="INVALID_SOCIAL_TOKEN",
    )
    try:
        claims = firebase_tokens.verify_id_token(id_token)
    except firebase_tokens.FirebaseUnavailable as exc:
        raise ApiError(
            "La connexion avec Google est momentanément indisponible.",
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            error_code="SOCIAL_AUTH_UNAVAILABLE",
        ) from exc
    except firebase_tokens.FirebaseTokenError as exc:
        raise invalid from exc
    firebase = claims.get("firebase")
    firebase = firebase if isinstance(firebase, dict) else {}
    identities = firebase.get("identities")
    google_ids = identities.get(GOOGLE_FIREBASE_PROVIDER) if isinstance(identities, dict) else None
    if firebase.get("sign_in_provider") != GOOGLE_FIREBASE_PROVIDER or not google_ids:
        raise invalid
    email = str(claims.get("email") or "").strip().lower()
    if not email or claims.get("email_verified") is not True:
        raise ApiError(
            "L'adresse email de ce compte Google n'est pas vérifiée.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="SOCIAL_EMAIL_UNVERIFIED",
        )
    return str(google_ids[0]), email, claims


def _link_google_account(user, uid, email, claims):
    """Rattache l'identite Google a un compte existant portant la meme adresse email."""
    fields = []
    if not user.is_verified:
        # Le compte a ete cree sans jamais prouver la possession de l'email : son mot de
        # passe et ses sessions sont peut-etre ceux d'un tiers, on les invalide.
        user.set_unusable_password()
        revoke_all_sessions(user)
        OtpCode.objects.filter(user=user, consumed_at__isnull=True).update(
            consumed_at=timezone.now()
        )
        user.is_verified = True
        fields += ["password", "is_verified"]
    first_name, last_name = _split_name(claims.get("name"))
    if not user.first_name and not user.last_name and first_name:
        user.first_name, user.last_name = first_name, last_name
        fields += ["first_name", "last_name"]
    if fields:
        user.save(update_fields=[*fields, "updated_at"])
    return SocialAccount.objects.create(
        user=user, provider=SocialAccount.Provider.GOOGLE, uid=uid, email=email
    )


def google_login(request, *, id_token):
    """Connexion / inscription avec Google : `{ access, refresh, user }`.

    Le compte est retrouve par l'identite Google, sinon par l'adresse email (verifiee
    par Google) ; a defaut il est cree, deja verifie et sans mot de passe.
    """
    uid, email, claims = _google_identity(id_token)
    with transaction.atomic():
        account = (
            SocialAccount.objects.select_related("user")
            .filter(provider=SocialAccount.Provider.GOOGLE, uid=uid)
            .first()
        )
        if account is not None:
            user = account.user
        else:
            user = User.objects.filter(email__iexact=email).first()
        if user is not None and not user.is_active:
            raise ApiError(
                "Ce compte a été désactivé. Contactez le support.",
                status_code=status.HTTP_403_FORBIDDEN,
                error_code="ACCOUNT_DISABLED",
            )
        if user is None:
            first_name, last_name = _split_name(claims.get("name"))
            user = User.objects.create_user(
                email=email,
                password=None,
                first_name=first_name,
                last_name=last_name,
                avatar_url=str(claims.get("picture") or "")[:500],
                is_verified=True,
            )
        if account is None:
            account = _link_google_account(user, uid, email, claims)
        else:
            account.email = email
            account.last_login_at = timezone.now()
            account.save(update_fields=["email", "last_login_at"])
        return session_for(user, request)


def verify_email(*, email, code, request=None):
    # Hors transaction : l'increment des tentatives d'un code faux doit
    # etre conserve malgre l'exception (limite anti-brute-force).
    user = check_otp(email, OtpCode.Purpose.VERIFY, code, consume=True)
    with transaction.atomic():
        if not user.is_verified:
            user.is_verified = True
            user.save(update_fields=["is_verified", "updated_at"])
        return session_for(user, request)


def resend_verification(*, email):
    """Renvoie le code de verification. Silencieux si le compte est inconnu ou deja verifie."""
    user = User.objects.filter(email__iexact=email, is_active=True, is_verified=False).first()
    if user is None:
        return
    wait = resend_wait_seconds(user, OtpCode.Purpose.VERIFY)
    if wait:
        raise ApiError(
            f"Patientez {wait} s avant de demander un nouveau code.",
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            error_code="OTP_COOLDOWN",
        )
    issue_otp(user, OtpCode.Purpose.VERIFY)


def forgot_password(*, email):
    """Envoie un code de reinitialisation. Ne revele jamais si l'email existe."""
    user = User.objects.filter(email__iexact=email, is_active=True).first()
    if user is None or resend_wait_seconds(user, OtpCode.Purpose.RESET):
        return
    issue_otp(user, OtpCode.Purpose.RESET)


def reset_password(*, email, code, password):
    # Hors transaction, comme `verify_email`.
    user = check_otp(email, OtpCode.Purpose.RESET, code, consume=True)
    with transaction.atomic():
        user.set_password(password)
        # L'utilisateur a prouve la possession de l'email.
        user.is_verified = True
        user.save(update_fields=["password", "is_verified", "updated_at"])
        revoke_all_sessions(user)
    return user


# --- Profil client (Module 9) ----------------------------------------------

# Statuts de commande qui empechent la suppression du compte (commande en cours).
ACTIVE_ORDER_STATUSES = ("received", "confirmed", "preparing", "shipped", "out_for_delivery")
DELETED_EMAIL_DOMAIN = "deleted.lajouzi.invalid"


def _phone_taken(phone, user):
    return bool(phone) and User.objects.filter(phone=phone).exclude(pk=user.pk).exists()


def phone_taken_error():
    return ApiError(
        "Un compte existe déjà avec ce numéro de téléphone.",
        status_code=status.HTTP_409_CONFLICT,
        error_code="PHONE_TAKEN",
    )


@transaction.atomic
def update_customer_profile(user, data):
    """Nom, prenom, telephone, date de naissance, genre (champs presents seulement)."""
    if "phone" in data and _phone_taken(data["phone"], user):
        raise phone_taken_error()
    fields = [f for f in ("first_name", "last_name", "phone", "birth_date", "gender") if f in data]
    for field in fields:
        setattr(user, field, data[field])
    if fields:
        user.save(update_fields=[*fields, "updated_at"])
    return user


def save_avatar(user, image, request=None):
    """Enregistre l'image dans `avatars/` et retourne son URL (absolue si `request`)."""
    extension = Path(image.name).suffix.lower() or ".png"
    name = default_storage.save(f"avatars/{user.pk}-{uuid.uuid4().hex[:8]}{extension}", image)
    url = default_storage.url(name)
    return request.build_absolute_uri(url) if request is not None else url


def _stored_avatar_name(url):
    """Chemin de stockage d'un avatar servi par l'application (`None` si URL externe)."""
    marker = "/avatars/"
    if not url or marker not in url:
        return None
    return "avatars/" + url.rsplit(marker, 1)[1]


def set_customer_avatar(user, image, request=None):
    """Remplace (image) ou retire (`None`) l'avatar ; l'ancien fichier est supprime."""
    old = _stored_avatar_name(user.avatar_url)
    user.avatar_url = save_avatar(user, image, request) if image else ""
    user.save(update_fields=["avatar_url", "updated_at"])
    if old and default_storage.exists(old):
        default_storage.delete(old)
    return user


def invalid_password_error():
    return ApiError(
        "Le mot de passe actuel est incorrect.",
        status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
        error_code="INVALID_PASSWORD",
    )


@transaction.atomic
def change_customer_password(user, *, new_password, current_password="", current_session_id=None):
    """Change le mot de passe ; les autres sessions de l'utilisateur sont revoquees.

    Un compte cree avec Google n'a pas de mot de passe : il en definit un sans
    fournir l'actuel.
    """
    if user.has_usable_password() and not user.check_password(current_password):
        raise invalid_password_error()
    user.set_password(new_password)
    user.save(update_fields=["password", "updated_at"])
    for session in active_sessions(user).exclude(pk=current_session_id):
        revoke_session(session)


def preferences_for(user):
    prefs, _ = UserPreferences.objects.get_or_create(user=user)
    return prefs


def update_preferences(user, data):
    prefs = preferences_for(user)
    for field, value in data.items():
        setattr(prefs, field, value)
    prefs.save()
    return prefs


def profile_summary(user):
    """Compteurs de l'ecran Profil : commandes, articles du panier, favoris."""
    from django.apps import apps

    order_model = apps.get_model("orders", "Order")
    cart_item_model = apps.get_model("cart", "CartItem")
    favorite_model = apps.get_model("favorites", "Favorite")
    return {
        "orders": order_model.objects.filter(user=user).count(),
        "cart": cart_item_model.objects.filter(cart__user=user).count(),
        "favorites": favorite_model.objects.filter(user=user).count(),
    }


@transaction.atomic
def delete_customer_account(user, *, password=""):
    """Suppression du compte par le client = anonymisation.

    Les commandes sont conservees (obligations comptables, statistiques) mais
    detachees de toute donnee personnelle du compte ; adresses, favoris, panier,
    preferences et sessions sont supprimes. Refusee pour un administrateur
    (utiliser le back-office) et tant qu'une commande est en cours.
    """
    from django.apps import apps

    if is_admin(user):
        raise ApiError(
            "Un compte administrateur se supprime depuis le back-office.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="ADMIN_ACCOUNT",
        )
    # Un compte cree avec Google n'a pas de mot de passe a confirmer.
    if user.has_usable_password() and not user.check_password(password):
        raise invalid_password_error()
    order_model = apps.get_model("orders", "Order")
    if order_model.objects.filter(user=user, status__in=ACTIVE_ORDER_STATUSES).exists():
        raise ApiError(
            "Vous avez une commande en cours. Vous pourrez supprimer votre compte "
            "une fois celle-ci livrée ou annulée.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="ACTIVE_ORDERS",
        )

    avatar = _stored_avatar_name(user.avatar_url)
    for model_label in (
        "addresses.Address", "favorites.Favorite",
        "notifications.DeviceToken", "notifications.Notification", "kids.Child",
        "tryon.TryOnReport",
    ):
        apps.get_model(model_label).objects.filter(user=user).delete()
    user.interests.clear()
    apps.get_model("cart", "Cart").objects.filter(user=user).delete()
    UserPreferences.objects.filter(user=user).delete()
    OtpCode.objects.filter(user=user).delete()
    # Une reconnexion avec Google creera un nouveau compte.
    SocialAccount.objects.filter(user=user).delete()
    revoke_all_sessions(user)

    user.email = f"deleted-{user.pk.hex}@{DELETED_EMAIL_DOMAIN}"
    user.phone = None
    user.first_name = ""
    user.last_name = ""
    user.avatar_url = ""
    user.birth_date = None
    user.gender = ""
    user.is_active = False
    user.is_verified = False
    user.deleted_at = timezone.now()
    user.set_unusable_password()
    user.save()
    if avatar:
        transaction.on_commit(lambda: default_storage.delete(avatar))


# --- Back-office : clients (Module 13) ------------------------------------------------

def customers():
    """Comptes clients (hors administrateurs), avec leurs agregats de commandes."""
    from django.apps import apps

    order_model = apps.get_model("orders", "Order")
    not_cancelled = ~Q(orders__status="cancelled")
    last_phone = order_model.objects.filter(user=OuterRef("pk")).exclude(
        customer_phone=""
    ).order_by("-created_at").values("customer_phone")[:1]
    return (
        User.objects.filter(role=User.Role.CUSTOMER, is_staff=False)
        .annotate(
            orders_count=Count("orders", distinct=True),
            total_spent=Coalesce(
                Sum("orders__total", filter=not_cancelled),
                Value(0),
                output_field=DecimalField(max_digits=14, decimal_places=2),
            ),
            last_order_at=Max("orders__created_at"),
            last_order_phone=Subquery(last_phone),
        )
    )


def customer_status(user):
    if user.deleted_at is not None:
        return "deleted"
    return "active" if user.is_active else "inactive"


def _customer_or_404(user_id):
    user = User.objects.filter(pk=user_id, role=User.Role.CUSTOMER, is_staff=False).first()
    if user is None:
        raise ApiError("Client introuvable.", status_code=404, error_code="NOT_FOUND")
    return user


@transaction.atomic
def set_customer_active(actor, user_id, *, active, reason="", request=None):
    """Desactive (sessions revoquees, connexion refusee) ou reactive un compte client."""
    from apps.backoffice.services import log_admin_action  # import circulaire sinon

    user = _customer_or_404(user_id)
    if user.deleted_at is not None:
        raise ApiError(
            "Ce compte a été supprimé par le client.",
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            error_code="ACCOUNT_DELETED",
        )
    if user.is_active == active:
        return user
    user.is_active = active
    user.save(update_fields=["is_active", "updated_at"])
    if not active:
        revoke_all_sessions(user)
    changes = {"is_active": [not active, active]}
    if reason:
        changes["reason"] = reason
    log_admin_action(
        actor,
        "customer.activate" if active else "customer.deactivate",
        target=user,
        changes=changes,
        request=request,
    )
    return user
