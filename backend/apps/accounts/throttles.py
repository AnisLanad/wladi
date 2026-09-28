"""Limitation de debit des routes d'authentification (par adresse IP).

Les taux sont definis dans `REST_FRAMEWORK["DEFAULT_THROTTLE_RATES"]`.
"""
from rest_framework.throttling import SimpleRateThrottle


class IpScopedThrottle(SimpleRateThrottle):
    def get_cache_key(self, request, view):
        return self.cache_format % {"scope": self.scope, "ident": self.get_ident(request)}


class LoginThrottle(IpScopedThrottle):
    scope = "auth_login"


class RegisterThrottle(IpScopedThrottle):
    scope = "auth_register"


class OtpThrottle(IpScopedThrottle):
    """forgot-password, resend-code, verification / saisie de code."""

    scope = "auth_otp"
