"""Tests du Module 9 — pages de contenu et support (`apps.content`)."""
import pytest
from django.utils import timezone

from apps.backoffice.models import AdminNotification, AuditLog
from apps.content.models import Page, SupportTicket

SYSTEM_SLUGS = {
    "faq", "about", "terms", "privacy-policy", "return-refund-policy", "safety-privacy",
    "legal-notice", "account-deletion",
}


def err(response):
    return response.json()["error"]


def _page(slug="promo", **kw):
    data = dict(slug=slug, title_fr="Titre FR", body_fr="Corps FR")
    data.update(kw)
    return Page.objects.create(**data)


def _ticket(**kw):
    data = dict(name="Sara", email="s@example.com", subject="order", message="Un message assez long")
    data.update(kw)
    return SupportTicket.objects.create(**data)


# --- migration ---------------------------------------------------------------


@pytest.mark.django_db
def test_system_pages_created_by_migration():
    system = Page.objects.filter(is_system=True)
    assert set(system.values_list("slug", flat=True)) == SYSTEM_SLUGS
    assert all(p.title_fr for p in system)


@pytest.mark.django_db
def test_account_deletion_page_public_fr_and_en(api_client):
    r = api_client.get("/api/content/account-deletion")
    assert r.status_code == 200
    body = r.json()
    assert body["title"] == "Suppression du compte"
    assert "ma_tabti@esi.dz" in body["body"]
    r = api_client.get("/api/content/account-deletion?lang=en")
    assert r.status_code == 200
    body = r.json()
    assert body["title"] == "Account deletion"
    assert "You can delete your Wladi account" in body["body"]
    assert "ma_tabti@esi.dz" in body["body"]


@pytest.mark.django_db
def test_privacy_policy_rewritten_by_migration():
    from importlib import import_module

    mig = import_module("apps.content.migrations.0003_account_deletion_page")
    page = Page.objects.get(slug="privacy-policy")
    url = "https://ecom-webapp-delta.vercel.app/#/pages/account-deletion"
    assert page.body_fr != mig.PLACEHOLDER_FR
    assert page.body_en != mig.PLACEHOLDER_EN
    assert url in page.body_fr
    assert url in page.body_en


@pytest.mark.django_db
def test_account_deletion_is_system_page_admin_rules(admin_client):
    p = Page.objects.get(slug="account-deletion")
    assert p.is_system and p.is_published
    r = admin_client.delete(f"/api/admin/pages/{p.pk}")
    assert r.status_code == 422
    assert err(r)["code"] == "SYSTEM_PAGE"
    assert Page.objects.filter(pk=p.pk).exists()
    r = admin_client.patch(f"/api/admin/pages/{p.pk}", {"slug": "autre"}, format="json")
    assert r.status_code == 400
    r = admin_client.patch(
        f"/api/admin/pages/{p.pk}", {"slug": "account-deletion", "body_fr": "Nouveau corps"}, format="json"
    )
    assert r.status_code == 200
    p.refresh_from_db()
    assert p.body_fr == "Nouveau corps"


@pytest.mark.django_db
def test_migration_0003_forwards_preserves_customised_content():
    from importlib import import_module

    from django.apps import apps

    mig = import_module("apps.content.migrations.0003_account_deletion_page")
    privacy = Page.objects.get(slug="privacy-policy")
    privacy.body_fr, privacy.body_en = "Politique perso FR", "Custom policy EN"
    privacy.save()
    deletion = Page.objects.get(slug="account-deletion")
    deletion.body_fr = "Corps modifie"
    deletion.save()

    mig.forwards(apps, None)
    privacy.refresh_from_db()
    deletion.refresh_from_db()
    assert privacy.body_fr == "Politique perso FR"
    assert privacy.body_en == "Custom policy EN"
    assert deletion.body_fr == "Corps modifie"
    assert Page.objects.filter(slug="account-deletion").count() == 1

    # le texte provisoire, lui, est remplace
    Page.objects.filter(pk=privacy.pk).update(body_fr=mig.PLACEHOLDER_FR, body_en=mig.PLACEHOLDER_EN)
    mig.forwards(apps, None)
    privacy.refresh_from_db()
    assert privacy.body_fr == mig.PRIVACY_FR
    assert privacy.body_en == mig.PRIVACY_EN


