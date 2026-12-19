"""Rebranding Ecom -> Wladi (2026-11-11) : nouveau nom par defaut de la boutique.

Renomme aussi la boutique existante si elle porte encore un ancien nom par defaut
(« Ecom » ou « Lajouzi ») ; un nom personnalise par l'admin est conserve.
"""

from django.db import migrations, models

OLD_DEFAULTS = ("Ecom", "Lajouzi")


def rename_default_store(apps, schema_editor):
    StoreSettings = apps.get_model("backoffice", "StoreSettings")
    StoreSettings.objects.filter(store_name__in=OLD_DEFAULTS).update(store_name="Wladi")


def restore_ecom(apps, schema_editor):
    StoreSettings = apps.get_model("backoffice", "StoreSettings")
    StoreSettings.objects.filter(store_name="Wladi").update(store_name="Ecom")


class Migration(migrations.Migration):

    dependencies = [
        ("backoffice", "0005_storesettings_ecom_and_arabic"),
    ]

    operations = [
        migrations.AlterField(
            model_name="storesettings",
            name="store_name",
            field=models.CharField(default="Wladi", max_length=120, verbose_name="nom de la boutique"),
        ),
        migrations.RunPython(rename_default_store, restore_ecom),
    ]
