from django.urls import reverse
from django.utils import timezone
from rest_framework import serializers

from apps.addresses.serializers import AddressSerializer, normalize_dz_phone
from apps.cart.serializers import money, serialize_line
from apps.promotions import services as promotion_services
from apps.shipping.models import DeliveryMode

from . import services
from .models import (
    ConfirmationResult,
    Order,
    OrderStatus,
    PaymentMethod,
    PaymentReceipt,
    PaymentSettings,
    WorkflowSettings,
)

MAX_ITEMS = 100


# --- Entrees ------------------------------------------------------------------------

class StopdeskSerializer(serializers.Serializer):
    id = serializers.CharField(max_length=40)
    name = serializers.CharField(max_length=160, required=False, allow_blank=True)
    address = serializers.CharField(max_length=255, required=False, allow_blank=True)
    commune = serializers.CharField(max_length=120, required=False, allow_blank=True)


class CheckoutSerializer(serializers.Serializer):
    """Corps de `POST /api/orders/preview` (paiement facultatif) et `POST /api/orders`."""

    item_ids = serializers.ListField(
        child=serializers.UUIDField(), required=False, allow_empty=True, max_length=MAX_ITEMS
    )
    address_id = serializers.UUIDField()
    delivery_mode = serializers.ChoiceField(choices=DeliveryMode.choices, default=DeliveryMode.HOME)
    stopdesk = StopdeskSerializer(required=False, allow_null=True)
    payment_method = serializers.ChoiceField(choices=PaymentMethod.choices, required=False)
    coupon_code = serializers.CharField(required=False, allow_blank=True, max_length=40)
    notes = serializers.CharField(required=False, allow_blank=True, max_length=500)


class PlaceOrderSerializer(CheckoutSerializer):
    payment_method = serializers.ChoiceField(choices=PaymentMethod.choices)


class CustomerCancelSerializer(serializers.Serializer):
    reason = serializers.ChoiceField(choices=list(services.CANCEL_REASONS.items()))
    note = serializers.CharField(required=False, allow_blank=True, max_length=500, default="")

    def validate(self, attrs):
        if attrs["reason"] == "other" and not attrs["note"].strip():
            raise serializers.ValidationError({"note": ["Précisez la raison de l'annulation."]})
        return attrs


class ReceiptUploadSerializer(serializers.Serializer):
    file = serializers.FileField(allow_empty_file=False)


class AdminCancelSerializer(serializers.Serializer):
    reason = serializers.CharField(max_length=500, trim_whitespace=True)


class AdminStatusSerializer(serializers.Serializer):
    status = serializers.ChoiceField(
        choices=[(s, OrderStatus(s).label) for s in services.TIMELINE]
    )
    note = serializers.CharField(required=False, allow_blank=True, max_length=500, default="")


class ShipSerializer(serializers.Serializer):
    tracking_number = serializers.CharField(
        required=False, allow_blank=True, max_length=64, default=""
    )


class RejectReceiptSerializer(serializers.Serializer):
    reason = serializers.CharField(max_length=300, trim_whitespace=True)


class PaymentSettingsSerializer(serializers.ModelSerializer):
    updated_by = serializers.SerializerMethodField()

    class Meta:
        model = PaymentSettings
        fields = (
            "cod_enabled",
            "bank_transfer_enabled",
            "bank_name",
            "ccp_account",
            "rib",
            "account_holder",
            "receipt_validation_hours",
            "updated_at",
            "updated_by",
        )
        read_only_fields = ("updated_at", "updated_by")
        extra_kwargs = {"receipt_validation_hours": {"min_value": 1, "max_value": 720}}

    def get_updated_by(self, obj):
        return getattr(obj.updated_by, "email", None)


class WorkflowSettingsSerializer(serializers.Serializer):
    """PATCH /api/admin/settings/workflow (tous les champs facultatifs)."""

    auto_confirmation = serializers.BooleanField(required=False)
    callback_delay_minutes = serializers.IntegerField(
        required=False, min_value=1, max_value=1440
    )
    max_attempts_before_cancellation = serializers.IntegerField(
        required=False, min_value=1, max_value=20
    )
    confirmation_deadline_hours = serializers.IntegerField(
        required=False, min_value=1, max_value=720
    )
    auto_cancel_hours_without_restock = serializers.IntegerField(
        required=False, min_value=0, max_value=720
    )
    critical_stock_threshold = serializers.IntegerField(
        required=False, min_value=0, max_value=100000
    )
    auto_unpublish_out_of_stock = serializers.BooleanField(required=False)