@pytest.mark.django_db
def test_terms_first_draft_written_by_migration(client):
    """Migration 0004 : les CGU ne contiennent plus le texte provisoire (FR et EN)."""
    page = Page.objects.get(slug="terms")
    assert "à rédiger" not in page.body_fr and "to be written" not in page.body_en
    assert "14. Contact" in page.body_fr and "14. Contact" in page.body_en
    # Migration 0005 : plus de renvoi a la politique de retour (page encore vide).
    assert "Politique de retour" not in page.body_fr and "refund policy" not in page.body_en
    assert "7. Retours, échanges et remboursements" in page.body_fr
    r = client.get("/api/content/terms?lang=en")
    assert r.status_code == 200
    assert "ma_tabti@esi.dz" in r.json()["body"]


@pytest.mark.django_db
def test_migration_0004_keeps_customised_terms():
    import importlib

    from django.apps import apps as django_apps

    migration = importlib.import_module("apps.content.migrations.0004_terms_first_draft")
    Page.objects.filter(slug="terms").update(body_fr="CGU maison", body_en=migration.PLACEHOLDER_EN)
    migration.forwards(django_apps, None)
    page = Page.objects.get(slug="terms")
    assert page.body_fr == "CGU maison"
    assert page.body_en == migration.TERMS_EN


# --- public pages ------------------------------------------------------------


@pytest.mark.django_db
def test_content_list_public_only_published(api_client):
    _page("visible")
    _page("cachee", is_published=False)
    r = api_client.get("/api/content")
    assert r.status_code == 200
    body = r.json()
    slugs = [p["slug"] for p in body["data"]]
    assert "visible" in slugs
    assert "cachee" not in slugs
    assert set(SYSTEM_SLUGS) <= set(slugs)
    assert body["meta"]["total"] == len(body["data"])
    assert "body" not in body["data"][0]


@pytest.mark.django_db
def test_content_detail_default_french(api_client):
    _page("x", title_en="EN", body_en="Body EN")
    body = api_client.get("/api/content/x").json()
    assert body["title"] == "Titre FR"
    assert body["body"] == "Corps FR"


@pytest.mark.django_db
def test_content_detail_lang_en_and_fallback(api_client):
    _page("x", title_en="EN title", body_en="")
    body = api_client.get("/api/content/x?lang=en").json()
    assert body["title"] == "EN title"
    assert body["body"] == "Corps FR"  # repli FR


@pytest.mark.django_db
def test_content_detail_accept_language(api_client):
    _page("x", title_en="EN title", body_en="EN body")
    r = api_client.get("/api/content/x", HTTP_ACCEPT_LANGUAGE="en-US,en;q=0.9")
    assert r.json()["title"] == "EN title"


@pytest.mark.django_db
def test_content_detail_query_lang_wins_over_header(api_client):
    _page("x", title_en="EN title")
    r = api_client.get("/api/content/x?lang=fr", HTTP_ACCEPT_LANGUAGE="en")
    assert r.json()["title"] == "Titre FR"


@pytest.mark.django_db
def test_content_detail_unknown_lang_defaults_fr(api_client):
    _page("x", title_en="EN title")
    assert api_client.get("/api/content/x?lang=de").json()["title"] == "Titre FR"


@pytest.mark.django_db
def test_content_detail_404_unknown_and_unpublished(api_client):
    _page("off", is_published=False)
    for slug in ("off", "inconnue"):
        r = api_client.get(f"/api/content/{slug}")
        assert r.status_code == 404
        assert err(r)["code"] == "NOT_FOUND"


# --- support contact ---------------------------------------------------------


def _contact(**kw):
    data = {"subject": "order", "message": "Bonjour, où est ma commande ?"}
    data.update(kw)
    return data


@pytest.mark.django_db
def test_contact_guest_requires_name_and_email(api_client):
    r = api_client.post("/api/support/contact", _contact(), format="json")
    assert r.status_code == 400
    assert {"name", "email"} <= set(err(r)["details"])
    r = api_client.post("/api/support/contact", _contact(name="A"), format="json")
    assert r.status_code == 400
    assert "email" in err(r)["details"]
    assert SupportTicket.objects.count() == 0


