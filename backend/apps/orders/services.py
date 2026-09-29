"""Regles metier des commandes et des paiements (Module 7).

- checkout : lignes cochees (ou `item_ids`) du panier, adresse du carnet, mode de
  livraison et moyen de paiement ; tout est recalcule cote serveur ;
- creation en transaction : verrouillage du stock, decrement, instantanes, vidage
  des lignes commandees du panier ;
- machine a etats `received → confirmed → preparing → shipped → out_for_delivery →
  delivered`, `cancelled` depuis `received|confirmed|preparing` ; chaque changement
  est journalise dans `OrderStatusHistory` ;
- paiement par recu : la preparation est bloquee tant que le recu n'est pas approuve.
"""
import logging
from dataclasses import dataclass, field
from datetime import timedelta
from decimal import Decimal

from django.conf import settings
from django.db import transaction
from django.db.models import F
from django.utils import timezone
from rest_framework import status

from apps.addresses.models import Address
from apps.backoffice.models import AdminNotification, StoreSettings
from apps.backoffice.services import diff, log_admin_action, notify_admins
from apps.cart import services as cart_services
from apps.cart.models import Cart, CartItem
from apps.catalog import services as catalog_services
from apps.catalog.models import Product, ProductVariant
from apps.core.emails import send_email
from apps.core.exceptions import ApiError
from apps.shipping import services as shipping_services
from apps.shipping.models import DeliveryMode
from apps.shipping.yalidine import YalidineError

from .models import (
    Order,
    OrderItem,
    OrderSequence,
    OrderStatus,
    OrderStatusHistory,
    PaymentMethod,
    PaymentReceipt,
    PaymentSettings,
    PaymentStatus,
)

logger = logging.getLogger(__name__)

ZERO = Decimal("0.00")

# Transitions autorisees (hors annulation, traitee a part).
TRANSITIONS = {
    OrderStatus.RECEIVED: {OrderStatus.CONFIRMED},
    OrderStatus.CONFIRMED: {OrderStatus.PREPARING},
    OrderStatus.PREPARING: {OrderStatus.SHIPPED},
    OrderStatus.SHIPPED: {OrderStatus.OUT_FOR_DELIVERY, OrderStatus.DELIVERED},
    OrderStatus.OUT_FOR_DELIVERY: {OrderStatus.DELIVERED},
}
ADMIN_CANCELLABLE = {OrderStatus.RECEIVED, OrderStatus.CONFIRMED, OrderStatus.PREPARING}
CUSTOMER_CANCELLABLE = {OrderStatus.RECEIVED, OrderStatus.CONFIRMED}
# Etapes de la timeline (Figma 32 / detail admin), dans l'ordre.
TIMELINE = (
    OrderStatus.RECEIVED,
    OrderStatus.CONFIRMED,
    OrderStatus.PREPARING,
    OrderStatus.SHIPPED,
    OrderStatus.OUT_FOR_DELIVERY,
    OrderStatus.DELIVERED,
)

# Motifs d'annulation proposes au client (pop-up « why », to-do Figma).
CANCEL_REASONS = {
    "changed_mind": "J'ai changé d'avis",
    "ordered_by_mistake": "Commande passée par erreur",
    "found_cheaper": "J'ai trouvé moins cher ailleurs",
    "delivery_too_long": "Délai de livraison trop long",
    "change_order": "Je veux modifier ma commande",
    "other": "Autre raison",
}
ADMIN_CANCEL_REASON = "admin"

RECEIPT_MAX_SIZE = 5 * 1024 * 1024
# Signature des fichiers acceptes -> type MIME (le type annonce par le client est ignore).
RECEIPT_SIGNATURES = (
    (b"\xff\xd8\xff", "image/jpeg"),
    (b"\x89PNG\r\n\x1a\n", "image/png"),
    (b"%PDF-", "application/pdf"),
)


