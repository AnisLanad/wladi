from rest_framework import serializers

from apps.accounts.serializers import normalize_phone

from .models import Page, SupportTicket

LANGUAGES = ("fr", "en")


class PublicPageSerializer(serializers.ModelSerializer):
    """Page dans la langue demandee (`context["language"]`, repli sur le francais)."""

    title = serializers.SerializerMethodField()
    body = serializers.SerializerMethodField()

    class Meta:
        model = Page
        fields = ("slug", "title", "body", "updated_at")
        read_only_fields = fields

    def _language(self):
        return self.context.get("language", "fr")

    def get_title(self, obj):
        return obj.title_for(self._language())

    def get_body(self, obj):
        return obj.body_for(self._language())


class PublicPageListSerializer(PublicPageSerializer):
    class Meta(PublicPageSerializer.Meta):
        fields = ("slug", "title", "updated_at")
        read_only_fields = fields


class AdminPageSerializer(serializers.ModelSerializer):
    class Meta:
        model = Page
        fields = (
            "id",
            "slug",
            "title_fr",
            "title_en",
            "body_fr",
            "body_en",
            "is_published",
            "is_system",
            "position",
            "created_at",
            "updated_at",
        )
        read_only_fields = ("id", "is_system", "created_at", "updated_at")

    def validate_slug(self, value):
        page = self.instance
        if page is not None and page.is_system and value != page.slug:
            raise serializers.ValidationError(
                "Le slug d'une page système ne peut pas être modifié."
            )
        return value


class ContactSerializer(serializers.Serializer):
    """POST /api/support/contact (nom / email deduits du compte si connecte)."""

    name = serializers.CharField(max_length=170, required=False, allow_blank=True)
    email = serializers.EmailField(required=False, allow_blank=True)
    phone = serializers.CharField(max_length=20, required=False, allow_blank=True)
    subject = serializers.ChoiceField(choices=SupportTicket.Subject.choices)
    order_number = serializers.CharField(max_length=20, required=False, allow_blank=True)
    message = serializers.CharField(min_length=10, max_length=2000)

    def validate_phone(self, value):
        return normalize_phone(value)

    def validate(self, attrs):
        user = self.context.get("user")
        if user is None or not user.is_authenticated:
            errors = {}
            if not attrs.get("name", "").strip():
                errors["name"] = ["Le nom est obligatoire."]
            if not attrs.get("email"):
                errors["email"] = ["L'email est obligatoire."]
            if errors:
                raise serializers.ValidationError(errors)
        return attrs


class AdminSupportTicketSerializer(serializers.ModelSerializer):
    subject_label = serializers.CharField(source="get_subject_display", read_only=True)
    resolved_by_email = serializers.EmailField(
        source="resolved_by.email", read_only=True, default=None
    )

    class Meta:
        model = SupportTicket
        fields = (
            "id",
            "user",
            "name",
            "email",
            "phone",
            "subject",
            "subject_label",
            "order_number",
            "message",
            "status",
            "admin_note",
            "resolved_at",
            "resolved_by_email",
            "created_at",
        )
        read_only_fields = fields


class AdminSupportTicketUpdateSerializer(serializers.Serializer):
    status = serializers.ChoiceField(choices=SupportTicket.Status.choices, required=False)
    admin_note = serializers.CharField(max_length=500, required=False, allow_blank=True)
