"""Fournisseurs SMS (optionnels) : une interface commune, un adaptateur par fournisseur.

Seul Twilio est branche (API REST publique et documentee). Les operateurs
algeriens cites par la maquette (Mobilis...) n'ont pas d'API publique : leur
adaptateur est `À COMPLÉTER` quand un contrat / une documentation sera fourni.
"""
import base64
import json
import logging
from urllib import error, parse

from django.conf import settings

from apps.shipping.yalidine import _urllib_transport

logger = logging.getLogger(__name__)


class SmsError(Exception):
    def __init__(self, message, *, status=None):
        super().__init__(message)
        self.status = status

    @property
    def is_auth_error(self):
        return self.status in (401, 403)


class SmsProvider:
    """Interface d'un fournisseur SMS."""

    code = ""
    name = ""
    # Champs d'identifiants attendus (le dernier secret n'est jamais renvoye en clair).
    fields = ()
    secret_fields = ()

    def __init__(self, credentials, *, transport=None, timeout=None):
        self.credentials = credentials
        self.transport = transport or _urllib_transport
        self.timeout = timeout or settings.SMS_TIMEOUT

    def test_connection(self):
        raise NotImplementedError

    def send(self, to, body):
        raise NotImplementedError


class TwilioProvider(SmsProvider):
    code = "twilio"
    name = "Twilio"
    fields = ("account_sid", "auth_token", "sender")
    secret_fields = ("auth_token",)
    BASE_URL = "https://api.twilio.com/2010-04-01/Accounts/"

    def _request(self, method, path, form=None):
        sid = self.credentials["account_sid"]
        auth = base64.b64encode(f"{sid}:{self.credentials['auth_token']}".encode()).decode()
        headers = {"Authorization": f"Basic {auth}", "Accept": "application/json"}
        body = None
        if form is not None:
            body = parse.urlencode(form).encode()
            headers["Content-Type"] = "application/x-www-form-urlencoded"
        url = f"{self.BASE_URL}{parse.quote(sid)}{path}"
        try:
            status, raw = self.transport(method, url, headers, body, self.timeout)
        except (error.URLError, TimeoutError, OSError) as exc:
            logger.warning("Twilio injoignable : %s", exc)
            raise SmsError("Le fournisseur SMS est injoignable.") from exc
        if status >= 400:
            try:
                message = json.loads(raw or b"{}").get("message", "")
            except ValueError:
                message = ""
            raise SmsError(message or f"Erreur Twilio ({status}).", status=status)
        return json.loads(raw or b"{}")

    def test_connection(self):
        self._request("GET", ".json")
        return True

    def send(self, to, body):
        data = self._request(
            "POST", "/Messages.json",
            form={"To": to, "From": self.credentials["sender"], "Body": body},
        )
        return data.get("sid", "")


PROVIDERS = {provider.code: provider for provider in (TwilioProvider,)}


def build_provider(credentials, **kwargs):
    """Adaptateur configure d'apres `{"provider": code, ...identifiants}`."""
    provider_cls = PROVIDERS.get(credentials.get("provider", ""))
    if provider_cls is None or not all(credentials.get(f) for f in provider_cls.fields):
        return None
    return provider_cls(credentials, **kwargs)
