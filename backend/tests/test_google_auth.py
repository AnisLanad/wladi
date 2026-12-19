"""Tests de la connexion Google via Firebase Authentication (`/api/auth/google`)."""
import datetime as dt
import json
import time
from urllib import error

import jwt
import pytest
from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import rsa
from cryptography.x509.oid import NameOID
from django.core.cache import cache
from rest_framework import status
from rest_framework.test import APIClient

from apps.accounts import firebase_tokens
from apps.accounts.firebase_tokens import (
    CERTS_CACHE_KEY,
    FirebaseTokenError,
    FirebaseUnavailable,
    verify_id_token,
)
from apps.accounts.models import DeviceSession, OtpCode, SocialAccount, User

URL = "/api/auth/google"
PROJECT = "test-project"
KID = "test-kid"
PASSWORD = "MotDePasse123!"
GOOGLE_UID = "1234567890"


def _make_key_and_cert():
    key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
    name = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, "test")])
    now = dt.datetime.now(dt.timezone.utc)
    cert = (
        x509.CertificateBuilder()
        .subject_name(name)
        .issuer_name(name)
        .public_key(key.public_key())
        .serial_number(x509.random_serial_number())
        .not_valid_before(now - dt.timedelta(days=1))
        .not_valid_after(now + dt.timedelta(days=30))
        .sign(key, hashes.SHA256())
    )
    pem = cert.public_bytes(serialization.Encoding.PEM).decode()
    private_pem = key.private_bytes(
        serialization.Encoding.PEM,
        serialization.PrivateFormat.PKCS8,
        serialization.NoEncryption(),
    )
    return private_pem, pem


PRIVATE_PEM, CERT_PEM = _make_key_and_cert()
OTHER_PRIVATE_PEM, _ = _make_key_and_cert()


def make_claims(**overrides):
    now = int(time.time())
    claims = {
        "iss": f"https://securetoken.google.com/{PROJECT}",
        "aud": PROJECT,
        "sub": "firebase-sub-1",
        "iat": now - 10,
        "exp": now + 3600,
        "email": "google.user@example.com",
        "email_verified": True,
        "name": "Amine Kaci Benali",
        "picture": "https://lh3.googleusercontent.com/a/photo.jpg",
        "firebase": {
            "sign_in_provider": "google.com",
            "identities": {
                "google.com": [GOOGLE_UID],
                "email": ["google.user@example.com"],
            },
        },
    }
    claims.update(overrides)
    return {k: v for k, v in claims.items() if v is not None}


def make_token(claims=None, *, key=PRIVATE_PEM, algorithm="RS256", headers=None, **overrides):
    claims = claims if claims is not None else make_claims(**overrides)
    hdrs = {"kid": KID} if headers is None else headers
    return jwt.encode(claims, key, algorithm=algorithm, headers=hdrs)


class FakeTransport:
    def __init__(self, certs=None, status_code=200, raw=None, exc=None):
        self.certs = {KID: CERT_PEM} if certs is None else certs
        self.status_code = status_code
        self.raw = raw
        self.exc = exc
        self.calls = 0

    def __call__(self, method, url, headers, body, timeout):
        self.calls += 1
        if self.exc:
            raise self.exc
        raw = self.raw if self.raw is not None else json.dumps(self.certs).encode()
        return self.status_code, raw


@pytest.fixture
def transport(monkeypatch, settings):
    settings.FIREBASE_PROJECT_ID = PROJECT
    cache.delete(CERTS_CACHE_KEY)
    fake = FakeTransport()
    monkeypatch.setattr(firebase_tokens, "_urllib_transport", fake)
    yield fake
    cache.delete(CERTS_CACHE_KEY)


def _post(client, token):
    return client.post(URL, {"id_token": token}, format="json")


# --- verify_id_token ----------------------------------------------------------------

def test_verify_accepts_valid_token(transport):
    claims = verify_id_token(make_token())
    assert claims["sub"] == "firebase-sub-1"
    assert claims["email"] == "google.user@example.com"


@pytest.mark.parametrize(
    "overrides",
    [
        {"exp": int(time.time()) - 3600},
        {"aud": "other-project"},
        {"iss": "https://securetoken.google.com/other-project"},
        {"sub": ""},
        {"sub": None},
        {"iat": None},
    ],
)
def test_verify_rejects_bad_claims(transport, overrides):
    with pytest.raises(FirebaseTokenError):
        verify_id_token(make_token(**overrides))


def test_verify_rejects_other_signing_key(transport):
    with pytest.raises(FirebaseTokenError):
        verify_id_token(make_token(key=OTHER_PRIVATE_PEM))


def test_verify_rejects_hs256(transport):
    token = jwt.encode(make_claims(), "x" * 64, algorithm="HS256", headers={"kid": KID})
    with pytest.raises(FirebaseTokenError):
        verify_id_token(token)


