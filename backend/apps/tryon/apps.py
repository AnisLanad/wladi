from django.apps import AppConfig


class TryOnConfig(AppConfig):
    default_auto_field = "django.db.models.BigAutoField"
    name = "apps.tryon"
    label = "tryon"
    verbose_name = "Essayage virtuel"
