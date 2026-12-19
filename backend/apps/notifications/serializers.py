from django.utils import timezone
from rest_framework import serializers

from .models import (
    CampaignAudience,
    CampaignLanguage,
    DeviceToken,
    Notification,
    NotificationTemplate,
    PushCampaign,
)
from .sms import PROVIDERS


# --- Client --------------------------------------------------------------------------

class DeviceSerializer(serializers.Serializer):
    token = serializers.CharField(max_length=512, trim_whitespace=True)
    platform = serializers.ChoiceField(choices=DeviceToken.Platform.choices)


class NotificationSerializer(serializers.ModelSerializer):
    is_read = serializers.SerializerMethodField()

    class Meta:
        model = Notification
        fields = ("id", "type", "title", "body", "data", "is_read", "read_at", "created_at")

    def get_is_read(self, obj):
        return obj.read_at is not None


# --- Admin : modeles transactionnels -------------------------------------------------

class NotificationTemplateSerializer(serializers.ModelSerializer):
    trigger_label = serializers.CharField(source="get_trigger_display", read_only=True)
    updated_by = serializers.EmailField(source="updated_by.email", read_only=True, default=None)

    class Meta:
        model = NotificationTemplate
        fields = (
            "id", "trigger", "trigger_label", "channel", "title_fr", "title_en",
            "message_fr", "message_en", "is_active", "updated_at", "updated_by",
        )
        read_only_fields = ("id", "updated_at")
        # Unicite (trigger, channel) verifiee par le service (409 TEMPLATE_EXISTS).
        validators = []

    def validate(self, attrs):
        # Le canal et l'evenement d'un modele existant ne changent pas.
        if self.instance is not None:
            attrs.pop("trigger", None)
            attrs.pop("channel", None)
        for field in ("message_fr", "message_en", "title_fr", "title_en"):
            if field in attrs:
                attrs[field] = attrs[field].strip()
        if "message_fr" in attrs and not attrs["message_fr"]:
            raise serializers.ValidationError({"message_fr": ["Ce champ est obligatoire."]})
        return attrs


# --- Admin : campagnes ---------------------------------------------------------------

class AudienceSerializer(serializers.Serializer):
    audience = serializers.ChoiceField(choices=CampaignAudience.choices)
    wilayas = serializers.ListField(child=serializers.IntegerField(min_value=1), required=False)
    categories = serializers.ListField(
        child=serializers.IntegerField(min_value=1), required=False
    )
    language = serializers.ChoiceField(
        choices=CampaignLanguage.choices, default=CampaignLanguage.ALL
    )

    def validate(self, attrs):
        audience = attrs["audience"]
        if audience == CampaignAudience.BY_WILAYA and not attrs.get("wilayas"):
            raise serializers.ValidationError({"wilayas": ["Choisissez au moins une wilaya."]})
        if audience == CampaignAudience.BY_CATEGORY_INTEREST and not attrs.get("categories"):
            raise serializers.ValidationError(
                {"categories": ["Choisissez au moins une catégorie."]}
            )
        return attrs

    def params(self):
        data = self.validated_data
        if data["audience"] == CampaignAudience.BY_WILAYA:
            return {"wilayas": sorted(set(data["wilayas"]))}
        if data["audience"] == CampaignAudience.BY_CATEGORY_INTEREST:
            return {"categories": sorted(set(data["categories"]))}
        return {}


class AudienceQuerySerializer(AudienceSerializer):
    """Version query string : `?wilayas=16,31&categories=3`."""

    def to_internal_value(self, data):
        data = {key: data.get(key) for key in ("audience", "language") if data.get(key)} | {
            key: [part for part in (data.get(key) or "").split(",") if part.strip()]
            for key in ("wilayas", "categories")
            if data.get(key)
        }
        return super().to_internal_value(data)


