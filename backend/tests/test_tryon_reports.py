"""Module 15 — signalement d'une image generee par IA (client) et moderation (admin).

Aucun appel reseau reel : le worker est simule par `services.process` + `FakeClient`.
"""
import csv
import io
import os
import uuid
from datetime import timedelta

import pytest
from django.utils import timezone

from apps.backoffice.models import AdminNotification, AuditLog
from apps.tryon import services
from apps.tryon.models import TryOnReport, TryOnRequest, TryOnResult, TryOnSettings
from tests.test_tryon import (  # noqa: F401  (fixtures `user` / `other_client` reutilisees)
    FakeClient,
    bottom,
    client_for,
    create,
    generated,
    make_user,
    other_client,
    top,
    user,
)

LIST_URL = "/api/admin/tryon/reports"


@pytest.fixture(autouse=True)
def _media_tmp(settings, tmp_path):
    settings.MEDIA_ROOT = tmp_path


# --- helpers -----------------------------------------------------------------------


def succeeded(user, *products, mannequin="6-9"):
    """Rendu `succeeded` (image ecrite sur le stockage temporaire) demande par `user`."""
    result, _ = create(user, *(products or (top(),)), mannequin=mannequin)
    return services.process(result, client=FakeClient(generated()))


def report_url(result):
    return f"/api/tryon/{result.pk}/report"


def detail_url(result):
    return f"/api/tryon/{result.pk}"


def send(client, result, reason="inappropriate", **extra):
    return client.post(report_url(result), {"reason": reason, **extra}, format="json")


def moderate(client, report, decision):
    return client.patch(f"{LIST_URL}/{report.pk}", {"status": decision}, format="json")


@pytest.fixture
def customer(user):
    return client_for(user)


@pytest.fixture
def render(user):
    return succeeded(user)


# --- POST /api/tryon/<id>/report ---------------------------------------------------


@pytest.mark.django_db
def test_report_requires_auth(api_client, render):
    assert send(api_client, render).status_code == 401
    assert TryOnReport.objects.count() == 0


@pytest.mark.django_db
def test_report_unknown_result_404(customer):
    r = customer.post(f"/api/tryon/{uuid.uuid4()}/report", {"reason": "other"}, format="json")
    assert r.status_code == 404
    assert r.json()["error"]["code"] == "NOT_FOUND"


@pytest.mark.django_db
def test_report_by_non_requester_404(other_client, render):
    r = send(other_client, render)
    assert r.status_code == 404
    assert TryOnReport.objects.count() == 0


@pytest.mark.django_db
@pytest.mark.parametrize("body", [
    {},
    {"comment": "sans motif"},
    {"reason": "nope"},
    {"reason": ""},
    {"reason": "other", "comment": "x" * 501},
])
def test_report_validation_400(customer, render, body):
    r = customer.post(report_url(render), body, format="json")
    assert r.status_code == 400
    assert r.json()["error"]["code"] == "VALIDATION_ERROR"
    assert TryOnReport.objects.count() == 0


@pytest.mark.django_db
def test_report_validation_details_name_the_field(customer, render):
    details = customer.post(report_url(render), {"reason": "x"}, format="json").json()[
        "error"]["details"]
    assert "reason" in details
    details = customer.post(report_url(render), {"reason": "other", "comment": "y" * 501},
                            format="json").json()["error"]["details"]
    assert "comment" in details


@pytest.mark.django_db
def test_report_comment_500_chars_accepted(customer, render):
    r = send(customer, render, "other", comment="x" * 500)
    assert r.status_code == 201
    assert len(TryOnReport.objects.get().comment) == 500


@pytest.mark.django_db
@pytest.mark.parametrize("reason", ["inappropriate", "distorted", "inaccurate", "other"])
def test_report_each_reason_accepted(customer, render, reason):
    r = send(customer, render, reason)
    assert r.status_code == 201
    assert r.json() == {"reason": reason, "comment": "", "reported": True}


@pytest.mark.django_db
@pytest.mark.parametrize("state", ["pending", "processing", "failed"])
def test_report_not_succeeded_409(user, customer, state):
    result, _ = create(user, top())
    TryOnResult.objects.filter(pk=result.pk).update(status=state)
    r = send(customer, result)
    assert r.status_code == 409
    assert r.json()["error"]["code"] == "TRYON_NOT_REPORTABLE"
    assert TryOnReport.objects.count() == 0
    assert AdminNotification.objects.count() == 0