class AddressChangeSerializer(serializers.Serializer):
    first_name = serializers.CharField(max_length=80, required=False)
    last_name = serializers.CharField(max_length=80, required=False)
    phone = serializers.CharField(max_length=25, required=False)
    wilaya_code = serializers.IntegerField(min_value=1, max_value=99)
    commune_id = serializers.IntegerField(min_value=1)
    street = serializers.CharField(max_length=255)
    postcode = serializers.CharField(max_length=10, required=False, allow_blank=True)

    def validate_phone(self, value):
        return normalize_dz_phone(value)


class CallResultSerializer(serializers.Serializer):
    """POST /api/admin/confirmations/<id>/result."""

    result = serializers.ChoiceField(choices=ConfirmationResult.choices)
    notes = serializers.CharField(required=False, allow_blank=True, max_length=500, default="")
    callback_at = serializers.DateTimeField(required=False, allow_null=True, default=None)
    address = AddressChangeSerializer(required=False, allow_null=True, default=None)
    confirm_after_update = serializers.BooleanField(required=False, default=True)
    # `updated_at` de la commande lue a l'ouverture (verrouillage optimiste).
    version = serializers.DateTimeField(required=False, allow_null=True, default=None)

    def validate(self, attrs):
        result = attrs["result"]
        if result == ConfirmationResult.CALLBACK_REQUESTED:
            callback_at = attrs.get("callback_at")
            if callback_at is None:
                raise serializers.ValidationError(
                    {"callback_at": ["Indiquez la date et l'heure du rappel."]}
                )
            if callback_at <= timezone.now():
                raise serializers.ValidationError(
                    {"callback_at": ["La date de rappel doit être dans le futur."]}
                )
        if result == ConfirmationResult.ADDRESS_CHANGE_REQUESTED and not attrs.get("address"):
            raise serializers.ValidationError({"address": ["Saisissez la nouvelle adresse."]})
        return attrs


# --- Sorties ------------------------------------------------------------------------

def checkout_payload(checkout, request):
    quote = checkout.quote
    return {
        "items": [serialize_line(line, request) for line in checkout.lines],
        "address": AddressSerializer(checkout.address).data,
        "delivery": {
            "mode": checkout.mode,
            "label": quote["label"],
            "fee": money(quote["fee"]),
            "base_fee": money(quote["base_fee"]),
            "is_free": quote["is_free"],
            "delivery_days": quote["delivery_days"],
            "stopdesk": checkout.stopdesk,
        },
        "payment_method": checkout.payment_method,
        "summary": {
            "item_count": checkout.item_count,
            "subtotal": money(checkout.subtotal),
            "shipping_fee": money(checkout.shipping_fee),
            "tax": money(checkout.tax),
            "discount": money(checkout.discount),
            "discount_label": checkout.discount_label,
            "coupon_code": checkout.coupon_code,
            "coupon": (
                promotion_services.coupon_payload(
                    checkout.coupon,
                    discount=None if checkout.coupon_error else checkout.discount,
                    error=checkout.coupon_error,
                )
                if checkout.coupon is not None else None
            ),
            "total": money(checkout.total),
            "currency": checkout.currency,
        },
        "payment": payment_payload(),
    }


def payment_payload(payment=None):
    return services.payment_methods(payment)


def receipt_data(receipt, request, *, admin=False):
    if receipt is None:
        return None
    name = "admin-receipt-file" if admin else "order-receipt-file"
    kwargs = {"pk": receipt.pk} if admin else {"pk": receipt.order_id}
    url = reverse(name, kwargs=kwargs)
    return {
        "id": receipt.pk,
        "status": receipt.status,
        "status_label": receipt.get_status_display(),
        "content_type": receipt.content_type,
        "file_url": request.build_absolute_uri(url) if request is not None else url,
        "submitted_at": receipt.submitted_at,
        "validated_at": receipt.validated_at,
        "validated_by": getattr(receipt.validated_by, "email", None) if admin else None,
        "rejection_reason": receipt.rejection_reason,
    }


