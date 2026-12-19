from rest_framework import serializers

from .models import MAX_CHILDREN, Child, Interest


class InterestSerializer(serializers.ModelSerializer):
    class Meta:
        model = Interest
        fields = ("id", "slug", "name", "name_en", "name_ar", "tone")
        read_only_fields = fields


class ChildSerializer(serializers.ModelSerializer):
    first_name = serializers.CharField(max_length=60, required=False, allow_blank=True)

    class Meta:
        model = Child
        fields = ("id", "first_name", "gender", "age_range", "position", "created_at")
        read_only_fields = ("id", "position", "created_at")

    def validate_first_name(self, value):
        return value.strip()


class ChildrenReplaceSerializer(serializers.Serializer):
    """PUT /api/children : remplace la liste (etape 3 de l'onboarding)."""

    children = ChildSerializer(many=True)

    def validate_children(self, value):
        if len(value) > MAX_CHILDREN:
            raise serializers.ValidationError(f"{MAX_CHILDREN} enfants au maximum.")
        return value


class InterestSelectionSerializer(serializers.Serializer):
    """PUT /api/users/me/interests : slugs des centres d'interet choisis."""

    interests = serializers.ListField(
        child=serializers.SlugField(max_length=60), allow_empty=True, max_length=50
    )

    def validate_interests(self, value):
        slugs = list(dict.fromkeys(value))
        known = set(
            Interest.objects.filter(slug__in=slugs, is_active=True).values_list("slug", flat=True)
        )
        unknown = [s for s in slugs if s not in known]
        if unknown:
            raise serializers.ValidationError(f"Centres d'interet inconnus : {', '.join(unknown)}.")
        return slugs