@pytest.mark.django_db
def test_report_created_then_updated(customer, user, render, admin_client):
    first = send(customer, render, "distorted", comment="  trop flou  ")
    assert first.status_code == 201
    assert first.json() == {"reason": "distorted", "comment": "trop flou", "reported": True}
    report = TryOnReport.objects.get()
    assert report.user == user and report.result == render
    assert report.status == TryOnReport.Status.OPEN and report.resolved_at is None

    second = send(customer, render, "other", comment="  finalement autre  ")
    assert second.status_code == 200
    assert second.json() == {"reason": "other", "comment": "finalement autre",
                             "reported": True}
    assert TryOnReport.objects.count() == 1  # meme ligne mise a jour
    updated = TryOnReport.objects.get()
    assert updated.pk == report.pk
    assert updated.reason == "other" and updated.comment == "finalement autre"


@pytest.mark.django_db
def test_report_comment_defaults_to_empty(customer, render):
    r = customer.post(report_url(render), {"reason": "inaccurate", "comment": ""}, format="json")
    assert r.status_code == 201 and r.json()["comment"] == ""


@pytest.mark.django_db
def test_report_alerts_admins_on_creation_only(customer, render, admin_client):
    send(customer, render, "inappropriate")
    alert = AdminNotification.objects.get(recipient=admin_client.user)
    assert alert.link == "/settings/tryon"
    assert alert.title == "Essayage IA : image signalée"
    assert "Choquante" in alert.body and "T-shirt" in alert.body
    send(customer, render, "other", comment="maj")
    send(customer, render, "distorted")
    assert AdminNotification.objects.filter(recipient=admin_client.user).count() == 1


@pytest.mark.django_db
def test_report_failed_attempt_creates_no_alert(customer, user, admin_client):
    result, _ = create(user, top())
    send(customer, result)
    assert AdminNotification.objects.count() == 0


@pytest.mark.django_db
def test_report_works_when_tryon_disabled(customer, render):
    config = TryOnSettings.load()
    config.enabled = False
    config.save()
    assert send(customer, render).status_code == 201


@pytest.mark.django_db
def test_report_works_without_openrouter_key(customer, render, settings):
    settings.OPENROUTER_API_KEY = ""
    assert send(customer, render).status_code == 201


@pytest.mark.django_db
def test_report_by_cache_hit_requester(render, other_client):
    """Un autre client qui a obtenu le meme rendu (cache) peut le signaler lui aussi."""
    from apps.tryon.models import TryOnResult as Result

    items = [render.items[i]["product_id"] for i in range(len(render.items))]
    r = other_client.post("/api/tryon", {"product_ids": items, "mannequin": "6-9"},
                          format="json")
    assert r.status_code == 200
    assert Result.objects.filter(pk=render.pk).exists()
    assert send(other_client, render, "inaccurate").status_code == 201
    assert TryOnReport.objects.filter(result=render).count() == 1


@pytest.mark.django_db
def test_report_throttled_after_20_per_hour(customer, other_client, render):
    codes = [send(customer, render).status_code for _ in range(21)]
    assert codes == [201] + [200] * 19 + [429]
    assert send(customer, render).json()["error"]["code"] == "TOO_MANY_REQUESTS"
    # Le plafond est par client : un autre client n'est pas bloque.
    other = other_client.user
    TryOnRequest.objects.create(user=other, result=render, cache_hit=True, counted=False)
    assert send(other_client, render).status_code == 201


@pytest.mark.django_db
def test_report_throttle_rate_is_configured():
    from django.conf import settings as dj_settings

    assert dj_settings.REST_FRAMEWORK["DEFAULT_THROTTLE_RATES"]["tryon_report"] == "20/hour"


# --- `reported` dans la reponse du rendu -----------------------------------------


@pytest.mark.django_db
def test_detail_reported_false_by_default_then_true(customer, render):
    assert customer.get(detail_url(render)).json()["reported"] is False
    send(customer, render)
    assert customer.get(detail_url(render)).json()["reported"] is True


@pytest.mark.django_db
def test_detail_reported_false_for_other_client(customer, other_client, render):
    send(customer, render)
    TryOnRequest.objects.create(user=other_client.user, result=render, cache_hit=True,
                                counted=False)
    assert other_client.get(detail_url(render)).json()["reported"] is False


