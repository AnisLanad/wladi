from rest_framework import serializers

from .services import MERGE_LIMIT


class FavoriteMergeSerializer(serializers.Serializer):
    """Corps de `POST /api/favorites/merge` (favoris accumules en mode invite)."""

    product_ids = serializers.ListField(
        child=serializers.UUIDField(), allow_empty=True, max_length=MERGE_LIMIT
    )
