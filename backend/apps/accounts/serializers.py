import re
from datetime import date

from django.conf import settings
from django.contrib.auth.password_validation import validate_password
from rest_framework import serializers

from .models import User, UserPreferences

PHONE_RE = re.compile(r"^\+?\d{8,15}$")
# Age minimal accepte pour la date de naissance du profil.
MIN_AGE_YEARS = 13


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


class UserSerializer(serializers.ModelSerializer):
    # Faux pour un compte cree avec Google tant qu'aucun mot de passe n'est defini.
    has_password = serializers.SerializerMethodField()

    class Meta:
        model = User
        fields = (
            "id",
            "email",
            "phone",
            "first_name",
            "last_name",
            "avatar_url",
            "birth_date",
            "gender",
            "is_verified",
            "has_password",
            "role",
            "created_at",
        )
        read_only_fields = fields

    def get_has_password(self, user):
        return user.has_usable_password()


class EmailSerializer(serializers.Serializer):
    email = serializers.EmailField()

    def validate_email(self, value):
        return value.strip().lower()


class RegisterSerializer(EmailSerializer):
    password = serializers.CharField(write_only=True, trim_whitespace=False)
    first_name = serializers.CharField(max_length=100)
    last_name = serializers.CharField(max_length=100)
    # Wladi (Module 14, ecran 173:6746) : telephone obligatoire a l'inscription ; la
    # verification reste un code envoye par email (decision client du 2026-11-11).
    phone = serializers.CharField(max_length=20)

    def validate_phone(self, value):
        phone = normalize_phone(value)
        if not phone:
            raise serializers.ValidationError("Le numéro de téléphone est obligatoire.")
        return phone

    def validate(self, attrs):
        # Validateurs Django (longueur >= 8, mots de passe courants, similarite...)
        candidate = User(
            email=attrs["email"], first_name=attrs["first_name"], last_name=attrs["last_name"]
        )
        try:
            validate_password(attrs["password"], user=candidate)
        except Exception as exc:
            raise serializers.ValidationError({"password": list(exc.messages)}) from exc
        return attrs


class LoginSerializer(EmailSerializer):
    password = serializers.CharField(write_only=True, trim_whitespace=False)


class CodeSerializer(EmailSerializer):
    code = serializers.RegexField(r"^\d{6}$", error_messages={"invalid": "Le code contient 6 chiffres."})


class ResetPasswordSerializer(CodeSerializer):
    password = serializers.CharField(write_only=True, trim_whitespace=False)

    def validate_password(self, value):
        try:
            validate_password(value)
        except Exception as exc:
            raise serializers.ValidationError(list(exc.messages)) from exc
        return value


class GoogleLoginSerializer(serializers.Serializer):
    """Jeton d'identite Firebase obtenu apres la connexion Google."""

    id_token = serializers.CharField(max_length=4096, trim_whitespace=True)


class RefreshSerializer(serializers.Serializer):
    refresh = serializers.CharField()


# --- Profil client (Module 9) ------------------------------------------------

class ProfileUpdateSerializer(serializers.Serializer):
    """PATCH /api/users/me : champs absents = inchanges."""

    first_name = serializers.CharField(max_length=100, required=False)
    last_name = serializers.CharField(max_length=100, required=False)
    phone = serializers.CharField(max_length=20, required=False, allow_blank=True, allow_null=True)
    birth_date = serializers.DateField(required=False, allow_null=True)
    gender = serializers.ChoiceField(
        choices=User.Gender.choices, required=False, allow_blank=True, allow_null=True
    )

    def validate_first_name(self, value):
        if not value.strip():
            raise serializers.ValidationError("Le prénom est obligatoire.")
        return value.strip()

    def validate_last_name(self, value):
        if not value.strip():
            raise serializers.ValidationError("Le nom est obligatoire.")
        return value.strip()

    def validate_phone(self, value):
        return normalize_phone(value) or None

    def validate_birth_date(self, value):
        if value is None:
            return value
        today = date.today()
        if value >= today:
            raise serializers.ValidationError("La date de naissance doit être dans le passé.")
        age = today.year - value.year - ((today.month, today.day) < (value.month, value.day))
        if age < MIN_AGE_YEARS:
            raise serializers.ValidationError(f"Vous devez avoir au moins {MIN_AGE_YEARS} ans.")
        if age > 120:
            raise serializers.ValidationError("Date de naissance invalide.")
        return value

    def validate_gender(self, value):
        return value or ""


class AvatarSerializer(serializers.Serializer):
    avatar = serializers.ImageField(validators=[validate_image_size])


class PasswordChangeSerializer(serializers.Serializer):
    # Facultatif : un compte cree avec Google n'a pas encore de mot de passe.
    current_password = serializers.CharField(
        write_only=True, trim_whitespace=False, required=False, allow_blank=True, default=""
    )
    new_password = serializers.CharField(write_only=True, trim_whitespace=False)

    def validate(self, attrs):
        user = self.context.get("user")
        if user is not None and user.has_usable_password() and not attrs["current_password"]:
            raise serializers.ValidationError({"current_password": ["Ce champ est obligatoire."]})
        try:
            validate_password(attrs["new_password"], user=self.context.get("user"))
        except Exception as exc:
            raise serializers.ValidationError({"new_password": list(exc.messages)}) from exc
        if attrs["new_password"] == attrs["current_password"]:
            raise serializers.ValidationError(
                {"new_password": ["Le nouveau mot de passe doit être différent de l'actuel."]}
            )
        return attrs


class DeleteAccountSerializer(serializers.Serializer):
    # Facultatif : un compte cree avec Google n'a pas de mot de passe a confirmer.
    password = serializers.CharField(
        write_only=True, trim_whitespace=False, required=False, allow_blank=True, default=""
    )

    def validate(self, attrs):
        user = self.context.get("user")
        if user is not None and user.has_usable_password() and not attrs["password"]:
            raise serializers.ValidationError({"password": ["Ce champ est obligatoire."]})
        return attrs


class UserPreferencesSerializer(serializers.ModelSerializer):
    class Meta:
        model = UserPreferences
        fields = ("language", "notify_push", "notify_email", "notify_sms", "updated_at")
        read_only_fields = ("updated_at",)