def business_error(
    message, error_code, status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, **details
):
    return ApiError(message, status_code=status_code, error_code=error_code,
                    details=details or None)


# --- Parametres de paiement ---------------------------------------------------------

def payment_methods(payment=None):
    """Moyens de paiement proposes au checkout (`GET /api/payment-methods`)."""
    payment = payment or PaymentSettings.load()
    return {
        "methods": [
            {
                "code": PaymentMethod.COD,
                "label": PaymentMethod.COD.label,
                "description": "Payez cash en espèces à la réception",
                "enabled": payment.cod_enabled,
            },
            {
                "code": PaymentMethod.BANK_TRANSFER,
                "label": PaymentMethod.BANK_TRANSFER.label,
                "description": "BaridiMob · CCP · Virement bancaire",
                "enabled": payment.bank_transfer_enabled,
            },
        ],
        "bank_details": {
            "bank_name": payment.bank_name,
            "ccp_account": payment.ccp_account,
            "rib": payment.rib,
            "account_holder": payment.account_holder,
        },
        "receipt_validation_hours": payment.receipt_validation_hours,
    }


PAYMENT_FIELDS = (
    "cod_enabled",
    "bank_transfer_enabled",
    "bank_name",
    "ccp_account",
    "rib",
    "account_holder",
    "receipt_validation_hours",
)


@transaction.atomic
def update_payment_settings(actor, data, *, request=None):
    payment = PaymentSettings.load()
    fields = [f for f in PAYMENT_FIELDS if f in data]
    before = {f: getattr(payment, f) for f in fields}
    for name in fields:
        setattr(payment, name, data[name])
    if not payment.cod_enabled and not payment.bank_transfer_enabled:
        raise business_error(
            "Au moins un moyen de paiement doit rester actif.", "NO_PAYMENT_METHOD"
        )
    changes = diff(before, {f: getattr(payment, f) for f in fields})
    if changes:
        payment.updated_by = actor
        payment.save()
        log_admin_action(
            actor, "settings.payment.update", target=payment, changes=changes, request=request
        )
    return payment


# --- Checkout -----------------------------------------------------------------------

@dataclass
class Checkout:
    lines: list
    address: Address
    mode: str
    stopdesk: dict | None
    payment_method: str | None
    quote: dict
    subtotal: Decimal = ZERO
    discount: Decimal = ZERO
    discount_label: str = ""
    coupon_code: str = ""
    tax: Decimal = ZERO
    currency: str = "DZD"
    warnings: list = field(default_factory=list)

    @property
    def shipping_fee(self):
        return self.quote["fee"]

    @property
    def total(self):
        return self.subtotal - self.discount + self.shipping_fee + self.tax

    @property
    def item_count(self):
        return sum(line.quantity for line in self.lines)


def _cart_lines(user, item_ids=None):
    """Lignes du panier a commander : `item_ids` si fourni, sinon les lignes cochees."""
    lines, _ = cart_services.read_cart(user)
    if item_ids:
        wanted = {str(i) for i in item_ids}
        lines = [line for line in lines if str(line.item.pk) in wanted]
        if len(lines) != len(wanted):
            raise business_error(
                "Certains articles ne sont plus dans votre panier.", "CART_CHANGED"
            )
    else:
        lines = [line for line in lines if line.selected]
    if not lines:
        raise business_error("Aucun article à commander.", "EMPTY_CART")
    issues = [
        {"item_id": str(line.item.pk), "product": line.product.name, "status": line.status,
         "available": line.available}
        for line in lines
        if not line.is_orderable
    ]
    if issues:
        raise business_error(
            "Certains articles ne sont plus disponibles dans la quantité demandée.",
            "CART_NOT_ORDERABLE",
            items=issues,
        )
    return lines


def _address(user, address_id):
    address = (
        Address.objects.select_related("wilaya", "wilaya__delivery_rate", "commune")
        .filter(user=user, pk=address_id)
        .first()
    )
    if address is None:
        raise ApiError("Adresse introuvable.", status_code=404, error_code="NOT_FOUND")
    return address


