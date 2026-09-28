"""Tests du Module 2 — Socle back-office (`apps.backoffice`, routes /api/admin/*)."""
import io
import json

import pytest
from django.core.files.uploadedfile import SimpleUploadedFile
from rest_framework import status
from rest_framework_simplejwt.tokens import RefreshToken

from apps.accounts.models import DeviceSession, OtpCode, User
from apps.backoffice.models import AdminNotification, AdminPreferences, AuditLog, StoreSettings

PASSWORD = "MotDePasse123!"


def _png_bytes(color=(255, 0, 0)):
    from PIL import Image

    buffer = io.BytesIO()
    Image.new("RGB", (10, 10), color).save(buffer, format="PNG")
    buffer.seek(0)
    return buffer.read()


def _png_upload(name="logo.png"):
    return SimpleUploadedFile(name, _png_bytes(), content_type="image/png")


@pytest.fixture
def client_user(db):
    return User.objects.create_user(
        email="client-verifie@example.com", password=PASSWORD, is_verified=True
    )


@pytest.fixture
def unverified_client_user(db):
    return User.objects.create_user(
        email="client-nonverifie@example.com", password=PASSWORD, is_verified=False
    )


# --- POST /api/admin/auth/login ---------------------------------------------


@pytest.mark.django_db
def test_admin_login_nominal_role_admin(api_client, db):
    admin = User.objects.create_user(
        email="root-admin@example.com", password=PASSWORD, is_verified=True, role=User.Role.ADMIN
    )

    response = api_client.post(
        "/api/admin/auth/login",
        {"email": admin.email, "password": PASSWORD},
        HTTP_USER_AGENT="pytest-agent",
        HTTP_X_FORWARDED_FOR="203.0.113.5, 10.0.0.1",
    )

    assert response.status_code == status.HTTP_200_OK
    body = response.json()
    assert "access" in body and "refresh" in body
    assert body["user"]["email"] == admin.email

    session = DeviceSession.objects.get(user=admin)
    assert session.user_agent == "pytest-agent"
    assert session.ip_address == "203.0.113.5"

    access = RefreshToken(body["refresh"]).access_token
    from rest_framework_simplejwt.tokens import AccessToken

    assert AccessToken(str(access))["sid"] == str(session.id)
    assert RefreshToken(body["refresh"])["sid"] == str(session.id)


@pytest.mark.django_db
def test_admin_login_nominal_is_staff(api_client, db):
    admin = User.objects.create_user(
        email="staff-admin@example.com", password=PASSWORD, is_verified=True, is_staff=True
    )

    response = api_client.post(
        "/api/admin/auth/login", {"email": admin.email, "password": PASSWORD}
    )

    assert response.status_code == status.HTTP_200_OK


@pytest.mark.django_db
def test_admin_login_refuse_client_verifie_403(api_client, client_user, mailoutbox):
    response = api_client.post(
        "/api/admin/auth/login", {"email": client_user.email, "password": PASSWORD}
    )

    assert response.status_code == status.HTTP_403_FORBIDDEN
    assert response.json()["error"]["code"] == "ADMIN_ONLY"
    assert len(mailoutbox) == 0


@pytest.mark.django_db
def test_admin_login_refuse_client_non_verifie_403_sans_otp(
    api_client, unverified_client_user, mailoutbox
):
    response = api_client.post(
        "/api/admin/auth/login",
        {"email": unverified_client_user.email, "password": PASSWORD},
    )

    assert response.status_code == status.HTTP_403_FORBIDDEN
    assert response.json()["error"]["code"] == "ADMIN_ONLY"
    assert len(mailoutbox) == 0
    assert not OtpCode.objects.filter(user=unverified_client_user).exists()


@pytest.mark.django_db
def test_admin_login_mauvais_mot_de_passe_401(api_client, client_user):
    response = api_client.post(
        "/api/admin/auth/login", {"email": client_user.email, "password": "faux"}
    )

    assert response.status_code == status.HTTP_401_UNAUTHORIZED
    assert response.json()["error"]["code"] == "INVALID_CREDENTIALS"


