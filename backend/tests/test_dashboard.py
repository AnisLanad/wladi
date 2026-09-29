"""Tests du Module 13 — dashboard, statistiques, rapport hebdomadaire, journal d'audit."""
import uuid
from datetime import date, datetime, timedelta
from decimal import Decimal
from zoneinfo import ZoneInfo

import pytest
from django.core import mail
from django.core.management import call_command
from django.core.management.base import CommandError
from django.utils import timezone

from apps.backoffice.models import AdminNotification, AdminPreferences, AuditLog
from apps.dashboard import services
from apps.dashboard.models import WeeklyReport
from apps.orders.models import (
    Order,
    OrderItem,
    PaymentReceipt,
    PaymentSettings,
    WorkflowSettings,
)
from apps.shipping.models import Wilaya
from tests.test_catalog import make_product

ALGIERS = ZoneInfo("Africa/Algiers")
DASH = "/api/admin/dashboard"
STATS = "/api/admin/stats"


@pytest.fixture
def customer(django_user_model):
    return django_user_model.objects.create_user(
        email="cust@example.com", password="motdepasse123", first_name="Sara", last_name="B",
        is_verified=True,
    )


def mk_order(user, total="1000.00", *, status="received", payment_status="pending",
             days_ago=0, hours_ago=0, confirmed=False, wilaya=16, method="cod",
             mode="home", items=()):
    order = Order.objects.create(
        number=f"T{uuid.uuid4().hex[:10]}", user=user, status=status,
        payment_status=payment_status, payment_method=method, total=Decimal(total),
        subtotal=Decimal(total), wilaya_code=wilaya, customer_name="Sara B",
        customer_phone="0555000000", delivery_mode=mode,
        shipping={"wilaya": {"code": wilaya, "name": "Alger"}},
        confirmed_at=timezone.now() if confirmed else None,
    )
    if days_ago or hours_ago:
        Order.objects.filter(pk=order.pk).update(
            created_at=timezone.now() - timedelta(days=days_ago, hours=hours_ago)
        )
    for name, product, qty, price in items:
        OrderItem.objects.create(
            order=order, product=product, product_name=name, quantity=qty,
            unit_price=Decimal(price),
        )
    order.refresh_from_db()
    return order


def today_algiers():
    return timezone.localtime(timezone.now(), ALGIERS).date()


def get(client, url, **params):
    return client.get(url, params)


# --- Auth / validation -------------------------------------------------------------


@pytest.mark.django_db
@pytest.mark.parametrize("url", [DASH, STATS, "/api/admin/audit-logs/filters"])
def test_dashboard_routes_auth(api_client, auth_client, admin_client, url):
    assert api_client.get(url).status_code == 401
    assert auth_client.get(url).status_code == 403
    assert admin_client.get(url).status_code == 200


@pytest.mark.django_db
def test_dashboard_default_is_week(admin_client):
    body = admin_client.get(DASH).json()
    assert body["period"]["key"] == "week" and body["period"]["days"] == 7
    assert set(body["kpis"]) == {
        "revenue", "orders_today", "confirmation_rate", "total_transactions"
    }


@pytest.mark.django_db
def test_dashboard_month_period(admin_client):
    body = get(admin_client, DASH, period="month").json()
    assert body["period"]["key"] == "month" and body["period"]["days"] == 30


@pytest.mark.django_db
def test_dashboard_custom_ok(admin_client):
    body = get(admin_client, DASH, period="custom", **{"from": "2026-01-01", "to": "2026-01-10"})
    assert body.status_code == 200
    data = body.json()["period"]
    assert data["days"] == 10 and data["previous_from"] == "2025-12-22"
    assert data["previous_to"] == "2025-12-31"


@pytest.mark.django_db
def test_dashboard_custom_missing_dates(admin_client):
    r = get(admin_client, DASH, period="custom")
    assert r.status_code == 400
    error = r.json()["error"]
    assert error["code"] == "VALIDATION_ERROR"
    assert "from" in error["details"] and "to" in error["details"]


