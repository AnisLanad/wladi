"""Dashboard du back-office et reporting (Module 13).

Definitions (cf. PROGRESS.md, Module 13) :
- **Chiffre d'affaires** (`revenue`) : total des commandes non annulees dont l'argent
  est acquis — livrees (paiement a la livraison) ou recu approuve / payees ;
- **Transactions** (`total_transactions`) : total et nombre de toutes les commandes
  non annulees passees sur la periode ;
- **Taux de confirmation** : commandes confirmees par telephone (`confirmed_at`, meme
  annulees ensuite) / commandes recues sur la periode ;
- les commandes sont rattachees a leur date de creation, dans le fuseau de la boutique.
"""
import logging
from dataclasses import dataclass
from datetime import date, datetime, time, timedelta
from decimal import Decimal
from zoneinfo import ZoneInfo, ZoneInfoNotFoundError

from django.contrib.auth import get_user_model
from django.db import IntegrityError, transaction
from django.db.models import Count, DecimalField, F, Max, Q, Sum, Value
from django.db.models.functions import Coalesce, TruncDate
from django.utils import timezone

from apps.backoffice.models import AdminNotification, StoreSettings
from apps.backoffice.services import admins, notify_admins
from apps.catalog import services as catalog_services
from apps.core.emails import send_email
from apps.orders.models import (
    Order,
    OrderItem,
    OrderStatus,
    PaymentReceipt,
    PaymentSettings,
    PaymentStatus,
    WorkflowSettings,
)
from apps.orders.serializers import admin_order_row
from apps.shipping.models import DeliveryMode, Wilaya

from .models import WeeklyReport

logger = logging.getLogger(__name__)
User = get_user_model()

ZERO = Decimal("0.00")
MONEY = DecimalField(max_digits=14, decimal_places=2)
RECENT_ORDERS = 6
OUT_OF_STOCK_NAMES = 5
TOP_PRODUCTS = 10
# Periodes predefinies du dashboard : nombre de jours glissants (aujourd'hui inclus).
PERIOD_DAYS = {"week": 7, "month": 30}
MAX_RANGE_DAYS = 366
# Le rapport de la semaine ecoulee part le lundi a partir de cette heure (fuseau boutique).
WEEKLY_REPORT_HOUR = 8

NOT_CANCELLED = ~Q(status=OrderStatus.CANCELLED)
REVENUE = NOT_CANCELLED & (
    Q(status=OrderStatus.DELIVERED)
    | Q(payment_status__in=(PaymentStatus.APPROVED, PaymentStatus.PAID))
)


def money(value):
    return f"{(value or ZERO):.2f}"


def store_tz():
    try:
        return ZoneInfo(StoreSettings.load().timezone or "Africa/Algiers")
    except (ZoneInfoNotFoundError, ValueError):
        return ZoneInfo("Africa/Algiers")


def _day_start(day, tz):
    return datetime.combine(day, time.min, tzinfo=tz)


@dataclass(frozen=True)
class Period:
    key: str
    first_day: date
    last_day: date
    start: datetime
    end: datetime  # exclusif
    previous_start: datetime
    previous_end: datetime

    @property
    def days(self):
        return (self.last_day - self.first_day).days + 1

    def as_dict(self):
        previous_first = self.first_day - timedelta(days=self.days)
        return {
            "key": self.key,
            "from": self.first_day.isoformat(),
            "to": self.last_day.isoformat(),
            "days": self.days,
            "previous_from": previous_first.isoformat(),
            "previous_to": (self.first_day - timedelta(days=1)).isoformat(),
        }


def resolve_period(key="week", date_from=None, date_to=None, now=None):
    """Periode des KPIs et periode precedente de meme duree.

    `week` / `month` : 7 / 30 derniers jours (aujourd'hui inclus, jusqu'a maintenant),
    compares a la meme fenetre decalee d'une periode (« From last week »).
    `custom` : jours `date_from`..`date_to` inclus, compares aux N jours precedents.
    """
    tz = store_tz()
    now = timezone.localtime(now or timezone.now(), tz)
    today = now.date()
    if key == "custom":
        first_day, last_day = date_from, date_to
        start = _day_start(first_day, tz)
        end = _day_start(last_day + timedelta(days=1), tz)
        if last_day >= today:
            end = min(end, now)
    else:
        days = PERIOD_DAYS.get(key, PERIOD_DAYS["week"])
        key = key if key in PERIOD_DAYS else "week"
        first_day, last_day = today - timedelta(days=days - 1), today
        start, end = _day_start(first_day, tz), now
    shift = timedelta(days=(last_day - first_day).days + 1)
    return Period(key, first_day, last_day, start, end, start - shift, end - shift)


