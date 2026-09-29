import re
from decimal import Decimal

from rest_framework import serializers

from .models import DAYS_RANGE_RE, Commune, DeliveryMode, DeliverySettings, Wilaya


def money(value):
    """Montant au format API (« 600.00 »), `None` conserve."""
    return None if value is None else f"{Decimal(value):.2f}"


class WilayaSerializer(serializers.ModelSerializer):
    is_delivered = serializers.SerializerMethodField()

    class Meta:
        model = Wilaya
        fields = ("code", "name", "name_ar", "is_delivered")

    def get_is_delivered(self, wilaya):
        return wilaya.code not in self.context.get("excluded_codes", set())


class WilayaRefSerializer(serializers.ModelSerializer):
    class Meta:
        model = Wilaya
        fields = ("code", "name", "name_ar")


class CommuneSerializer(serializers.ModelSerializer):
    wilaya = serializers.IntegerField(source="wilaya_id")

    class Meta:
        model = Commune
        fields = ("id", "name", "name_ar", "wilaya")


class CommuneQuerySerializer(serializers.Serializer):
    wilaya = serializers.PrimaryKeyRelatedField(queryset=Wilaya.objects.all())
    q = serializers.CharField(required=False, allow_blank=True, max_length=80)


class WilayaQuerySerializer(serializers.Serializer):
    wilaya = serializers.PrimaryKeyRelatedField(
        queryset=Wilaya.objects.select_related("delivery_rate")
    )


class QuoteQuerySerializer(WilayaQuerySerializer):
    mode = serializers.ChoiceField(choices=DeliveryMode.choices, required=False)
    subtotal = serializers.DecimalField(
        max_digits=12, decimal_places=2, min_value=Decimal("0"), required=False
    )


def option_data(option):
    return {
        "mode": option["mode"],
        "label": option["label"],
        "fee": money(option["fee"]),
        "base_fee": money(option["base_fee"]),
        "is_free": option["is_free"],
        "delivery_days": option["delivery_days"],
    }


def quote_data(result):
    data = {
        "wilaya": WilayaRefSerializer(result["wilaya"]).data,
        "subtotal": money(result["subtotal"]),
        "free_delivery_from": money(result["free_delivery_from"]),
        "currency": result["currency"],
    }
    if "options" in result:
        data["options"] = [option_data(o) for o in result["options"]]
    else:
        data.update(option_data(result))
    return data


def info_data(info):
    return {
        "home": option_data(info["home"]),
        "stopdesk": option_data(info["stopdesk"]),
        "free_delivery_from": money(info["free_delivery_from"]),
        "currency": info["currency"],
        "carrier": info["carrier"],
        "excluded_wilayas": info["excluded_wilayas"],
    }


# --- Admin -------------------------------------------------------------------

def _validate_days(value):
    if not re.match(DAYS_RANGE_RE, value):
        raise serializers.ValidationError("Format attendu : « 2-4 » ou « 3 » (jours ouvrés).")
    bounds = [int(v) for v in value.split("-")]
    if bounds[0] < 1 or bounds[-1] < bounds[0]:
        raise serializers.ValidationError("Intervalle de jours invalide.")
    return value


FEE_KWARGS = {"max_digits": 12, "decimal_places": 2, "min_value": Decimal("0")}


class DeliverySettingsSerializer(serializers.ModelSerializer):
    home_delivery_fee = serializers.DecimalField(**FEE_KWARGS)
    stopdesk_fee = serializers.DecimalField(**FEE_KWARGS)
    free_delivery_from = serializers.DecimalField(
        max_digits=12, decimal_places=2, min_value=Decimal("1"), allow_null=True, required=False
    )
    home_delivery_days = serializers.CharField(max_length=5, validators=[_validate_days])
    stopdesk_delivery_days = serializers.CharField(max_length=5, validators=[_validate_days])
    excluded_wilayas = serializers.PrimaryKeyRelatedField(
        queryset=Wilaya.objects.all(), many=True, required=False
    )
    updated_by = serializers.EmailField(source="updated_by.email", read_only=True, default=None)

    class Meta:
        model = DeliverySettings
        fields = (
            "home_delivery_fee",
            "stopdesk_fee",
            "free_delivery_from",
            "home_delivery_days",
            "stopdesk_delivery_days",
            "excluded_wilayas",
            "updated_at",
            "updated_by",
        )
        read_only_fields = ("updated_at",)

    def to_representation(self, instance):
        data = super().to_representation(instance)
        data["excluded_wilayas"] = sorted(data["excluded_wilayas"])
        return data

    def to_internal_value(self, data):
        # Le formulaire envoie "" pour « laisser vide pour désactiver ».
        if hasattr(data, "copy") and data.get("free_delivery_from") == "":
            data = data.copy()
            data["free_delivery_from"] = None
        return super().to_internal_value(data)


class YalidineCredentialsSerializer(serializers.Serializer):
    api_id = serializers.CharField(max_length=200, trim_whitespace=True)
    api_token = serializers.CharField(max_length=500, trim_whitespace=True)


class YalidineTestSerializer(serializers.Serializer):
    api_id = serializers.CharField(max_length=200, required=False, allow_blank=True)
    api_token = serializers.CharField(max_length=500, required=False, allow_blank=True)

    def validate(self, attrs):
        if bool(attrs.get("api_id")) != bool(attrs.get("api_token")):
            raise serializers.ValidationError(
                {"api_token": "Renseignez l'identifiant et le jeton, ou aucun des deux."}
            )
        return attrs


class YalidineStatusSerializer(serializers.Serializer):
    provider = serializers.CharField()
    name = serializers.CharField()
    is_connected = serializers.BooleanField()
    api_id = serializers.CharField()
    api_token_masked = serializers.CharField()
    connected_at = serializers.DateTimeField(allow_null=True)
    connected_by = serializers.EmailField(allow_null=True)
    last_checked_at = serializers.DateTimeField(allow_null=True)
    last_error = serializers.CharField()
    stats = serializers.DictField(allow_null=True)
