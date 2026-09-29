"""Client Firebase Cloud Messaging, API HTTP v1.

L'API « legacy » (cle serveur) est fermee par Google depuis 2024 : l'authentification
se fait avec le JSON d'un compte de service (jeton OAuth2 obtenu par un JWT signe en
RS256 avec `cryptography`, deja une dependance du projet). Bibliotheque standard pour
le HTTP ; les tests remplacent `transport`.
"""
import base64
import json
import logging
import time
from urllib import error, parse

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import padding
from django.conf import settings
from django.core.cache import cache

from apps.shipping.yalidine import _urllib_transport

logger = logging.getLogger(__name__)

SCOPE = "https://www.googleapis.com/auth/firebase.messaging"
DEFAULT_TOKEN_URI = "https://oauth2.googleapis.com/token"
REQUIRED_KEYS = ("project_id", "private_key", "client_email")
# Codes FCM signifiant que le jeton d'appareil n'est plus valable (a supprimer).
STALE_TOKEN_CODES = {"UNREGISTERED", "INVALID_ARGUMENT", "SENDER_ID_MISMATCH"}


class FcmError(Exception):
    """Echec d'un appel FCM. `code` = code d'erreur FCM (`UNREGISTERED`...), `status` = HTTP."""

    def __init__(self, message, *, status=None, code=""):
        super().__init__(message)
        self.status = status
        self.code = code

    @property
    def is_stale_token(self):
        return self.code in STALE_TOKEN_CODES


def _b64(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def parse_service_account(raw):
    """Dict du compte de service (JSON texte ou dict) ; `ValueError` s'il est incomplet."""
    if isinstance(raw, str):
        try:
            raw = json.loads(raw)
        except ValueError as exc:
            raise ValueError("Le fichier du compte de service n'est pas un JSON valide.") from exc
    if not isinstance(raw, dict):
        raise ValueError("Le fichier du compte de service n'est pas un JSON valide.")
    if raw.get("type", "service_account") != "service_account":
        raise ValueError("Ce JSON n'est pas un compte de service Firebase.")
    missing = [key for key in REQUIRED_KEYS if not raw.get(key)]
    if missing:
        raise ValueError(f"Champs manquants : {', '.join(missing)}.")
    try:
        serialization.load_pem_private_key(raw["private_key"].encode(), password=None)
    except (ValueError, TypeError) as exc:
        raise ValueError("La clé privée du compte de service est illisible.") from exc
    return {
        "project_id": raw["project_id"],
        "client_email": raw["client_email"],
        "private_key": raw["private_key"],
        "token_uri": raw.get("token_uri") or DEFAULT_TOKEN_URI,
    }


class FcmClient:
    def __init__(self, service_account, *, timeout=None, transport=None):
        self.account = parse_service_account(service_account)
        self.project_id = self.account["project_id"]
        self.timeout = timeout or settings.FCM_TIMEOUT
        self.transport = transport or _urllib_transport

    # --- Authentification --------------------------------------------------

    def _assertion(self, now):
        header = {"alg": "RS256", "typ": "JWT"}
        claims = {
            "iss": self.account["client_email"],
            "scope": SCOPE,
            "aud": self.account["token_uri"],
            "iat": now,
            "exp": now + 3600,
        }
        signing_input = f"{_b64(json.dumps(header).encode())}.{_b64(json.dumps(claims).encode())}"
        key = serialization.load_pem_private_key(self.account["private_key"].encode(), None)
        signature = key.sign(signing_input.encode(), padding.PKCS1v15(), hashes.SHA256())
        return f"{signing_input}.{_b64(signature)}"

    def _call(self, method, url, headers, body):
        try:
            return self.transport(method, url, headers, body, self.timeout)
        except (error.URLError, TimeoutError, OSError) as exc:
            logger.warning("FCM injoignable : %s", exc)
            raise FcmError("Firebase est injoignable.") from exc

    def access_token(self, *, force=False):
        cache_key = f"notifications:fcm:token:{self.account['client_email']}"
        token = None if force else cache.get(cache_key)
        if token:
            return token
        body = parse.urlencode({
            "grant_type": "urn:ietf:params:oauth:grant-type:jwt-bearer",
            "assertion": self._assertion(int(time.time())),
        }).encode()
        status, raw = self._call(
            "POST", self.account["token_uri"],
            {"Content-Type": "application/x-www-form-urlencoded"}, body,
        )
        try:
            data = json.loads(raw or b"{}")
        except ValueError:
            data = {}
        if status >= 400 or not data.get("access_token"):
            raise FcmError(
                "Compte de service Firebase refusé.", status=status or 401,
                code=data.get("error", "AUTH") if isinstance(data, dict) else "AUTH",
            )
        # Marge d'une minute avant l'expiration annoncee.
        cache.set(cache_key, data["access_token"], max(int(data.get("expires_in", 3600)) - 60, 60))
        return data["access_token"]

    # --- API ---------------------------------------------------------------

    def test_connection(self):
        """Leve `FcmError` si le compte de service est refuse."""
        self.access_token(force=True)
        return True

    def send(self, token, *, title, body, data=None):
        """Envoie une notification a un appareil ; retourne l'identifiant du message."""
        message = {
            "token": token,
            "notification": {"title": title, "body": body},
            # FCM n'accepte que des valeurs texte dans `data`.
            "data": {key: str(value) for key, value in (data or {}).items()},
            "android": {
                "priority": "high",
                "notification": {"channel_id": settings.FCM_ANDROID_CHANNEL_ID},
            },
            "apns": {"payload": {"aps": {"sound": "default"}}},
        }
        url = f"https://fcm.googleapis.com/v1/projects/{self.project_id}/messages:send"
        headers = {
            "Authorization": f"Bearer {self.access_token()}",
            "Content-Type": "application/json",
        }
        status, raw = self._call("POST", url, headers, json.dumps({"message": message}).encode())
        try:
            payload = json.loads(raw or b"{}")
        except ValueError:
            payload = {}
        if status >= 400:
            err = payload.get("error", {}) if isinstance(payload, dict) else {}
            code = err.get("status", "")
            for detail in err.get("details", []) or []:
                code = detail.get("errorCode") or code
            logger.info("FCM %s -> %s %s", self.project_id, status, code)
            raise FcmError(err.get("message") or f"Erreur FCM ({status}).", status=status, code=code)
        return payload.get("name", "")