def check_payment_method(method, payment=None):
    payment = payment or PaymentSettings.load()
    enabled = {
        PaymentMethod.COD: payment.cod_enabled,
        PaymentMethod.BANK_TRANSFER: payment.bank_transfer_enabled,
    }
    if not enabled.get(method, False):
        raise business_error(
            "Ce moyen de paiement n'est pas disponible pour le moment.",
            "PAYMENT_METHOD_DISABLED",
            payment_method=method,
        )


def _apply_coupon(checkout, code):
    """Codes promo : Module 12. En attendant, tout code saisi est refuse."""
    if code:
        raise business_error("Ce code promo n'est pas valide.", "INVALID_COUPON", code=code)


def build_checkout(user, data):
    """Recalcule entierement un checkout (apercu et creation partagent ce calcul)."""
    lines = _cart_lines(user, data.get("item_ids"))
    address = _address(user, data["address_id"])
    mode = data.get("delivery_mode") or DeliveryMode.HOME
    subtotal = sum((line.line_total for line in lines), ZERO)
    quote = shipping_services.quote(address.wilaya, mode=mode, subtotal=subtotal)
    method = data.get("payment_method")
    if method:
        check_payment_method(method)
    stopdesk = data.get("stopdesk") if mode == DeliveryMode.STOPDESK else None
    checkout = Checkout(
        lines=lines,
        address=address,
        mode=mode,
        stopdesk=stopdesk or None,
        payment_method=method,
        quote=quote,
        subtotal=subtotal,
        currency=StoreSettings.load().currency,
    )
    _apply_coupon(checkout, (data.get("coupon_code") or "").strip())
    return checkout


# --- Creation -----------------------------------------------------------------------

def next_number(now=None):
    year = (now or timezone.now()).year
    OrderSequence.objects.get_or_create(year=year)
    sequence = OrderSequence.objects.select_for_update().get(year=year)
    sequence.last_value += 1
    sequence.save(update_fields=["last_value"])
    return f"CMD-{year}-{sequence.last_value:06d}"


def _shipping_snapshot(checkout):
    address = checkout.address
    return {
        "first_name": address.first_name,
        "last_name": address.last_name,
        "phone": address.phone,
        "country": address.country,
        "wilaya": {"code": address.wilaya_id, "name": address.wilaya.name},
        "commune": {"id": address.commune_id, "name": address.commune.name},
        "postcode": address.postcode,
        "street": address.street,
        "mode": checkout.mode,
        "mode_label": DeliveryMode(checkout.mode).label,
        "delivery_days": checkout.quote["delivery_days"],
        "stopdesk": checkout.stopdesk,
    }


def _reserve_stock(line):
    """Decremente le stock (verrouille) d'une ligne ; retourne `(deduit, precommande)`."""
    product = Product.objects.select_for_update().get(pk=line.product.pk)
    variant = (
        ProductVariant.objects.select_for_update().get(pk=line.variant.pk)
        if line.variant is not None else None
    )
    if product.status != Product.Status.PUBLISHED:
        raise business_error(
            f"« {product.name} » n'est plus disponible.", "PRODUCT_UNAVAILABLE",
            product_id=str(product.pk),
        )
    holder = variant if variant is not None else product
    stock = max(holder.stock, 0)
    quantity = line.quantity
    if quantity > stock and not product.allow_backorder:
        code = "OUT_OF_STOCK" if stock <= 0 else "INSUFFICIENT_STOCK"
        raise business_error(
            f"Stock insuffisant pour « {product.name} » : {stock} disponible(s).",
            code,
            product_id=str(product.pk),
            available=stock,
        )
    deducted = min(quantity, stock)
    previous_stock = product.stock
    holder.stock = F("stock") - deducted
    holder.sold_count = F("sold_count") + quantity
    holder.save(update_fields=["stock", "sold_count", "updated_at"])
    if variant is not None:
        Product.objects.filter(pk=product.pk).update(sold_count=F("sold_count") + quantity)
    product.refresh_from_db()
    catalog_services.sync_stock(product, previous_stock=previous_stock)
    return deducted, quantity > stock