@pytest.mark.django_db
def test_dashboard_custom_inverted_and_too_long(admin_client):
    r = get(admin_client, DASH, period="custom", **{"from": "2026-02-10", "to": "2026-02-01"})
    assert r.status_code == 400 and r.json()["error"]["code"] == "VALIDATION_ERROR"
    r = get(admin_client, DASH, period="custom", **{"from": "2025-01-01", "to": "2026-03-01"})
    assert r.status_code == 400
    # 366 jours exactement : accepte
    r = get(admin_client, DASH, period="custom", **{"from": "2025-01-01", "to": "2026-01-01"})
    assert r.status_code == 200


@pytest.mark.django_db
def test_dashboard_invalid_period_and_date(admin_client):
    assert get(admin_client, DASH, period="year").status_code == 400
    r = get(admin_client, DASH, period="custom", **{"from": "pas-une-date", "to": "2026-01-01"})
    assert r.status_code == 400
    assert "from" in r.json()["error"]["details"]


# --- KPIs ---------------------------------------------------------------------------


@pytest.mark.django_db
def test_kpis_empty(admin_client):
    k = admin_client.get(DASH).json()["kpis"]
    assert k["revenue"] == {"value": "0.00", "previous": "0.00", "delta": 0.0}
    assert k["orders_today"]["value"] == 0 and k["orders_today"]["delta"] == 0.0
    assert k["confirmation_rate"]["value"] == 0.0
    assert k["total_transactions"]["count"] == 0


@pytest.mark.django_db
def test_revenue_rules(admin_client, customer):
    mk_order(customer, "1000.00", status="delivered")                         # compte
    mk_order(customer, "500.00", status="preparing", payment_status="approved")  # compte
    mk_order(customer, "200.00", status="received", payment_status="paid")       # compte
    mk_order(customer, "300.00", status="received")                          # COD non livree
    mk_order(customer, "9000.00", status="cancelled", payment_status="approved")  # annulee
    k = admin_client.get(DASH).json()["kpis"]
    assert k["revenue"]["value"] == "1700.00"
    # transactions = toutes les non annulees
    assert k["total_transactions"]["value"] == "2000.00"
    assert k["total_transactions"]["count"] == 4


@pytest.mark.django_db
def test_delta_vs_previous_window(admin_client, customer):
    mk_order(customer, "1500.00", status="delivered")
    mk_order(customer, "1000.00", status="delivered", days_ago=8)  # fenetre precedente
    k = admin_client.get(DASH).json()["kpis"]
    assert k["revenue"]["previous"] == "1000.00"
    assert k["revenue"]["delta"] == 50.0
    # hors des deux fenetres : ignore
    mk_order(customer, "7777.00", status="delivered", days_ago=20)
    k = admin_client.get(DASH).json()["kpis"]
    assert k["revenue"]["value"] == "1500.00" and k["revenue"]["previous"] == "1000.00"


@pytest.mark.django_db
def test_delta_null_when_previous_zero(admin_client, customer):
    mk_order(customer, "1500.00", status="delivered")
    k = admin_client.get(DASH).json()["kpis"]
    assert k["revenue"]["delta"] is None
    assert k["total_transactions"]["delta"] is None
    assert k["orders_today"]["delta"] is None  # 1 aujourd'hui, 0 hier


@pytest.mark.django_db
def test_delta_negative(admin_client, customer):
    mk_order(customer, "500.00", status="delivered")
    mk_order(customer, "1000.00", status="delivered", days_ago=8)
    assert admin_client.get(DASH).json()["kpis"]["revenue"]["delta"] == -50.0


@pytest.mark.django_db
def test_orders_today_vs_yesterday(admin_client, customer):
    for _ in range(3):
        mk_order(customer)
    for _ in range(2):
        mk_order(customer, days_ago=1)
    mk_order(customer, days_ago=3)  # ni aujourd'hui ni hier
    k = admin_client.get(DASH).json()["kpis"]["orders_today"]
    assert k["value"] == 3 and k["previous"] == 2 and k["delta"] == 50.0


