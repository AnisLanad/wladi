"""Integration Email (SMTP) : module smtp, services, endpoints admin et emails sortants.

Aucun test n'ouvre de connexion reseau : `EmailBackend.open/close/send_messages` ou
`smtp.test_connection` sont toujours remplaces.
"""
import json
import smtplib

import pytest
from django.core import mail
from django.core.mail.backends.smtp import EmailBackend

from apps.accounts.models import OtpCode
from apps.backoffice.models import AuditLog
from apps.core import emails
from apps.notifications import services, smtp
from apps.shipping.models import IntegrationSettings

URL = "/api/admin/settings/integrations/smtp"
SECRET = "SMTP-SECRET-PASSWORD-1234"


def body(**kw):
    data = {"host": "smtp.example.test", "port": 587, "encryption": "tls",
            "username": "user", "password": SECRET, "from_email": "Shop@Example.com",
            "from_name": "Boutique"}
    data.update(kw)
    return data


def err(response):
    return response.json()["error"]


@pytest.fixture
def smtp_ok(monkeypatch):
    """test_connection reussit et enregistre les identifiants recus."""
    calls = []
    monkeypatch.setattr(smtp, "test_connection", lambda creds: calls.append(creds) or True)
    return calls


@pytest.fixture
def smtp_fail(monkeypatch):
    state = {"error": smtp.SmtpError("refuse", status=401)}

    def fake(creds):
        raise state["error"]

    monkeypatch.setattr(smtp, "test_connection", fake)
    return state


@pytest.fixture
def smtp_connected(admin_client, smtp_ok):
    assert admin_client.patch(URL, body(), format="json").status_code == 200
    return admin_client


@pytest.fixture
def fake_backend(monkeypatch):
    """Remplace EmailBackend.open/close/send_messages : aucun socket."""
    log = {"open": 0, "close": 0, "sent": [], "backends": []}

    def open_(self):
        log["open"] += 1
        return True

    def close(self):
        log["close"] += 1

    def send_messages(self, messages):
        log["backends"].append(self)
        log["sent"].extend(messages)
        return len(messages)

    monkeypatch.setattr(EmailBackend, "open", open_)
    monkeypatch.setattr(EmailBackend, "close", close)
    monkeypatch.setattr(EmailBackend, "send_messages", send_messages)
    return log


# --- Module smtp ----------------------------------------------------------------------


@pytest.mark.parametrize(
    "encryption,tls,ssl",
    [("tls", True, False), ("ssl", False, True), ("none", False, False)],
)
def test_build_connection_encryption(encryption, tls, ssl, settings):
    settings.SMTP_TIMEOUT = 7
    conn = smtp.build_connection({"host": "h", "port": "2525", "encryption": encryption,
                                  "username": "u", "password": "p"})
    assert conn.use_tls is tls and conn.use_ssl is ssl
    assert conn.host == "h" and conn.port == 2525
    assert conn.username == "u" and conn.password == "p"
    assert conn.timeout == 7 and conn.fail_silently is False


def test_sender_formats():
    assert smtp.sender({"from_email": "a@b.co", "from_name": "Shop"}) == "Shop <a@b.co>"
    assert smtp.sender({"from_email": "a@b.co", "from_name": ""}) == "a@b.co"
    assert smtp.sender({"from_email": "a@b.co"}) == "a@b.co"


def _creds():
    return {"host": "h", "port": 587, "encryption": "tls", "from_email": "a@b.co"}


def test_test_connection_ok_closes(fake_backend):
    assert smtp.test_connection(_creds()) is True
    assert fake_backend["open"] == 1 and fake_backend["close"] == 1