@pytest.mark.django_db
def test_contact_guest_nominal_notifies_admins(api_client, admin_client):
    r = api_client.post(
        "/api/support/contact",
        _contact(name="Invité", email="inv@example.com", phone="0555 11 22 33",
                 order_number="lj-0042"),
        format="json",
    )
    assert r.status_code == 201
    ticket = SupportTicket.objects.get()
    assert ticket.id == r.json()["id"]
    assert ticket.status == "open"
    assert ticket.user is None
    assert ticket.order_number == "LJ-0042"
    assert ticket.phone == "0555112233"
    notif = AdminNotification.objects.get(recipient=admin_client.user)
    assert notif.kind == AdminNotification.Kind.SYSTEM
    assert notif.link == f"/help/support?ticket={ticket.pk}"


@pytest.mark.django_db
def test_contact_authenticated_infers_identity(auth_client):
    user = auth_client.user
    user.first_name, user.last_name, user.phone = "Sara", "Ali", "0555123456"
    user.save()
    r = auth_client.post("/api/support/contact", _contact(), format="json")
    assert r.status_code == 201
    ticket = SupportTicket.objects.get()
    assert ticket.user == user
    assert ticket.name == "Sara Ali"
    assert ticket.email == "tester@example.com"
    assert ticket.phone == "0555123456"


@pytest.mark.django_db
def test_contact_authenticated_without_name_falls_back_to_email(auth_client):
    auth_client.post("/api/support/contact", _contact(), format="json")
    assert SupportTicket.objects.get().name == "tester@example.com"


@pytest.mark.django_db
@pytest.mark.parametrize(
    "overrides,field",
    [
        ({"subject": "bogus"}, "subject"),
        ({"subject": ""}, "subject"),
        ({"message": "court"}, "message"),
        ({"message": "x" * 9}, "message"),
        ({"message": "x" * 2001}, "message"),
        ({"phone": "abc"}, "phone"),
    ],
)
def test_contact_validation_400(auth_client, overrides, field):
    r = auth_client.post("/api/support/contact", _contact(**overrides), format="json")
    assert r.status_code == 400
    assert field in err(r)["details"]


@pytest.mark.django_db
def test_contact_message_length_boundaries(auth_client):
    for n in (10, 2000):
        r = auth_client.post("/api/support/contact", _contact(message="x" * n), format="json")
        assert r.status_code == 201


@pytest.mark.django_db
def test_contact_all_subjects_accepted(auth_client):
    for s in ("order", "payment", "delivery", "product", "account", "other"):
        assert auth_client.post("/api/support/contact", _contact(subject=s), format="json").status_code == 201


@pytest.mark.django_db
def test_contact_throttled(api_client, settings):
    from rest_framework.throttling import SimpleRateThrottle

    monkey = dict(SimpleRateThrottle.THROTTLE_RATES)
    monkey["support_contact"] = "2/hour"
    SimpleRateThrottle.THROTTLE_RATES = monkey
    try:
        body = _contact(name="A", email="a@example.com")
        codes = [api_client.post("/api/support/contact", body, format="json").status_code for _ in range(3)]
    finally:
        SimpleRateThrottle.THROTTLE_RATES = {**monkey, "support_contact": "10/hour"}
    assert codes == [201, 201, 429]


# --- admin pages -------------------------------------------------------------


@pytest.mark.django_db
@pytest.mark.parametrize(
    "method,path",
    [("get", "/api/admin/pages"), ("post", "/api/admin/pages"),
     ("get", "/api/admin/pages/1"), ("patch", "/api/admin/pages/1"),
     ("delete", "/api/admin/pages/1"), ("get", "/api/admin/support"),
     ("get", "/api/admin/support/1"), ("patch", "/api/admin/support/1")],
)
def test_admin_routes_deny_customer_and_anonymous(api_client, auth_client, method, path):
    assert getattr(api_client, method)(path).status_code == 401
    assert getattr(auth_client, method)(path).status_code == 403