@pytest.mark.django_db
def test_confirmation_rate_and_points_delta(admin_client, customer):
    # periode courante : 1 confirmee / 3 recues = 33.3 %
    mk_order(customer, confirmed=True)
    mk_order(customer)
    mk_order(customer)
    # precedente : 1 / 2 = 50 %
    mk_order(customer, days_ago=8, confirmed=True)
    mk_order(customer, days_ago=8)
    k = admin_client.get(DASH).json()["kpis"]["confirmation_rate"]
    assert k["value"] == 33.3 and k["previous"] == 50.0
    assert k["delta"] == -16.7
    assert k["confirmed"] == 1 and k["received"] == 3


@pytest.mark.django_db
def test_confirmation_rate_counts_cancelled_confirmed(admin_client, customer):
    mk_order(customer, status="cancelled", confirmed=True)
    k = admin_client.get(DASH).json()["kpis"]["confirmation_rate"]
    assert k["value"] == 100.0


@pytest.mark.django_db
def test_custom_period_compares_with_previous_days(admin_client, customer):
    today = today_algiers()
    first = today - timedelta(days=9)
    last = today - timedelta(days=5)
    mk_order(customer, "1000.00", status="delivered", days_ago=7)   # dans la plage
    mk_order(customer, "500.00", status="delivered", days_ago=12)   # 5 jours precedents
    r = get(admin_client, DASH, period="custom", **{"from": first.isoformat(), "to": last.isoformat()})
    k = r.json()["kpis"]["revenue"]
    assert k["value"] == "1000.00" and k["previous"] == "500.00" and k["delta"] == 100.0


# --- Commandes recentes / alertes ----------------------------------------------------


@pytest.mark.django_db
def test_recent_orders_limit_order_and_label(admin_client, customer):
    created = [mk_order(customer, hours_ago=i, mode="stopdesk" if i == 0 else "home")
               for i in range(8)]
    rows = admin_client.get(DASH).json()["recent_orders"]
    assert len(rows) == 6
    assert [r["number"] for r in rows] == [o.number for o in created[:6]]
    assert rows[0]["delivery_mode_label"] and rows[1]["delivery_mode_label"]
    assert rows[0]["delivery_mode_label"] != rows[1]["delivery_mode_label"]
    assert rows[0]["wilaya"] == "Alger"


@pytest.mark.django_db
def test_recent_orders_uses_snapshot_mode_label(admin_client, customer):
    order = mk_order(customer)
    Order.objects.filter(pk=order.pk).update(
        shipping={"wilaya": {"name": "Alger"}, "mode_label": "Point relais"}
    )
    assert admin_client.get(DASH).json()["recent_orders"][0]["delivery_mode_label"] == "Point relais"


@pytest.mark.django_db
def test_pending_alerts_orders_to_confirm(admin_client, customer):
    WorkflowSettings.load()
    WorkflowSettings.objects.update(confirmation_deadline_hours=24)
    mk_order(customer, hours_ago=30)
    mk_order(customer, hours_ago=2)
    mk_order(customer, status="confirmed", hours_ago=50)
    alerts = admin_client.get(DASH).json()["pending_alerts"]
    assert alerts["orders_to_confirm"]["count"] == 2
    assert alerts["orders_to_confirm"]["overdue"] == 1
    assert alerts["orders_to_confirm"]["deadline_hours"] == 24


@pytest.mark.django_db
def test_pending_alerts_deadline_setting_changes_overdue(admin_client, customer):
    WorkflowSettings.load()
    WorkflowSettings.objects.update(confirmation_deadline_hours=1)
    mk_order(customer, hours_ago=2)
    alerts = admin_client.get(DASH).json()["pending_alerts"]
    assert alerts["orders_to_confirm"]["overdue"] == 1