@pytest.mark.django_db
def test_create_response_reported(customer, other_client, render):
    ids = [i["product_id"] for i in render.items]
    body = {"product_ids": ids, "mannequin": "6-9"}
    assert customer.post("/api/tryon", body, format="json").json()["reported"] is False
    send(customer, render)
    again = customer.post("/api/tryon", body, format="json")
    assert again.status_code == 200 and again.json()["reported"] is True
    other = other_client.post("/api/tryon", body, format="json")
    assert other.status_code == 200 and other.json()["reported"] is False


@pytest.mark.django_db
def test_create_pending_reported_false(customer):
    r = customer.post("/api/tryon", {"product_ids": [str(top().pk)], "mannequin": "6-9"},
                      format="json")
    assert r.status_code == 202 and r.json()["reported"] is False


@pytest.mark.django_db
def test_detail_reported_false_once_resolved_as_kept(customer, admin_client, render):
    send(customer, render)
    report = TryOnReport.objects.get()
    assert moderate(admin_client, report, "kept").status_code == 200
    assert customer.get(detail_url(render)).json()["reported"] is False


# --- GET /api/admin/tryon/reports ----------------------------------------------------


@pytest.mark.django_db
def test_admin_list_auth(api_client, auth_client, admin_client):
    assert api_client.get(LIST_URL).status_code == 401
    assert auth_client.get(LIST_URL).status_code == 403
    assert admin_client.get(LIST_URL).status_code == 200
    assert api_client.patch(f"{LIST_URL}/1", {"status": "kept"}, format="json").status_code == 401
    assert auth_client.patch(f"{LIST_URL}/1", {"status": "kept"},
                             format="json").status_code == 403


@pytest.mark.django_db
def test_admin_list_empty(admin_client):
    body = admin_client.get(LIST_URL).json()
    assert body["data"] == []
    assert body["meta"] == {"page": 1, "limit": 20, "total": 0,
                            "counts": {"all": 0, "open": 0, "handled": 0}}


@pytest.mark.django_db
def test_admin_list_row_shape(customer, user, render, admin_client):
    user.first_name, user.last_name = "Samira", "Benali"
    user.save()
    send(customer, render, "distorted", comment="Main déformée")
    row = admin_client.get(LIST_URL).json()["data"][0]
    report = TryOnReport.objects.get()
    assert set(row) == {"id", "status", "reason", "reason_label", "comment", "customer",
                        "render", "created_at", "resolved_at", "resolved_by"}
    assert row["id"] == report.pk and row["status"] == "open"
    assert row["reason"] == "distorted" and row["reason_label"] == "Déformée ou ratée"
    assert row["comment"] == "Main déformée"
    assert row["customer"] == {"id": str(user.pk), "name": "Samira Benali",
                               "email": "essayeur@example.com"}
    assert row["render"]["id"] == str(render.pk)
    assert row["render"]["image_url"].startswith("http")
    assert row["render"]["mannequin"] == "6-9"
    assert row["render"]["items"] == [{"name": "T-shirt", "slot": "top"}]
    assert row["resolved_at"] is None and row["resolved_by"] is None


@pytest.mark.django_db
def test_admin_list_customer_name_fallback(customer, render, admin_client):
    send(customer, render)
    row = admin_client.get(LIST_URL).json()["data"][0]
    assert row["customer"]["name"] == "Client"


def three_reports(user, django_user_model):
    """Trois signalements sur trois rendus : un traite 'kept', un 'withdrawn', un ouvert."""
    users = [user, make_user(django_user_model, "b@example.com"),
             make_user(django_user_model, "c@example.com")]
    makers = [lambda: top("T-shirt"), lambda: bottom("Jean slim"),
              lambda: make_product_shoes()]
    rows = []
    for u, make in zip(users, makers):
        result = succeeded(u, make())
        rows.append(services.report_result(u, result.pk, reason="other",
                                           comment=f"note {u.email}")[0])
    return users, rows


def make_product_shoes():
    from tests.test_catalog import make_product

    return make_product("Baskets", with_image=True)


