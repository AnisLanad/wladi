"""Back-office commandes, validations des recus, Settings > Payment (Module 7) ;
file d'appels de confirmation et Settings > Workflow (Module 8). Permission IsAdmin."""
from datetime import datetime, time

from django.core.exceptions import ValidationError as DjangoValidationError
from django.db.models import Count, Q
from django.http import HttpResponse
from django.shortcuts import get_object_or_404
from django.utils import timezone
from rest_framework import serializers
from rest_framework.response import Response

from apps.core.admin_api import AdminAPIView, AdminListAPIView
from apps.core.pagination import StandardPagination

from . import documents, services
from .models import Order, OrderStatus, PaymentReceipt, PaymentSettings
from .serializers import (
    AdminCancelSerializer,
    CallResultSerializer,
    WorkflowSettingsSerializer,
    confirmation_detail,
    confirmation_row,
    AdminStatusSerializer,
    PaymentSettingsSerializer,
    RejectReceiptSerializer,
    ShipSerializer,
    admin_order_detail,
    admin_order_row,
    admin_receipt_row,
    orders_queryset,
    receipt_queryset,
)
from .views import receipt_file_response

# Onglets de la liste Orders -> filtre.
ORDER_TABS = {
    "all": Q(),
    "to_confirm": Q(status=OrderStatus.RECEIVED),
    "confirmed": Q(status__in=(
        OrderStatus.CONFIRMED, OrderStatus.PREPARING, OrderStatus.SHIPPED,
        OrderStatus.OUT_FOR_DELIVERY,
    )),
    "delivered": Q(status=OrderStatus.DELIVERED),
    "cancelled": Q(status=OrderStatus.CANCELLED),
}
RECEIPT_TABS = {
    "all": Q(),
    "to_confirm": Q(status=PaymentReceipt.Status.PENDING),
    "confirmed": Q(status=PaymentReceipt.Status.APPROVED),
    "rejected": Q(status=PaymentReceipt.Status.REJECTED),
}


def _search(queryset, q, prefix=""):
    q = (q or "").strip()
    if not q:
        return queryset
    digits = "".join(c for c in q if c.isdigit())
    condition = (
        Q(**{f"{prefix}number__icontains": q})
        | Q(**{f"{prefix}customer_name__icontains": q})
        | Q(**{f"{prefix}user__email__icontains": q})
        | Q(**{f"{prefix}customer_phone__icontains": q})
    )
    if len(digits) >= 4:
        # « 0555 12 34 56 » retrouve « +213555123456 ».
        condition |= Q(**{f"{prefix}customer_phone__icontains": digits.lstrip("0")})
    return queryset.filter(condition)


def _parse_date(value, *, end=False):
    try:
        day = datetime.strptime(value, "%Y-%m-%d").date()
    except (TypeError, ValueError):
        return None
    return timezone.make_aware(datetime.combine(day, time.max if end else time.min))


def _filter_orders(queryset, params, prefix=""):
    if params.get("wilaya", "").isdigit():
        queryset = queryset.filter(**{f"{prefix}wilaya_code": int(params["wilaya"])})
    if params.get("payment_method") in ("cod", "bank_transfer"):
        queryset = queryset.filter(**{f"{prefix}payment_method": params["payment_method"]})
    if params.get("payment_status"):
        queryset = queryset.filter(**{f"{prefix}payment_status": params["payment_status"]})
    if params.get("status") in OrderStatus.values:
        queryset = queryset.filter(**{f"{prefix}status": params["status"]})
    start, end = _parse_date(params.get("date_from")), _parse_date(params.get("date_to"), end=True)
    if start:
        queryset = queryset.filter(**{f"{prefix}created_at__gte": start})
    if end:
        queryset = queryset.filter(**{f"{prefix}created_at__lte": end})
    return _search(queryset, params.get("q"), prefix)


class _RowSerializer(serializers.BaseSerializer):
    def to_representation(self, instance):
        return admin_order_row(instance)


class _ReceiptRowSerializer(serializers.BaseSerializer):
    def to_representation(self, instance):
        return admin_receipt_row(instance, self.context.get("request"))


