"""Tests du Module 13 — clients du back-office (/api/admin/users) et connexion desactivee."""
import csv
import io
from datetime import timedelta

import pytest
from django.utils import timezone

from apps.accounts import services as accounts_services
from apps.accounts.models import DeviceSession
from apps.backoffice.models import AuditLog
from apps.orders.models import Order
from tests.test_dashboard import mk_order
from tests.test_orders import make_address

USERS = "/api/admin/users"


@pytest.fixture
def make_customer(django_user_model):
    def factory(email, **kw):
        kw.setdefault("is_verified", True)
        return django_user_model.objects.create_user(email=email, password="motdepasse123", **kw)

    return factory


def emails(response):
    return [row["email"] for row in response.json()["data"]]


@pytest.mark.django_db
@pytest.mark.parametrize("suffix", ["", "/orders"])
def test_customers_routes_auth(api_client, auth_client, admin_client, suffix):
    url = f"{USERS}/{auth_client.user.pk}{suffix}"
    assert api_client.get(url).status_code == 401
    assert auth_client.get(url).status_code == 403
    assert admin_client.get(url).status_code == 200
    assert api_client.get(USERS).status_code == 401
    assert auth_client.get(USERS).status_code == 403
    for action in ("deactivate", "activate"):
        u = f"{USERS}/{auth_client.user.pk}/{action}"
        assert api_client.post(u).status_code == 401
        assert auth_client.post(u).status_code == 403


@pytest.mark.django_db
def test_list_only_customers(admin_client, make_customer, django_user_model):
    make_customer("a@example.com")
    django_user_model.objects.create_superuser(email="root@example.com", password="x")
    django_user_model.objects.create_user(
        email="role-admin@example.com", password="x", role="admin"
    )
    r = admin_client.get(USERS)
    assert r.status_code == 200
    # admin_client (is_staff) et superuser exclus ; role=admin non staff : cf. customers()
    assert "a@example.com" in emails(r)
    assert "admin-tester@example.com" not in emails(r)
    assert "root@example.com" not in emails(r)
    assert "role-admin@example.com" not in emails(r)
    row = next(x for x in r.json()["data"] if x["email"] == "a@example.com")
    assert row["status"] == "active" and row["orders_count"] == 0
    assert row["total_spent"] == "0.00" and row["last_order_at"] is None


@pytest.mark.django_db
def test_list_tabs_and_counts(admin_client, make_customer):
    make_customer("act@example.com")
    make_customer("off@example.com", is_active=False)
    make_customer("del@example.com", is_active=False, deleted_at=timezone.now())
    all_ = admin_client.get(USERS).json()
    assert all_["meta"]["total"] == 3
    assert all_["meta"]["counts"] == {"all": 3, "active": 1, "inactive": 2}
    assert emails(admin_client.get(USERS, {"tab": "active"})) == ["act@example.com"]
    assert set(emails(admin_client.get(USERS, {"tab": "inactive"}))) == {
        "off@example.com", "del@example.com",
    }
    statuses = {r["email"]: r["status"] for r in all_["data"]}
    assert statuses == {"act@example.com": "active", "off@example.com": "inactive",
                        "del@example.com": "deleted"}


@pytest.mark.django_db
def test_list_search(admin_client, make_customer):
    make_customer("sara@example.com", first_name="Sara", last_name="Benali", phone="+213555111222")
    make_customer("karim@example.com", first_name="Karim", last_name="Haddad")
    assert emails(admin_client.get(USERS, {"q": "sara@"})) == ["sara@example.com"]
    assert emails(admin_client.get(USERS, {"q": "haddad"})) == ["karim@example.com"]
    assert emails(admin_client.get(USERS, {"q": "555111"})) == ["sara@example.com"]
    assert emails(admin_client.get(USERS, {"q": "Sara Benali"})) == ["sara@example.com"]
    assert emails(admin_client.get(USERS, {"q": "zzz"})) == []


@pytest.mark.django_db
def test_list_aggregates_exclude_cancelled(admin_client, make_customer):
    u = make_customer("buyer@example.com")
    mk_order(u, "1000.00", status="delivered")
    mk_order(u, "500.00")
    mk_order(u, "9000.00", status="cancelled")
    row = admin_client.get(USERS).json()["data"][0]
    assert row["orders_count"] == 3
    assert row["total_spent"] == "1500.00"
    assert row["last_order_at"] is not None
    assert row["phone"] == "0555000000"  # repli sur le telephone de commande


