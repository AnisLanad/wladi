"""Controle systeme : toute route /api/admin/ doit exiger `IsAdmin`."""
from django.core.checks import Error, register
from django.urls import URLPattern, URLResolver, get_resolver

from .permissions import IsAdmin

ADMIN_PREFIX = "api/admin/"


def _walk(patterns, prefix=""):
    for pattern in patterns:
        route = prefix + str(pattern.pattern)
        if isinstance(pattern, URLResolver):
            yield from _walk(pattern.url_patterns, route)
        elif isinstance(pattern, URLPattern):
            yield route, pattern.callback


def _permission_classes(callback):
    view_class = getattr(callback, "cls", None) or getattr(callback, "view_class", None)
    return getattr(view_class, "permission_classes", None) or ()


def _is_public(callback):
    view_class = getattr(callback, "cls", None) or getattr(callback, "view_class", None)
    return getattr(callback, "admin_public", False) or getattr(view_class, "admin_public", False)


def unprotected_admin_routes():
    return [
        route
        for route, callback in _walk(get_resolver().url_patterns)
        if route.startswith(ADMIN_PREFIX)
        and not _is_public(callback)
        and not any(
            isinstance(cls, type) and issubclass(cls, IsAdmin)
            for cls in _permission_classes(callback)
        )
    ]


@register()
def check_admin_routes(app_configs, **kwargs):
    return [
        Error(
            f"La route /{route} n'exige pas IsAdmin.",
            hint="Utiliser les classes de apps/core/admin_api.py (ou admin_public pour le login).",
            id="core.E001",
        )
        for route in unprotected_admin_routes()
    ]