def delta_percent(current, previous):
    """Variation en % (1 decimale) ; `None` si la periode precedente est a zero."""
    current, previous = Decimal(current or 0), Decimal(previous or 0)
    if previous == 0:
        return 0.0 if current == 0 else None
    return float(round((current - previous) / previous * 100, 1))


def rate(part, whole):
    return float(round(Decimal(part) / Decimal(whole) * 100, 1)) if whole else 0.0


def period_metrics(start, end):
    """Agregats des commandes creees dans [start, end[ (une seule requete)."""
    money_sum = lambda condition: Coalesce(  # noqa: E731
        Sum("total", filter=condition), Value(ZERO), output_field=MONEY
    )
    data = Order.objects.filter(created_at__gte=start, created_at__lt=end).aggregate(
        revenue=money_sum(REVENUE),
        transactions_amount=money_sum(NOT_CANCELLED),
        transactions_count=Count("pk", filter=NOT_CANCELLED),
        received=Count("pk"),
        confirmed=Count("pk", filter=Q(confirmed_at__isnull=False)),
        cancelled=Count("pk", filter=Q(status=OrderStatus.CANCELLED)),
        delivered=Count("pk", filter=Q(status=OrderStatus.DELIVERED)),
    )
    data["confirmation_rate"] = rate(data["confirmed"], data["received"])
    data["cancellation_rate"] = rate(data["cancelled"], data["received"])
    return data


def _orders_count(start, end):
    return Order.objects.filter(created_at__gte=start, created_at__lt=end).count()


# --- Dashboard (Overview) ------------------------------------------------------------

def _recent_order(order):
    row = admin_order_row(order)
    mode = order.delivery_mode or (order.shipping or {}).get("mode", "")
    row["delivery_mode_label"] = (order.shipping or {}).get("mode_label") or (
        DeliveryMode(mode).label if mode in DeliveryMode.values else ""
    )
    return row


def recent_orders(limit=RECENT_ORDERS):
    queryset = Order.objects.select_related("user").prefetch_related("items")
    return [_recent_order(order) for order in queryset.order_by("-created_at")[:limit]]


def pending_alerts(now=None):
    """Encart « Pending alerts » : appels en retard, recus a valider, ruptures."""
    now = now or timezone.now()
    deadline_hours = WorkflowSettings.load().confirmation_deadline_hours
    to_confirm = Order.objects.filter(status=OrderStatus.RECEIVED).aggregate(
        count=Count("pk"),
        overdue=Count("pk", filter=Q(created_at__lt=now - timedelta(hours=deadline_hours))),
    )
    receipt_hours = PaymentSettings.load().receipt_validation_hours
    receipts = PaymentReceipt.objects.filter(status=PaymentReceipt.Status.PENDING).aggregate(
        count=Count("pk"),
        overdue=Count("pk", filter=Q(submitted_at__lt=now - timedelta(hours=receipt_hours))),
    )
    stock = catalog_services.stock_alerts(limit=OUT_OF_STOCK_NAMES)
    return {
        "orders_to_confirm": {**to_confirm, "deadline_hours": deadline_hours},
        "receipts_pending": {**receipts, "deadline_hours": receipt_hours},
        "products_out_of_stock": {
            "count": stock["out_of_stock"]["count"],
            "products": stock["out_of_stock"]["products"],
        },
        "products_low_stock": {
            "count": stock["low_stock"]["count"],
            "threshold": stock["threshold"],
        },
    }


def dashboard(period, now=None):
    """Donnees de `GET /api/admin/dashboard`."""
    tz = store_tz()
    now = timezone.localtime(now or timezone.now(), tz)
    current = period_metrics(period.start, period.end)
    previous = period_metrics(period.previous_start, period.previous_end)
    today_start = _day_start(now.date(), tz)
    yesterday_start = today_start - timedelta(days=1)
    orders_today = _orders_count(today_start, now + timedelta(microseconds=1))
    orders_yesterday = _orders_count(yesterday_start, today_start)
    return {
        "period": period.as_dict(),
        "kpis": {
            "revenue": {
                "value": money(current["revenue"]),
                "previous": money(previous["revenue"]),
                "delta": delta_percent(current["revenue"], previous["revenue"]),
            },
            "orders_today": {
                "value": orders_today,
                "previous": orders_yesterday,
                "delta": delta_percent(orders_today, orders_yesterday),
            },
            "confirmation_rate": {
                "value": current["confirmation_rate"],
                "previous": previous["confirmation_rate"],
                # Variation en points de pourcentage (pas en % relatif).
                "delta": round(current["confirmation_rate"] - previous["confirmation_rate"], 1),
                "confirmed": current["confirmed"],
                "received": current["received"],
            },
            "total_transactions": {
                "value": money(current["transactions_amount"]),
                "count": current["transactions_count"],
                "previous": money(previous["transactions_amount"]),
                "delta": delta_percent(
                    current["transactions_amount"], previous["transactions_amount"]
                ),
            },
        },
        "currency": StoreSettings.load().currency,
        "recent_orders": recent_orders(),
        "pending_alerts": pending_alerts(now),
    }