def _receipt(order, *, hours_ago=0, status=PaymentReceipt.Status.PENDING):
    receipt = PaymentReceipt.objects.create(order=order, file="r.png", status=status)
    PaymentReceipt.objects.filter(pk=receipt.pk).update(
        submitted_at=timezone.now() - timedelta(hours=hours_ago)
    )
    return receipt


@pytest.mark.django_db
def test_pending_alerts_receipts(admin_client, customer):
    PaymentSettings.load()
    PaymentSettings.objects.update(receipt_validation_hours=24)
    def order():
        return mk_order(customer, method="bank_transfer")

    _receipt(order(), hours_ago=30)
    _receipt(order(), hours_ago=1)
    _receipt(order(), hours_ago=90, status=PaymentReceipt.Status.APPROVED)
    r = admin_client.get(DASH).json()["pending_alerts"]["receipts_pending"]
    assert r["count"] == 2 and r["overdue"] == 1 and r["deadline_hours"] == 24


@pytest.mark.django_db
def test_pending_alerts_stock(admin_client):
    make_product("Rupture A", stock=0)
    make_product("Rupture B", stock=0)
    make_product("Presque", stock=1)
    make_product("Bien", stock=100)
    alerts = admin_client.get(DASH).json()["pending_alerts"]
    out = alerts["products_out_of_stock"]
    assert out["count"] == 2
    assert {p["name"] for p in out["products"]} == {"Rupture A", "Rupture B"}
    assert alerts["products_low_stock"]["count"] >= 1
    assert "threshold" in alerts["products_low_stock"]


@pytest.mark.django_db
def test_pending_alerts_all_zero(admin_client):
    a = admin_client.get(DASH).json()["pending_alerts"]
    assert a["orders_to_confirm"]["count"] == 0 and a["receipts_pending"]["count"] == 0
    assert a["products_out_of_stock"]["count"] == 0 and a["products_out_of_stock"]["products"] == []


# --- Stats ---------------------------------------------------------------------------


@pytest.mark.django_db
def test_stats_default_30_days(admin_client, customer):
    body = admin_client.get(STATS).json()
    assert len(body["revenue_by_day"]) == 30
    assert body["range"]["to"] == today_algiers().isoformat()
    assert all(d["revenue"] == "0.00" and d["orders"] == 0 for d in body["revenue_by_day"])
    assert len(body["orders_by_status"]) == 7


@pytest.mark.django_db
def test_stats_fills_empty_days_and_sums(admin_client, customer):
    mk_order(customer, "1000.00", status="delivered", days_ago=2)
    mk_order(customer, "400.00", days_ago=2)
    d = (today_algiers() - timedelta(days=2)).isoformat()
    body = get(admin_client, STATS, **{"from": (today_algiers() - timedelta(days=4)).isoformat(),
                                        "to": today_algiers().isoformat()}).json()
    days = {row["date"]: row for row in body["revenue_by_day"]}
    assert len(days) == 5
    assert days[d]["revenue"] == "1000.00" and days[d]["transactions"] == "1400.00"
    assert days[d]["orders"] == 2
    empty = [r for k, r in days.items() if k != d]
    assert all(r["revenue"] == "0.00" and r["orders"] == 0 for r in empty)
    assert body["totals"]["revenue"] == "1000.00"
    assert body["totals"]["orders"] == 2 and body["totals"]["delivered"] == 1
    assert body["totals"]["average_order_value"] == "700.00"


@pytest.mark.django_db
def test_stats_orders_by_status_and_cancellation_rate(admin_client, customer):
    mk_order(customer)
    mk_order(customer, status="delivered")
    mk_order(customer, status="cancelled")
    mk_order(customer, status="cancelled")
    body = admin_client.get(STATS).json()
    counts = {s["status"]: s["count"] for s in body["orders_by_status"]}
    assert counts["received"] == 1 and counts["delivered"] == 1 and counts["cancelled"] == 2
    assert body["cancellation_rate"] == 50.0
    assert body["totals"]["cancelled"] == 2


