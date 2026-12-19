"""Tests du module Authentification & Compte (`apps.accounts`)."""
import re

import pytest
from django.utils import timezone
from rest_framework import status
from rest_framework_simplejwt.tokens import RefreshToken

from apps.accounts.models import OtpCode, User
from apps.accounts.services import _hash_code

PASSWORD = "MotDePasse123!"


def _extract_code(mail_body):
    match = re.search(r"Votre code : (\d{6})", mail_body)
    assert match, f"code introuvable dans: {mail_body}"
    return match.group(1)


def _register_payload(**overrides):
    payload = {
        "email": "nouvel.utilisateur@example.com",
        "password": PASSWORD,
        "first_name": "Amine",
        "last_name": "Kaci",
        "phone": "0661 23 45 67",
    }
    payload.update(overrides)
    return payload


@pytest.fixture
def verified_user(db):
    user = User.objects.create_user(
        email="verifie@example.com", password=PASSWORD, first_name="Sara", last_name="Ali",
        is_verified=True,
    )
    return user


@pytest.fixture
def unverified_user(db):
    user = User.objects.create_user(
        email="nonverifie@example.com", password=PASSWORD, first_name="Yanis", last_name="Bel",
        is_verified=False,
    )
    return user


def _create_otp(user, purpose, *, code="123456", attempts=0, expires_delta=None, consumed=False):
    from datetime import timedelta

    expires_at = timezone.now() + (expires_delta or timedelta(minutes=10))
    return OtpCode.objects.create(
        user=user,
        purpose=purpose,
        code_hash=_hash_code(code),
        attempts=attempts,
        expires_at=expires_at,
        consumed_at=timezone.now() if consumed else None,
    )


# --- register ----------------------------------------------------------------


@pytest.mark.django_db
def test_register_nominal_cree_le_compte_et_envoie_un_email(api_client, mailoutbox):
    response = api_client.post("/api/auth/register", _register_payload(phone="0555 12 34 56"))

    assert response.status_code == status.HTTP_201_CREATED
    body = response.json()
    assert body["user"]["email"] == "nouvel.utilisateur@example.com"
    assert "message" in body

    user = User.objects.get(email="nouvel.utilisateur@example.com")
    assert user.phone == "0555123456"
    assert user.is_verified is False
    assert OtpCode.objects.filter(user=user, purpose=OtpCode.Purpose.VERIFY).exists()

    assert len(mailoutbox) == 1
    assert "code" in mailoutbox[0].body.lower()


@pytest.mark.django_db
def test_register_normalise_l_email_en_minuscules(api_client):
    response = api_client.post("/api/auth/register", _register_payload(email="Nouvel.User@Example.COM"))

    assert response.status_code == status.HTTP_201_CREATED
    assert User.objects.filter(email="nouvel.user@example.com").exists()


@pytest.mark.django_db
def test_register_telephone_vide_400(api_client):
    response = api_client.post("/api/auth/register", _register_payload(phone=""))

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert "phone" in response.json()["error"]["details"]
    assert not User.objects.filter(email="nouvel.utilisateur@example.com").exists()


@pytest.mark.django_db
def test_register_telephone_absent_400(api_client):
    payload = _register_payload()
    del payload["phone"]
    response = api_client.post("/api/auth/register", payload)

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"
    assert "phone" in response.json()["error"]["details"]


@pytest.mark.django_db
def test_register_telephone_invalide_400(api_client):
    response = api_client.post("/api/auth/register", _register_payload(phone="abc"))

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"
    assert "phone" in response.json()["error"]["details"]


@pytest.mark.django_db
@pytest.mark.parametrize("password", ["short1A", "12345678", "password"])
def test_register_mot_de_passe_faible_400(api_client, password):
    response = api_client.post("/api/auth/register", _register_payload(password=password))

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    body = response.json()
    assert body["error"]["code"] == "VALIDATION_ERROR"
    assert "password" in body["error"]["details"]


@pytest.mark.django_db
def test_register_email_existant_insensible_a_la_casse_409(api_client, verified_user):
    response = api_client.post(
        "/api/auth/register", _register_payload(email=verified_user.email.upper())
    )

    assert response.status_code == status.HTTP_409_CONFLICT
    assert response.json()["error"]["code"] == "EMAIL_TAKEN"