@pytest.mark.django_db
def test_admin_pages_list_search_sort_filter(admin_client):
    _page("aaa", title_fr="Alpha", is_published=False, position=50)
    _page("zzz", title_fr="Zeta", position=60)
    r = admin_client.get("/api/admin/pages?limit=100")
    assert r.status_code == 200
    body = r.json()
    assert body["meta"]["total"] == 10  # 8 pages systeme + 2
    assert [p["slug"] for p in body["data"]][-2:] == ["aaa", "zzz"]  # tri par position
    assert [p["slug"] for p in admin_client.get("/api/admin/pages?q=alpha").json()["data"]] == ["aaa"]
    assert admin_client.get("/api/admin/pages?is_published=false").json()["meta"]["total"] == 1
    r = admin_client.get("/api/admin/pages?sort=-slug&limit=100").json()["data"]
    assert r[0]["slug"] == "zzz"


@pytest.mark.django_db
def test_admin_page_create_logs_audit(admin_client):
    r = admin_client.post(
        "/api/admin/pages",
        {"slug": "nouvelle", "title_fr": "Nouvelle", "body_fr": "x", "is_system": True},
        format="json",
    )
    assert r.status_code == 201
    assert r.json()["is_system"] is False  # non modifiable via l'API
    assert AuditLog.objects.filter(action="page.create", actor=admin_client.user).count() == 1


@pytest.mark.django_db
@pytest.mark.parametrize(
    "payload,field",
    [
        ({"slug": "Bad Slug!", "title_fr": "T"}, "slug"),
        ({"slug": "ok"}, "title_fr"),
        ({"title_fr": "T"}, "slug"),
        ({"slug": "faq", "title_fr": "T"}, "slug"),  # doublon
        ({"slug": "ok", "title_fr": "T", "position": -1}, "position"),
    ],
)
def test_admin_page_create_validation(admin_client, payload, field):
    r = admin_client.post("/api/admin/pages", payload, format="json")
    assert r.status_code == 400
    assert field in err(r)["details"]


@pytest.mark.django_db
def test_admin_page_get_and_404(admin_client):
    p = _page()
    assert admin_client.get(f"/api/admin/pages/{p.pk}").json()["slug"] == "promo"
    for method in ("get", "patch", "delete"):
        assert getattr(admin_client, method)("/api/admin/pages/999999").status_code == 404


@pytest.mark.django_db
def test_admin_page_update_logs_and_skips_noop(admin_client):
    p = _page()
    r = admin_client.patch(f"/api/admin/pages/{p.pk}", {"is_published": False}, format="json")
    assert r.status_code == 200
    p.refresh_from_db()
    assert p.is_published is False
    assert AuditLog.objects.filter(action="page.update").count() == 1
    admin_client.patch(f"/api/admin/pages/{p.pk}", {"is_published": False}, format="json")
    assert AuditLog.objects.filter(action="page.update").count() == 1


@pytest.mark.django_db
def test_admin_system_page_slug_immutable_but_content_editable(admin_client):
    p = Page.objects.get(slug="faq")
    r = admin_client.patch(f"/api/admin/pages/{p.pk}", {"slug": "autre"}, format="json")
    assert r.status_code == 400
    assert "slug" in err(r)["details"]
    # même slug renvoyé + contenu modifié : accepté
    r = admin_client.patch(
        f"/api/admin/pages/{p.pk}", {"slug": "faq", "title_fr": "Nouvelle FAQ"}, format="json"
    )
    assert r.status_code == 200
    p.refresh_from_db()
    assert p.title_fr == "Nouvelle FAQ"


@pytest.mark.django_db
def test_admin_non_system_slug_editable(admin_client):
    p = _page()
    assert admin_client.patch(f"/api/admin/pages/{p.pk}", {"slug": "renomme"}, format="json").status_code == 200


@pytest.mark.django_db
def test_admin_delete_system_page_422(admin_client):
    p = Page.objects.get(slug="terms")
    r = admin_client.delete(f"/api/admin/pages/{p.pk}")
    assert r.status_code == 422
    assert err(r)["code"] == "SYSTEM_PAGE"
    assert Page.objects.filter(pk=p.pk).exists()
    assert not AuditLog.objects.filter(action="page.delete").exists()


@pytest.mark.django_db
def test_admin_delete_regular_page_logs(admin_client):
    p = _page()
    assert admin_client.delete(f"/api/admin/pages/{p.pk}").status_code == 204
    assert not Page.objects.filter(pk=p.pk).exists()
    assert AuditLog.objects.filter(action="page.delete").count() == 1