@pytest.mark.django_db
def test_admin_login_validation_400(api_client):
    response = api_client.post("/api/admin/auth/login", {"email": "pas-un-email"})

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert response.json()["error"]["code"] == "VALIDATION_ERROR"


# --- refresh / logout : session d'appareil ----------------------------------


@pytest.mark.django_db
def test_refresh_conserve_le_sid_et_met_a_jour_la_session(api_client, db):
    admin = User.objects.create_user(
        email="refresh-admin@example.com", password=PASSWORD, is_verified=True, is_staff=True
    )
    login = api_client.post(
        "/api/admin/auth/login", {"email": admin.email, "password": PASSWORD}
    ).json()
    session = DeviceSession.objects.get(user=admin)
    old_jti = session.current_jti

    response = api_client.post("/api/auth/refresh", {"refresh": login["refresh"]})

    assert response.status_code == status.HTTP_200_OK
    new_refresh = RefreshToken(response.json()["refresh"])
    assert new_refresh["sid"] == str(session.id)

    session.refresh_from_db()
    assert session.current_jti != old_jti
    assert session.current_jti == new_refresh["jti"]


@pytest.mark.django_db
def test_refresh_session_revoquee_401(api_client, db):
    admin = User.objects.create_user(
        email="revoked-admin@example.com", password=PASSWORD, is_verified=True, is_staff=True
    )
    login = api_client.post(
        "/api/admin/auth/login", {"email": admin.email, "password": PASSWORD}
    ).json()
    DeviceSession.objects.filter(user=admin).update(revoked_at="2020-01-01T00:00:00Z")

    response = api_client.post("/api/auth/refresh", {"refresh": login["refresh"]})

    assert response.status_code == status.HTTP_401_UNAUTHORIZED
    assert response.json()["error"]["code"] == "SESSION_REVOKED"


@pytest.mark.django_db
def test_logout_revoque_la_device_session(api_client, db):
    admin = User.objects.create_user(
        email="logout-admin@example.com", password=PASSWORD, is_verified=True, is_staff=True
    )
    login = api_client.post(
        "/api/admin/auth/login", {"email": admin.email, "password": PASSWORD}
    ).json()
    session = DeviceSession.objects.get(user=admin)

    response = api_client.post("/api/auth/logout", {"refresh": login["refresh"]})

    assert response.status_code == status.HTTP_204_NO_CONTENT
    session.refresh_from_db()
    assert session.revoked_at is not None


# --- Protection systemique des routes /api/admin/* --------------------------

ADMIN_ROUTES_GET = [
    "/api/admin/settings/general",
    "/api/admin/audit-logs",
    "/api/admin/notifications",
    "/api/admin/profile",
    "/api/admin/profile/preferences",
    "/api/admin/sessions",
]


@pytest.mark.django_db
@pytest.mark.parametrize("route", ADMIN_ROUTES_GET)
def test_routes_admin_401_sans_jeton(api_client, route):
    response = api_client.get(route)

    assert response.status_code == status.HTTP_401_UNAUTHORIZED


@pytest.mark.django_db
@pytest.mark.parametrize("route", ADMIN_ROUTES_GET)
def test_routes_admin_403_pour_un_client(auth_client, route):
    response = auth_client.get(route)

    assert response.status_code == status.HTTP_403_FORBIDDEN


def test_checks_toutes_les_routes_admin_sont_protegees():
    from apps.core.checks import unprotected_admin_routes

    assert unprotected_admin_routes() == []


@pytest.mark.django_db
def test_checks_detecte_une_route_admin_non_protegee(settings):
    from django.urls import clear_url_caches
    from django.urls import path
    from rest_framework.response import Response
    from rest_framework.views import APIView

    from apps.core.checks import unprotected_admin_routes

    class UnprotectedAdminView(APIView):
        def get(self, request):
            return Response({})

    class _Urlconf:
        urlpatterns = [
            path("api/admin/unprotected", UnprotectedAdminView.as_view()),
        ]

    settings.ROOT_URLCONF = _Urlconf
    clear_url_caches()
    try:
        assert "api/admin/unprotected" in unprotected_admin_routes()
    finally:
        clear_url_caches()