@pytest.mark.django_db
def test_register_telephone_existant_409(api_client, db):
    User.objects.create_user(
        email="dejainscrit@example.com", password=PASSWORD, phone="0555123456"
    )

    response = api_client.post("/api/auth/register", _register_payload(phone="0555 12 34 56"))

    assert response.status_code == status.HTTP_409_CONFLICT
    assert response.json()["error"]["code"] == "PHONE_TAKEN"
    # Rollback : aucun nouveau compte cree.
    assert not User.objects.filter(email="nouvel.utilisateur@example.com").exists()


# --- login ---------------------------------------------------------------


@pytest.mark.django_db
def test_login_nominal(api_client, verified_user):
    response = api_client.post(
        "/api/auth/login", {"email": verified_user.email, "password": PASSWORD}
    )

    assert response.status_code == status.HTTP_200_OK
    body = response.json()
    assert "access" in body and "refresh" in body
    assert body["user"]["email"] == verified_user.email


@pytest.mark.django_db
def test_login_email_insensible_a_la_casse(api_client, verified_user):
    response = api_client.post(
        "/api/auth/login", {"email": verified_user.email.upper(), "password": PASSWORD}
    )

    assert response.status_code == status.HTTP_200_OK


@pytest.mark.django_db
def test_login_mauvais_mot_de_passe_401(api_client, verified_user):
    response = api_client.post(
        "/api/auth/login", {"email": verified_user.email, "password": "mauvais123"}
    )

    assert response.status_code == status.HTTP_401_UNAUTHORIZED
    assert response.json()["error"]["code"] == "INVALID_CREDENTIALS"


@pytest.mark.django_db
def test_login_email_inconnu_401(api_client):
    response = api_client.post(
        "/api/auth/login", {"email": "inconnu@example.com", "password": PASSWORD}
    )

    assert response.status_code == status.HTTP_401_UNAUTHORIZED
    assert response.json()["error"]["code"] == "INVALID_CREDENTIALS"


@pytest.mark.django_db
def test_login_compte_desactive_403(api_client, verified_user):
    """Module 13 : un compte desactive (bon mot de passe) recoit 403 ACCOUNT_DISABLED."""
    verified_user.is_active = False
    verified_user.save(update_fields=["is_active"])

    response = api_client.post(
        "/api/auth/login", {"email": verified_user.email, "password": PASSWORD}
    )
    assert response.status_code == status.HTTP_403_FORBIDDEN
    assert response.json()["error"]["code"] == "ACCOUNT_DISABLED"

    # Mauvais mot de passe : pas de fuite de l'etat du compte.
    response = api_client.post(
        "/api/auth/login", {"email": verified_user.email, "password": "Mauvais123"}
    )
    assert response.status_code == status.HTTP_401_UNAUTHORIZED
    assert response.json()["error"]["code"] == "INVALID_CREDENTIALS"


@pytest.mark.django_db
def test_login_compte_non_verifie_403_et_envoie_un_code(api_client, unverified_user, mailoutbox):
    response = api_client.post(
        "/api/auth/login", {"email": unverified_user.email, "password": PASSWORD}
    )

    assert response.status_code == status.HTTP_403_FORBIDDEN
    assert response.json()["error"]["code"] == "EMAIL_NOT_VERIFIED"
    assert len(mailoutbox) == 1
    assert OtpCode.objects.filter(user=unverified_user, purpose=OtpCode.Purpose.VERIFY).exists()


@pytest.mark.django_db
def test_login_compte_non_verifie_ne_renvoie_pas_de_code_pendant_le_cooldown(
    api_client, unverified_user, mailoutbox
):
    _create_otp(unverified_user, OtpCode.Purpose.VERIFY)

    response = api_client.post(
        "/api/auth/login", {"email": unverified_user.email, "password": PASSWORD}
    )

    assert response.status_code == status.HTTP_403_FORBIDDEN
    assert len(mailoutbox) == 0
    assert OtpCode.objects.filter(user=unverified_user, purpose=OtpCode.Purpose.VERIFY).count() == 1


# --- verify-email ----------------------------------------------------------


@pytest.mark.django_db
def test_verify_email_nominal(api_client, unverified_user):
    otp = _create_otp(unverified_user, OtpCode.Purpose.VERIFY, code="654321")

    response = api_client.post(
        "/api/auth/verify-email", {"email": unverified_user.email, "code": "654321"}
    )

    assert response.status_code == status.HTTP_200_OK
    body = response.json()
    assert "access" in body and "refresh" in body

    unverified_user.refresh_from_db()
    assert unverified_user.is_verified is True
    otp.refresh_from_db()
    assert otp.consumed_at is not None