@pytest.mark.django_db
def test_admin_list_tabs_and_counts(user, django_user_model, admin_client):
    _, rows = three_reports(user, django_user_model)
    moderate(admin_client, rows[0], "kept")
    moderate(admin_client, rows[1], "withdrawn")
    counts = {"all": 3, "open": 1, "handled": 2}
    for tab, expected in counts.items():
        body = admin_client.get(LIST_URL, {"tab": tab}).json()
        assert body["meta"]["total"] == expected
        assert body["meta"]["counts"] == counts  # les compteurs ignorent l'onglet
    open_rows = admin_client.get(LIST_URL, {"tab": "open"}).json()["data"]
    assert [r["id"] for r in open_rows] == [rows[2].pk]
    handled = admin_client.get(LIST_URL, {"tab": "handled"}).json()["data"]
    assert {r["status"] for r in handled} == {"kept", "withdrawn"}
    assert admin_client.get(LIST_URL).json()["meta"]["total"] == 3
    assert admin_client.get(LIST_URL, {"tab": "bogus"}).json()["meta"]["total"] == 3


@pytest.mark.django_db
def test_admin_list_search(user, django_user_model, admin_client):
    three_reports(user, django_user_model)
    by_email = admin_client.get(LIST_URL, {"q": "b@example"}).json()
    assert by_email["meta"]["total"] == 1
    assert by_email["data"][0]["customer"]["email"] == "b@example.com"
    by_comment = admin_client.get(LIST_URL, {"q": "NOTE c@"}).json()
    assert by_comment["meta"]["total"] == 1
    assert by_comment["meta"]["counts"]["all"] == 1  # compteurs : recherche appliquee
    assert admin_client.get(LIST_URL, {"q": "zzz-inconnu"}).json()["data"] == []


@pytest.mark.django_db
def test_admin_list_sort_and_pagination(user, django_user_model, admin_client):
    _, rows = three_reports(user, django_user_model)
    TryOnReport.objects.filter(pk=rows[0].pk).update(reason="inaccurate")
    TryOnReport.objects.filter(pk=rows[1].pk).update(reason="distorted")
    TryOnReport.objects.filter(pk=rows[2].pk).update(reason="other")
    newest = admin_client.get(LIST_URL).json()["data"]
    assert [r["id"] for r in newest] == [rows[2].pk, rows[1].pk, rows[0].pk]
    asc = admin_client.get(LIST_URL, {"sort": "reason"}).json()["data"]
    assert [r["reason"] for r in asc] == ["distorted", "inaccurate", "other"]
    desc = admin_client.get(LIST_URL, {"sort": "-reason"}).json()["data"]
    assert [r["reason"] for r in desc] == ["other", "inaccurate", "distorted"]
    junk = admin_client.get(LIST_URL, {"sort": "user__password"})
    assert junk.status_code == 200 and junk.json()["meta"]["total"] == 3
    page2 = admin_client.get(LIST_URL, {"limit": 2, "page": 2}).json()
    assert page2["meta"] == {"page": 2, "limit": 2, "total": 3,
                             "counts": {"all": 3, "open": 3, "handled": 0}}
    assert [r["id"] for r in page2["data"]] == [rows[0].pk]


@pytest.mark.django_db
def test_admin_list_export_csv(user, django_user_model, admin_client):
    three_reports(user, django_user_model)
    TryOnReport.objects.filter(comment__contains="b@").update(comment="=cmd()")
    r = admin_client.get(LIST_URL, {"export": "csv", "tab": "open"})
    assert r.status_code == 200
    assert r["Content-Type"].startswith("text/csv")
    assert "signalements-essayage-" in r["Content-Disposition"]
    text = b"".join(r.streaming_content).decode("utf-8").lstrip("\ufeff")
    rows = list(csv.reader(io.StringIO(text), delimiter=";"))
    assert rows[0] == ["Date", "Motif", "Commentaire", "Client", "Articles", "Mannequin",
                       "Statut", "Traité le", "Traité par"]
    assert len(rows) == 4
    assert {row[3] for row in rows[1:]} == {"essayeur@example.com", "b@example.com",
                                            "c@example.com"}
    assert any(row[2] == "'=cmd()" for row in rows[1:])  # injection de formule neutralisee
    assert all(row[1] == "Autre problème" and row[6] == "À traiter" for row in rows[1:])
    assert {row[4] for row in rows[1:]} == {"T-shirt", "Jean slim", "Baskets"}
    assert admin_client.get(LIST_URL, {"export": "csv", "tab": "handled"}) is not None


@pytest.mark.django_db
def test_admin_list_export_csv_respects_tab(user, django_user_model, admin_client):
    _, rows = three_reports(user, django_user_model)
    moderate(admin_client, rows[0], "kept")
    r = admin_client.get(LIST_URL, {"export": "csv", "tab": "handled"})
    text = b"".join(r.streaming_content).decode("utf-8").lstrip("\ufeff")
    lines = list(csv.reader(io.StringIO(text), delimiter=";"))
    assert len(lines) == 2
    assert lines[1][6] == "Image gardée" and lines[1][8] == "admin-tester@example.com"