@pytest.mark.parametrize(
    "exc,expected",
    [
        (smtplib.SMTPAuthenticationError(535, b"bad"), 401),
        (smtplib.SMTPException("boom"), 400),
        (smtplib.SMTPConnectError(421, "no"), 400),
        (OSError("unknown host"), None),
        (TimeoutError("timeout"), None),
    ],
)
def test_test_connection_errors_map_status_and_close(monkeypatch, exc, expected):
    closed = []

    def boom(self):
        raise exc

    monkeypatch.setattr(EmailBackend, "open", boom)
    monkeypatch.setattr(EmailBackend, "close", lambda self: closed.append(1))
    with pytest.raises(smtp.SmtpError) as info:
        smtp.test_connection(_creds())
    assert info.value.status == expected
    assert closed == [1]


# --- Serializer / endpoint PATCH ------------------------------------------------------


def test_status_disconnected(admin_client):
    r = admin_client.get(URL)
    assert r.status_code == 200
    data = r.json()
    assert data["is_connected"] is False and data["provider"] == "smtp"
    assert data["name"] == "Email (SMTP)"
    assert data["credentials"]["password"] == ""


@pytest.mark.django_db
def test_connect_ok_masks_password_encrypts_and_audits(admin_client, smtp_ok):
    r = admin_client.patch(URL, body(), format="json")
    assert r.status_code == 200, r.content
    data = r.json()
    assert data["is_connected"] is True and data["connected_by"] == admin_client.user.email
    creds = data["credentials"]
    assert creds["host"] == "smtp.example.test" and creds["port"] == 587
    assert creds["from_email"] == "shop@example.com"  # minuscules
    assert creds["password"] != SECRET
    assert SECRET not in r.content.decode()
    # le service a teste avec le vrai mot de passe
    assert smtp_ok[0]["password"] == SECRET
    row = IntegrationSettings.objects.get(provider="smtp")
    assert row.is_connected and SECRET not in row.encrypted_credentials
    assert services.smtp_credentials()["password"] == SECRET
    log = AuditLog.objects.get(action="integration.connect")
    assert SECRET not in json.dumps(log.changes)
    assert log.changes["host"] == "smtp.example.test"
    # GET ne fuit pas non plus le secret
    assert SECRET not in admin_client.get(URL).content.decode()


@pytest.mark.django_db
def test_connect_without_auth_is_accepted(admin_client, smtp_ok):
    r = admin_client.patch(URL, body(username="", password="", encryption="none", from_name=""),
                           format="json")
    assert r.status_code == 200, r.content
    assert services.smtp_credentials()["encryption"] == "none"


@pytest.mark.django_db
@pytest.mark.parametrize(
    "override,field",
    [
        ({"host": ""}, "host"),
        ({"port": 0}, "port"),
        ({"port": 65536}, "port"),
        ({"port": "abc"}, "port"),
        ({"encryption": "starttls"}, "encryption"),
        ({"from_email": "pas-un-email"}, "from_email"),
        ({"from_email": ""}, "from_email"),
        ({"username": "u", "password": ""}, "password"),
    ],
)
def test_connect_validation(admin_client, smtp_ok, override, field):
    r = admin_client.patch(URL, body(**override), format="json")
    assert r.status_code == 400 and err(r)["code"] == "VALIDATION_ERROR"
    assert field in err(r)["details"]
    assert smtp_ok == []
    assert not IntegrationSettings.objects.filter(provider="smtp", is_connected=True).exists()


@pytest.mark.django_db
def test_connect_missing_required_fields(admin_client, smtp_ok):
    r = admin_client.patch(URL, {}, format="json")
    assert r.status_code == 400
    assert {"host", "port", "encryption", "from_email"} <= set(err(r)["details"])


@pytest.mark.django_db
def test_connect_port_bounds_accepted(admin_client, smtp_ok):
    assert admin_client.patch(URL, body(port=1), format="json").status_code == 200
    assert admin_client.patch(URL, body(port=65535), format="json").status_code == 200