@pytest.mark.django_db
def test_verify_email_format_invalide_400(api_client, unverified_user):
    response = api_client.post(
        "/api/auth/verify-email", {"email": unverified_user.email, "code": "12"}
    )

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
def test_verify_email_code_faux_422_incremente_attempts(api_client, unverified_user):
    otp = _create_otp(unverified_user, OtpCode.Purpose.VERIFY, code="654321")

    response = api_client.post(
        "/api/auth/verify-email", {"email": unverified_user.email, "code": "000000"}
    )

    assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    assert response.json()["error"]["code"] == "INVALID_CODE"
    otp.refresh_from_db()
    assert otp.attempts == 1


@pytest.mark.django_db
def test_verify_email_trop_de_tentatives_422_meme_avec_bon_code(api_client, unverified_user):
    _create_otp(unverified_user, OtpCode.Purpose.VERIFY, code="654321", attempts=5)

    response = api_client.post(
        "/api/auth/verify-email", {"email": unverified_user.email, "code": "654321"}
    )

    assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    assert response.json()["error"]["code"] == "TOO_MANY_ATTEMPTS"


@pytest.mark.django_db
def test_verify_email_code_expire_422(api_client, unverified_user):
    from datetime import timedelta

    _create_otp(
        unverified_user, OtpCode.Purpose.VERIFY, code="654321", expires_delta=timedelta(minutes=-1)
    )

    response = api_client.post(
        "/api/auth/verify-email", {"email": unverified_user.email, "code": "654321"}
    )

    assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    assert response.json()["error"]["code"] == "CODE_EXPIRED"


@pytest.mark.django_db
def test_verify_email_code_deja_consomme_non_reutilisable(api_client, unverified_user):
    _create_otp(unverified_user, OtpCode.Purpose.VERIFY, code="654321", consumed=True)

    response = api_client.post(
        "/api/auth/verify-email", {"email": unverified_user.email, "code": "654321"}
    )

    assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    assert response.json()["error"]["code"] == "INVALID_CODE"


@pytest.mark.django_db
def test_un_nouvel_envoi_invalide_les_codes_precedents(api_client, unverified_user):
    ancien = _create_otp(unverified_user, OtpCode.Purpose.VERIFY, code="111111")

    from apps.accounts import services

    services.issue_otp(unverified_user, OtpCode.Purpose.VERIFY)

    ancien.refresh_from_db()
    assert ancien.consumed_at is not None

    response = api_client.post(
        "/api/auth/verify-email", {"email": unverified_user.email, "code": "111111"}
    )
    assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    assert response.json()["error"]["code"] == "INVALID_CODE"


# --- resend-code -----------------------------------------------------------


@pytest.mark.django_db
def test_resend_code_nominal_envoie_un_nouveau_code(api_client, unverified_user, mailoutbox):
    response = api_client.post("/api/auth/resend-code", {"email": unverified_user.email})

    assert response.status_code == status.HTTP_200_OK
    assert len(mailoutbox) == 1


@pytest.mark.django_db
def test_resend_code_email_inconnu_silencieux_200(api_client, mailoutbox):
    response = api_client.post("/api/auth/resend-code", {"email": "inconnu@example.com"})

    assert response.status_code == status.HTTP_200_OK
    assert len(mailoutbox) == 0


@pytest.mark.django_db
def test_resend_code_deja_verifie_silencieux_200(api_client, verified_user, mailoutbox):
    response = api_client.post("/api/auth/resend-code", {"email": verified_user.email})

    assert response.status_code == status.HTTP_200_OK
    assert len(mailoutbox) == 0


@pytest.mark.django_db
def test_resend_code_cooldown_429(api_client, unverified_user, mailoutbox):
    _create_otp(unverified_user, OtpCode.Purpose.VERIFY)

    response = api_client.post("/api/auth/resend-code", {"email": unverified_user.email})

    assert response.status_code == status.HTTP_429_TOO_MANY_REQUESTS
    assert response.json()["error"]["code"] == "OTP_COOLDOWN"
    assert len(mailoutbox) == 0


# --- forgot-password ---------------------------------------------------------


@pytest.mark.django_db
def test_forgot_password_email_inconnu_200_sans_email(api_client, mailoutbox):
    response = api_client.post("/api/auth/forgot-password", {"email": "inconnu@example.com"})

    assert response.status_code == status.HTTP_200_OK
    assert len(mailoutbox) == 0