# --- PATCH /api/admin/tryon/reports/<id> ---------------------------------------------


@pytest.mark.django_db
@pytest.mark.parametrize("body", [{}, {"status": "open"}, {"status": "nope"}, {"status": ""},
                                  {"status": "resolved"}])
def test_moderate_validation_400(customer, render, admin_client, body):
    send(customer, render)
    report = TryOnReport.objects.get()
    r = admin_client.patch(f"{LIST_URL}/{report.pk}", body, format="json")
    assert r.status_code == 400
    assert r.json()["error"]["code"] == "VALIDATION_ERROR"
    assert "status" in r.json()["error"]["details"]
    report.refresh_from_db()
    assert report.status == "open"
    assert AuditLog.objects.filter(action__startswith="tryon.report").count() == 0


@pytest.mark.django_db
def test_moderate_unknown_404(admin_client):
    r = moderate(admin_client, type("R", (), {"pk": 999999})(), "kept")
    assert r.status_code == 404


@pytest.mark.django_db
def test_moderate_kept(customer, user, render, admin_client):
    send(customer, render, "distorted")
    report = TryOnReport.objects.get()
    path = render.image.path
    assert os.path.exists(path)
    r = moderate(admin_client, report, "kept")
    assert r.status_code == 200
    row = r.json()
    assert row["id"] == report.pk and row["status"] == "kept"
    assert row["resolved_at"] is not None
    assert row["resolved_by"] == "admin-tester@example.com"
    assert row["render"]["image_url"].startswith("http")
    report.refresh_from_db()
    assert report.status == "kept" and report.resolved_by == admin_client.user
    assert report.resolved_at is not None
    log = AuditLog.objects.get(action="tryon.report.kept")
    assert log.actor == admin_client.user
    assert log.target_type == "tryon.tryonresult" and log.target_id == str(render.pk)
    assert log.changes == {"reports": 1, "reason": "distorted"}
    # Image toujours servie, rendu intact.
    render.refresh_from_db()
    assert render.status == "succeeded" and os.path.exists(path)
    body = customer.get(detail_url(render)).json()
    assert body["status"] == "succeeded" and body["image_url"] and body["reported"] is False


@pytest.mark.django_db
def test_kept_allows_a_new_report(customer, render, admin_client):
    send(customer, render)
    moderate(admin_client, TryOnReport.objects.get(), "kept")
    again = send(customer, render, "other")
    assert again.status_code == 201
    assert TryOnReport.objects.count() == 2
    assert TryOnReport.objects.filter(status="open").count() == 1
    assert customer.get(detail_url(render)).json()["reported"] is True


@pytest.mark.django_db
@pytest.mark.parametrize("first,second", [("kept", "kept"), ("kept", "withdrawn"),
                                          ("withdrawn", "kept"), ("withdrawn", "withdrawn")])
def test_moderate_already_resolved_409(customer, render, admin_client, first, second):
    send(customer, render)
    report = TryOnReport.objects.get()
    assert moderate(admin_client, report, first).status_code == 200
    r = moderate(admin_client, report, second)
    assert r.status_code == 409
    assert r.json()["error"]["code"] == "TRYON_REPORT_RESOLVED"
    report.refresh_from_db()
    assert report.status == first
    assert AuditLog.objects.filter(action__startswith="tryon.report").count() == 1


@pytest.mark.django_db
def test_decision_applies_to_all_open_reports_of_the_image_only(
        user, customer, other_client, admin_client, django_capture_on_commit_callbacks):
    render_a = succeeded(user)
    render_b = succeeded(user, bottom("Jean slim"))
    # Un second client partage le rendu A (cache) et le signale aussi.
    TryOnRequest.objects.create(user=other_client.user, result=render_a, cache_hit=True,
                                counted=False)
    send(customer, render_a, "inappropriate")
    send(other_client, render_a, "distorted")
    send(customer, render_b, "other")
    report_a1 = TryOnReport.objects.get(user=user, result=render_a)
    report_a2 = TryOnReport.objects.get(user=other_client.user, result=render_a)
    report_b = TryOnReport.objects.get(result=render_b)

    with django_capture_on_commit_callbacks(execute=True):
        r = moderate(admin_client, report_a1, "withdrawn")
    assert r.status_code == 200
    for report in (report_a1, report_a2, report_b):
        report.refresh_from_db()
    assert report_a1.status == report_a2.status == "withdrawn"
    assert report_a1.resolved_by == report_a2.resolved_by == admin_client.user
    assert report_a1.resolved_at == report_a2.resolved_at is not None
    assert report_b.status == "open" and report_b.resolved_at is None
    render_b.refresh_from_db()
    assert render_b.status == "succeeded" and os.path.exists(render_b.image.path)
    log = AuditLog.objects.get(action="tryon.report.withdrawn")
    assert log.changes["reports"] == 2
    # Un signalement deja couvert par la decision ne peut plus etre traite.
    assert moderate(admin_client, report_a2, "kept").status_code == 409
    # Les deux signalements traites disparaissent de l'onglet « a traiter ».
    assert admin_client.get(LIST_URL, {"tab": "open"}).json()["meta"]["total"] == 1