# --- Statistiques (GET /api/admin/stats) --------------------------------------------

def default_range(now=None, days=30):
    today = timezone.localtime(now or timezone.now(), store_tz()).date()
    return today - timedelta(days=days - 1), today


def stats(first_day, last_day, *, top=TOP_PRODUCTS):
    tz = store_tz()
    start = _day_start(first_day, tz)
    end = _day_start(last_day + timedelta(days=1), tz)
    orders = Order.objects.filter(created_at__gte=start, created_at__lt=end)

    per_day = {
        row["day"]: row
        for row in orders.annotate(day=TruncDate("created_at", tzinfo=tz))
        .values("day")
        .annotate(
            orders=Count("pk"),
            revenue=Coalesce(Sum("total", filter=REVENUE), Value(ZERO), output_field=MONEY),
            transactions=Coalesce(
                Sum("total", filter=NOT_CANCELLED), Value(ZERO), output_field=MONEY
            ),
        )
    }
    revenue_by_day = []
    day = first_day
    while day <= last_day:
        row = per_day.get(day, {})
        revenue_by_day.append({
            "date": day.isoformat(),
            "revenue": money(row.get("revenue")),
            "transactions": money(row.get("transactions")),
            "orders": row.get("orders", 0),
        })
        day += timedelta(days=1)

    status_counts = dict(orders.values_list("status").annotate(n=Count("pk")))
    orders_by_status = [
        {"status": value, "label": label, "count": status_counts.get(value, 0)}
        for value, label in OrderStatus.choices
    ]

    top_products = [
        {
            "product_id": str(row["product_id"]) if row["product_id"] else None,
            "name": row["name"],
            "quantity": row["sold"],
            "revenue": money(row["amount"]),
            "orders": row["orders"],
        }
        for row in OrderItem.objects.filter(
            order__created_at__gte=start, order__created_at__lt=end
        )
        .exclude(order__status=OrderStatus.CANCELLED)
        .values("product_id")
        .annotate(
            name=Max("product_name"),
            # Noms distincts des champs `quantity` / `unit_price` (sinon F() cible l'agregat).
            sold=Sum("quantity"),
            amount=Sum(F("quantity") * F("unit_price"), output_field=MONEY),
            orders=Count("order", distinct=True),
        )
        .order_by("-sold", "-amount")[:top]
    ]

    wilaya_names = dict(Wilaya.objects.values_list("code", "name"))
    sales_by_wilaya = [
        {
            "wilaya_code": row["wilaya_code"],
            "wilaya": wilaya_names.get(row["wilaya_code"], ""),
            "orders": row["orders"],
            "revenue": money(row["revenue"]),
        }
        for row in orders.filter(NOT_CANCELLED)
        .values("wilaya_code")
        .annotate(
            orders=Count("pk"),
            revenue=Coalesce(Sum("total"), Value(ZERO), output_field=MONEY),
        )
        .order_by("-revenue", "wilaya_code")
    ]

    metrics = period_metrics(start, end)
    new_customers = User.objects.filter(
        role=User.Role.CUSTOMER, is_staff=False, created_at__gte=start, created_at__lt=end
    ).count()
    return {
        "range": {"from": first_day.isoformat(), "to": last_day.isoformat()},
        "totals": {
            "revenue": money(metrics["revenue"]),
            "transactions": money(metrics["transactions_amount"]),
            "orders": metrics["received"],
            "delivered": metrics["delivered"],
            "cancelled": metrics["cancelled"],
            "average_order_value": money(
                metrics["transactions_amount"] / metrics["transactions_count"]
                if metrics["transactions_count"] else ZERO
            ),
        },
        "revenue_by_day": revenue_by_day,
        "orders_by_status": orders_by_status,
        "top_products": top_products,
        "new_customers": new_customers,
        "confirmation_rate": metrics["confirmation_rate"],
        "cancellation_rate": metrics["cancellation_rate"],
        "sales_by_wilaya": sales_by_wilaya,
        "currency": StoreSettings.load().currency,
    }


# --- Rapport hebdomadaire (commande `send_weekly_report`) ---------------------------

def last_complete_week(now=None):
    """Lundi de la derniere semaine complete (lundi -> dimanche, fuseau boutique)."""
    today = timezone.localtime(now or timezone.now(), store_tz()).date()
    return today - timedelta(days=today.weekday() + 7)


def weekly_report_recipients():
    return admins().exclude(admin_preferences__notify_weekly_reports=False).exclude(email="")