@pytest.mark.django_db
def test_forgot_password_nominal_envoie_un_code(api_client, verified_user, mailoutbox):
    response = api_client.post("/api/auth/forgot-password", {"email": verified_user.email})

    assert response.status_code == status.HTTP_200_OK
    assert len(mailoutbox) == 1
    assert OtpCode.objects.filter(user=verified_user, purpose=OtpCode.Purpose.RESET).exists()


@pytest.mark.django_db
def test_forgot_password_cooldown_200_sans_renvoi(api_client, verified_user, mailoutbox):
    _create_otp(verified_user, OtpCode.Purpose.RESET)

    response = api_client.post("/api/auth/forgot-password", {"email": verified_user.email})

    assert response.status_code == status.HTTP_200_OK
    assert len(mailoutbox) == 0


# --- check-reset-code --------------------------------------------------------


@pytest.mark.django_db
def test_check_reset_code_valide_ne_consomme_pas(api_client, verified_user):
    otp = _create_otp(verified_user, OtpCode.Purpose.RESET, code="222222")

    response = api_client.post(
        "/api/auth/check-reset-code", {"email": verified_user.email, "code": "222222"}
    )

    assert response.status_code == status.HTTP_200_OK
    assert response.json() == {"valid": True}
    otp.refresh_from_db()
    assert otp.consumed_at is None


@pytest.mark.django_db
def test_check_reset_code_faux_422(api_client, verified_user):
    _create_otp(verified_user, OtpCode.Purpose.RESET, code="222222")

    response = api_client.post(
        "/api/auth/check-reset-code", {"email": verified_user.email, "code": "000000"}
    )

    assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    assert response.json()["error"]["code"] == "INVALID_CODE"


# --- reset-password ----------------------------------------------------------


@pytest.mark.django_db
def test_reset_password_nominal_revoque_les_sessions(api_client, verified_user):
    _create_otp(verified_user, OtpCode.Purpose.RESET, code="333333")
    verified_user.is_verified = False
    verified_user.save(update_fields=["is_verified"])
    refresh = RefreshToken.for_user(verified_user)

    response = api_client.post(
        "/api/auth/reset-password",
        {"email": verified_user.email, "code": "333333", "password": "NouveauMdp456!"},
    )

    assert response.status_code == status.HTTP_200_OK
    verified_user.refresh_from_db()
    assert verified_user.check_password("NouveauMdp456!") is True
    assert verified_user.is_verified is True

    refresh_response = api_client.post("/api/auth/refresh", {"refresh": str(refresh)})
    assert refresh_response.status_code == status.HTTP_401_UNAUTHORIZED


@pytest.mark.django_db
def test_reset_password_mot_de_passe_faible_400(api_client, verified_user):
    _create_otp(verified_user, OtpCode.Purpose.RESET, code="333333")

    response = api_client.post(
        "/api/auth/reset-password",
        {"email": verified_user.email, "code": "333333", "password": "12345678"},
    )

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"


@pytest.mark.django_db
def test_reset_password_code_reutilise_422(api_client, verified_user):
    _create_otp(verified_user, OtpCode.Purpose.RESET, code="333333", consumed=True)

    response = api_client.post(
        "/api/auth/reset-password",
        {"email": verified_user.email, "code": "333333", "password": "NouveauMdp456!"},
    )

    assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    assert response.json()["error"]["code"] == "INVALID_CODE"
    verified_user.refresh_from_db()
    assert verified_user.check_password(PASSWORD) is True


# --- refresh / logout --------------------------------------------------------


@pytest.mark.django_db
def test_refresh_nominal_avec_rotation(api_client, verified_user):
    refresh = RefreshToken.for_user(verified_user)

    response = api_client.post("/api/auth/refresh", {"refresh": str(refresh)})

    assert response.status_code == status.HTTP_200_OK
    body = response.json()
    assert "access" in body and "refresh" in body
    assert body["refresh"] != str(refresh)


@pytest.mark.django_db
def test_refresh_ancien_jeton_reutilise_401(api_client, verified_user):
    refresh = RefreshToken.for_user(verified_user)
    first = api_client.post("/api/auth/refresh", {"refresh": str(refresh)})
    assert first.status_code == status.HTTP_200_OK

    second = api_client.post("/api/auth/refresh", {"refresh": str(refresh)})
    assert second.status_code == status.HTTP_401_UNAUTHORIZED


