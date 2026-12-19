"""Envoi d'emails transactionnels.

Serveur SMTP saisi dans Settings › Integrations s'il est connecte ; sinon le
backend email de Django (`EMAIL_BACKEND`) : console en dev, `locmem` pendant les
tests (pytest-django).
"""
import logging

from django.conf import settings
from django.core.mail import EmailMessage

logger = logging.getLogger(__name__)


def _smtp_connection():
    """(connexion, expediteur) du serveur SMTP administrable, ou (None, defaut)."""
    from apps.notifications import services, smtp

    try:
        creds = services.smtp_credentials()
    except Exception:
        logger.exception("Lecture de l'integration SMTP impossible")
        creds = {}
    if not creds:
        return None, settings.DEFAULT_FROM_EMAIL
    return smtp.build_connection(creds), smtp.sender(creds)


def send_email(to, subject, body):
    """Envoie un email texte. Retourne False (et journalise) en cas d'echec."""
    try:
        connection, from_email = _smtp_connection()
        EmailMessage(subject, body, from_email, [to], connection=connection).send()
    except Exception:
        logger.exception("Echec d'envoi d'email a %s (%s)", to, subject)
        return False
    return True
