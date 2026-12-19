"""Back-office : clients (Module 13). Permission IsAdmin."""
from django.db.models import Count, F, Q
from rest_framework import serializers
from rest_framework.response import Response

from apps.core.admin_api import AdminAPIView, TabbedListAPIView
from apps.core.pagination import StandardPagination
from apps.orders.models import Order, OrderStatus
from apps.orders.serializers import admin_order_row

from . import services


def _money(value):
    return f"{(value or 0):.2f}"


def customer_row(user):
    return {
        "id": str(user.pk),
        "email": user.email,
        "first_name": user.first_name,
        "last_name": user.last_name,
        "full_name": user.full_name,
        "phone": user.phone or getattr(user, "last_order_phone", None) or "",
        "avatar_url": user.avatar_url,
        "status": services.customer_status(user),
        "is_active": user.is_active,
        "is_verified": user.is_verified,
        "orders_count": getattr(user, "orders_count", 0),
        "total_spent": _money(getattr(user, "total_spent", 0)),
        "last_order_at": getattr(user, "last_order_at", None),
        "last_login": user.last_login,
        "created_at": user.created_at,
    }


class _CustomerRowSerializer(serializers.BaseSerializer):
    def to_representation(self, instance):
        return customer_row(instance)


class AdminCustomerListView(TabbedListAPIView):
    """GET /api/admin/users (?tab=all|active|inactive&q=&sort=&export=csv) — clients."""

    serializer_class = _CustomerRowSerializer
    TABS = {
        "all": Q(),
        "active": Q(is_active=True, deleted_at__isnull=True),
        "inactive": Q(is_active=False) | Q(deleted_at__isnull=False),
    }
    SORTS = {
        "created_at": "created_at", "email": "email", "name": "last_name",
        "orders_count": "orders_count", "total_spent": "total_spent",
        "last_order_at": "last_order_at", "last_login": "last_login",
    }
    export_filename = "clients"
    export_fields = (
        ("email", "Email"),
        ("first_name", "Prénom"),
        ("last_name", "Nom"),
        (lambda u: u.phone or u.last_order_phone or "", "Téléphone"),
        (lambda u: services.customer_status(u), "Statut"),
        ("orders_count", "Commandes"),
        ("total_spent", "Total dépensé"),
        ("last_order_at", "Dernière commande"),
        ("created_at", "Inscription"),
    )

    def base_queryset(self):
        queryset = services.customers()
        q = self.request.query_params.get("q", "").strip()
        if q:
            condition = (
                Q(email__icontains=q) | Q(first_name__icontains=q) | Q(last_name__icontains=q)
                | Q(phone__icontains=q) | Q(orders__customer_phone__icontains=q)
            )
            parts = q.split()
            if len(parts) >= 2:
                condition |= Q(first_name__icontains=parts[0], last_name__icontains=parts[-1])
            queryset = queryset.filter(
                pk__in=services.User.objects.filter(condition).values("pk")
            )
        return queryset

    def get_queryset(self):
        queryset = super().get_queryset()
        sort = self.request.query_params.get("sort", "")
        if sort.lstrip("-") in {"last_order_at", "last_login"}:
            # Clients sans commande / jamais connectes en dernier, quel que soit le sens.
            field = F(self.SORTS[sort.lstrip("-")])
            expression = (
                field.desc(nulls_last=True) if sort.startswith("-") else field.asc(nulls_last=True)
            )
            return queryset.order_by(expression, "-created_at")
        return queryset


def customer_detail(user):
    data = customer_row(user)
    counts = Order.objects.filter(user=user).aggregate(
        delivered=Count("pk", filter=Q(status=OrderStatus.DELIVERED)),
        cancelled=Count("pk", filter=Q(status=OrderStatus.CANCELLED)),
        in_progress=Count(
            "pk", filter=~Q(status__in=(OrderStatus.DELIVERED, OrderStatus.CANCELLED))
        ),
    )
    not_cancelled = data["orders_count"] - counts["cancelled"]
    data.update(
        phone=user.phone or "",
        birth_date=user.birth_date,
        gender=user.gender,
        deleted_at=user.deleted_at,
        stats={
            **counts,
            "orders": data["orders_count"],
            "total_spent": data["total_spent"],
            "average_order_value": _money(
                float(data["total_spent"]) / not_cancelled if not_cancelled > 0 else 0
            ),
        },
        addresses=[
            {
                "id": str(a.pk),
                "full_name": f"{a.first_name} {a.last_name}".strip(),
                "phone": a.phone,
                "street": a.street,
                "postcode": a.postcode,
                "wilaya": a.wilaya.name,
                "commune": a.commune.name,
                "is_default": a.is_default,
            }
            for a in user.addresses.select_related("wilaya", "commune")
        ],
        active_sessions=services.active_sessions(user).count(),
        # Module 14 : profils enfants et centres d'interet saisis a l'onboarding.
        children=[
            {
                "id": str(c.pk),
                "first_name": c.first_name,
                "gender": c.gender,
                "age_range": c.age_range,
            }
            for c in user.children.all()
        ],
        interests=[
            {"slug": i.slug, "name": i.name, "name_en": i.name_en, "name_ar": i.name_ar}
            for i in user.interests.filter(is_active=True)
        ],
    )
    return data


def _customer(pk):
    return services.customers().filter(pk=pk).first() or services._customer_or_404(pk)


class AdminCustomerDetailView(AdminAPIView):
    """GET /api/admin/users/<id> — fiche client (statistiques, adresses)."""

    def get(self, request, pk):
        return Response(customer_detail(_customer(pk)))


class _OrderRowSerializer(serializers.BaseSerializer):
    def to_representation(self, instance):
        return admin_order_row(instance)


class AdminCustomerOrdersView(TabbedListAPIView):
    """GET /api/admin/users/<id>/orders (?page=&limit=&sort=) — historique de commandes."""

    serializer_class = _OrderRowSerializer
    pagination_class = StandardPagination
    SORTS = {"created_at": "created_at", "total": "total", "status": "status"}

    def base_queryset(self):
        user = services._customer_or_404(self.kwargs["pk"])
        return Order.objects.filter(user=user).select_related("user").prefetch_related("items")


class DeactivateSerializer(serializers.Serializer):
    reason = serializers.CharField(max_length=300, required=False, allow_blank=True)


class AdminCustomerDeactivateView(AdminAPIView):
    """POST /api/admin/users/<id>/deactivate {reason?} — sessions revoquees."""

    active = False

    def post(self, request, pk):
        serializer = DeactivateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.set_customer_active(
            request.user, pk, active=self.active,
            reason=serializer.validated_data.get("reason", ""), request=request,
        )
        return Response(customer_detail(_customer(pk)))


class AdminCustomerActivateView(AdminCustomerDeactivateView):
    """POST /api/admin/users/<id>/activate — reactive un compte desactive."""

    active = True