def _release_stock(item):
    """Restitue au stock la quantite retiree a la commande (annulation)."""
    if item.product_id is None:
        return
    product = Product.objects.select_for_update().filter(pk=item.product_id).first()
    if product is None:
        return
    previous_stock = product.stock
    if item.variant_id:
        ProductVariant.objects.filter(pk=item.variant_id).update(
            stock=F("stock") + item.stock_deducted
        )
        ProductVariant.objects.filter(pk=item.variant_id, sold_count__gte=item.quantity).update(
            sold_count=F("sold_count") - item.quantity
        )
        Product.objects.filter(pk=product.pk, sold_count__gte=item.quantity).update(
            sold_count=F("sold_count") - item.quantity
        )
    else:
        Product.objects.filter(pk=product.pk).update(stock=F("stock") + item.stock_deducted)
        Product.objects.filter(pk=product.pk, sold_count__gte=item.quantity).update(
            sold_count=F("sold_count") - item.quantity
        )
    product.refresh_from_db()
    catalog_services.sync_stock(product, previous_stock=previous_stock)


def _item_image(line):
    """URL (relative au stockage) de la miniature, rendue absolue a la lecture."""
    image = line.product.main_image
    if not image:
        return ""
    return (image.thumbnail or image.image).url


def add_history(order, new_status, *, actor=None, note=""):
    return OrderStatusHistory.objects.create(
        order=order, status=new_status, note=note[:500],
        changed_by=actor if getattr(actor, "pk", None) else None,
    )


@transaction.atomic
def place_order(user, data, *, request=None):
    """Cree la commande (transaction) ; 422 si le stock a change entre-temps."""
    method = data["payment_method"]
    check_payment_method(method)
    # Verrou du panier : deux validations simultanees ne commandent pas deux fois.
    cart = cart_services.get_cart(user)
    Cart.objects.select_for_update().get(pk=cart.pk)
    checkout = build_checkout(user, data)

    now = timezone.now()
    address = checkout.address
    order = Order.objects.create(
        number=next_number(now),
        user=user,
        subtotal=checkout.subtotal,
        discount=checkout.discount,
        discount_label=checkout.discount_label,
        coupon_code=checkout.coupon_code,
        shipping_fee=checkout.shipping_fee,
        tax=checkout.tax,
        total=checkout.total,
        currency=checkout.currency,
        payment_method=method,
        payment_status=PaymentStatus.PENDING,
        shipping=_shipping_snapshot(checkout),
        wilaya_code=address.wilaya_id,
        customer_name=address.full_name,
        customer_phone=address.phone,
        delivery_mode=checkout.mode,
        notes=(data.get("notes") or "").strip(),
    )
    for line in checkout.lines:
        deducted, backorder = _reserve_stock(line)
        OrderItem.objects.create(
            order=order,
            product=line.product,
            variant=line.variant,
            product_name=line.product.name,
            product_slug=line.product.slug,
            category_name=line.product.category.name if line.product.category_id else "",
            image=_item_image(line),
            sku=(line.variant.sku if line.variant is not None and line.variant.sku else "")
            or (line.product.sku or ""),
            options=(line.variant.options or {}) if line.variant is not None else {},
            quantity=line.quantity,
            unit_price=line.unit_price,
            is_backorder=backorder,
            stock_deducted=deducted,
        )
    add_history(order, OrderStatus.RECEIVED, actor=user)
    CartItem.objects.filter(pk__in=[line.item.pk for line in checkout.lines]).delete()
    Cart.objects.filter(pk=cart.pk).update(updated_at=now)

    transaction.on_commit(lambda: _after_order_placed(order.pk))
    return order