@pytest.mark.django_db
def test_list_sorts(admin_client, make_customer):
    big = make_customer("big@example.com")
    many = make_customer("many@example.com")
    make_customer("none@example.com")
    mk_order(big, "5000.00", days_ago=5)
    for _ in range(3):
        mk_order(many, "100.00", days_ago=1)
    assert emails(admin_client.get(USERS, {"sort": "-total_spent"}))[:2] == [
        "big@example.com", "many@example.com"
    ]
    assert emails(admin_client.get(USERS, {"sort": "-orders_count"}))[:2] == [
        "many@example.com", "big@example.com"
    ]
    assert emails(admin_client.get(USERS, {"sort": "-last_order_at"})) == [
        "many@example.com", "big@example.com", "none@example.com"
    ]
    # ascendant : les sans-commande restent en dernier
    assert emails(admin_client.get(USERS, {"sort": "last_order_at"})) == [
        "big@example.com", "many@example.com", "none@example.com"
    ]


@pytest.mark.django_db
def test_list_export_csv(admin_client, make_customer):
    u = make_customer("csv@example.com", first_name="Sara")
    mk_order(u, "1000.00")
    r = admin_client.get(USERS, {"export": "csv"})
    assert r.status_code == 200 and "text/csv" in r["Content-Type"]
    content = b"".join(r.streaming_content).decode() if r.streaming else r.content.decode()
    rows = list(csv.reader(io.StringIO(content.lstrip("\ufeff")), delimiter=";"))
    assert rows[0][0] == "Email"
    assert rows[1][0] == "csv@example.com" and "1000.00" in rows[1]


@pytest.mark.django_db
def test_detail_stats_and_addresses(admin_client, make_customer):
    u = make_customer("detail@example.com", first_name="Sara", last_name="B")
    make_address(u)
    mk_order(u, "1000.00", status="delivered")
    mk_order(u, "500.00", status="preparing")
    mk_order(u, "300.00", status="cancelled")
    body = admin_client.get(f"{USERS}/{u.pk}").json()
    assert body["stats"] == {
        "delivered": 1, "cancelled": 1, "in_progress": 1, "orders": 3,
        "total_spent": "1500.00", "average_order_value": "750.00",
    }
    assert len(body["addresses"]) == 1
    assert body["addresses"][0]["street"] == "12 rue Didouche"
    assert body["addresses"][0]["wilaya"] and body["addresses"][0]["commune"]
    assert body["status"] == "active" and body["active_sessions"] == 0


@pytest.mark.django_db
def test_detail_children_and_interests(admin_client, make_customer):
    from apps.kids.models import Child, Interest

    u = make_customer("kids@example.com")
    Child.objects.create(user=u, first_name="Lina", gender="girl", age_range="3-5", position=0)
    Child.objects.create(user=u, gender="boy", age_range="10-13", position=1)
    u.interests.add(*Interest.objects.filter(slug__in=["toys-games", "school"]))
    body = admin_client.get(f"{USERS}/{u.pk}").json()
    assert [(c["first_name"], c["gender"], c["age_range"]) for c in body["children"]] == [
        ("Lina", "girl", "3-5"), ("", "boy", "10-13"),
    ]
    assert {i["slug"] for i in body["interests"]} == {"toys-games", "school"}
    assert all("name" in i for i in body["interests"])


@pytest.mark.django_db
def test_detail_without_children_nor_interests(admin_client, make_customer):
    u = make_customer("nokids@example.com")
    body = admin_client.get(f"{USERS}/{u.pk}").json()
    assert body["children"] == [] and body["interests"] == []


@pytest.mark.django_db
def test_detail_no_orders_average_zero(admin_client, make_customer):
    u = make_customer("zero@example.com")
    assert admin_client.get(f"{USERS}/{u.pk}").json()["stats"]["average_order_value"] == "0.00"


@pytest.mark.django_db
def test_detail_404(admin_client):
    import uuid

    assert admin_client.get(f"{USERS}/{uuid.uuid4()}").status_code == 404
    # un administrateur n'est pas un client
    r = admin_client.get(f"{USERS}/{admin_client.user.pk}")
    assert r.status_code == 404 and r.json()["error"]["code"] == "NOT_FOUND"
    assert admin_client.post(f"{USERS}/{admin_client.user.pk}/deactivate").status_code == 404
    assert admin_client.get(f"{USERS}/{admin_client.user.pk}/orders").status_code == 404


@pytest.mark.django_db
def test_customer_orders_paginated(admin_client, make_customer):
    u = make_customer("hist@example.com")
    other = make_customer("other@example.com")
    for i in range(5):
        mk_order(u, "100.00", hours_ago=i)
    mk_order(other, "100.00")
    r = admin_client.get(f"{USERS}/{u.pk}/orders", {"limit": 2, "page": 2})
    body = r.json()
    assert r.status_code == 200
    assert body["meta"]["total"] == 5 and body["meta"]["page"] == 2 and len(body["data"]) == 2
    assert all(row["customer_email"] == "hist@example.com" for row in body["data"])
    assert Order.objects.count() == 6