@pytest.mark.django_db
@pytest.mark.parametrize(
    "error,code,http",
    [
        (smtp.SmtpError("refuse", status=401), "INVALID_CREDENTIALS", 422),
        (smtp.SmtpError("Erreur SMTP : x", status=400), "SMTP_ERROR", 422),
        (smtp.SmtpError("injoignable"), "INTEGRATION_UNAVAILABLE", 502),
    ],
)
def test_connect_errors_do_not_persist(admin_client, smtp_fail, error, code, http):
    smtp_fail["error"] = error
    r = admin_client.patch(URL, body(), format="json")
    assert r.status_code == http and err(r)["code"] == code
    row = IntegrationSettings.objects.filter(provider="smtp").first()
    assert row is None or (not row.is_connected and not row.encrypted_credentials)
    assert not AuditLog.objects.filter(action="integration.connect").exists()
    assert admin_client.get(URL).json()["is_connected"] is False


# --- Test / deconnexion ---------------------------------------------------------------


@pytest.mark.django_db
def test_test_sends_email_to_actor(smtp_connected, fake_backend, smtp_ok):
    r = smtp_connected.post(URL + "/test")
    assert r.status_code == 200, r.content
    data = r.json()
    assert data["ok"] is True and data["sent_to"] == smtp_connected.user.email
    assert data["is_connected"] is True and data["last_error"] == ""
    assert data["last_checked_at"] is not None
    assert len(fake_backend["sent"]) == 1
    msg = fake_backend["sent"][0]
    assert msg.to == [smtp_connected.user.email]
    assert msg.from_email == "Boutique <shop@example.com>"
    assert SECRET not in r.content.decode()


@pytest.mark.django_db
def test_test_not_configured_422(admin_client, smtp_ok):
    r = admin_client.post(URL + "/test")
    assert r.status_code == 422 and err(r)["code"] == "INTEGRATION_NOT_CONFIGURED"
    assert smtp_ok == []


@pytest.mark.django_db
def test_test_connection_failure_records_last_error(smtp_connected, smtp_fail, fake_backend):
    smtp_fail["error"] = smtp.SmtpError("Identifiant refusé", status=401)
    r = smtp_connected.post(URL + "/test")
    assert r.status_code == 422 and err(r)["code"] == "INVALID_CREDENTIALS"
    assert IntegrationSettings.objects.get(provider="smtp").last_error == "Identifiant refusé"
    assert fake_backend["sent"] == []


@pytest.mark.django_db
def test_test_unreachable_502(smtp_connected, smtp_fail):
    smtp_fail["error"] = smtp.SmtpError("injoignable")
    r = smtp_connected.post(URL + "/test")
    assert r.status_code == 502 and err(r)["code"] == "INTEGRATION_UNAVAILABLE"


@pytest.mark.django_db
def test_test_send_failure_422_and_last_error(smtp_connected, monkeypatch):
    # La connexion passe, mais l'envoi leve (expediteur non valide chez le fournisseur).
    def boom(self, messages):
        raise smtplib.SMTPSenderRefused(550, b"sender not verified", "x@y.z")

    monkeypatch.setattr(EmailBackend, "open", lambda self: True)
    monkeypatch.setattr(EmailBackend, "close", lambda self: None)
    monkeypatch.setattr(EmailBackend, "send_messages", boom)
    r = smtp_connected.post(URL + "/test")
    assert r.status_code == 422 and err(r)["code"] == "SMTP_ERROR"
    assert "échoué" in IntegrationSettings.objects.get(provider="smtp").last_error


@pytest.mark.django_db
def test_disconnect_clears_and_audits(smtp_connected):
    r = smtp_connected.delete(URL)
    assert r.status_code == 200 and r.json()["is_connected"] is False
    row = IntegrationSettings.objects.get(provider="smtp")
    assert row.encrypted_credentials == "" and row.connected_by is None
    assert services.smtp_credentials() == {}
    assert AuditLog.objects.filter(action="integration.disconnect").count() == 1
    # idempotent : pas de second journal
    smtp_connected.delete(URL)
    assert AuditLog.objects.filter(action="integration.disconnect").count() == 1


