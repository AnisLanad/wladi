"""Tests de `IsAdmin` et `IsOwner`."""
from types import SimpleNamespace

import pytest
from django.contrib.auth.models import AnonymousUser

from apps.core.permissions import IsAdmin, IsOwner


def test_is_admin_refuse_utilisateur_anonyme():
    request = SimpleNamespace(user=AnonymousUser())

    assert IsAdmin().has_permission(request, None) is False


@pytest.mark.django_db
def test_is_admin_refuse_utilisateur_normal(django_user_model):
    user = django_user_model.objects.create_user(email="normal@example.com", password="motdepasse123")

    assert IsAdmin().has_permission(SimpleNamespace(user=user), None) is False


@pytest.mark.django_db
def test_is_admin_accepte_is_staff(django_user_model):
    user = django_user_model.objects.create_user(
        email="staffeur@example.com", password="motdepasse123", is_staff=True
    )

    assert IsAdmin().has_permission(SimpleNamespace(user=user), None) is True


@pytest.mark.django_db
def test_is_admin_accepte_role_admin(django_user_model):
    user = django_user_model.objects.create_user(email="roleadmin@example.com", password="motdepasse123")
    user.role = "admin"

    assert IsAdmin().has_permission(SimpleNamespace(user=user), None) is True


def test_is_owner_accepte_quand_user_id_identique():
    request = SimpleNamespace(user=SimpleNamespace(id=1))
    obj = SimpleNamespace(user_id=1)

    assert IsOwner().has_object_permission(request, None, obj) is True


def test_is_owner_refuse_quand_user_id_different():
    request = SimpleNamespace(user=SimpleNamespace(id=1))
    obj = SimpleNamespace(user_id=2)

    assert IsOwner().has_object_permission(request, None, obj) is False