# --- withdrawn -------------------------------------------------------------------------


@pytest.mark.django_db
def test_withdrawn_deletes_file_after_commit_and_fails_render(
        customer, user, render, admin_client, django_capture_on_commit_callbacks):
    send(customer, render)
    report = TryOnReport.objects.get()
    path = render.image.path
    assert os.path.exists(path)
    with django_capture_on_commit_callbacks(execute=False) as callbacks:
        r = moderate(admin_client, report, "withdrawn")
        assert r.status_code == 200
        assert os.path.exists(path)  # pas de suppression avant le commit
    assert len(callbacks) == 1
    callbacks[0]()
    assert not os.path.exists(path)

    row = r.json()
    assert row["status"] == "withdrawn" and row["render"]["image_url"] is None
    render.refresh_from_db()
    assert render.status == "failed" and render.error_code == "TRYON_WITHDRAWN"
    assert not render.image
    log = AuditLog.objects.get(action="tryon.report.withdrawn")
    assert log.changes == {"reports": 1, "reason": "inappropriate"}


@pytest.mark.django_db
def test_withdrawn_client_sees_dedicated_message(
        customer, render, admin_client, django_capture_on_commit_callbacks):
    send(customer, render)
    with django_capture_on_commit_callbacks(execute=True):
        moderate(admin_client, TryOnReport.objects.get(), "withdrawn")
    body = customer.get(detail_url(render)).json()
    assert body["status"] == "failed" and body["image_url"] is None
    assert body["reported"] is False
    assert body["error"]["code"] == "TRYON_WITHDRAWN"
    assert body["error"]["message"] == (
        "Cette image a été retirée. Vous pouvez demander un nouveau rendu.")


@pytest.mark.django_db
def test_withdrawn_hides_image_from_other_clients_sharing_the_render(
        customer, other_client, render, admin_client, django_capture_on_commit_callbacks):
    TryOnRequest.objects.create(user=other_client.user, result=render, cache_hit=True,
                                counted=False)
    send(customer, render)
    with django_capture_on_commit_callbacks(execute=True):
        moderate(admin_client, TryOnReport.objects.get(), "withdrawn")
    body = other_client.get(detail_url(render)).json()
    assert body["status"] == "failed" and body["image_url"] is None
    assert body["error"]["code"] == "TRYON_WITHDRAWN"


@pytest.mark.django_db
def test_withdrawn_render_cannot_be_reported(
        customer, render, admin_client, django_capture_on_commit_callbacks):
    send(customer, render)
    with django_capture_on_commit_callbacks(execute=True):
        moderate(admin_client, TryOnReport.objects.get(), "withdrawn")
    r = send(customer, render)
    assert r.status_code == 409 and r.json()["error"]["code"] == "TRYON_NOT_REPORTABLE"


@pytest.mark.django_db
def test_withdrawn_gives_quota_back(
        customer, user, render, admin_client, django_capture_on_commit_callbacks):
    assert services.user_quota(user)["used"] == 1
    send(customer, render)
    with django_capture_on_commit_callbacks(execute=True):
        moderate(admin_client, TryOnReport.objects.get(), "withdrawn")
    assert services.user_quota(user)["used"] == 0
    assert services.user_quota(user)["remaining"] == 5