@pytest.mark.django_db
@pytest.mark.parametrize(
    "method,url",
    [("get", URL), ("patch", URL), ("delete", URL), ("post", URL + "/test")],
)
def test_endpoints_reject_anonymous_and_customers(api_client, auth_client, smtp_ok, method, url):
    assert getattr(api_client, method)(url).status_code == 401
    r = getattr(auth_client, method)(url, body() if method == "patch" else None, format="json")
    assert r.status_code == 403
    assert smtp_ok == []


# --- core.emails.send_email ---------------------------------------------------------


@pytest.mark.django_db
def test_send_email_default_backend_when_not_connected(settings):
    settings.DEFAULT_FROM_EMAIL = "Defaut <def@example.com>"
    assert emails.send_email("c@example.com", "Sujet", "Corps") is True
    assert len(mail.outbox) == 1
    assert mail.outbox[0].from_email == "Defaut <def@example.com>"
    assert mail.outbox[0].to == ["c@example.com"]


@pytest.mark.django_db
def test_send_email_uses_smtp_backend_and_sender(smtp_connected, fake_backend):
    assert emails.send_email("c@example.com", "Sujet", "Corps") is True
    assert mail.outbox == []
    assert len(fake_backend["sent"]) == 1
    msg = fake_backend["sent"][0]
    assert msg.from_email == "Boutique <shop@example.com>" and msg.to == ["c@example.com"]
    backend = fake_backend["backends"][0]
    assert backend.host == "smtp.example.test" and backend.use_tls is True
    assert backend.password == SECRET


@pytest.mark.django_db
def test_send_email_returns_false_on_failure(smtp_connected, monkeypatch):
    def boom(self, messages):
        raise smtplib.SMTPException("down")

    monkeypatch.setattr(EmailBackend, "send_messages", boom)
    assert emails.send_email("c@example.com", "S", "C") is False


@pytest.mark.django_db
def test_send_email_falls_back_when_credentials_unreadable(monkeypatch):
    def boom():
        raise RuntimeError("decrypt")

    monkeypatch.setattr(services, "smtp_credentials", boom)
    assert emails.send_email("c@example.com", "S", "C") is True
    assert len(mail.outbox) == 1


@pytest.mark.django_db
def test_send_email_back_to_default_after_disconnect(smtp_connected, fake_backend):
    smtp_connected.delete(URL)
    assert emails.send_email("c@example.com", "S", "C") is True
    assert fake_backend["sent"] == [] and len(mail.outbox) == 1


# --- Regle metier : inscription -> email OTP -----------------------------------------


def _register(client):
    from tests.test_accounts import _register_payload

    return client.post("/api/auth/register", _register_payload())


@pytest.mark.django_db
def test_register_sends_otp_via_locmem_when_smtp_not_connected(api_client):
    r = _register(api_client)
    assert r.status_code == 201, r.content
    assert len(mail.outbox) == 1 and "code" in mail.outbox[0].body.lower()
    assert OtpCode.objects.filter(purpose=OtpCode.Purpose.VERIFY).exists()


@pytest.mark.django_db
def test_register_sends_otp_via_configured_smtp(smtp_connected, api_client, fake_backend):
    r = _register(api_client)
    assert r.status_code == 201, r.content
    assert mail.outbox == []
    assert len(fake_backend["sent"]) == 1
    msg = fake_backend["sent"][0]
    assert msg.from_email == "Boutique <shop@example.com>"
    assert "code" in msg.body.lower()


@pytest.mark.django_db
def test_register_succeeds_even_if_smtp_send_fails(smtp_connected, api_client, monkeypatch):
    def boom(self, messages):
        raise smtplib.SMTPException("down")

    monkeypatch.setattr(EmailBackend, "send_messages", boom)
    r = _register(api_client)
    assert r.status_code == 201, r.content
    assert OtpCode.objects.filter(purpose=OtpCode.Purpose.VERIFY).exists()