# --- Desactivation / reactivation ----------------------------------------------------


@pytest.mark.django_db
def test_deactivate_revokes_sessions_and_logs(admin_client, make_customer, api_client):
    u = make_customer("victim@example.com")
    session = accounts_services.session_for(u)
    assert DeviceSession.objects.filter(user=u, revoked_at__isnull=True).exists()
    r = admin_client.post(f"{USERS}/{u.pk}/deactivate", {"reason": "Fraude"}, format="json")
    assert r.status_code == 200, r.content
    assert r.json()["status"] == "inactive" and r.json()["is_active"] is False
    u.refresh_from_db()
    assert u.is_active is False
    assert not DeviceSession.objects.filter(user=u, revoked_at__isnull=True).exists()
    refreshed = api_client.post("/api/auth/refresh", {"refresh": session["refresh"]}, format="json")
    assert refreshed.status_code in (401, 403)
    entry = AuditLog.objects.get(action="customer.deactivate")
    assert entry.changes["reason"] == "Fraude" and entry.target_id == str(u.pk)
    assert entry.actor == admin_client.user


@pytest.mark.django_db
def test_deactivate_without_reason_and_idempotent(admin_client, make_customer):
    u = make_customer("v2@example.com")
    assert admin_client.post(f"{USERS}/{u.pk}/deactivate").status_code == 200
    assert admin_client.post(f"{USERS}/{u.pk}/deactivate", {"reason": "x"}, format="json"
                             ).status_code == 200
    assert AuditLog.objects.filter(action="customer.deactivate").count() == 1


@pytest.mark.django_db
def test_deactivate_reason_too_long(admin_client, make_customer):
    u = make_customer("v3@example.com")
    r = admin_client.post(f"{USERS}/{u.pk}/deactivate", {"reason": "x" * 301}, format="json")
    assert r.status_code == 400 and r.json()["error"]["code"] == "VALIDATION_ERROR"
    assert "reason" in r.json()["error"]["details"]
    u.refresh_from_db()
    assert u.is_active is True


@pytest.mark.django_db
def test_activate(admin_client, make_customer):
    u = make_customer("back@example.com", is_active=False)
    r = admin_client.post(f"{USERS}/{u.pk}/activate")
    assert r.status_code == 200 and r.json()["status"] == "active"
    u.refresh_from_db()
    assert u.is_active is True
    assert AuditLog.objects.filter(action="customer.activate", target_id=str(u.pk)).count() == 1
    # deja actif : pas de nouvelle trace
    assert admin_client.post(f"{USERS}/{u.pk}/activate").status_code == 200
    assert AuditLog.objects.filter(action="customer.activate").count() == 1


@pytest.mark.django_db
def test_deleted_account_cannot_be_toggled(admin_client, make_customer):
    u = make_customer("gone@example.com", is_active=False, deleted_at=timezone.now())
    for action in ("deactivate", "activate"):
        r = admin_client.post(f"{USERS}/{u.pk}/{action}")
        assert r.status_code == 422 and r.json()["error"]["code"] == "ACCOUNT_DELETED"
    u.refresh_from_db()
    assert u.is_active is False and AuditLog.objects.count() == 0


# --- Connexion d'un compte desactive ---------------------------------------------------


@pytest.mark.django_db
def test_login_disabled_account(api_client, make_customer):
    u = make_customer("locked@example.com", is_active=False)
    r = api_client.post(
        "/api/auth/login", {"email": u.email, "password": "motdepasse123"}, format="json"
    )
    assert r.status_code == 403 and r.json()["error"]["code"] == "ACCOUNT_DISABLED"
    r = api_client.post("/api/auth/login", {"email": u.email, "password": "mauvais-mdp"},
                        format="json")
    assert r.status_code == 401 and r.json()["error"]["code"] == "INVALID_CREDENTIALS"


@pytest.mark.django_db
def test_login_deleted_account_stays_invalid_credentials(api_client, make_customer):
    u = make_customer("deleted@example.com", is_active=False, deleted_at=timezone.now())
    r = api_client.post(
        "/api/auth/login", {"email": u.email, "password": "motdepasse123"}, format="json"
    )
    assert r.status_code == 401 and r.json()["error"]["code"] == "INVALID_CREDENTIALS"


@pytest.mark.django_db
def test_login_reactivated_account_works(admin_client, api_client, make_customer):
    u = make_customer("cycle@example.com")
    admin_client.post(f"{USERS}/{u.pk}/deactivate")
    admin_client.post(f"{USERS}/{u.pk}/activate")
    r = api_client.post(
        "/api/auth/login", {"email": u.email, "password": "motdepasse123"}, format="json"
    )
    assert r.status_code == 200
