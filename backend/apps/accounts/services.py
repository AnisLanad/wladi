"""Logique metier de l'authentification."""
import hashlib
import hmac
import math
import secrets
from datetime import timedelta

from django.conf import settings
from django.contrib.auth import authenticate
from django.contrib.auth.models import update_last_login
from django.db import transaction
from django.utils import timezone
from rest_framework import status
from rest_framework.exceptions import AuthenticationFailed
from rest_framework_simplejwt.exceptions import TokenError
from rest_framework_simplejwt.token_blacklist.models import BlacklistedToken, OutstandingToken
from rest_framework_simplejwt.tokens import RefreshToken

from apps.core.emails import send_email
from apps.core.exceptions import ApiError

from .models import DeviceSession, OtpCode, User

OTP_LENGTH = 6
OTP_TTL = timedelta(minutes=10)
OTP_MAX_ATTEMPTS = 5
# Delai minimal entre deux envois de code pour un meme compte.
OTP_RESEND_COOLDOWN = timedelta(seconds=60)

EMAIL_SUBJECTS = {
    OtpCode.Purpose.VERIFY: "Lajouzi — votre code de vérification",
    OtpCode.Purpose.RESET: "Lajouzi — réinitialisation de votre mot de passe",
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
