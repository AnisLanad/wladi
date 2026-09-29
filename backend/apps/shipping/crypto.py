"""Chiffrement symetrique des secrets d'integration (cles API).

La cle Fernet vient de `INTEGRATIONS_ENCRYPTION_KEY` (.env) ; a defaut, elle est
derivee de `SECRET_KEY` (changer SECRET_KEY rend alors les secrets illisibles :
il suffit de reconnecter l'integration).
"""
import base64
import hashlib
import json

from cryptography.fernet import Fernet, InvalidToken
from django.conf import settings


def _fernet():
    key = settings.INTEGRATIONS_ENCRYPTION_KEY
    if not key:
        digest = hashlib.sha256(f"integrations:{settings.SECRET_KEY}".encode()).digest()
        key = base64.urlsafe_b64encode(digest).decode()
    return Fernet(key.encode() if isinstance(key, str) else key)


def encrypt(data: dict) -> str:
    return _fernet().encrypt(json.dumps(data).encode()).decode()


def decrypt(token: str) -> dict:
    """Secret dechiffre, ou `{}` si absent / illisible (cle changee)."""
    if not token:
        return {}
    try:
        return json.loads(_fernet().decrypt(token.encode()))
    except (InvalidToken, ValueError):
        return {}


def mask(secret: str) -> str:
    """« ••••••••1234 » : seuls les 4 derniers caracteres restent visibles."""
    if not secret:
        return ""
    return "•" * 8 + secret[-4:] if len(secret) > 4 else "•" * 8