def test_verify_rejects_missing_kid(transport):
    with pytest.raises(FirebaseTokenError):
        verify_id_token(make_token(headers={}))


def test_verify_rejects_unknown_kid(transport):
    with pytest.raises(FirebaseTokenError):
        verify_id_token(make_token(headers={"kid": "inconnu"}))


@pytest.mark.parametrize("token", ["", "pas-un-jwt", "a.b.c"])
def test_verify_rejects_unreadable_token(transport, token):
    with pytest.raises(FirebaseTokenError):
        verify_id_token(token)


def test_verify_unavailable_without_project_id(transport, settings):
    settings.FIREBASE_PROJECT_ID = ""
    with pytest.raises(FirebaseUnavailable):
        verify_id_token(make_token())
    assert transport.calls == 0


def test_verify_unavailable_when_transport_raises(transport):
    transport.exc = error.URLError("down")
    with pytest.raises(FirebaseUnavailable):
        verify_id_token(make_token())


def test_verify_unavailable_on_http_error(transport):
    transport.status_code = 503
    with pytest.raises(FirebaseUnavailable):
        verify_id_token(make_token())


def test_verify_unavailable_on_bad_json(transport):
    transport.raw = b"<html>nope</html>"
    with pytest.raises(FirebaseUnavailable):
        verify_id_token(make_token())


def test_verify_unavailable_on_empty_certs(transport):
    transport.raw = b"{}"
    with pytest.raises(FirebaseUnavailable):
        verify_id_token(make_token())


def test_verify_unavailable_on_unreadable_certificate(transport):
    transport.certs = {KID: "pas un certificat"}
    with pytest.raises(FirebaseUnavailable):
        verify_id_token(make_token())


def test_certificates_are_cached(transport):
    verify_id_token(make_token())
    verify_id_token(make_token())
    assert transport.calls == 1


def test_unknown_kid_forces_certificate_reload(transport):
    verify_id_token(make_token())
    assert transport.calls == 1
    # Rotation : Google publie une nouvelle cle sous un autre kid.
    transport.certs = {KID: CERT_PEM, "kid-2": CERT_PEM}
    verify_id_token(make_token(headers={"kid": "kid-2"}))
    assert transport.calls == 2


def test_failed_fetch_is_not_cached(transport):
    transport.status_code = 500
    with pytest.raises(FirebaseUnavailable):
        verify_id_token(make_token())
    transport.status_code = 200
    verify_id_token(make_token())
    assert transport.calls == 2


# --- POST /api/auth/google : creation -----------------------------------------------

@pytest.mark.django_db
def test_google_login_creates_account(transport, api_client):
    r = _post(api_client, make_token())
    assert r.status_code == status.HTTP_200_OK
    assert set(r.data) >= {"access", "refresh", "user"}
    assert r.data["user"]["has_password"] is False
    assert r.data["user"]["email"] == "google.user@example.com"

    user = User.objects.get(email="google.user@example.com")
    assert user.is_verified is True
    assert user.has_usable_password() is False
    assert user.first_name == "Amine"
    assert user.last_name == "Kaci Benali"
    assert user.avatar_url == "https://lh3.googleusercontent.com/a/photo.jpg"
    account = SocialAccount.objects.get(user=user)
    assert (account.provider, account.uid, account.email) == (
        "google", GOOGLE_UID, "google.user@example.com",
    )
    assert DeviceSession.objects.filter(user=user, revoked_at__isnull=True).count() == 1

    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {r.data['access']}")
    me = client.get("/api/auth/me")
    assert me.status_code == 200
    assert me.data["email"] == "google.user@example.com" or me.data.get("user", {}).get(
        "email"
    ) == "google.user@example.com"


@pytest.mark.django_db
def test_google_login_single_name(transport, api_client):
    _post(api_client, make_token(name="Madonna"))
    user = User.objects.get(email="google.user@example.com")
    assert (user.first_name, user.last_name) == ("Madonna", "")


@pytest.mark.django_db
def test_second_login_reuses_user(transport, api_client):
    _post(api_client, make_token())
    r = _post(api_client, make_token())
    assert r.status_code == 200
    assert User.objects.filter(email="google.user@example.com").count() == 1
    assert SocialAccount.objects.count() == 1
    assert DeviceSession.objects.count() == 2


@pytest.mark.django_db
def test_login_by_uid_when_google_email_changed(transport, api_client):
    first = _post(api_client, make_token())
    user_id = first.data["user"]["id"]
    r = _post(api_client, make_token(email="nouveau@example.com"))
    assert r.status_code == 200
    assert r.data["user"]["id"] == user_id
    assert User.objects.count() == 1
    assert SocialAccount.objects.get().email == "nouveau@example.com"
    # L'email du compte local n'est pas modifie.
    assert User.objects.get().email == "google.user@example.com"


