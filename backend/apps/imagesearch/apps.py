from django.apps import AppConfig


class ImageSearchConfig(AppConfig):
    default_auto_field = "django.db.models.BigAutoField"
    name = "apps.imagesearch"
    label = "imagesearch"
    verbose_name = "Recherche par image"