def _after_order_placed(order_id):
    order = Order.objects.select_related("user").get(pk=order_id)
    notify_admins(
        AdminNotification.Kind.NEW_ORDER,
        f"Nouvelle commande {order.number}",
        body=f"{order.customer_name} · {order.total:.2f} {order.currency}",
        link=f"/orders/{order.pk}",
    )
    send_order_confirmation(order)


# --- Emails -------------------------------------------------------------------------

def _money(value, currency):
    return f"{value:.2f} {currency}"


def send_order_confirmation(order):
    payment = PaymentSettings.load()
    lines = [
        f"Bonjour {order.shipping.get('first_name', '')},",
        "",
        f"Merci pour votre commande {order.number} ({_money(order.total, order.currency)}).",
        "Notre équipe va vous appeler pour la confirmer.",
    ]
    if order.payment_method == PaymentMethod.BANK_TRANSFER:
        lines += [
            "",
            "Paiement par reçu : envoyez votre reçu de virement depuis l'application.",
            f"Validation manuelle sous {payment.receipt_validation_hours} h ouvrées.",
        ]
    lines += ["", "L'équipe Lajouzi"]
    return send_email(order.user.email, f"Commande {order.number} reçue", "\n".join(lines))


def send_receipt_result(receipt):
    order = receipt.order
    if receipt.status == PaymentReceipt.Status.APPROVED:
        subject = f"Paiement validé — {order.number}"
        body = "Votre reçu de paiement a été validé. Votre commande va être préparée."
    else:
        subject = f"Reçu refusé — {order.number}"
        body = (
            f"Votre reçu de paiement a été refusé : {receipt.rejection_reason}\n"
            "Vous pouvez envoyer un nouveau reçu depuis l'application."
        )
    return send_email(
        order.user.email, subject,
        f"Bonjour {order.shipping.get('first_name', '')},\n\n{body}\n\nL'équipe Lajouzi",
    )


# --- Machine a etats ----------------------------------------------------------------

def can_transition(order, new_status):
    return new_status in TRANSITIONS.get(order.status, set())


def _check_transition(order, new_status):
    if order.status == new_status:
        raise business_error(
            "La commande est déjà dans ce statut.", "INVALID_TRANSITION",
            status_code=status.HTTP_409_CONFLICT, current=order.status, target=new_status,
        )
    if not can_transition(order, new_status):
        raise business_error(
            f"Transition impossible : {order.get_status_display()} → "
            f"{OrderStatus(new_status).label}.",
            "INVALID_TRANSITION",
            current=order.status,
            target=new_status,
        )
    if (
        new_status == OrderStatus.PREPARING
        and order.payment_method == PaymentMethod.BANK_TRANSFER
        and order.payment_status not in (PaymentStatus.APPROVED, PaymentStatus.PAID)
    ):
        raise business_error(
            "Le reçu de paiement doit être approuvé avant la préparation.",
            "PAYMENT_NOT_VALIDATED",
        )


TIMESTAMP_FIELDS = {
    OrderStatus.CONFIRMED: "confirmed_at",
    OrderStatus.SHIPPED: "shipped_at",
    OrderStatus.DELIVERED: "delivered_at",
}


def _locked(order):
    return Order.objects.select_for_update().get(pk=order.pk)


@transaction.atomic
def change_status(order, new_status, *, actor=None, note="", request=None):
    order = _locked(order)
    _check_transition(order, new_status)
    previous = order.status
    order.status = new_status
    fields = ["status", "updated_at"]
    stamp = TIMESTAMP_FIELDS.get(new_status)
    if stamp:
        setattr(order, stamp, timezone.now())
        fields.append(stamp)
    # COD : paye a la livraison ; recu approuve : solde a la livraison.
    if new_status == OrderStatus.DELIVERED and order.payment_status in (
        PaymentStatus.PENDING, PaymentStatus.APPROVED
    ):
        order.payment_status = PaymentStatus.PAID
        fields.append("payment_status")
    order.save(update_fields=fields)
    add_history(order, new_status, actor=actor, note=note)
    if actor is not None and actor != order.user:
        log_admin_action(
            actor, f"order.status.{new_status}", target=order,
            changes={"status": [previous, new_status]}, request=request,
        )
    return order


