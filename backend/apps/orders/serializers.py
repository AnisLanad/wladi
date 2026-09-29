from django.urls import reverse
from rest_framework import serializers

from apps.addresses.serializers import AddressSerializer
from apps.cart.serializers import money, serialize_line
from apps.shipping.models import DeliveryMode

from . import services
from .models import Order, OrderStatus, PaymentMethod, PaymentReceipt, PaymentSettings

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
    """Ligne de liste (client) : pas d'historique."""
    items = list(order.items.all())
    return {
        **_base_order(order),
        "thumbnail": absolute(next((i.image for i in items if i.image), None), request),
        "delivery_mode": order.delivery_mode,
        "tracking_number": order.tracking_number,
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
        "cancel_reason_label": services.CANCEL_REASONS.get(order.cancel_reason, ""),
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
    }
    return data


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
        "items", "receipts__validated_by", "history__changed_by"
    )


def receipt_queryset():
    return PaymentReceipt.objects.select_related("order", "order__user", "validated_by").prefetch_related(
        "order__items"
    )
