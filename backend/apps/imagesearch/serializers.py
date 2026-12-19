from django.conf import settings
from rest_framework import serializers

from .images import ImageError, prepare_image


class ImageSearchSerializer(serializers.Serializer):
    """Corps multipart de `POST /api/search/image` : une photo (JPG / PNG / WebP).

    `validated_data["image"]` = JPEG prepare (orientation appliquee, <= 512 px, sans
    metadonnees) : la photo d'origine n'est ni conservee ni transmise.
    """

    image = serializers.FileField(allow_empty_file=False)

    def validate_image(self, upload):
        if upload.size > settings.IMAGE_SEARCH_MAX_UPLOAD_SIZE:
            limit = settings.IMAGE_SEARCH_MAX_UPLOAD_SIZE // (1024 * 1024)
            raise serializers.ValidationError(f"La photo ne doit pas dépasser {limit} Mo.")
        try:
            return prepare_image(upload.read())
        except ImageError as exc:
            raise serializers.ValidationError(str(exc)) from exc


class ImageSearchSettingsSerializer(serializers.Serializer):
    """Corps de `PATCH /api/admin/image-search/settings`."""

    enabled = serializers.BooleanField(required=False)
    daily_user_limit = serializers.IntegerField(required=False, min_value=1, max_value=500)
    daily_search_limit = serializers.IntegerField(required=False, min_value=1, max_value=100_000)

    def validate(self, attrs):
        if not attrs:
            raise serializers.ValidationError("Aucun réglage à modifier.")
        return attrs


class ReindexSerializer(serializers.Serializer):
    """Corps de `POST /api/admin/image-search/reindex`."""

    failed_only = serializers.BooleanField(required=False, default=False)