@transaction.atomic
def cancel_order(order, *, reason, note="", actor=None, by_customer=False, request=None):
    order = _locked(order)
    allowed = CUSTOMER_CANCELLABLE if by_customer else ADMIN_CANCELLABLE
    if order.status == OrderStatus.CANCELLED:
        raise business_error(
            "La commande est déjà annulée.", "INVALID_TRANSITION",
            status_code=status.HTTP_409_CONFLICT, current=order.status,
        )
    if order.status not in allowed:
        raise business_error(
            "Cette commande ne peut plus être annulée.", "ORDER_NOT_CANCELLABLE",
            current=order.status,
        )
    previous = order.status
    for item in order.items.all():
        _release_stock(item)
    now = timezone.now()
    order.status = OrderStatus.CANCELLED
    order.cancel_reason = reason
    order.cancel_note = note[:500]
    order.cancelled_by = "customer" if by_customer else "admin"
    order.cancelled_at = now
    order.save(update_fields=[
        "status", "cancel_reason", "cancel_note", "cancelled_by", "cancelled_at", "updated_at",
    ])
    # Un recu en attente d'une commande annulee sort de la file de validation.
    order.receipts.filter(status=PaymentReceipt.Status.PENDING).update(
        status=PaymentReceipt.Status.REJECTED,
        rejection_reason="Commande annulée.",
        validated_at=now,
        updated_at=now,
    )
    label = CANCEL_REASONS.get(reason, "")
    history_note = " — ".join(part for part in (label, note) if part)
    add_history(order, OrderStatus.CANCELLED, actor=actor, note=history_note)
    if not by_customer:
        log_admin_action(
            actor, "order.cancel", target=order,
            changes={"status": [previous, OrderStatus.CANCELLED], "reason": note},
            request=request,
        )
    return order


# --- Recus de paiement --------------------------------------------------------------

def sniff_receipt(upload):
    """Type MIME d'apres la signature du fichier ; 400 si type / taille refuses."""
    from rest_framework.exceptions import ValidationError

    if upload.size > RECEIPT_MAX_SIZE:
        raise ValidationError({"file": ["Le fichier dépasse 5 Mo."]})
    head = upload.read(16)
    upload.seek(0)
    for signature, content_type in RECEIPT_SIGNATURES:
        if head.startswith(signature):
            return content_type
    if head[:4] == b"RIFF" and head[8:12] == b"WEBP":
        return "image/webp"
    raise ValidationError({"file": ["Formats acceptés : JPG, PNG, WebP ou PDF."]})


@transaction.atomic
def submit_receipt(order, upload):
    order = _locked(order)
    if order.payment_method != PaymentMethod.BANK_TRANSFER:
        raise business_error(
            "Cette commande est payable à la livraison.", "RECEIPT_NOT_ALLOWED"
        )
    if order.status in (OrderStatus.CANCELLED, OrderStatus.DELIVERED):
        raise business_error(
            "Cette commande n'attend plus de paiement.", "RECEIPT_NOT_ALLOWED",
            current=order.status,
        )
    if order.payment_status == PaymentStatus.RECEIPT_SUBMITTED:
        raise business_error(
            "Un reçu est déjà en cours de validation.", "RECEIPT_ALREADY_SUBMITTED",
            status_code=status.HTTP_409_CONFLICT,
        )
    if order.payment_status in (PaymentStatus.APPROVED, PaymentStatus.PAID):
        raise business_error(
            "Le paiement de cette commande est déjà validé.", "PAYMENT_ALREADY_VALIDATED"
        )
    content_type = sniff_receipt(upload)
    receipt = PaymentReceipt.objects.create(
        order=order,
        file=upload,
        content_type=content_type,
        original_name=(getattr(upload, "name", "") or "")[:200],
    )
    order.payment_status = PaymentStatus.RECEIPT_SUBMITTED
    order.save(update_fields=["payment_status", "updated_at"])
    transaction.on_commit(lambda: _notify_pending_receipts(order))
    return receipt


