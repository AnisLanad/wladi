"""Briques des vues du back-office (`apps/*/admin_views.py`, montees sous /api/admin/).

Toute vue admin herite de ces classes ou utilise `admin_api_view` : la permission
`IsAdmin` est ainsi appliquee par defaut. Le controle systeme `core.E001`
(cf. `apps/core/checks.py`) refuse une route /api/admin/ qui ne l'applique pas ;
une route volontairement publique (login) le declare avec `admin_public = True`.
"""
from rest_framework import generics, viewsets
from rest_framework.decorators import api_view, permission_classes
from rest_framework.views import APIView

from .export import CsvExportMixin
from .permissions import IsAdmin

ADMIN_PERMISSIONS = (IsAdmin,)


class AdminAPIView(APIView):
    permission_classes = ADMIN_PERMISSIONS


class AdminGenericAPIView(generics.GenericAPIView):
    permission_classes = ADMIN_PERMISSIONS


class AdminListAPIView(CsvExportMixin, generics.ListAPIView):
    """Liste paginee (`?page=&limit=&sort=&q=`) exportable en CSV (`?export=csv`)."""

    permission_classes = ADMIN_PERMISSIONS


class AdminModelViewSet(CsvExportMixin, viewsets.ModelViewSet):
    permission_classes = ADMIN_PERMISSIONS


def admin_api_view(methods):
    """Equivalent de `@api_view(methods)` restreint aux administrateurs."""

    def decorator(func):
        return api_view(methods)(permission_classes(ADMIN_PERMISSIONS)(func))

    return decorator


def admin_public(view):
    """Marque une vue /api/admin/ volontairement accessible sans etre admin (login)."""
    view.admin_public = True
    return view