def latest_receipt(order):
    receipts = list(order.receipts.all())
    return receipts[0] if receipts else None


def absolute(url, request):
    if url and url.startswith("/") and request is not None:
        return request.build_absolute_uri(url)
    return url or None


def item_data(item, request=None):
    options = item.options or {}
    return {
        "id": item.pk,
        "product_id": str(item.product_id) if item.product_id else None,
        "product_slug": item.product_slug,
        "name": item.product_name,
        "category": item.category_name,
        "image": absolute(item.image, request),
        "sku": item.sku,
        "options": options,
        "size": options.get("size"),
        "color": options.get("color"),
        "quantity": item.quantity,
        "unit_price": money(item.unit_price),
        "line_total": money(item.line_total),
        "is_backorder": item.is_backorder,
    }


def timeline_data(order):
    return [
        {**step, "at": step["at"].isoformat() if step["at"] else None}
        for step in services.timeline(order)
    ]


def _base_order(order):
    return {
        "id": str(order.pk),
        "number": order.number,
        "status": order.status,
        "status_label": order.get_status_display(),
        "payment_method": order.payment_method,
        "payment_method_label": order.get_payment_method_display(),
        "payment_status": order.payment_status,
        "payment_status_label": order.get_payment_status_display(),
        "total": money(order.total),
        "currency": order.currency,
        "item_count": order.item_count,
        "created_at": order.created_at,
    }


def order_summary_data(order, request=None):
    """Ligne de liste (client, « Mes achats ») : pas d'historique."""
    items = list(order.items.all())
    return {
        **_base_order(order),
        "thumbnail": absolute(next((i.image for i in items if i.image), None), request),
        "item_names": [i.product_name for i in items[:3]],
        "delivery_mode": order.delivery_mode,
        "tracking_number": order.tracking_number,
        "updated_at": order.updated_at,
    }


def order_detail_data(order, request):
    payment = PaymentSettings.load()
    data = {
        **_base_order(order),
        "subtotal": money(order.subtotal),
        "discount": money(order.discount),
        "discount_label": order.discount_label,
        "coupon_code": order.coupon_code,
        "shipping_fee": money(order.shipping_fee),
        "tax": money(order.tax),
        "items": [item_data(i, request) for i in order.items.all()],
        "shipping": order.shipping,
        "delivery_mode": order.delivery_mode,
        "delivery_service": order.delivery_service,
        "tracking_number": order.tracking_number,
        "notes": order.notes,
        "can_cancel": services.customer_cancellable(order),
        "cancel_reason": order.cancel_reason,
        "cancel_reason_label": services.cancel_reason_label(order.cancel_reason),
        "cancel_note": order.cancel_note,
        "cancelled_by": order.cancelled_by,
        "cancelled_at": order.cancelled_at,
        "receipt": receipt_data(latest_receipt(order), request),
        "can_submit_receipt": (
            order.payment_method == PaymentMethod.BANK_TRANSFER
            and order.status not in (OrderStatus.CANCELLED, OrderStatus.DELIVERED)
            and order.payment_status in ("pending", "rejected")
        ),
        "receipt_validation_hours": payment.receipt_validation_hours,
        "bank_details": (
            services.payment_methods(payment)["bank_details"]
            if order.payment_method == PaymentMethod.BANK_TRANSFER else None
        ),
        "timeline": timeline_data(order),
        # Suivi (Module 8) : lien transporteur, bandeau « nous allons vous appeler ».
        "tracking_url": services.tracking_url(order),
        "carrier_status": order.carrier_status,
        "awaiting_call": order.status == OrderStatus.RECEIVED,
        "callback_at": (
            order.next_callback_at
            if order.status == OrderStatus.RECEIVED and _callback_requested(order) else None
        ),
        "can_reorder": order.status in (OrderStatus.DELIVERED, OrderStatus.CANCELLED),
        "can_review": order.status == OrderStatus.DELIVERED,
    }
    if order.status == OrderStatus.DELIVERED:
        _add_review_statuses(order, data["items"])
    return data