def pending_receipts():
    return PaymentReceipt.objects.filter(status=PaymentReceipt.Status.PENDING)


def _notify_pending_receipts(order):
    count = pending_receipts().count()
    notify_admins(
        AdminNotification.Kind.PENDING_RECEIPT,
        f"{count} reçu(s) en attente de validation",
        body=f"Nouveau reçu pour la commande {order.number}.",
        link="/validations",
    )


def _pending_receipt(receipt):
    receipt = PaymentReceipt.objects.select_for_update().select_related("order").get(
        pk=receipt.pk
    )
    if receipt.status != PaymentReceipt.Status.PENDING:
        raise business_error(
            "Ce reçu a déjà été traité.", "RECEIPT_ALREADY_PROCESSED",
            status_code=status.HTTP_409_CONFLICT, current=receipt.status,
        )
    return receipt


@transaction.atomic
def approve_receipt(receipt, *, actor, request=None):
    receipt = _pending_receipt(receipt)
    now = timezone.now()
    receipt.status = PaymentReceipt.Status.APPROVED
    receipt.validated_by, receipt.validated_at = actor, now
    receipt.save(update_fields=["status", "validated_by", "validated_at", "updated_at"])
    order = receipt.order
    order.payment_status = PaymentStatus.APPROVED
    order.save(update_fields=["payment_status", "updated_at"])
    log_admin_action(actor, "receipt.approve", target=order, request=request)
    transaction.on_commit(lambda: send_receipt_result(receipt))
    return receipt


@transaction.atomic
def reject_receipt(receipt, *, actor, reason, request=None):
    receipt = _pending_receipt(receipt)
    now = timezone.now()
    receipt.status = PaymentReceipt.Status.REJECTED
    receipt.rejection_reason = reason[:300]
    receipt.validated_by, receipt.validated_at = actor, now
    receipt.save(update_fields=[
        "status", "rejection_reason", "validated_by", "validated_at", "updated_at",
    ])
    order = receipt.order
    order.payment_status = PaymentStatus.REJECTED
    order.save(update_fields=["payment_status", "updated_at"])
    log_admin_action(
        actor, "receipt.reject", target=order, changes={"reason": reason}, request=request
    )
    # Notification push au client : Module 10 ; email des maintenant.
    transaction.on_commit(lambda: send_receipt_result(receipt))
    return receipt


def notify_overdue_receipts(now=None):
    """Alerte (une fois par recu) les recus en attente au-dela de `receipt_validation_hours`."""
    now = now or timezone.now()
    hours = PaymentSettings.load().receipt_validation_hours
    overdue = pending_receipts().filter(
        submitted_at__lt=now - timedelta(hours=hours), overdue_notified_at__isnull=True
    )
    count = overdue.count()
    if not count:
        return 0
    notify_admins(
        AdminNotification.Kind.PENDING_RECEIPT,
        f"{count} reçu(s) en attente depuis plus de {hours} h",
        body="Le délai de validation des reçus est dépassé.",
        link="/validations?tab=to_confirm",
    )
    overdue.update(overdue_notified_at=now)
    return count


# --- Expedition ---------------------------------------------------------------------