@pytest.mark.django_db
def test_email_is_matched_case_insensitively(transport, api_client):
    User.objects.create_user(email="google.user@example.com", password=PASSWORD, is_verified=True)
    r = _post(api_client, make_token(email="Google.User@Example.com"))
    assert r.status_code == 200
    assert User.objects.count() == 1


# --- Rattachement a un compte existant ------------------------------------------------

@pytest.mark.django_db
def test_links_verified_account_keeps_password(transport, api_client):
    user = User.objects.create_user(
        email="google.user@example.com", password=PASSWORD, first_name="Sara", last_name="Ali",
        is_verified=True,
    )
    r = _post(api_client, make_token())
    assert r.status_code == 200
    assert r.data["user"]["id"] == str(user.id)
    assert r.data["user"]["has_password"] is True
    user.refresh_from_db()
    assert (user.first_name, user.last_name) == ("Sara", "Ali")
    assert SocialAccount.objects.filter(user=user, uid=GOOGLE_UID).exists()
    login = APIClient().post(
        "/api/auth/login", {"email": "google.user@example.com", "password": PASSWORD}, format="json"
    )
    assert login.status_code == 200


@pytest.mark.django_db
def test_links_unverified_account_prevents_preemptive_takeover(transport, api_client):
    from apps.accounts.services import _hash_code, session_for

    user = User.objects.create_user(
        email="google.user@example.com", password=PASSWORD, is_verified=False
    )
    old = session_for(user)
    otp = OtpCode.objects.create(
        user=user, purpose=OtpCode.Purpose.VERIFY, code_hash=_hash_code("123456"),
        expires_at=dt.datetime.now(dt.timezone.utc) + dt.timedelta(minutes=10),
    )
    old_session = DeviceSession.objects.get(user=user)

    r = _post(api_client, make_token())
    assert r.status_code == 200
    assert r.data["user"]["id"] == str(user.id)
    assert r.data["user"]["has_password"] is False
    user.refresh_from_db()
    assert user.is_verified is True
    assert user.has_usable_password() is False
    old_session.refresh_from_db()
    assert old_session.revoked_at is not None
    otp.refresh_from_db()
    assert otp.consumed_at is not None
    # L'ancien mot de passe ne permet plus de se connecter.
    login = APIClient().post(
        "/api/auth/login", {"email": "google.user@example.com", "password": PASSWORD}, format="json"
    )
    assert login.status_code in (400, 401)
    # L'ancien refresh token est refuse.
    refresh = APIClient().post("/api/auth/refresh", {"refresh": old["refresh"]}, format="json")
    assert refresh.status_code == 401
    # La nouvelle session reste valide.
    assert DeviceSession.objects.filter(user=user, revoked_at__isnull=True).count() == 1


# --- Compte desactive ------------------------------------------------------------------

@pytest.mark.django_db
def test_disabled_account_found_by_email(transport, api_client):
    User.objects.create_user(
        email="google.user@example.com", password=PASSWORD, is_verified=True, is_active=False
    )
    r = _post(api_client, make_token())
    assert r.status_code == 403
    assert r.data["error"]["code"] == "ACCOUNT_DISABLED"
    assert SocialAccount.objects.count() == 0


@pytest.mark.django_db
def test_disabled_account_found_by_uid(transport, api_client):
    _post(api_client, make_token())
    User.objects.update(is_active=False)
    r = _post(api_client, make_token())
    assert r.status_code == 403
    assert r.data["error"]["code"] == "ACCOUNT_DISABLED"


# --- Erreurs --------------------------------------------------------------------------

@pytest.mark.django_db
@pytest.mark.parametrize(
    "token_kwargs",
    [
        {"exp": int(time.time()) - 3600},
        {"aud": "autre"},
        {"firebase": {"sign_in_provider": "password", "identities": {"email": ["a@b.c"]}}},
        {"firebase": {"sign_in_provider": "google.com", "identities": {"email": ["a@b.c"]}}},
        {"firebase": {"sign_in_provider": "google.com", "identities": {"google.com": []}}},
        {"firebase": None},
        {"firebase": "texte"},
    ],
)
def test_invalid_social_token(transport, api_client, token_kwargs):
    r = _post(api_client, make_token(**token_kwargs))
    assert r.status_code == 401
    assert r.data["error"]["code"] == "INVALID_SOCIAL_TOKEN"
    assert set(r.data["error"]) >= {"code", "message"}
    assert User.objects.count() == 0


@pytest.mark.django_db
def test_garbage_token_is_401(transport, api_client):
    r = _post(api_client, "garbage")
    assert r.status_code == 401
    assert r.data["error"]["code"] == "INVALID_SOCIAL_TOKEN"