class _TabbedListView(AdminListAPIView):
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


class AdminOrderListView(_TabbedListView):
    """GET /api/admin/orders (?tab=&q=&wilaya=&payment_method=&payment_status=&status=
    &date_from=&date_to=&sort=&export=csv)"""

    serializer_class = _RowSerializer
    TABS = ORDER_TABS
    SORTS = {
        "created_at": "created_at", "total": "total", "number": "number",
        "customer": "customer_name", "wilaya": "wilaya_code", "status": "status",
    }
    export_filename = "commandes"
    export_fields = (
        ("number", "N° commande"),
        ("created_at", "Date"),
        ("customer_name", "Client"),
        ("customer_phone", "Téléphone"),
        ("user.email", "Email"),
        (lambda o: (o.shipping.get("wilaya") or {}).get("name", ""), "Wilaya"),
        (lambda o: (o.shipping.get("commune") or {}).get("name", ""), "Commune"),
        (lambda o: o.shipping.get("mode_label", ""), "Mode"),
        ("get_payment_method_display", "Paiement"),
        ("get_payment_status_display", "Statut paiement"),
        ("get_status_display", "Statut"),
        ("subtotal", "Sous-total"),
        ("shipping_fee", "Livraison"),
        ("discount", "Remise"),
        ("total", "Total"),
        ("tracking_number", "Suivi"),
    )

    def base_queryset(self):
        return _filter_orders(
            Order.objects.select_related("user").prefetch_related("items"),
            self.request.query_params,
        )


def _order(pk):
    return get_object_or_404(orders_queryset(), pk=pk)


def _history_counts(order):
    return Order.objects.filter(user_id=order.user_id).aggregate(
        orders=Count("pk"),
        delivered=Count("pk", filter=Q(status=OrderStatus.DELIVERED)),
        cancelled=Count("pk", filter=Q(status=OrderStatus.CANCELLED)),
    )


def detail_response(request, pk):
    order = _order(pk)
    return Response(admin_order_detail(order, request, _history_counts(order)))


class AdminOrderDetailView(AdminAPIView):
    """GET /api/admin/orders/<id> — client, historique, timeline, actions possibles."""

    def get(self, request, pk):
        return detail_response(request, pk)


class AdminOrderConfirmView(AdminAPIView):
    """POST /api/admin/orders/<id>/confirm"""

    def post(self, request, pk):
        services.change_status(
            _order(pk), OrderStatus.CONFIRMED, actor=request.user, request=request
        )
        return detail_response(request, pk)


class AdminOrderCancelView(AdminAPIView):
    """POST /api/admin/orders/<id>/cancel { reason } — motif obligatoire."""

    def post(self, request, pk):
        serializer = AdminCancelSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.cancel_order(
            _order(pk), reason=services.ADMIN_CANCEL_REASON,
            note=serializer.validated_data["reason"], actor=request.user, request=request,
        )
        return detail_response(request, pk)


class AdminOrderStatusView(AdminAPIView):
    """POST /api/admin/orders/<id>/status { status, note } — transition explicite."""

    def post(self, request, pk):
        serializer = AdminStatusSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        services.change_status(
            _order(pk), data["status"], actor=request.user, note=data["note"], request=request
        )
        return detail_response(request, pk)


class AdminOrderShipView(AdminAPIView):
    """POST /api/admin/orders/<id>/ship { tracking_number? } — colis Yalidine ou suivi manuel."""

    def post(self, request, pk):
        serializer = ShipSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.ship_order(
            _order(pk), actor=request.user,
            tracking_number=serializer.validated_data["tracking_number"].strip(),
            request=request,
        )
        return detail_response(request, pk)


class AdminOrderDocumentView(AdminAPIView):
    """GET /api/admin/orders/<id>/receipt.pdf — bon de commande imprimable."""

    def get(self, request, pk):
        order = _order(pk)
        response = HttpResponse(documents.order_pdf(order), content_type="application/pdf")
        response["Content-Disposition"] = f'attachment; filename="{order.number}.pdf"'
        return response