def _parcel_payload(order):
    ship = order.shipping
    stopdesk = ship.get("stopdesk") or {}
    is_stopdesk = order.delivery_mode == DeliveryMode.STOPDESK
    # Recu approuve : colis deja paye (montant a encaisser = 0).
    to_collect = ZERO if order.payment_method == PaymentMethod.BANK_TRANSFER else order.total
    products = ", ".join(f"{i.quantity}x {i.product_name}" for i in order.items.all())
    return {
        "order_id": order.number,
        "from_wilaya_name": settings.YALIDINE_FROM_WILAYA,
        "firstname": ship.get("first_name", ""),
        "familyname": ship.get("last_name", ""),
        "contact_phone": (ship.get("phone") or "").replace("+213", "0"),
        "address": ship.get("street", ""),
        "to_commune_name": (ship.get("commune") or {}).get("name", ""),
        "to_wilaya_name": (ship.get("wilaya") or {}).get("name", ""),
        "product_list": products[:250],
        "price": int(to_collect),
        "do_insurance": False,
        "declared_value": int(order.subtotal),
        "freeshipping": order.shipping_fee == ZERO,
        "is_stopdesk": is_stopdesk,
        "stopdesk_id": stopdesk.get("id") if is_stopdesk else None,
        "has_exchange": False,
    }


@transaction.atomic
def ship_order(order, *, actor, tracking_number="", request=None):
    """Passe la commande en `shipped` : colis Yalidine cree via l'API, ou numero saisi."""
    order = _locked(order)
    _check_transition(order, OrderStatus.SHIPPED)
    service = "yalidine"
    if not tracking_number:
        client = shipping_services.yalidine_client()
        if client is None:
            raise business_error(
                "Yalidine n'est pas connecté : saisissez le numéro de suivi manuellement.",
                "INTEGRATION_NOT_CONFIGURED",
            )
        try:
            parcel = client.create_parcel(_parcel_payload(order))
        except YalidineError as exc:
            logger.warning("Creation du colis Yalidine refusee (%s) : %s", order.number, exc)
            if exc.status is None or exc.is_auth_error or exc.status >= 500:
                raise shipping_services._carrier_error(exc) from exc
            raise business_error(
                f"Yalidine a refusé le colis : {exc}", "PARCEL_REJECTED"
            ) from exc
        tracking_number = parcel.get("tracking") or ""
    order.tracking_number = tracking_number[:64]
    order.delivery_service = service
    order.save(update_fields=["tracking_number", "delivery_service", "updated_at"])
    return change_status(
        order, OrderStatus.SHIPPED, actor=actor,
        note=f"Suivi {order.tracking_number}", request=request,
    )


# --- Lecture ------------------------------------------------------------------------

def timeline(order):
    """Etapes de la timeline : date de passage, ou `None` (« En attente »)."""
    reached = {}
    for entry in order.history.all():
        reached.setdefault(entry.status, entry.created_at)
    steps = [
        {"status": step, "label": OrderStatus(step).label, "at": reached.get(step),
         "done": step in reached}
        for step in TIMELINE
    ]
    if order.status == OrderStatus.CANCELLED:
        steps = [s for s in steps if s["done"]]
        steps.append({
            "status": OrderStatus.CANCELLED, "label": OrderStatus.CANCELLED.label,
            "at": reached.get(OrderStatus.CANCELLED), "done": True,
        })
    return steps


def customer_cancellable(order):
    return order.status in CUSTOMER_CANCELLABLE


def available_actions(order):
    """Actions proposees dans le detail admin (boutons du panneau Status)."""
    actions = [s for s in TRANSITIONS.get(order.status, set())]
    return {
        "confirm": OrderStatus.CONFIRMED in actions,
        "cancel": order.status in ADMIN_CANCELLABLE,
        "next_statuses": sorted(actions, key=list(TIMELINE).index),
        "can_ship": OrderStatus.SHIPPED in actions,
        "payment_blocked": (
            order.status == OrderStatus.CONFIRMED
            and order.payment_method == PaymentMethod.BANK_TRANSFER
            and order.payment_status not in (PaymentStatus.APPROVED, PaymentStatus.PAID)
        ),
    }