def _add_review_statuses(order, items):
    """Avis produits (Module 11) : etat de l'avis du client pour chaque article livre
    (`review_status` = null | pending | approved | rejected ; `can_review` si produit
    encore au catalogue et pas encore note)."""
    from apps.reviews.services import statuses_by_product

    statuses = statuses_by_product(order.user, [item["product_id"] for item in items])
    for item in items:
        review_status = statuses.get(item["product_id"]) if item["product_id"] else None
        item["review_status"] = review_status
        item["can_review"] = bool(item["product_id"]) and review_status is None


def _callback_requested(order):
    """Le client a demande a etre rappele (et non un simple rappel apres echec)."""
    log = list(getattr(order, "confirmation_log").all())
    return bool(log) and log[0].result == ConfirmationResult.CALLBACK_REQUESTED


def admin_order_row(order):
    ship = order.shipping or {}
    return {
        **_base_order(order),
        "customer_name": order.customer_name,
        "customer_phone": order.customer_phone,
        "customer_email": order.user.email,
        "wilaya": (ship.get("wilaya") or {}).get("name", ""),
        "wilaya_code": order.wilaya_code,
        "delivery_mode": order.delivery_mode,
    }


def admin_order_detail(order, request, history_counts):
    data = order_detail_data(order, request)
    data["confirmation_attempts"] = order.confirmation_attempts
    data["next_callback_at"] = order.next_callback_at
    data.update(admin_order_row(order))
    data["receipt"] = receipt_data(latest_receipt(order), request, admin=True)
    data["receipts"] = [receipt_data(r, request, admin=True) for r in order.receipts.all()]
    data["history"] = [
        {
            "status": h.status,
            "status_label": h.get_status_display(),
            "note": h.note,
            "changed_by": getattr(h.changed_by, "email", None),
            "created_at": h.created_at,
        }
        for h in order.history.all()
    ]
    data["customer"] = {
        "id": str(order.user_id),
        "email": order.user.email,
        "name": order.customer_name,
        "phone": order.customer_phone,
        **history_counts,
    }
    data["actions"] = services.available_actions(order)
    return data


def admin_receipt_row(receipt, request):
    order = receipt.order
    return {
        **receipt_data(receipt, request, admin=True),
        "order": {
            **admin_order_row(order),
        },
    }



def orders_queryset():
    return Order.objects.select_related("user").prefetch_related(
        "items", "receipts__validated_by", "history__changed_by", "confirmation_log__admin"
    )


# --- File d'appels (Module 8) -------------------------------------------------------

def attempt_data(attempt):
    return {
        "id": attempt.pk,
        "result": attempt.result,
        "result_label": attempt.get_result_display(),
        "notes": attempt.notes,
        "callback_at": attempt.callback_at,
        "admin": getattr(attempt.admin, "email", None),
        "created_at": attempt.created_at,
    }


def confirmation_row(order, now=None):
    log = list(order.confirmation_log.all())
    return {
        **admin_order_row(order),
        "confirmation_status": services.confirmation_status(order, now),
        "confirmation_attempts": order.confirmation_attempts,
        "next_callback_at": order.next_callback_at,
        "last_result": log[0].result if log else None,
        "last_call_at": log[0].created_at if log else None,
        "locked_by": (
            getattr(order.confirmation_locked_by, "email", None)
            if order.confirmation_locked_by_id else None
        ),
    }


def confirmation_detail(order, request, history_counts, *, user):
    data = admin_order_detail(order, request, history_counts)
    data.update(confirmation_row(order))
    other = services.locked_by_other(order, user)
    data["locked_by"] = getattr(other, "email", None)
    data["attempts"] = [attempt_data(a) for a in order.confirmation_log.all()]
    data["version"] = order.updated_at
    data["workflow"] = {
        "max_attempts_before_cancellation": WorkflowSettings.load().max_attempts_before_cancellation,
    }
    return data


def receipt_queryset():
    return PaymentReceipt.objects.select_related("order", "order__user", "validated_by").prefetch_related(
        "order__items"
    )
