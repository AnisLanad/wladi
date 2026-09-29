"""Briques des vues du back-office (`apps/*/admin_views.py`, montees sous /api/admin/).

Toute vue admin herite de ces classes ou utilise `admin_api_view` : la permission
`IsAdmin` est ainsi appliquee par defaut. Le controle systeme `core.E001`
(cf. `apps/core/checks.py`) refuse une route /api/admin/ qui ne l'applique pas ;
une route volontairement publique (login) le declare avec `admin_public = True`.
"""
from django.db.models import Count, Q
from rest_framework import generics, viewsets
from rest_framework.decorators import api_view, permission_classes
from rest_framework.views import APIView

from .export import CsvExportMixin
from .pagination import StandardPagination
from .permissions import IsAdmin

ADMIN_PERMISSIONS = (IsAdmin,)


class AdminAPIView(APIView):
    permission_classes = ADMIN_PERMISSIONS


class AdminGenericAPIView(generics.GenericAPIView):
    permission_classes = ADMIN_PERMISSIONS


class AdminListAPIView(CsvExportMixin, generics.ListAPIView):
    """Liste paginee (`?page=&limit=&sort=&q=`) exportable en CSV (`?export=csv`)."""

    permission_classes = ADMIN_PERMISSIONS


class TabbedListAPIView(AdminListAPIView):
    """Liste a onglets (`?tab=`) : chaque onglet est un `Q` de `TABS` ; `meta.counts`
    donne le total par onglet (filtres et recherche appliques). Tri `?sort=` limite
    aux cles de `SORTS` (prefixe `-` = decroissant)."""

    filter_backends = ()
    pagination_class = StandardPagination
    TABS = {}
    SORTS = {}
    default_sort = "-created_at"

    def base_queryset(self):
        raise NotImplementedError

    def filtered(self, *, with_tab=True):
        queryset = self.base_queryset()
        if with_tab:
            queryset = queryset.filter(self.TABS.get(self.request.query_params.get("tab"), Q()))
        return queryset

    def get_queryset(self):
        sort = self.request.query_params.get("sort", self.default_sort)
        field = self.SORTS.get(sort.lstrip("-"))
        if field is None:
            return self.filtered().order_by(self.default_sort)
        prefix = "-" if sort.startswith("-") else ""
        return self.filtered().order_by(f"{prefix}{field}", self.default_sort)

    def filter_queryset(self, queryset):
        return queryset

    def list(self, request, *args, **kwargs):
        response = super().list(request, *args, **kwargs)
        if isinstance(getattr(response, "data", None), dict) and "meta" in response.data:
            base = self.filtered(with_tab=False)
            response.data["meta"]["counts"] = base.aggregate(
                **{tab: Count("pk", filter=condition) for tab, condition in self.TABS.items()}
            )
        return response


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
