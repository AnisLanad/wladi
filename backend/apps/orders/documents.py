"""Bon de commande PDF (« Export receipt » du detail admin)."""
from django.utils import timezone

from apps.backoffice.models import StoreSettings

from .pdf import MARGIN, PdfDocument


def _money(value, currency):
    return f"{value:,.2f} {currency}".replace(",", " ")


def order_pdf(order):
    store = StoreSettings.load()
    ship = order.shipping or {}
    doc = PdfDocument()
    doc.line(store.store_name, size=18, bold=True)
    contact = " · ".join(v for v in (store.contact_phone, store.contact_email) if v)
    if contact:
        doc.line(contact, size=9)
    doc.spacer(12)
    doc.line(f"Bon de commande {order.number}", size=14, bold=True)
    doc.line(f"Date : {timezone.localtime(order.created_at):%d/%m/%Y %H:%M}")
    doc.line(f"Statut : {order.get_status_display()}")
    doc.rule()

    doc.line("Client", size=11, bold=True)
    doc.line(f"{order.customer_name} — {order.customer_phone}")
    doc.line(order.user.email)
    wilaya = (ship.get("wilaya") or {}).get("name", "")
    commune = (ship.get("commune") or {}).get("name", "")
    doc.line(f"{ship.get('street', '')}, {commune}, {wilaya} {ship.get('postcode', '')}")
    mode = ship.get("mode_label", "")
    stopdesk = (ship.get("stopdesk") or {}).get("name")
    doc.line(f"Livraison : {mode}{f' — {stopdesk}' if stopdesk else ''} (Yalidine)")
    if order.tracking_number:
        doc.line(f"Suivi : {order.tracking_number}")
    doc.line(
        f"Paiement : {order.get_payment_method_display()} ({order.get_payment_status_display()})"
    )
    doc.rule()

    columns = (MARGIN, MARGIN + 270, MARGIN + 370, MARGIN + 420)
    doc.row(list(zip(columns, ("Produit", "Prix unitaire", "Qté", "Total"))), bold=True)
    for item in order.items.all():
        options = " / ".join(str(v) for v in (item.options or {}).values())
        name = item.product_name + (f" ({options})" if options else "")
        doc.row(list(zip(columns, (
            name[:48],
            _money(item.unit_price, order.currency),
            f"x{item.quantity}",
            _money(item.line_total, order.currency),
        ))))
    doc.rule()
    totals = [
        ("Sous-total", order.subtotal),
        ("Livraison", order.shipping_fee),
        ("Taxe", order.tax),
    ]
    if order.discount:
        totals.append((f"Remise {order.discount_label}".strip(), -order.discount))
    for label, value in totals:
        doc.row([(columns[2] - 60, label), (columns[3], _money(value, order.currency))])
    doc.row(
        [(columns[2] - 60, "Total"), (columns[3], _money(order.total, order.currency))],
        size=12, bold=True,
    )
    return doc.render()