@pytest.mark.django_db
@pytest.mark.parametrize("overrides", [{"email_verified": False}, {"email": None}, {"email": ""}])
def test_unverified_google_email_is_422(transport, api_client, overrides):
    r = _post(api_client, make_token(**overrides))
    assert r.status_code == 422
    assert r.data["error"]["code"] == "SOCIAL_EMAIL_UNVERIFIED"
    assert User.objects.count() == 0


@pytest.mark.django_db
def test_email_verified_as_string_is_refused(transport, api_client):
    r = _post(api_client, make_token(email_verified="true"))
    assert r.status_code == 422


@pytest.mark.django_db
def test_unconfigured_project_is_503(transport, api_client, settings):
    settings.FIREBASE_PROJECT_ID = ""
    r = _post(api_client, make_token())
    assert r.status_code == 503
    assert r.data["error"]["code"] == "SOCIAL_AUTH_UNAVAILABLE"


@pytest.mark.django_db
def test_unreachable_certificates_is_503(transport, api_client):
    transport.exc = error.URLError("down")
    r = _post(api_client, make_token())
    assert r.status_code == 503
    assert r.data["error"]["code"] == "SOCIAL_AUTH_UNAVAILABLE"


@pytest.mark.django_db
@pytest.mark.parametrize("payload", [{}, {"id_token": ""}, {"id_token": None}])
def test_missing_id_token_is_400(transport, api_client, payload):
    r = api_client.post(URL, payload, format="json")
    assert r.status_code == 400
    assert r.data["error"]["code"] == "VALIDATION_ERROR"
    assert "id_token" in r.data["error"]["details"]


@pytest.mark.django_db
def test_route_is_public_even_with_invalid_bearer(transport):
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION="Bearer jeton.expire.invalide")
    r = _post(client, make_token())
    assert r.status_code == 200


@pytest.mark.django_db
def test_get_not_allowed(api_client):
    assert api_client.get(URL).status_code == 405


# --- Comptes Google sans mot de passe ----------------------------------------------------

ME = "/api/users/me"


def _google_client(api_client, **overrides):
    r = _post(api_client, make_token(**overrides))
    assert r.status_code == 200
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {r.data['access']}")
    return client, User.objects.get(pk=r.data["user"]["id"])


@pytest.mark.django_db
def test_google_account_sets_password_without_current(transport, api_client):
    client, user = _google_client(api_client)
    r = client.post(ME + "/change-password", {"new_password": "NouveauMdp123!"}, format="json")
    assert r.status_code in (200, 204)
    user.refresh_from_db()
    assert user.has_usable_password()
    me = client.get("/api/auth/me")
    assert (me.data.get("user") or me.data)["has_password"] is True
    login = APIClient().post(
        "/api/auth/login",
        {"email": "google.user@example.com", "password": "NouveauMdp123!"},
        format="json",
    )
    assert login.status_code == 200


@pytest.mark.django_db
def test_google_account_delete_without_password_removes_social_accounts(transport, api_client):
    client, user = _google_client(api_client)
    r = client.delete(ME, {}, format="json")
    assert r.status_code in (200, 204)
    user.refresh_from_db()
    assert user.is_active is False
    assert user.email.endswith("@deleted.lajouzi.invalid")
    assert SocialAccount.objects.count() == 0
    # Reconnexion Google : nouveau compte.
    again = _post(api_client, make_token())
    assert again.status_code == 200
    assert again.data["user"]["id"] != str(user.id)
    assert User.objects.filter(is_active=True).count() == 1


@pytest.mark.django_db
def test_password_account_change_password_requires_current(auth_client):
    r = auth_client.post(ME + "/change-password", {"new_password": "NouveauMdp123!"}, format="json")
    assert r.status_code == 400
    assert r.data["error"]["code"] == "VALIDATION_ERROR"
    assert "current_password" in r.data["error"]["details"]


@pytest.mark.django_db
def test_password_account_change_password_wrong_current(auth_client):
    r = auth_client.post(
        ME + "/change-password",
        {"current_password": "mauvais", "new_password": "NouveauMdp123!"},
        format="json",
    )
    assert r.status_code == 422
    assert r.data["error"]["code"] == "INVALID_PASSWORD"


@pytest.mark.django_db
def test_password_account_delete_requires_password(auth_client):
    r = auth_client.delete(ME, {}, format="json")
    assert r.status_code == 400
    assert r.data["error"]["code"] == "VALIDATION_ERROR"
    assert "password" in r.data["error"]["details"]


@pytest.mark.django_db
def test_password_account_delete_wrong_password(auth_client):
    r = auth_client.delete(ME, {"password": "mauvais"}, format="json")
    assert r.status_code == 422
    assert r.data["error"]["code"] == "INVALID_PASSWORD"
    auth_client.user.refresh_from_db()
    assert auth_client.user.is_active is True
