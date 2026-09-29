from django.conf import settings
from rest_framework import serializers

from apps.accounts.serializers import validate_image_size
from apps.catalog.serializers import file_url

from . import services

TITLE_MAX = 120
COMMENT_MAX = 2000

SORTS = {
    "newest": ("-created_at", "-id"),
    "oldest": ("created_at", "id"),
    "rating_desc": ("-rating", "-created_at"),
    "rating_asc": ("rating", "-created_at"),
}


def _images_field():
    return serializers.ListField(
        child=serializers.ImageField(validators=[validate_image_size]),
        required=False,
        max_length=settings.REVIEW_MAX_IMAGES,
        error_messages={
            "max_length": f"{settings.REVIEW_MAX_IMAGES} photos maximum.",
        },
    )


class ReviewQuerySerializer(serializers.Serializer):
    """Parametres de `GET /api/products/<id>/reviews`."""

    sort = serializers.ChoiceField(choices=tuple(SORTS), required=False, default="newest")
    rating = serializers.IntegerField(min_value=1, max_value=5, required=False)
    with_photos = serializers.BooleanField(required=False, default=False)


class ReviewWriteSerializer(serializers.Serializer):
    """Corps (JSON ou multipart `images`) de `POST` / `PATCH` d'un avis."""

    rating = serializers.IntegerField(min_value=1, max_value=5)
    title = serializers.CharField(max_length=TITLE_MAX, required=False, allow_blank=True)
    comment = serializers.CharField(max_length=COMMENT_MAX, required=False, allow_blank=True)
    order_id = serializers.UUIDField(required=False)
    images = _images_field()
    remove_images = serializers.BooleanField(required=False, default=False)

    def validate_title(self, value):
        return value.strip()

    def validate_comment(self, value):
        return value.strip()


class RejectReviewSerializer(serializers.Serializer):
    reason = serializers.CharField(max_length=255, required=False, allow_blank=True, default="")


def review_data(review, request=None, *, owner=False):
    """Avis public ; `owner` ajoute l'etat de moderation (avis du client connecte)."""
    user = getattr(request, "user", None)
    data = {
        "id": review.pk,
        "rating": review.rating,
        "title": review.title,
        "comment": review.comment,
        "images": services.image_urls(review, request),
        "author_name": services.author_name(review.user),
        "verified_purchase": review.order_id is not None,
        "is_mine": bool(user and user.is_authenticated and user.pk == review.user_id),
        "created_at": review.created_at,
        "updated_at": review.updated_at,
    }
    if owner:
        data["status"] = review.status
        data["rejection_reason"] = review.rejection_reason
    return data


def admin_review_row(review, request=None):
    product = review.product
    image = product.main_image
    user = review.user
    return {
        "id": review.pk,
        "product": {
            "id": str(product.pk),
            "name": product.name,
            "slug": product.slug,
            "thumbnail": file_url(image.thumbnail or image.image, request) if image else None,
        },
        "customer": {
            "id": str(user.pk),
            "name": " ".join(p for p in (user.first_name, user.last_name) if p) or "Client",
            "email": user.email,
            "phone": user.phone or "",
        },
        "order": (
            {"id": str(review.order_id), "number": review.order.number}
            if review.order_id else None
        ),
        "rating": review.rating,
        "title": review.title,
        "comment": review.comment,
        "images": services.image_urls(review, request),
        "status": review.status,
        "status_label": review.get_status_display(),
        "rejection_reason": review.rejection_reason,
        "created_at": review.created_at,
        "updated_at": review.updated_at,
        "moderated_at": review.moderated_at,
        "moderated_by": getattr(review.moderated_by, "email", None),
    }