class AdminReceiptListView(_TabbedListView):
    """GET /api/admin/receipts (?tab=all|to_confirm|confirmed|rejected&q=&wilaya=&sort=
    &export=csv)"""

    serializer_class = _ReceiptRowSerializer
    TABS = RECEIPT_TABS
    default_sort = "-submitted_at"
    SORTS = {
        "submitted_at": "submitted_at", "total": "order__total", "number": "order__number",
        "customer": "order__customer_name", "wilaya": "order__wilaya_code",
    }
    export_filename = "validations"
    export_fields = (
        ("order.number", "N° commande"),
        ("submitted_at", "Envoyé le"),
        ("order.customer_name", "Client"),
        ("order.customer_phone", "Téléphone"),
        (lambda r: (r.order.shipping.get("wilaya") or {}).get("name", ""), "Wilaya"),
        ("order.total", "Total"),
        ("get_status_display", "Statut"),
        ("validated_at", "Traité le"),
        (lambda r: getattr(r.validated_by, "email", ""), "Par"),
        ("rejection_reason", "Motif de rejet"),
    )

    def base_queryset(self):
        params = self.request.query_params.copy()
        params.pop("status", None)
        return _filter_orders(receipt_queryset(), params, prefix="order__")


def _receipt(pk):
    return get_object_or_404(receipt_queryset(), pk=pk)


def receipt_response(request, pk):
    return Response(admin_receipt_row(_receipt(pk), request))


class AdminReceiptApproveView(AdminAPIView):
    """POST /api/admin/receipts/<id>/approve"""

    def post(self, request, pk):
        services.approve_receipt(_receipt(pk), actor=request.user, request=request)
        return receipt_response(request, pk)


class AdminReceiptRejectView(AdminAPIView):
    """POST /api/admin/receipts/<id>/reject { reason } — motif obligatoire."""

    def post(self, request, pk):
        serializer = RejectReceiptSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.reject_receipt(
            _receipt(pk), actor=request.user, reason=serializer.validated_data["reason"],
            request=request,
        )
        return receipt_response(request, pk)


class AdminReceiptFileView(AdminAPIView):
    """GET /api/admin/receipts/<id>/file — visionneuse image / PDF."""

    def get(self, request, pk):
        return receipt_file_response(_receipt(pk))


def _payment():
    return PaymentSettings.objects.select_related("updated_by").get(pk=PaymentSettings.load().pk)