@pytest.mark.django_db
def test_stats_top_products_aggregate(admin_client, customer):
    p1 = make_product("Tee", price="1000.00")
    p2 = make_product("Cap", price="500.00")
    mk_order(customer, items=[("Tee", p1, 2, "1000.00"), ("Cap", p2, 1, "500.00")])
    mk_order(customer, items=[("Tee", p1, 3, "1000.00")])
    mk_order(customer, status="cancelled", items=[("Cap", p2, 50, "500.00")])
    top = admin_client.get(STATS).json()["top_products"]
    assert [t["name"] for t in top] == ["Tee", "Cap"]
    assert top[0]["quantity"] == 5 and top[0]["revenue"] == "5000.00" and top[0]["orders"] == 2
    assert top[1]["quantity"] == 1 and top[1]["revenue"] == "500.00"
    assert top[0]["product_id"] == str(p1.pk)


@pytest.mark.django_db
def test_stats_top_products_limited_to_10(admin_client, customer):
    for i in range(12):
        product = make_product(f"P{i}")
        mk_order(customer, items=[(f"P{i}", product, i + 1, "10.00")])
    assert len(admin_client.get(STATS).json()["top_products"]) == 10


@pytest.mark.django_db
def test_stats_sales_by_wilaya(admin_client, customer):
    Wilaya.objects.get_or_create(code=16, defaults={"name": "Alger"})
    Wilaya.objects.get_or_create(code=31, defaults={"name": "Oran"})
    mk_order(customer, "1000.00", wilaya=16)
    mk_order(customer, "2000.00", wilaya=31)
    mk_order(customer, "500.00", wilaya=31)
    mk_order(customer, "9999.00", wilaya=16, status="cancelled")
    rows = admin_client.get(STATS).json()["sales_by_wilaya"]
    assert [r["wilaya_code"] for r in rows] == [31, 16]
    assert rows[0]["orders"] == 2 and rows[0]["revenue"] == "2500.00"
    assert rows[0]["wilaya"] == "Oran"


@pytest.mark.django_db
def test_stats_new_customers_excludes_admins(admin_client, customer, django_user_model):
    django_user_model.objects.create_user(email="other@example.com", password="x")
    django_user_model.objects.create_superuser(email="root@example.com", password="x")
    old = django_user_model.objects.create_user(email="old@example.com", password="x")
    django_user_model.objects.filter(pk=old.pk).update(
        created_at=timezone.now() - timedelta(days=90)
    )
    # customer + other ; l'admin_client (is_staff) et le superuser sont exclus
    assert admin_client.get(STATS).json()["new_customers"] == 2


@pytest.mark.django_db
def test_stats_date_validation(admin_client):
    assert get(admin_client, STATS, **{"from": "2026-02-10", "to": "2026-02-01"}).status_code == 400
    assert get(admin_client, STATS, **{"from": "2024-01-01", "to": "2026-01-01"}).status_code == 400
    assert get(admin_client, STATS, **{"from": "abc"}).status_code == 400
    r = get(admin_client, STATS, **{"from": "2026-03-01"})
    assert r.status_code == 200 and len(r.json()["revenue_by_day"]) == 30


@pytest.mark.django_db
def test_stats_only_to_gives_30_days_ending_there(admin_client):
    body = get(admin_client, STATS, to="2026-03-30").json()
    assert body["range"] == {"from": "2026-03-01", "to": "2026-03-30"}


# --- Rapport hebdomadaire ------------------------------------------------------------


def algiers(y, m, d, h=9):
    return datetime(y, m, d, h, 0, tzinfo=ALGIERS)


# 2026-09-28 est un lundi.
MONDAY = (2026, 9, 28)