# --- GET/PATCH /api/admin/settings/general ----------------------------------


@pytest.mark.django_db
def test_settings_general_get_valeurs_par_defaut(admin_client):
    response = admin_client.get("/api/admin/settings/general")

    assert response.status_code == status.HTTP_200_OK
    body = response.json()
    assert body["store_name"] == "Lajouzi"
    assert body["timezone"] == "Africa/Algiers"
    assert body["currency"] == "DZD"
    assert body["default_language"] == "fr"


@pytest.mark.django_db
def test_settings_general_patch_partiel_cree_un_audit_log(admin_client):
    response = admin_client.patch(
        "/api/admin/settings/general", {"store_name": "Lajouzi Store"}, format="json"
    )

    assert response.status_code == status.HTTP_200_OK
    assert response.json()["store_name"] == "Lajouzi Store"

    log = AuditLog.objects.get(action="settings.update")
    assert log.changes == {"store_name": ["Lajouzi", "Lajouzi Store"]}
    assert log.actor_email == admin_client.user.email


@pytest.mark.django_db
def test_settings_general_patch_sans_changement_ne_journalise_pas(admin_client):
    admin_client.patch("/api/admin/settings/general", {"store_name": "Lajouzi"}, format="json")

    assert AuditLog.objects.filter(action="settings.update").count() == 0


@pytest.mark.django_db
def test_settings_general_timezone_inconnue_400(admin_client):
    response = admin_client.patch(
        "/api/admin/settings/general", {"timezone": "Mars/Phobos"}, format="json"
    )

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert "timezone" in response.json()["error"]["details"]


@pytest.mark.django_db
def test_settings_general_devise_normalisee_en_majuscule(admin_client):
    response = admin_client.patch(
        "/api/admin/settings/general", {"currency": "eur"}, format="json"
    )

    assert response.status_code == status.HTTP_200_OK
    assert response.json()["currency"] == "EUR"


@pytest.mark.django_db
def test_settings_general_devise_non_supportee_400(admin_client):
    response = admin_client.patch(
        "/api/admin/settings/general", {"currency": "GBP"}, format="json"
    )

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert "currency" in response.json()["error"]["details"]


@pytest.mark.django_db
def test_settings_general_telephone_invalide_400(admin_client):
    response = admin_client.patch(
        "/api/admin/settings/general", {"contact_phone": "abc"}, format="json"
    )

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert "contact_phone" in response.json()["error"]["details"]


@pytest.mark.django_db
def test_settings_general_email_invalide_400(admin_client):
    response = admin_client.patch(
        "/api/admin/settings/general", {"contact_email": "pas-un-email"}, format="json"
    )

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert "contact_email" in response.json()["error"]["details"]