@pytest.mark.django_db
def test_withdrawn_outfit_can_be_regenerated_with_new_file_name(
        customer, user, render, admin_client, django_capture_on_commit_callbacks):
    old_name = render.image.name
    old_path = render.image.path
    product_ids = [i["product_id"] for i in render.items]
    send(customer, render)
    with django_capture_on_commit_callbacks(execute=True):
        moderate(admin_client, TryOnReport.objects.get(), "withdrawn")
    assert not os.path.exists(old_path)

    r = customer.post("/api/tryon", {"product_ids": product_ids, "mannequin": "6-9"},
                      format="json")
    assert r.status_code == 202
    assert r.json()["id"] == str(render.pk) and r.json()["status"] == "pending"
    assert r.json()["reported"] is False and r.json()["error"] is None
    assert r.json()["quota"]["used"] == 1

    redo = services.process(TryOnResult.objects.get(pk=render.pk),
                            client=FakeClient(generated()))
    assert redo.status == "succeeded" and redo.error_code == ""
    assert redo.image.name != old_name
    assert os.path.exists(redo.image.path)
    assert not os.path.exists(old_path)
    assert redo.image.name.startswith(old_name[:2]) and redo.image.name.endswith(".webp")

    body = customer.get(detail_url(render)).json()
    assert body["status"] == "succeeded" and body["image_url"].endswith(redo.image.name.split(
        "/")[-1])
    assert body["reported"] is False
    # Nouveau signalement possible sur l'image refaite : nouvelle ligne.
    again = send(customer, render, "distorted")
    assert again.status_code == 201
    assert TryOnReport.objects.count() == 2
    assert sorted(TryOnReport.objects.values_list("status", flat=True)) == ["open", "withdrawn"]
    assert customer.get(detail_url(render)).json()["reported"] is True


@pytest.mark.django_db
def test_withdrawn_alert_not_duplicated_and_old_report_not_reopened(
        customer, render, admin_client, django_capture_on_commit_callbacks):
    send(customer, render)
    old = TryOnReport.objects.get()
    with django_capture_on_commit_callbacks(execute=True):
        moderate(admin_client, old, "withdrawn")
    ids = [i["product_id"] for i in render.items]
    customer.post("/api/tryon", {"product_ids": ids, "mannequin": "6-9"}, format="json")
    services.process(TryOnResult.objects.get(pk=render.pk), client=FakeClient(generated()))
    send(customer, render)
    old.refresh_from_db()
    assert old.status == "withdrawn"
    assert AdminNotification.objects.filter(recipient=admin_client.user).count() == 2


@pytest.mark.django_db
def test_withdrawn_file_not_deleted_when_transaction_rolls_back(
        customer, render, admin_client, django_capture_on_commit_callbacks):
    """Le fichier n'est supprime qu'apres commit : si la transaction est annulee, il reste."""
    from django.db import transaction

    send(customer, render)
    report = TryOnReport.objects.get()
    path = render.image.path
    with django_capture_on_commit_callbacks(execute=True) as callbacks:
        with pytest.raises(RuntimeError):
            with transaction.atomic():
                services.moderate_report(report, "withdrawn", actor=admin_client.user)
                raise RuntimeError("rollback")
    assert callbacks == []
    assert os.path.exists(path)
    render.refresh_from_db()
    report.refresh_from_db()
    assert render.status == "succeeded" and report.status == "open"


# --- cleanup / stats / suppression de compte ------------------------------------------


@pytest.mark.django_db
def test_cleanup_keeps_render_with_open_report(customer, user, render, admin_client, settings):
    settings.TRYON_RETENTION_DAYS = 30
    send(customer, render)
    TryOnResult.objects.filter(pk=render.pk).update(
        last_used_at=timezone.now() - timedelta(days=200))
    assert services.cleanup() == 0
    assert TryOnResult.objects.filter(pk=render.pk).exists()
    # Une fois traite (garde), le rendu inutilise redevient purgeable.
    moderate(admin_client, TryOnReport.objects.get(), "kept")
    assert os.path.exists(render.image.path)
    assert services.cleanup() == 1
    assert not TryOnResult.objects.filter(pk=render.pk).exists()


@pytest.mark.django_db
def test_cleanup_ignores_only_open_reports_of_the_same_render(user, django_user_model,
                                                              settings):
    settings.TRYON_RETENTION_DAYS = 30
    reported = succeeded(user, top("T-shirt"))
    plain = succeeded(user, bottom("Jean slim"))
    services.report_result(user, reported.pk, reason="other")
    old = timezone.now() - timedelta(days=200)
    TryOnResult.objects.update(last_used_at=old)
    assert services.cleanup() == 1
    assert TryOnResult.objects.filter(pk=reported.pk).exists()
    assert not TryOnResult.objects.filter(pk=plain.pk).exists()