# --- admin support -----------------------------------------------------------


@pytest.mark.django_db
def test_admin_support_list_counts_filter_search(admin_client):
    _ticket(name="Alice", message="Ma commande est en retard", order_number="LJ-1")
    _ticket(name="Bob", email="bob@example.com", status="resolved")
    _ticket(name="Carl", status="resolved")
    r = admin_client.get("/api/admin/support")
    assert r.status_code == 200
    body = r.json()
    assert body["meta"]["total"] == 3
    assert body["meta"]["counts"] == {"open": 1, "resolved": 2}
    r = admin_client.get("/api/admin/support?status=open").json()
    assert [t["name"] for t in r["data"]] == ["Alice"]
    assert r["meta"]["counts"] == {"open": 1, "resolved": 2}  # compteurs globaux
    assert [t["name"] for t in admin_client.get("/api/admin/support?q=bob").json()["data"]] == ["Bob"]
    assert admin_client.get("/api/admin/support?sort=name").json()["data"][0]["name"] == "Alice"
    assert admin_client.get("/api/admin/support?sort=-name").json()["data"][0]["name"] == "Carl"


@pytest.mark.django_db
def test_admin_support_csv_export(admin_client):
    _ticket(name="Alice")
    r = admin_client.get("/api/admin/support?export=csv")
    assert r.status_code == 200
    assert r["Content-Type"].startswith("text/csv")
    content = b"".join(r.streaming_content).decode("utf-8-sig")
    assert "Alice" in content
    assert content.splitlines()[0].startswith("Date")


@pytest.mark.django_db
def test_admin_support_detail_and_404(admin_client):
    t = _ticket()
    body = admin_client.get(f"/api/admin/support/{t.pk}").json()
    assert body["subject_label"] == "Commande"
    assert body["resolved_by_email"] is None
    assert admin_client.get("/api/admin/support/999999").status_code == 404
    assert admin_client.patch("/api/admin/support/999999", {}, format="json").status_code == 404


@pytest.mark.django_db
def test_admin_support_resolve_then_reopen(admin_client):
    t = _ticket()
    r = admin_client.patch(
        f"/api/admin/support/{t.pk}", {"status": "resolved", "admin_note": "Rappelé"}, format="json"
    )
    assert r.status_code == 200
    t.refresh_from_db()
    assert t.status == "resolved"
    assert t.admin_note == "Rappelé"
    assert t.resolved_at is not None
    assert t.resolved_by == admin_client.user
    assert r.json()["resolved_by_email"] == admin_client.user.email
    log = AuditLog.objects.get(action="support.update")
    assert log.target_id == str(t.pk)

    r = admin_client.patch(f"/api/admin/support/{t.pk}", {"status": "open"}, format="json")
    assert r.status_code == 200
    t.refresh_from_db()
    assert t.status == "open"
    assert t.resolved_at is None
    assert t.resolved_by is None
    assert AuditLog.objects.filter(action="support.update").count() == 2


@pytest.mark.django_db
def test_admin_support_resolve_twice_keeps_resolved_at(admin_client):
    t = _ticket(status="resolved", resolved_at=timezone.now())
    stamp = t.resolved_at
    admin_client.patch(f"/api/admin/support/{t.pk}", {"status": "resolved"}, format="json")
    t.refresh_from_db()
    assert t.resolved_at == stamp
    assert not AuditLog.objects.filter(action="support.update").exists()


@pytest.mark.django_db
def test_admin_support_patch_validation(admin_client):
    t = _ticket()
    r = admin_client.patch(f"/api/admin/support/{t.pk}", {"status": "nope"}, format="json")
    assert r.status_code == 400
    assert "status" in err(r)["details"]
    r = admin_client.patch(f"/api/admin/support/{t.pk}", {"admin_note": "x" * 501}, format="json")
    assert r.status_code == 400
    assert "admin_note" in err(r)["details"]
    assert admin_client.patch(f"/api/admin/support/{t.pk}", {"admin_note": "x" * 500}, format="json").status_code == 200


def test_manage_check_is_clean():
    from django.core.management import call_command

    call_command("check")