@pytest.mark.django_db
def test_settings_general_upload_logo_puis_suppression(admin_client, settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path

    upload = admin_client.patch(
        "/api/admin/settings/general", {"logo": _png_upload()}, format="multipart"
    )

    assert upload.status_code == status.HTTP_200_OK
    assert upload.json()["logo"]
    store = StoreSettings.load()
    assert store.logo.name

    removal = admin_client.patch("/api/admin/settings/general", {"logo": None}, format="json")

    assert removal.status_code == status.HTTP_200_OK
    assert removal.json()["logo"] is None
    store.refresh_from_db()
    assert not store.logo


@pytest.mark.django_db
def test_settings_general_image_trop_grande_400(admin_client, settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path
    settings.MAX_IMAGE_UPLOAD_SIZE = 10  # tres petit, force le refus

    response = admin_client.patch(
        "/api/admin/settings/general", {"logo": _png_upload()}, format="multipart"
    )

    assert response.status_code == status.HTTP_400_BAD_REQUEST
    assert "logo" in response.json()["error"]["details"]


# --- GET /api/admin/audit-logs -----------------------------------------------


@pytest.fixture
def some_audit_logs(admin_client, db):
    admin = admin_client.user
    AuditLog.objects.create(actor=admin, actor_email=admin.email, action="settings.update")
    AuditLog.objects.create(actor=admin, actor_email=admin.email, action="profile.update")
    AuditLog.objects.create(
        actor=admin,
        actor_email=admin.email,
        action="order.confirm",
        changes={"status": ["pending", "confirmed"]},
    )
    return admin


@pytest.mark.django_db
def test_audit_logs_pagination(admin_client, some_audit_logs):
    response = admin_client.get("/api/admin/audit-logs")

    assert response.status_code == status.HTTP_200_OK
    body = response.json()
    assert body["meta"]["total"] == 3
    assert len(body["data"]) == 3


@pytest.mark.django_db
def test_audit_logs_filtre_action(admin_client, some_audit_logs):
    response = admin_client.get("/api/admin/audit-logs", {"action": "settings.update"})

    body = response.json()
    assert body["meta"]["total"] == 1
    assert body["data"][0]["action"] == "settings.update"


@pytest.mark.django_db
def test_audit_logs_recherche_q(admin_client, some_audit_logs):
    response = admin_client.get("/api/admin/audit-logs", {"q": "order.confirm"})

    body = response.json()
    assert body["meta"]["total"] == 1


@pytest.mark.django_db
def test_audit_logs_tri_sort(admin_client, some_audit_logs):
    response = admin_client.get("/api/admin/audit-logs", {"sort": "action"})

    actions = [row["action"] for row in response.json()["data"]]
    assert actions == sorted(actions)


@pytest.mark.django_db
def test_audit_logs_export_csv(admin_client, some_audit_logs):
    response = admin_client.get("/api/admin/audit-logs", {"export": "csv", "action": "settings.update"})

    assert response.status_code == status.HTTP_200_OK
    assert response["Content-Type"].startswith("text/csv")
    assert "attachment" in response["Content-Disposition"]
    content = b"".join(response.streaming_content).decode("utf-8")
    assert content.startswith("﻿")
    lines = content.strip().split("\r\n")
    assert ";" in lines[0]
    # Une seule ligne de donnees (filtre respecte).
    assert len(lines) == 2


@pytest.mark.django_db
def test_audit_logs_export_neutralise_les_formules(admin_client, db):
    admin = User.objects.create_user(
        email="formula-admin@example.com", password=PASSWORD, is_verified=True, is_staff=True
    )
    AuditLog.objects.create(actor=admin, actor_email=admin.email, action="=cmd|'/c calc'!A0")

    response = admin_client.get("/api/admin/audit-logs", {"export": "csv"})

    content = b"".join(response.streaming_content).decode("utf-8")
    assert "'=cmd" in content


@pytest.mark.django_db
def test_audit_logs_export_cellule_dict_en_json(admin_client, some_audit_logs):
    response = admin_client.get(
        "/api/admin/audit-logs", {"export": "csv", "action": "order.confirm"}
    )

    content = b"".join(response.streaming_content).decode("utf-8")
    assert '"pending"' in content or "pending" in content


def test_export_format_cell_bool_dict_datetime_formule():
    from datetime import datetime

    from django.utils import timezone as djtz

    from apps.core.export import format_cell

    assert format_cell(None) == ""
    assert format_cell(True) == "oui"
    assert format_cell(False) == "non"
    assert format_cell({"a": 1}) == json.dumps({"a": 1}, ensure_ascii=False, default=str)
    naive = djtz.make_aware(datetime(2024, 1, 2, 3, 4))
    assert format_cell(naive) == djtz.localtime(naive).strftime("%Y-%m-%d %H:%M")
    assert format_cell("=1+1") == "'=1+1"
    assert format_cell("valeur normale") == "valeur normale"


def test_export_resolve_chemin_et_callable():
    from types import SimpleNamespace

    from apps.core.export import resolve

    obj = SimpleNamespace(user=SimpleNamespace(email="a@b.com"))
    assert resolve(obj, "user.email") == "a@b.com"
    assert resolve(obj, lambda o: o.user.email.upper()) == "A@B.COM"
    assert resolve(obj, "user.inconnu.plus") is None


# --- Notifications -----------------------------------------------------------


@pytest.mark.django_db
def test_notifications_ne_renvoie_que_celles_du_destinataire(admin_client, db):
    autre_admin = User.objects.create_user(
        email="autre-admin@example.com", password=PASSWORD, is_verified=True, is_staff=True
    )
    AdminNotification.objects.create(recipient=admin_client.user, kind="system", title="Pour moi")
    AdminNotification.objects.create(recipient=autre_admin, kind="system", title="Pas pour moi")

    response = admin_client.get("/api/admin/notifications")

    body = response.json()
    assert body["meta"]["total"] == 1
    assert body["data"][0]["title"] == "Pour moi"


@pytest.mark.django_db
def test_notifications_filtre_unread_et_meta(admin_client):
    admin = admin_client.user
    AdminNotification.objects.create(recipient=admin, kind="system", title="Lue", read_at="2024-01-01T00:00:00Z")
    AdminNotification.objects.create(recipient=admin, kind="system", title="Non lue")

    response = admin_client.get("/api/admin/notifications", {"unread": "true"})

    body = response.json()
    assert body["meta"]["total"] == 1
    assert body["meta"]["unread"] == 1
    assert body["data"][0]["title"] == "Non lue"


@pytest.mark.django_db
def test_notification_read_marque_comme_lue(admin_client):
    notif = AdminNotification.objects.create(
        recipient=admin_client.user, kind="system", title="A lire"
    )

    response = admin_client.post(f"/api/admin/notifications/{notif.id}/read")

    assert response.status_code == status.HTTP_200_OK
    notif.refresh_from_db()
    assert notif.read_at is not None


@pytest.mark.django_db
def test_notification_read_404_pour_notif_d_un_autre_admin(admin_client, db):
    autre_admin = User.objects.create_user(
        email="autre-admin2@example.com", password=PASSWORD, is_verified=True, is_staff=True
    )
    notif = AdminNotification.objects.create(recipient=autre_admin, kind="system", title="X")

    response = admin_client.post(f"/api/admin/notifications/{notif.id}/read")

    assert response.status_code == status.HTTP_404_NOT_FOUND


@pytest.mark.django_db
def test_notifications_read_all(admin_client):
    admin = admin_client.user
    AdminNotification.objects.create(recipient=admin, kind="system", title="A")
    AdminNotification.objects.create(recipient=admin, kind="system", title="B")

    response = admin_client.post("/api/admin/notifications/read-all")

    assert response.status_code == status.HTTP_200_OK
    assert response.json()["updated"] == 2
    assert AdminNotification.objects.filter(recipient=admin, read_at__isnull=True).count() == 0


@pytest.mark.django_db
def test_notify_admins_respecte_preferences_stock_alert(db):
    from apps.backoffice.services import notify_admins

    admin_avec_pref = User.objects.create_user(
        email="pref-off@example.com", password=PASSWORD, is_verified=True, is_staff=True
    )
    AdminPreferences.objects.create(user=admin_avec_pref, notify_stock_alerts=False)
    admin_sans_pref = User.objects.create_user(
        email="pref-defaut@example.com", password=PASSWORD, is_verified=True, is_staff=True
    )

    notify_admins("stock_alert", "Rupture de stock")

    assert not AdminNotification.objects.filter(recipient=admin_avec_pref, kind="stock_alert").exists()
    assert AdminNotification.objects.filter(recipient=admin_sans_pref, kind="stock_alert").exists()


@pytest.mark.django_db
def test_notify_admins_system_toujours_envoyee_meme_avec_prefs_off(db):
    from apps.backoffice.services import notify_admins

    admin = User.objects.create_user(
        email="system-admin@example.com", password=PASSWORD, is_verified=True, is_staff=True
    )
    AdminPreferences.objects.create(
        user=admin,
        notify_new_orders=False,
        notify_pending_receipts=False,
        notify_stock_alerts=False,
        notify_weekly_reports=False,
    )

    notify_admins("system", "Maintenance planifiee")

    assert AdminNotification.objects.filter(recipient=admin, kind="system").exists()


@pytest.mark.django_db
def test_notify_admins_n_envoie_pas_aux_clients_ni_inactifs(db):
    from apps.backoffice.services import notify_admins

    User.objects.create_user(email="client-simple@example.com", password=PASSWORD)
    admin_inactif = User.objects.create_user(
        email="admin-inactif@example.com",
        password=PASSWORD,
        is_staff=True,
        is_active=False,
    )

    notify_admins("system", "Titre")

    assert AdminNotification.objects.count() == 0
    assert not AdminNotification.objects.filter(recipient=admin_inactif).exists()


# --- Profil ------------------------------------------------------------------


@pytest.mark.django_db
def test_profile_get_contient_last_login(admin_client):
    response = admin_client.get("/api/admin/profile")

    assert response.status_code == status.HTTP_200_OK
    assert "last_login" in response.json()


@pytest.mark.django_db
def test_profile_patch_nominal(admin_client):
    response = admin_client.patch(
        "/api/admin/profile", {"first_name": "Amine", "phone": "0555 12 34 56"}, format="json"
    )

    assert response.status_code == status.HTTP_200_OK
    assert response.json()["first_name"] == "Amine"
    assert response.json()["phone"] == "0555123456"
    assert AuditLog.objects.filter(action="profile.update").exists()


@pytest.mark.django_db
def test_profile_patch_telephone_deja_pris_409(admin_client, db):
    User.objects.create_user(email="phone-owner@example.com", password=PASSWORD, phone="0555123456")

    response = admin_client.patch("/api/admin/profile", {"phone": "0555123456"}, format="json")

    assert response.status_code == status.HTTP_409_CONFLICT
    assert response.json()["error"]["code"] == "PHONE_TAKEN"


@pytest.mark.django_db
def test_profile_patch_telephone_vide_devient_null(admin_client):
    admin_client.user.phone = "0555123456"
    admin_client.user.save(update_fields=["phone"])

    response = admin_client.patch("/api/admin/profile", {"phone": ""}, format="json")

    assert response.status_code == status.HTTP_200_OK
    assert response.json()["phone"] is None


@pytest.mark.django_db
def test_profile_patch_avatar_multipart(admin_client, settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path

    response = admin_client.patch(
        "/api/admin/profile", {"avatar": _png_upload("avatar.png")}, format="multipart"
    )

    assert response.status_code == status.HTTP_200_OK
    assert response.json()["avatar_url"].startswith("http")


@pytest.mark.django_db
def test_profile_password_actuel_faux_422(admin_client):
    response = admin_client.post(
        "/api/admin/profile/password",
        {"current_password": "mauvais", "new_password": "NouveauMdp456!"},
        format="json",
    )

    assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    assert response.json()["error"]["code"] == "INVALID_PASSWORD"


@pytest.mark.django_db
def test_profile_password_faible_400(admin_client):
    response = admin_client.post(
        "/api/admin/profile/password",
        {"current_password": "motdepasse123", "new_password": "1234"},
        format="json",
    )

    assert response.status_code == status.HTTP_400_BAD_REQUEST


@pytest.mark.django_db
def test_profile_password_revoque_les_autres_sessions_mais_pas_la_courante(admin_client):
    from apps.accounts import services as accounts_services

    autre_session = accounts_services.session_for(admin_client.user)

    response = admin_client.post(
        "/api/admin/profile/password",
        {"current_password": "motdepasse123", "new_password": "NouveauMdp456!"},
        format="json",
    )

    assert response.status_code == status.HTTP_200_OK

    other_refresh = api_refresh(autre_session["refresh"])
    assert other_refresh.status_code == status.HTTP_401_UNAUTHORIZED

    current_check = admin_client.get("/api/admin/profile")
    assert current_check.status_code == status.HTTP_200_OK


def api_refresh(refresh_token):
    from rest_framework.test import APIClient

    return APIClient().post("/api/auth/refresh", {"refresh": refresh_token})


@pytest.mark.django_db
def test_profile_preferences_get_et_patch(admin_client):
    get_response = admin_client.get("/api/admin/profile/preferences")
    assert get_response.status_code == status.HTTP_200_OK
    assert get_response.json()["notify_new_orders"] is True

    patch_response = admin_client.patch(
        "/api/admin/profile/preferences", {"notify_stock_alerts": False}, format="json"
    )
    assert patch_response.status_code == status.HTTP_200_OK
    assert patch_response.json()["notify_stock_alerts"] is False


@pytest.mark.django_db
def test_profile_delete_dernier_admin_422(admin_client):
    response = admin_client.delete("/api/admin/profile")

    assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    assert response.json()["error"]["code"] == "LAST_ADMIN"
    admin_client.user.refresh_from_db()
    assert admin_client.user.is_active is True


@pytest.mark.django_db
def test_profile_delete_nominal_desactive_et_revoque(admin_client, db):
    User.objects.create_user(
        email="autre-admin-actif@example.com", password=PASSWORD, is_verified=True, is_staff=True
    )

    response = admin_client.delete("/api/admin/profile")

    assert response.status_code == status.HTTP_204_NO_CONTENT
    admin_client.user.refresh_from_db()
    assert admin_client.user.is_active is False
    assert AuditLog.objects.filter(action="account.delete").exists()


# --- Sessions ------------------------------------------------------------------


@pytest.mark.django_db
def test_sessions_get_seulement_les_actives_de_l_utilisateur(admin_client, db):
    from apps.accounts import services as accounts_services

    autre_admin = User.objects.create_user(
        email="autre-session-admin@example.com", password=PASSWORD, is_verified=True, is_staff=True
    )
    accounts_services.session_for(autre_admin)

    response = admin_client.get("/api/admin/sessions")

    body = response.json()
    assert body["meta"]["total"] == 1
    assert body["data"][0]["is_current"] is True


@pytest.mark.django_db
def test_session_delete_revoque_et_journalise(admin_client):
    from apps.accounts import services as accounts_services
    from apps.accounts.models import DeviceSession as DS

    extra_session = accounts_services.session_for(admin_client.user)
    session_id = DS.objects.filter(user=admin_client.user).exclude(
        current_jti=RefreshToken(extra_session["refresh"])["jti"]
    ).first()
    target = DS.objects.get(current_jti=RefreshToken(extra_session["refresh"])["jti"])

    response = admin_client.delete(f"/api/admin/sessions/{target.id}")

    assert response.status_code == status.HTTP_204_NO_CONTENT
    target.refresh_from_db()
    assert target.revoked_at is not None
    assert AuditLog.objects.filter(action="session.revoke").exists()

    revoked_refresh = api_refresh(extra_session["refresh"])
    assert revoked_refresh.status_code == status.HTTP_401_UNAUTHORIZED


@pytest.mark.django_db
def test_session_delete_404_pour_session_d_un_autre_utilisateur(admin_client, db):
    from apps.accounts import services as accounts_services

    autre_admin = User.objects.create_user(
        email="autre-admin-session2@example.com", password=PASSWORD, is_verified=True, is_staff=True
    )
    autre_session = accounts_services.session_for(autre_admin)
    session_id = RefreshToken(autre_session["refresh"])["sid"]

    response = admin_client.delete(f"/api/admin/sessions/{session_id}")

    assert response.status_code == status.HTTP_404_NOT_FOUND


# --- seed_dev ------------------------------------------------------------------


@pytest.mark.django_db
def test_seed_dev_cree_store_settings_et_notifications(settings):
    from django.core.management import call_command

    settings.DEBUG = True

    call_command("seed_dev")

    assert StoreSettings.objects.filter(pk=StoreSettings.SINGLETON_PK).exists()
    admin = User.objects.get(email="admin@lajouzi.dev")
    assert AdminNotification.objects.filter(recipient=admin).count() == 3


@pytest.mark.django_db
def test_seed_dev_est_idempotent_pour_le_backoffice(settings):
    from django.core.management import call_command

    settings.DEBUG = True

    call_command("seed_dev")
    call_command("seed_dev")

    admin = User.objects.get(email="admin@lajouzi.dev")
    assert AdminNotification.objects.filter(recipient=admin).count() == 3
