import re

from rest_framework import serializers

from apps.shipping.models import Commune, Wilaya
from apps.shipping.services import excluded_wilaya_codes
from apps.shipping.serializers import WilayaRefSerializer

from .models import Address

# Numero algerien : 0XXXXXXXXX, +213XXXXXXXXX ou 213XXXXXXXXX (fixe 2-4, mobile 5-7).
DZ_PHONE_RE = re.compile(r"^(?:\+?213|0)([2-7]\d{8})$")
POSTCODE_RE = re.compile(r"^\d{5}$")


def normalize_dz_phone(value):
    phone = re.sub(r"[\s.()-]", "", value or "")
    match = DZ_PHONE_RE.match(phone)
    if not match:
        raise serializers.ValidationError(
            "Numéro algérien invalide (ex. 0550 12 34 56 ou +213 550 12 34 56)."
        )
    return f"+213{match.group(1)}"


class CommuneRefSerializer(serializers.ModelSerializer):
    class Meta:
        model = Commune
        fields = ("id", "name", "name_ar")


class AddressSerializer(serializers.ModelSerializer):
    """Lecture : wilaya / commune imbriquees + `is_deliverable` (wilaya non exclue)."""

    full_name = serializers.CharField(read_only=True)
    wilaya = WilayaRefSerializer(read_only=True)
    commune = CommuneRefSerializer(read_only=True)
    is_deliverable = serializers.SerializerMethodField()

    class Meta:
        model = Address
        fields = (
            "id",
            "first_name",
            "last_name",
            "full_name",
            "phone",
            "country",
            "wilaya",
            "commune",
            "postcode",
            "street",
            "is_default",
            "is_deliverable",
            "created_at",
            "updated_at",
        )

    def get_is_deliverable(self, address):
        excluded = self.context.get("excluded_codes")
        if excluded is None:
            excluded = self.context["excluded_codes"] = excluded_wilaya_codes()
        return address.wilaya_id not in excluded


class AddressWriteSerializer(serializers.ModelSerializer):
    """Ecriture : `wilaya` = code (1-58), `commune` = identifiant de la commune."""

    first_name = serializers.CharField(max_length=80)
    last_name = serializers.CharField(max_length=80)
    phone = serializers.CharField(max_length=25)
    wilaya = serializers.PrimaryKeyRelatedField(queryset=Wilaya.objects.all())
    commune = serializers.PrimaryKeyRelatedField(queryset=Commune.objects.all())
    postcode = serializers.CharField(max_length=5)
    street = serializers.CharField(max_length=255)
    is_default = serializers.BooleanField(required=False)

    class Meta:
        model = Address
        fields = (
            "first_name",
            "last_name",
            "phone",
            "wilaya",
            "commune",
            "postcode",
            "street",
            "is_default",
        )

    def validate_phone(self, value):
        return normalize_dz_phone(value)

    def validate_postcode(self, value):
        value = value.strip()
        if not POSTCODE_RE.match(value):
            raise serializers.ValidationError("Le code postal doit comporter 5 chiffres.")
        return value

    def validate(self, attrs):
        instance = self.instance
        wilaya = attrs.get("wilaya", getattr(instance, "wilaya", None))
        commune = attrs.get("commune", getattr(instance, "commune", None))
        if wilaya is not None and commune is not None and commune.wilaya_id != wilaya.pk:
            raise serializers.ValidationError(
                {"commune": "Cette commune n'appartient pas à la wilaya choisie."}
            )
        return attrs
