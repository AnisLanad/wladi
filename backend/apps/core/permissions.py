"""Permissions partagees."""
from rest_framework.permissions import BasePermission


class IsAdmin(BasePermission):
    """Equivalent du middleware requireRole('admin')."""

    def has_permission(self, request, view):
        user = request.user
        return bool(
            user
            and user.is_authenticated
            and (user.is_staff or getattr(user, "role", None) == "admin")
        )


class IsOwner(BasePermission):
    """L'objet doit appartenir a l'utilisateur courant (champ `user`)."""

    def has_object_permission(self, request, view, obj):
        return getattr(obj, "user_id", None) == getattr(request.user, "id", None)
