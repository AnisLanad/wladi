import re
import zoneinfo

from django.conf import settings
from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password
from rest_framework import serializers

from apps.accounts.serializers import PHONE_RE

from .models import AdminNotification, AdminPreferences, AuditLog, StoreSettings

User = get_user_model()

TIMEZONES = zoneinfo.available_timezones()
# Devises proposees par l'ecran Settings > General.
CURRENCIES = ("DZD", "EUR", "USD")


def validate_image_size(image):
    if image and image.size > settings.MAX_IMAGE_UPLOAD_SIZE:
        limit = settings.MAX_IMAGE_UPLOAD_SIZE // (1024 * 1024)
        raise serializers.ValidationError(f"L'image ne doit pas dépasser {limit} Mo.")
    return image


def normalize_phone(value):
    if not value:
        return ""
    phone = re.sub(r"[\s.-]", "", value)
    if not PHONE_RE.match(phone):
        raise serializers.ValidationError("Numéro de téléphone invalide.")
    return phone


class StoreSettingsSerializer(serializers.ModelSerializer):
    logo = serializers.ImageField(
        required=False, allow_null=True, validators=[validate_image_size]
    )

    class Meta:
        model = StoreSettings
        fields = (
            "store_name",
            "contact_email",
            "contact_phone",
            "timezone",
            "currency",
            "default_language",
            "logo",
            "updated_at",
        )
        read_only_fields = ("updated_at",)

    def validate_timezone(self, value):
        if value not in TIMEZONES:
            raise serializers.ValidationError("Fuseau horaire inconnu.")
        return value

    def validate_currency(self, value):
        value = value.upper()
        if value not in CURRENCIES:
            raise serializers.ValidationError(f"Devise non prise en charge ({', '.join(CURRENCIES)}).")
        return value

    def validate_contact_phone(self, value):
        return normalize_phone(value)


class AuditLogSerializer(serializers.ModelSerializer):
    class Meta:
        model = AuditLog
        fields = (
            "id",
            "actor",
            "actor_email",
            "action",
            "target_type",
            "target_id",
            "target_label",
            "changes",
            "ip_address",
            "created_at",
        )
        read_only_fields = fields


class AdminNotificationSerializer(serializers.ModelSerializer):
    is_read = serializers.SerializerMethodField()

    class Meta:
        model = AdminNotification
        fields = ("id", "kind", "title", "body", "link", "is_read", "read_at", "created_at")
        read_only_fields = fields

    def get_is_read(self, obj):
        return obj.read_at is not None


class AdminProfileSerializer(serializers.ModelSerializer):
    """Profil de l'admin connecte (lecture) : identite + bloc « Account »."""

    class Meta:
        model = User
        fields = (
            "id",
            "email",
            "phone",
            "first_name",
            "last_name",
            "avatar_url",
            "role",
            "created_at",
            "last_login",
        )
        read_only_fields = fields


class AdminProfileUpdateSerializer(serializers.Serializer):
    first_name = serializers.CharField(max_length=100, required=False, allow_blank=True)
    last_name = serializers.CharField(max_length=100, required=False, allow_blank=True)
    phone = serializers.CharField(max_length=20, required=False, allow_blank=True, allow_null=True)
    avatar = serializers.ImageField(required=False, allow_null=True, validators=[validate_image_size])

    def validate_phone(self, value):
        return normalize_phone(value) or None


class ChangePasswordSerializer(serializers.Serializer):
    current_password = serializers.CharField(write_only=True, trim_whitespace=False)
    new_password = serializers.CharField(write_only=True, trim_whitespace=False)

    def validate(self, attrs):
        try:
            validate_password(attrs["new_password"], user=self.context.get("user"))
        except Exception as exc:
            raise serializers.ValidationError({"new_password": list(exc.messages)}) from exc
        return attrs


class AdminPreferencesSerializer(serializers.ModelSerializer):
    class Meta:
        model = AdminPreferences
        fields = (
            "notify_new_orders",
            "notify_pending_receipts",
            "notify_stock_alerts",
            "notify_weekly_reports",
        )


class SessionSerializer(serializers.Serializer):
    id = serializers.UUIDField()
    user_agent = serializers.CharField()
    ip_address = serializers.IPAddressField(allow_null=True)
    created_at = serializers.DateTimeField()
    last_seen_at = serializers.DateTimeField()
    is_current = serializers.SerializerMethodField()

    def get_is_current(self, obj):
        return str(obj.pk) == str(self.context.get("current_session_id"))
