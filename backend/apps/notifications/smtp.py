"""Serveur d'envoi d'emails (SMTP) administrable depuis Settings › Integrations.

Les identifiants (Brevo, Gmail, Mailgun...) sont chiffres dans
`shipping.IntegrationSettings` ; tant qu'aucun serveur n'est connecte, les emails
passent par le `EMAIL_BACKEND` de Django (console en dev).
"""
import smtplib
from email.utils import formataddr

from django.conf import settings
from django.core.mail.backends.smtp import EmailBackend

ENCRYPTIONS = ("tls", "ssl", "none")
FIELDS = ("host", "port", "encryption", "username", "password", "from_email", "from_name")
SECRET_FIELDS = ("password",)


class SmtpError(Exception):
    def __init__(self, message, *, status=None):
        super().__init__(message)
        self.status = status


def build_connection(credentials):
    """Backend Django configure d'apres les identifiants enregistres."""
    encryption = credentials.get("encryption", "tls")
    return EmailBackend(
        host=credentials["host"],
        port=int(credentials["port"]),
        username=credentials.get("username", ""),
        password=credentials.get("password", ""),
        use_tls=encryption == "tls",
        use_ssl=encryption == "ssl",
        timeout=settings.SMTP_TIMEOUT,
        fail_silently=False,
    )


def sender(credentials):
    """« Nom <adresse> » ou l'adresse seule."""
    name = credentials.get("from_name", "")
    email = credentials["from_email"]
    return formataddr((name, email)) if name else email


def test_connection(credentials):
    """Ouvre puis ferme une session SMTP authentifiee ; leve `SmtpError` sinon."""
    connection = build_connection(credentials)
    try:
        connection.open()
    except smtplib.SMTPAuthenticationError as exc:
        raise SmtpError("Identifiant ou mot de passe SMTP refusé.", status=401) from exc
    except smtplib.SMTPException as exc:
        raise SmtpError(f"Erreur SMTP : {exc}", status=400) from exc
    except OSError as exc:
        # Hote inconnu, port ferme, delai depasse (TimeoutError herite d'OSError).
        raise SmtpError("Le serveur SMTP est injoignable (hôte ou port incorrect ?).") from exc
    finally:
        connection.close()
    return True