class PaymentSettingsView(AdminAPIView):
    """GET / PATCH /api/admin/settings/payment"""

    def get(self, request):
        return Response(PaymentSettingsSerializer(_payment()).data)

    def patch(self, request):
        serializer = PaymentSettingsSerializer(_payment(), data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        services.update_payment_settings(request.user, serializer.validated_data, request=request)
        return Response(PaymentSettingsSerializer(_payment()).data)



# --- File d'appels (Module 8) -------------------------------------------------------

def _confirmation_tabs(now):
    received = Q(status=OrderStatus.RECEIVED)
    return {
        "all": Q(),
        "waiting": received & Q(next_callback_at__isnull=True),
        "reminders": received & Q(next_callback_at__isnull=False),
        "confirmed": ~Q(status__in=(OrderStatus.RECEIVED, OrderStatus.CANCELLED)),
        "cancelled": Q(status=OrderStatus.CANCELLED),
    }


class _ConfirmationRowSerializer(serializers.BaseSerializer):
    def to_representation(self, instance):
        return confirmation_row(instance)


class AdminConfirmationListView(_TabbedListView):
    """GET /api/admin/confirmations (?tab=all|waiting|reminders|confirmed|cancelled&q=
    &wilaya=&payment_method=&date_from=&date_to=&sort=&export=csv)

    `meta.counts` : compteurs des onglets (KPI) ; `meta.reminders_due` : rappels echus ;
    `meta.treated_session` : appels enregistres aujourd'hui par l'admin connecte.
    """

    serializer_class = _ConfirmationRowSerializer
    SORTS = {
        "created_at": "created_at", "total": "total", "number": "number",
        "customer": "customer_name", "wilaya": "wilaya_code",
        "next_callback_at": "next_callback_at",
    }
    export_filename = "confirmations"
    export_fields = (
        ("number", "N° commande"),
        ("created_at", "Date"),
        ("customer_name", "Client"),
        ("customer_phone", "Téléphone"),
        (lambda o: (o.shipping.get("wilaya") or {}).get("name", ""), "Wilaya"),
        ("total", "Total"),
        ("get_status_display", "Statut"),
        ("confirmation_attempts", "Tentatives"),
        ("next_callback_at", "Rappel"),
    )

    @property
    def TABS(self):  # noqa: N802 (interface de _TabbedListView)
        return _confirmation_tabs(timezone.now())

    def base_queryset(self):
        params = self.request.query_params.copy()
        params.pop("status", None)
        return _filter_orders(
            Order.objects.select_related("user", "confirmation_locked_by").prefetch_related(
                "items", "confirmation_log"
            ),
            params,
        )

    def get_queryset(self):
        # File d'appels : par defaut les plus anciennes d'abord (rappels par echeance).
        if not self.request.query_params.get("sort"):
            tab = self.request.query_params.get("tab")
            order = "next_callback_at" if tab == "reminders" else "created_at"
            return self.filtered().order_by(order, "created_at")
        return super().get_queryset()

    def list(self, request, *args, **kwargs):
        response = super().list(request, *args, **kwargs)
        if isinstance(getattr(response, "data", None), dict) and "meta" in response.data:
            response.data["meta"]["reminders_due"] = services.call_queue().filter(
                next_callback_at__isnull=False
            ).count()
            response.data["meta"]["treated_session"] = services.treated_count(request.user)
        return response


def _confirmation_order(pk):
    return get_object_or_404(
        orders_queryset().select_related("confirmation_locked_by"), pk=pk
    )


def confirmation_response(request, pk, status_code=200):
    order = _confirmation_order(pk)
    return Response(
        confirmation_detail(order, request, _history_counts(order), user=request.user),
        status=status_code,
    )


class AdminConfirmationNextView(AdminAPIView):
    """GET /api/admin/confirmations/next (?exclude=<id>,<id>) — prochaine commande a
    appeler, verrouillee pour l'admin ; `{"order": null}` si la file est vide."""

    def get(self, request):
        exclude = [
            value for value in request.query_params.get("exclude", "").split(",")
            if value.strip()
        ]
        try:
            order = services.next_to_call(request.user, exclude=exclude)
        except (ValueError, DjangoValidationError):
            raise serializers.ValidationError({"exclude": ["Identifiants invalides."]})
        if order is None:
            return Response({"order": None, "remaining": 0})
        order = _confirmation_order(order.pk)
        return Response({
            "order": confirmation_detail(
                order, request, _history_counts(order), user=request.user
            ),
            "remaining": services.call_queue().count(),
        })


class AdminConfirmationDetailView(AdminAPIView):
    """GET /api/admin/confirmations/<id> — fiche d'appel (verrouille si possible) ;
    DELETE — libere le verrou (l'admin quitte la fiche sans enregistrer)."""

    def get(self, request, pk):
        order = _confirmation_order(pk)
        services.lock_for_call(order, request.user)
        return confirmation_response(request, pk)

    def delete(self, request, pk):
        services.release_lock(_confirmation_order(pk), request.user)
        return Response(status=204)


class AdminConfirmationResultView(AdminAPIView):
    """POST /api/admin/confirmations/<id>/result { result, notes, callback_at, address,
    confirm_after_update, version }"""

    def post(self, request, pk):
        serializer = CallResultSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        services.record_call_result(
            _confirmation_order(pk), actor=request.user, request=request,
            **serializer.validated_data,
        )
        return confirmation_response(request, pk)


class WorkflowSettingsView(AdminAPIView):
    """GET / PATCH /api/admin/settings/workflow"""

    def get(self, request):
        return Response(services.workflow_settings())

    def patch(self, request):
        serializer = WorkflowSettingsSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return Response(
            services.update_workflow_settings(
                request.user, serializer.validated_data, request=request
            )
        )