@pytest.mark.django_db
def test_refresh_jeton_invalide_401(api_client):
    response = api_client.post("/api/auth/refresh", {"refresh": "invalide"})

    assert response.status_code == status.HTTP_401_UNAUTHORIZED


@pytest.mark.django_db
def test_logout_nominal_204_et_revoque(api_client, verified_user):
    refresh = RefreshToken.for_user(verified_user)

    response = api_client.post("/api/auth/logout", {"refresh": str(refresh)})

    assert response.status_code == status.HTTP_204_NO_CONTENT

    refresh_response = api_client.post("/api/auth/refresh", {"refresh": str(refresh)})
    assert refresh_response.status_code == status.HTTP_401_UNAUTHORIZED


@pytest.mark.django_db
def test_logout_idempotent_jeton_invalide_ou_deja_revoque(api_client, verified_user):
    refresh = RefreshToken.for_user(verified_user)

    first = api_client.post("/api/auth/logout", {"refresh": str(refresh)})
    second = api_client.post("/api/auth/logout", {"refresh": str(refresh)})
    third = api_client.post("/api/auth/logout", {"refresh": "jeton-invalide"})

    assert first.status_code == status.HTTP_204_NO_CONTENT
    assert second.status_code == status.HTTP_204_NO_CONTENT
    assert third.status_code == status.HTTP_204_NO_CONTENT


@pytest.mark.django_db
def test_bearer_invalide_ne_bloque_pas_les_routes_publiques(api_client, verified_user):
    api_client.credentials(HTTP_AUTHORIZATION="Bearer un-jeton-completement-invalide")

    response = api_client.post(
        "/api/auth/login", {"email": verified_user.email, "password": PASSWORD}
    )

    assert response.status_code == status.HTTP_200_OK


# --- me ------------------------------------------------------------------


@pytest.mark.django_db
def test_me_nominal(auth_client):
    response = auth_client.get("/api/auth/me")

    assert response.status_code == status.HTTP_200_OK
    body = response.json()
    for field in (
        "id",
        "email",
        "phone",
        "first_name",
        "last_name",
        "avatar_url",
        "is_verified",
        "role",
        "created_at",
    ):
        assert field in body


@pytest.mark.django_db
def test_me_sans_jeton_401(api_client):
    response = api_client.get("/api/auth/me")

    assert response.status_code == status.HTTP_401_UNAUTHORIZED
    assert response.json()["error"]["code"] == "UNAUTHENTICATED"


# --- throttling --------------------------------------------------------------


@pytest.mark.django_db
def test_login_throttle_par_ip_429_apres_la_limite(api_client, monkeypatch, verified_user):
    # `SimpleRateThrottle.THROTTLE_RATES` est fige a l'import (valeur de
    # `api_settings.DEFAULT_THROTTLE_RATES`) : on patche donc directement
    # l'attribut de classe plutot que `settings.REST_FRAMEWORK`.
    from apps.accounts.throttles import LoginThrottle

    monkeypatch.setattr(LoginThrottle, "THROTTLE_RATES", {"auth_login": "3/min"})

    for _ in range(3):
        response = api_client.post(
            "/api/auth/login", {"email": verified_user.email, "password": "mauvais"}
        )
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    response = api_client.post(
        "/api/auth/login", {"email": verified_user.email, "password": "mauvais"}
    )

    assert response.status_code == status.HTTP_429_TOO_MANY_REQUESTS
    assert response.json()["error"]["code"] == "TOO_MANY_REQUESTS"
    assert "Trop de tentatives" in response.json()["error"]["message"]


# --- IsAdmin / superuser ------------------------------------------------------


@pytest.mark.django_db
def test_create_superuser_est_admin_verifie(db):
    user = User.objects.create_superuser(email="root@example.com", password=PASSWORD)

    assert user.is_staff is True
    assert user.is_superuser is True
    assert user.is_verified is True
    assert user.role == User.Role.ADMIN


@pytest.mark.django_db
def test_reset_password_code_faux_incremente_attempts(api_client):
    from apps.accounts.models import OtpCode, User
    from apps.accounts.services import issue_otp

    user = User.objects.create_user(email="reset-attempts@example.com", password="Lajouzi!2026")
    issue_otp(user, OtpCode.Purpose.RESET)
    response = api_client.post(
        "/api/auth/reset-password",
        {"email": user.email, "code": "000000", "password": "Nouveau!2026"},
        format="json",
    )
    assert response.status_code == 422
    assert OtpCode.objects.get(user=user, consumed_at__isnull=True).attempts == 1