@pytest.mark.django_db
def test_cleanup_withdrawn_render_kept_7_days_purged_after_retention(
        customer, render, admin_client, settings, django_capture_on_commit_callbacks):
    settings.TRYON_RETENTION_DAYS = 30
    send(customer, render)
    with django_capture_on_commit_callbacks(execute=True):
        moderate(admin_client, TryOnReport.objects.get(), "withdrawn")
    now = timezone.now()
    # Echec classique de plus de 7 jours : purge. Rendu retire : conserve.
    TryOnResult.objects.filter(pk=render.pk).update(
        completed_at=now - timedelta(days=8), last_used_at=now - timedelta(days=8))
    other_failed = TryOnResult.objects.create(
        cache_key="a" * 64, status="failed", error_code="TRYON_REJECTED", mannequin="6-9",
        prompt_version="1", last_used_at=now - timedelta(days=8),
        completed_at=now - timedelta(days=8))
    assert services.cleanup(now=now) == 1
    assert not TryOnResult.objects.filter(pk=other_failed.pk).exists()
    assert TryOnResult.objects.filter(pk=render.pk).exists()
    # Passe la retention : purge (le signalement traite part avec le rendu).
    assert services.cleanup(now=now + timedelta(days=31)) == 1
    assert not TryOnResult.objects.filter(pk=render.pk).exists()
    assert TryOnReport.objects.count() == 0


@pytest.mark.django_db
def test_stats_withdrawn_counts_as_generation_not_failure(
        customer, render, admin_client, monkeypatch, django_capture_on_commit_callbacks):
    monkeypatch.setattr(services, "openrouter_credits", lambda: None)
    before = admin_client.get("/api/admin/tryon/stats").json()
    assert before["today"]["generations"] == 1 and before["today"]["failures"] == 0
    send(customer, render)
    with django_capture_on_commit_callbacks(execute=True):
        moderate(admin_client, TryOnReport.objects.get(), "withdrawn")
    after = admin_client.get("/api/admin/tryon/stats").json()
    assert after["today"]["generations"] == 1
    assert after["today"]["failures"] == 0
    assert after["last_30_days"]["generations"] == 1
    assert after["last_30_days"]["failures"] == 0
    assert after["today"]["cost_usd"] == before["today"]["cost_usd"]


@pytest.mark.django_db
def test_stats_real_failure_still_counted(user, admin_client, monkeypatch):
    monkeypatch.setattr(services, "openrouter_credits", lambda: None)
    result, _ = create(user, top())
    services.process(result, client=FakeClient(Exception_for_failure(), Exception_for_failure()))
    body = admin_client.get("/api/admin/tryon/stats").json()
    assert body["today"]["failures"] == 1 and body["today"]["generations"] == 0


def Exception_for_failure():
    from apps.tryon.openrouter import OpenRouterError

    return OpenRouterError("HTTP 500", status=500, model="m")


@pytest.mark.django_db
def test_account_deletion_removes_own_reports_only(customer, user, other_client, render):
    TryOnRequest.objects.create(user=other_client.user, result=render, cache_hit=True,
                                counted=False)
    send(customer, render)
    send(other_client, render, "other")
    assert TryOnReport.objects.count() == 2
    from apps.accounts.services import delete_customer_account

    delete_customer_account(user, password="motdepasse123")
    assert TryOnReport.objects.filter(user=user).count() == 0
    remaining = TryOnReport.objects.get()
    assert remaining.user == other_client.user


@pytest.mark.django_db
def test_account_deletion_via_api_removes_reports(customer, user, render):
    send(customer, render)
    assert TryOnReport.objects.count() == 1
    r = customer.delete("/api/users/me", {"password": "motdepasse123"}, format="json")
    assert r.status_code == 204, r.content
    assert TryOnReport.objects.count() == 0


@pytest.mark.django_db
def test_open_report_unique_constraint_per_user_and_result(user, render):
    from django.db import IntegrityError, transaction

    TryOnReport.objects.create(user=user, result=render, reason="other")
    with pytest.raises(IntegrityError):
        with transaction.atomic():
            TryOnReport.objects.create(user=user, result=render, reason="distorted")
    TryOnReport.objects.filter(user=user).update(status="kept")
    TryOnReport.objects.create(user=user, result=render, reason="distorted")
    assert TryOnReport.objects.count() == 2
