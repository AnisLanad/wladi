"""Tests de la commande `manage.py seed_dev`."""
import os

import pytest
from django.core.management import call_command
from django.core.management.base import CommandError


@pytest.mark.django_db
def test_seed_dev_cree_admin_et_client(django_user_model, settings):
    settings.DEBUG = True

    call_command("seed_dev")

    admin = django_user_model.objects.get(email="admin@lajouzi.dev")
    assert admin.is_staff is True
    assert admin.is_superuser is True

    client_user = django_user_model.objects.get(email="client@lajouzi.dev")
    assert client_user.email == "client@lajouzi.dev"

    password = os.getenv("DEV_SEED_PASSWORD", "motdepasse123")
    assert admin.check_password(password) is True
    assert client_user.check_password(password) is True


@pytest.mark.django_db
def test_seed_dev_est_idempotent(django_user_model, settings):
    settings.DEBUG = True

    call_command("seed_dev")
    call_command("seed_dev")

    assert django_user_model.objects.filter(email="admin@lajouzi.dev").count() == 1
    assert django_user_model.objects.filter(email="client@lajouzi.dev").count() == 1


@pytest.mark.django_db
def test_seed_dev_refuse_hors_debug(settings):
    settings.DEBUG = False

    with pytest.raises(CommandError):
        call_command("seed_dev")
