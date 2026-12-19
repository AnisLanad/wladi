from decimal import Decimal

from rest_framework import serializers

from apps.catalog.models import AgeRange
from apps.catalog.serializers import file_url

from .models import TryOnReport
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


class TryOnReportSerializer(serializers.Serializer):
    """Corps de `POST /api/tryon/<id>/report`."""

    reason = serializers.ChoiceField(choices=TryOnReport.Reason.choices)
    comment = serializers.CharField(max_length=500, required=False, allow_blank=True, default="")


class TryOnReportDecisionSerializer(serializers.Serializer):
    """Corps de `PATCH /api/admin/tryon/reports/<id>`."""

    status = serializers.ChoiceField(choices=(
        TryOnReport.Status.KEPT.value, TryOnReport.Status.WITHDRAWN.value))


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


def admin_report_row(report, request=None):
    """Ligne de `GET /api/admin/tryon/reports` ; l'image d'un rendu retire n'existe plus."""
    result, user = report.result, report.user
    withdrawn = report.status == TryOnReport.Status.WITHDRAWN
    return {
        "id": report.pk,
        "status": report.status,
        "reason": report.reason,
        "reason_label": report.get_reason_display(),
        "comment": report.comment,
        "customer": {
            "id": str(user.pk),
            "name": " ".join(p for p in (user.first_name, user.last_name) if p) or "Client",
            "email": user.email,
        },
        "render": {
            "id": str(result.pk),
            "image_url": file_url(result.image, request) if result.image and not withdrawn
            else None,
            "mannequin": result.mannequin,
            "items": [{"name": i["name"], "slot": i["slot"]} for i in result.items],
        },
        "created_at": report.created_at,
        "resolved_at": report.resolved_at,
        "resolved_by": getattr(report.resolved_by, "email", None),
    }