@pytest.mark.django_db
def test_weekly_report_not_sent_monday_before_8(admin_client):
    assert services.send_weekly_report(now=algiers(*MONDAY, h=7)) is None
    assert WeeklyReport.objects.count() == 0 and mail.outbox == []


@pytest.mark.django_db
def test_weekly_report_sent_once_per_week(admin_client, customer):
    report = services.send_weekly_report(now=algiers(*MONDAY, h=8))
    assert report is not None
    assert report.week_start == date(2026, 9, 21) and report.week_end == date(2026, 9, 27)
    assert report.recipients == 1 and len(mail.outbox) == 1
    assert services.send_weekly_report(now=algiers(*MONDAY, h=12)) is None
    assert services.send_weekly_report(now=algiers(2026, 9, 30)) is None
    assert WeeklyReport.objects.count() == 1 and len(mail.outbox) == 1


@pytest.mark.django_db
def test_weekly_report_midweek_sends_previous_full_week(admin_client):
    report = services.send_weekly_report(now=algiers(2026, 9, 30))
    assert report.week_start == date(2026, 9, 21)
    # dimanche : la semaine complete precedente est encore celle du 21
    other = services.last_complete_week(algiers(2026, 10, 4))
    assert other == date(2026, 9, 21)
    assert services.last_complete_week(algiers(2026, 10, 5)) == date(2026, 9, 28)


@pytest.mark.django_db
def test_weekly_report_force_resends(admin_client):
    services.send_weekly_report(now=algiers(*MONDAY))
    again = services.send_weekly_report(now=algiers(*MONDAY), force=True)
    assert again is not None and again.recipients == 1
    assert len(mail.outbox) == 2 and WeeklyReport.objects.count() == 1
    # force fonctionne aussi avant 8 h
    assert services.send_weekly_report(now=algiers(*MONDAY, h=6), force=True) is not None


@pytest.mark.django_db
def test_weekly_report_recipients_filter(admin_client, django_user_model):
    opted_out = django_user_model.objects.create_user(
        email="noreport@example.com", password="x", is_staff=True
    )
    AdminPreferences.objects.create(user=opted_out, notify_weekly_reports=False)
    django_user_model.objects.create_user(
        email="inactive@example.com", password="x", is_staff=True, is_active=False
    )
    django_user_model.objects.create_user(email="client@example.com", password="x")
    with_prefs = django_user_model.objects.create_user(
        email="yes@example.com", password="x", is_staff=True
    )
    AdminPreferences.objects.create(user=with_prefs, notify_weekly_reports=True)
    report = services.send_weekly_report(now=algiers(*MONDAY))
    recipients = {m.to[0] for m in mail.outbox}
    assert recipients == {"admin-tester@example.com", "yes@example.com"}
    assert report.recipients == 2


@pytest.mark.django_db
def test_weekly_report_creates_bell_notification(admin_client):
    services.send_weekly_report(now=algiers(*MONDAY))
    notif = AdminNotification.objects.get(kind=AdminNotification.Kind.WEEKLY_REPORT)
    assert notif.recipient == admin_client.user
    assert "from=2026-09-21" in notif.link and "to=2026-09-27" in notif.link


@pytest.mark.django_db
def test_weekly_report_content_covers_previous_week(admin_client, customer):
    now = algiers(*MONDAY)
    in_week = mk_order(customer, "2500.00", status="delivered")
    Order.objects.filter(pk=in_week.pk).update(created_at=algiers(2026, 9, 23, 10))
    out = mk_order(customer, "8000.00", status="delivered")
    Order.objects.filter(pk=out.pk).update(created_at=algiers(2026, 9, 28, 7))
    report = services.send_weekly_report(now=now)
    assert report.data["totals"]["revenue"] == "2500.00"
    assert report.data["totals"]["orders"] == 1
    assert "2500.00" in mail.outbox[0].body


