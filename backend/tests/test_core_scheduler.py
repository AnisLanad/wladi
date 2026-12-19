"""Boucle unique des taches periodiques (`run_scheduler`)."""
from io import StringIO
from unittest import mock

import pytest
from django.core.management import call_command

from apps.core.management.commands import run_scheduler


@pytest.mark.django_db
def test_run_scheduler_once_execute_toutes_les_commandes_dans_l_ordre():
    calls = []
    with mock.patch.object(run_scheduler, "call_command",
                           side_effect=lambda name, **kw: calls.append(name)):
        call_command("run_scheduler", "--once")
    assert calls == list(run_scheduler.SCHEDULER_COMMANDS)


@pytest.mark.django_db
def test_run_scheduler_continue_apres_une_commande_en_echec(caplog):
    calls = []

    def fake(name, **kw):
        calls.append(name)
        if name == "check_confirmations":
            raise RuntimeError("boom")

    with mock.patch.object(run_scheduler, "call_command", side_effect=fake):
        call_command("run_scheduler", "--once")
    assert calls == list(run_scheduler.SCHEDULER_COMMANDS)
    assert "check_confirmations a echoue" in caplog.text


@pytest.mark.django_db
def test_run_scheduler_once_execute_reellement_les_commandes():
    out = StringIO()
    call_command("run_scheduler", "--once", stdout=out)
    assert "produit(s) publie(s)" in out.getvalue()
