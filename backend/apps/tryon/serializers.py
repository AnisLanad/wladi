from decimal import Decimal

from rest_framework import serializers

from apps.catalog.models import AgeRange

from .services import MAX_ITEMS


class TryOnRequestSerializer(serializers.Serializer):
    """Corps de `POST /api/tryon` : 1 a 4 produits differents + tranche d'age du mannequin."""

    product_ids = serializers.ListField(
        child=serializers.UUIDField(), min_length=1, max_length=MAX_ITEMS
    )
    mannequin = serializers.ChoiceField(choices=AgeRange.choices)

    def validate_product_ids(self, value):
        if len(set(value)) != len(value):
            raise serializers.ValidationError("Chaque article ne peut figurer qu'une fois.")
        return value


class TryOnSettingsSerializer(serializers.Serializer):
    """Corps de `PATCH /api/admin/tryon/settings`."""

    enabled = serializers.BooleanField(required=False)
    daily_user_limit = serializers.IntegerField(required=False, min_value=1, max_value=100)
    daily_budget_usd = serializers.DecimalField(
        required=False, max_digits=8, decimal_places=2, min_value=Decimal("0.01"),
        max_value=Decimal("1000"),
    )

    def validate(self, attrs):
        if not attrs:
            raise serializers.ValidationError("Aucun réglage à modifier.")
        return attrs
