"""Verification des jetons d'identite Firebase Authentication (connexion Google).

L'app mobile / web se connecte a Google via Firebase Authentication puis envoie
le jeton d'identite Firebase (JWT RS256). Il est verifie ici avec les certificats
publics de Google, sans SDK : `PyJWT` + `cryptography`, deja dependances du projet.
Les tests remplacent `_urllib_transport` (ou pre-remplissent le cache).
"""
import json
import logging
from urllib import error

import jwt
from cryptography import x509
from django.conf import settings
from django.core.cache import cache

from apps.shipping.yalidine import _urllib_transport

logger = logging.getLogger(__name__)

CERTS_URL = (
    "https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com"
)
ISSUER_PREFIX = "https://securetoken.google.com/"
CERTS_CACHE_KEY = "accounts:firebase:certs"
# Google renouvelle ses cles toutes les quelques heures ; une cle inconnue force un rechargement.
CERTS_TTL = 3600
# Tolerance d'horloge entre Google et ce serveur (secondes).
LEEWAY = 60


class FirebaseTokenError(Exception):
    """Jeton absent, mal forme, expire, mal signe ou emis pour un autre projet."""


class FirebaseUnavailable(Exception):
    """Verification impossible : projet non configure ou certificats Google injoignables."""


def _certificates(*, force=False):
    """Certificats publics `{kid: PEM}` de Firebase Authentication (mis en cache)."""
    certs = None if force else cache.get(CERTS_CACHE_KEY)
    if certs:
        return certs
    try:
        status, raw = _urllib_transport(
            "GET", CERTS_URL, {"Accept": "application/json"}, None, settings.FIREBASE_AUTH_TIMEOUT
        )
    except (error.URLError, TimeoutError, OSError) as exc:
        logger.warning("Certificats Firebase injoignables : %s", exc)
        raise FirebaseUnavailable("Les certificats Firebase sont injoignables.") from exc
    try:
        certs = json.loads(raw or b"{}")
    except ValueError:
        certs = None
    if status >= 400 or not isinstance(certs, dict) or not certs:
        logger.warning("Certificats Firebase illisibles (HTTP %s).", status)
        raise FirebaseUnavailable("Les certificats Firebase sont illisibles.")
    cache.set(CERTS_CACHE_KEY, certs, CERTS_TTL)
    return certs


def _public_key(kid):
    certs = _certificates()
    if kid not in certs:
        # Rotation des cles depuis la mise en cache.
        certs = _certificates(force=True)
    pem = certs.get(kid)
    if not pem:
        raise FirebaseTokenError("Clé de signature inconnue.")
    try:
        return x509.load_pem_x509_certificate(pem.encode()).public_key()
    except ValueError as exc:
        raise FirebaseUnavailable("Certificat Firebase illisible.") from exc


def verify_id_token(token):
    """Retourne les claims d'un jeton d'identite Firebase valide pour ce projet.

    Leve `FirebaseTokenError` si le jeton est refuse, `FirebaseUnavailable` si la
    verification est impossible (configuration absente, Google injoignable).
    """
    project_id = settings.FIREBASE_PROJECT_ID
    if not project_id:
        raise FirebaseUnavailable("FIREBASE_PROJECT_ID n'est pas configuré.")
    try:
        header = jwt.get_unverified_header(token)
    except jwt.PyJWTError as exc:
        raise FirebaseTokenError("Jeton illisible.") from exc
    if header.get("alg") != "RS256" or not header.get("kid"):
        raise FirebaseTokenError("En-tête de jeton invalide.")
    try:
        claims = jwt.decode(
            token,
            key=_public_key(header["kid"]),
            algorithms=["RS256"],
            audience=project_id,
            issuer=ISSUER_PREFIX + project_id,
            leeway=LEEWAY,
            options={"require": ["exp", "iat", "aud", "iss", "sub"]},
        )
    except jwt.PyJWTError as exc:
        raise FirebaseTokenError(str(exc)) from exc
    if not isinstance(claims.get("sub"), str) or not claims["sub"]:
        raise FirebaseTokenError("Jeton sans utilisateur.")
    return claims