def weekly_report_body(data, store_name):
    totals = data["totals"]
    currency = data["currency"]
    lines = [
        f"Rapport hebdomadaire {store_name} — semaine du {data['range']['from']} "
        f"au {data['range']['to']}",
        "",
        f"Chiffre d'affaires : {totals['revenue']} {currency} "
        f"({_signed(data['revenue_delta'])} vs semaine précédente)",
        f"Transactions : {totals['transactions']} {currency} — {totals['orders']} commande(s), "
        f"panier moyen {totals['average_order_value']} {currency}",
        f"Taux de confirmation : {data['confirmation_rate']} % · "
        f"Taux d'annulation : {data['cancellation_rate']} %",
        f"Commandes livrées : {totals['delivered']} · annulées : {totals['cancelled']}",
        f"Nouveaux clients : {data['new_customers']}",
        "",
        "Meilleures ventes :",
    ]
    lines += [
        f"  {i}. {p['name']} — {p['quantity']} vendu(s), {p['revenue']} {currency}"
        for i, p in enumerate(data["top_products"][:5], start=1)
    ] or ["  (aucune vente)"]
    lines += ["", "Ventes par wilaya :"]
    lines += [
        f"  - {w['wilaya'] or w['wilaya_code'] or '—'} : {w['orders']} commande(s), "
        f"{w['revenue']} {currency}"
        for w in data["sales_by_wilaya"][:5]
    ] or ["  (aucune vente)"]
    alerts = data["pending_alerts"]
    lines += [
        "",
        "À traiter :",
        f"  - {alerts['orders_to_confirm']['count']} commande(s) à confirmer "
        f"(dont {alerts['orders_to_confirm']['overdue']} en retard)",
        f"  - {alerts['receipts_pending']['count']} reçu(s) à valider",
        f"  - {alerts['products_out_of_stock']['count']} produit(s) en rupture de stock",
        "",
        "Vous recevez cet email car « Rapports hebdomadaires » est activé dans votre profil "
        "administrateur.",
    ]
    return "\n".join(lines)


def _signed(delta):
    if delta is None:
        return "n/a"
    return f"{'+' if delta >= 0 else ''}{delta} %"


def build_weekly_report(week_start, now=None):
    week_end = week_start + timedelta(days=6)
    data = stats(week_start, week_end, top=5)
    previous = stats(week_start - timedelta(days=7), week_start - timedelta(days=1), top=0)
    data["revenue_delta"] = delta_percent(
        Decimal(data["totals"]["revenue"]), Decimal(previous["totals"]["revenue"])
    )
    data["pending_alerts"] = pending_alerts(now)
    data.pop("revenue_by_day", None)
    return data


def send_weekly_report(now=None, *, week_start=None, force=False):
    """Envoie le rapport de la derniere semaine complete s'il n'est pas deja parti.

    Sans `force`, n'envoie rien avant lundi `WEEKLY_REPORT_HOUR` h (fuseau boutique).
    Retourne le `WeeklyReport` cree, ou `None` (deja envoye / trop tot).
    """
    tz = store_tz()
    now = timezone.localtime(now or timezone.now(), tz)
    week_start = week_start or last_complete_week(now)
    if not force:
        if now.weekday() == 0 and now.hour < WEEKLY_REPORT_HOUR:
            return None
        if WeeklyReport.objects.filter(week_start=week_start).exists():
            return None
    data = build_weekly_report(week_start, now)
    values = {"week_end": week_start + timedelta(days=6), "data": data}
    if force:
        report, _ = WeeklyReport.objects.update_or_create(week_start=week_start, defaults=values)
    else:
        try:
            with transaction.atomic():
                report = WeeklyReport.objects.create(week_start=week_start, **values)
        except IntegrityError:  # envoi concurrent : deja pris en charge
            return None

    store_name = StoreSettings.load().store_name
    subject = f"{store_name} — rapport hebdomadaire du {week_start:%d/%m/%Y}"
    body = weekly_report_body(data, store_name)
    sent = sum(send_email(user.email, subject, body) for user in weekly_report_recipients())
    report.recipients = sent
    report.save(update_fields=["recipients"])
    notify_admins(
        AdminNotification.Kind.WEEKLY_REPORT,
        f"Rapport de la semaine du {week_start:%d/%m}",
        body=(
            f"CA {data['totals']['revenue']} {data['currency']} · "
            f"{data['totals']['orders']} commande(s) · confirmation {data['confirmation_rate']} %"
        ),
        link=(
            f"/dashboard?period=custom&from={week_start.isoformat()}"
            f"&to={(week_start + timedelta(days=6)).isoformat()}"
        ),
    )
    logger.info("Rapport hebdomadaire %s envoye a %s admin(s)", week_start, sent)
    return report
