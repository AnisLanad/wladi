import re

from django.contrib.auth.password_validation import validate_password
from rest_framework import serializers

from .models import User

PHONE_RE = re.compile(r"^\+?\d{8,15}$")


class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = (
            "id",
            "email",
            "phone",
            "first_name",
            "last_name",
            "avatar_url",
            "is_verified",
            "role",
            "created_at",
        )
        read_only_fields = fields


class EmailSerializer(serializers.Serializer):
    email = serializers.EmailField()

    def validate_email(self, value):
        return value.strip().lower()


class RegisterSerializer(EmailSerializer):
    password = serializers.CharField(write_only=True, trim_whitespace=False)
    first_name = serializers.CharField(max_length=100)
    last_name = serializers.CharField(max_length=100)
    phone = serializers.CharField(max_length=20, required=False, allow_blank=True, allow_null=True)

    def validate_phone(self, value):
        if not value:
            return None
        phone = re.sub(r"[\s.-]", "", value)
        if not PHONE_RE.match(phone):
            raise serializers.ValidationError("Numéro de téléphone invalide.")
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


class RefreshSerializer(serializers.Serializer):
    refresh = serializers.CharField()
