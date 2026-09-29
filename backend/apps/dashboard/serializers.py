"""Validation des parametres du dashboard et des statistiques."""
from datetime import timedelta

from rest_framework import serializers

from . import services


def _check_range(date_from, date_to):
    if date_from > date_to:
        raise serializers.ValidationError({"to": "La date de fin précède la date de début."})
    if (date_to - date_from).days + 1 > services.MAX_RANGE_DAYS:
        raise serializers.ValidationError(
            {"to": f"La période ne peut pas dépasser {services.MAX_RANGE_DAYS} jours."}
        )


class DashboardQuerySerializer(serializers.Serializer):
    """`?period=week|month|custom&from=YYYY-MM-DD&to=YYYY-MM-DD`"""

    period = serializers.ChoiceField(choices=("week", "month", "custom"), default="week")
    # `from` est un mot reserve Python : champs renommes via `source`.
    date_from = serializers.DateField(required=False)
    date_to = serializers.DateField(required=False)

    def to_internal_value(self, data):
        data = {
            "period": data.get("period") or "week",
            **({"date_from": data["from"]} if data.get("from") else {}),
            **({"date_to": data["to"]} if data.get("to") else {}),
        }
        try:
            return super().to_internal_value(data)
        except serializers.ValidationError as exc:
            detail = exc.detail
            if isinstance(detail, dict):
                renamed = {"date_from": "from", "date_to": "to"}
                detail = {renamed.get(k, k): v for k, v in detail.items()}
            raise serializers.ValidationError(detail) from exc

    def validate(self, attrs):
        if attrs["period"] == "custom":
            missing = {
                name: "Obligatoire pour une période personnalisée."
                for name, key in (("from", "date_from"), ("to", "date_to"))
                if not attrs.get(key)
            }
            if missing:
                raise serializers.ValidationError(missing)
            _check_range(attrs["date_from"], attrs["date_to"])
        return attrs


class StatsQuerySerializer(DashboardQuerySerializer):
    """`?from=&to=` (defaut : 30 derniers jours)."""

    def validate(self, attrs):
        default_from, default_to = services.default_range()
        date_to = attrs.get("date_to") or (
            attrs["date_from"] + timedelta(days=29) if attrs.get("date_from") else default_to
        )
        date_from = attrs.get("date_from") or date_to - timedelta(days=29)
        _check_range(date_from, date_to)
        attrs.update(date_from=date_from, date_to=date_to)
        return attrs