@pytest.mark.django_db
def test_weekly_report_command(admin_client):
    call_command("send_weekly_report", "--force")
    assert WeeklyReport.objects.count() == 1 and len(mail.outbox) == 1
    call_command("send_weekly_report", "--week", "2026-09-14")
    assert WeeklyReport.objects.filter(week_start=date(2026, 9, 14)).exists()


@pytest.mark.django_db
def test_weekly_report_command_rejects_non_monday(admin_client):
    with pytest.raises(CommandError):
        call_command("send_weekly_report", "--week", "2026-09-15")
    with pytest.raises(CommandError):
        call_command("send_weekly_report", "--week", "n'importe quoi")


# --- Journal d'audit -----------------------------------------------------------------


def log(actor, action, created=None):
    entry = AuditLog.objects.create(actor=actor, actor_email=actor.email, action=action)
    if created:
        AuditLog.objects.filter(pk=entry.pk).update(created_at=created)
    return entry


@pytest.mark.django_db
def test_audit_logs_domain_filter_is_prefix(admin_client):
    log(admin_client.user, "order.confirm")
    log(admin_client.user, "order.cancel")
    log(admin_client.user, "orders_export.run")  # ne doit pas matcher `order`
    log(admin_client.user, "customer.deactivate")
    r = admin_client.get("/api/admin/audit-logs", {"domain": "order"})
    assert {e["action"] for e in r.json()["data"]} == {"order.confirm", "order.cancel"}
    assert r.json()["meta"]["total"] == 2


@pytest.mark.django_db
def test_audit_logs_date_range_inclusive(admin_client):
    log(admin_client.user, "a.one", algiers(2026, 3, 9, 23))
    log(admin_client.user, "a.two", algiers(2026, 3, 10, 0))
    log(admin_client.user, "a.three", algiers(2026, 3, 10, 23))
    log(admin_client.user, "a.four", algiers(2026, 3, 11, 0))
    r = admin_client.get(
        "/api/admin/audit-logs", {"date_from": "2026-03-10", "date_to": "2026-03-10"}
    )
    assert {e["action"] for e in r.json()["data"]} == {"a.two", "a.three"}
    r = admin_client.get("/api/admin/audit-logs", {"date_from": "2026-03-10"})
    assert len(r.json()["data"]) == 3
    r = admin_client.get("/api/admin/audit-logs", {"date_to": "2026-03-09"})
    assert {e["action"] for e in r.json()["data"]} == {"a.one"}
    # date invalide ignoree
    assert len(admin_client.get("/api/admin/audit-logs", {"date_from": "xx"}).json()["data"]) == 4


@pytest.mark.django_db
def test_audit_logs_actor_filter(admin_client, django_user_model):
    other = django_user_model.objects.create_user(email="o@example.com", password="x", is_staff=True)
    log(admin_client.user, "order.confirm")
    log(other, "order.cancel")
    r = admin_client.get("/api/admin/audit-logs", {"actor": str(other.pk)})
    assert [e["action"] for e in r.json()["data"]] == ["order.cancel"]


@pytest.mark.django_db
def test_audit_log_filters_endpoint(admin_client, django_user_model):
    other = django_user_model.objects.create_user(
        email="a-first@example.com", password="x", is_staff=True
    )
    log(admin_client.user, "order.confirm")
    log(admin_client.user, "order.confirm")
    log(other, "catalog.create")
    log(admin_client.user, "customer.deactivate")
    body = admin_client.get("/api/admin/audit-logs/filters").json()
    assert body["actions"] == ["catalog.create", "customer.deactivate", "order.confirm"]
    assert body["domains"] == ["catalog", "customer", "order"]
    assert [a["email"] for a in body["actors"]] == [
        "a-first@example.com", "admin-tester@example.com",
    ]
    assert body["actors"][0]["id"] == str(other.pk)


@pytest.mark.django_db
def test_audit_log_filters_empty(admin_client):
    assert admin_client.get("/api/admin/audit-logs/filters").json() == {
        "actions": [], "domains": [], "actors": []
    }
