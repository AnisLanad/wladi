"""Envoi d'emails transactionnels.

S'appuie sur le backend email de Django (`EMAIL_BACKEND`) : console en dev,
SMTP en prod, `locmem` pendant les tests (pytest-django).
"""
import logging

from django.conf import settings
from django.core.mail import send_mail

logger = logging.getLogger(__name__)


def send_email(to, subject, body):
    """Envoie un email texte. Retourne False (et journalise) en cas d'echec."""
    try:
        send_mail(subject, body, settings.DEFAULT_FROM_EMAIL, [to], fail_silently=False)
    except Exception:
        logger.exception("Echec d'envoi d'email a %s (%s)", to, subject)
        return False
    return True