class CampaignSerializer(serializers.ModelSerializer):
    wilayas = serializers.ListField(
        child=serializers.IntegerField(min_value=1), required=False, write_only=True
    )
    categories = serializers.ListField(
        child=serializers.IntegerField(min_value=1), required=False, write_only=True
    )
    created_by = serializers.EmailField(source="created_by.email", read_only=True, default=None)

    class Meta:
        model = PushCampaign
        fields = (
            "id", "title", "body", "audience", "audience_params", "wilayas", "categories",
            "language", "status", "scheduled_at", "sent_at", "recipients_count",
            "pushed_count", "created_at", "created_by",
        )
        read_only_fields = (
            "id", "audience_params", "status", "sent_at", "recipients_count", "pushed_count",
            "created_at",
        )

    def validate_title(self, value):
        value = value.strip()
        if not value:
            raise serializers.ValidationError("Ce champ est obligatoire.")
        return value

    def validate_body(self, value):
        value = value.strip()
        if not value:
            raise serializers.ValidationError("Ce champ est obligatoire.")
        return value

    def validate_scheduled_at(self, value):
        if value is not None and value <= timezone.now():
            raise serializers.ValidationError("La date d'envoi doit être dans le futur.")
        return value

    def validate(self, attrs):
        instance = self.instance
        audience = attrs.get("audience", getattr(instance, "audience", CampaignAudience.ALL))
        current = getattr(instance, "audience_params", {}) or {}
        wilayas = attrs.pop("wilayas", None)
        categories = attrs.pop("categories", None)
        params = {}
        if audience == CampaignAudience.BY_WILAYA:
            params = {"wilayas": sorted(set(wilayas if wilayas is not None
                                            else current.get("wilayas", [])))}
            if not params["wilayas"]:
                raise serializers.ValidationError({"wilayas": ["Choisissez au moins une wilaya."]})
        elif audience == CampaignAudience.BY_CATEGORY_INTEREST:
            params = {"categories": sorted(set(categories if categories is not None
                                               else current.get("categories", [])))}
            if not params["categories"]:
                raise serializers.ValidationError(
                    {"categories": ["Choisissez au moins une catégorie."]}
                )
        if instance is None or "audience" in attrs or wilayas is not None or categories is not None:
            attrs["audience_params"] = params
        return attrs


# --- Admin : integrations ------------------------------------------------------------

class FcmConnectSerializer(serializers.Serializer):
    # Contenu du fichier JSON du compte de service (Firebase > Parametres > Comptes de service).
    service_account = serializers.CharField(max_length=10_000)


class SmsConnectSerializer(serializers.Serializer):
    provider = serializers.ChoiceField(choices=[(code, cls.name) for code, cls in PROVIDERS.items()])
    account_sid = serializers.CharField(max_length=100, required=False, allow_blank=True)
    auth_token = serializers.CharField(max_length=200, required=False, allow_blank=True)
    sender = serializers.CharField(max_length=30, required=False, allow_blank=True)

    def validate(self, attrs):
        fields = PROVIDERS[attrs["provider"]].fields
        errors = {
            field: ["Ce champ est obligatoire."]
            for field in fields if not (attrs.get(field) or "").strip()
        }
        if errors:
            raise serializers.ValidationError(errors)
        return {"provider": attrs["provider"], **{f: attrs[f].strip() for f in fields}}


class SmtpConnectSerializer(serializers.Serializer):
    host = serializers.CharField(max_length=255)
    port = serializers.IntegerField(min_value=1, max_value=65535)
    encryption = serializers.ChoiceField(choices=[("tls", "STARTTLS"), ("ssl", "SSL/TLS"),
                                                  ("none", "Aucun")])
    username = serializers.CharField(max_length=255, required=False, allow_blank=True, default="")
    password = serializers.CharField(max_length=500, required=False, allow_blank=True, default="",
                                     trim_whitespace=False)
    from_email = serializers.EmailField()
    from_name = serializers.CharField(max_length=100, required=False, allow_blank=True, default="")

    def validate_host(self, value):
        return value.strip()

    def validate(self, attrs):
        if attrs["username"].strip() and not attrs["password"]:
            raise serializers.ValidationError({"password": ["Ce champ est obligatoire."]})
        attrs["username"] = attrs["username"].strip()
        attrs["from_name"] = attrs["from_name"].strip()
        attrs["from_email"] = attrs["from_email"].strip().lower()
        return attrs
