"""Referentiel des 58 wilayas et 1541 communes + transporteur Yalidine par defaut.

Source : jeu de donnees public othmanus/algeria-cities (noms ASCII + arabes).
"""
import json
from pathlib import Path

from django.db import migrations

DATA_FILE = Path(__file__).resolve().parent.parent / "data" / "algeria.json"


def seed(apps, schema_editor):
    Wilaya = apps.get_model("shipping", "Wilaya")
    Commune = apps.get_model("shipping", "Commune")
    DeliveryService = apps.get_model("shipping", "DeliveryService")

    data = json.loads(DATA_FILE.read_text(encoding="utf-8"))
    Wilaya.objects.bulk_create(
        [Wilaya(code=w["code"], name=w["name"], name_ar=w["name_ar"]) for w in data],
        ignore_conflicts=True,
    )
    Commune.objects.bulk_create(
        [
            Commune(id=c[0], wilaya_id=w["code"], name=c[1], name_ar=c[2])
            for w in data
            for c in w["communes"]
        ],
        ignore_conflicts=True,
    )
    DeliveryService.objects.get_or_create(
        code="yalidine",
        defaults={
            "name": "Yalidine Express",
            "description": "Transporteur principal — suivi en temps réel",
            "is_active": True,
            "is_default": True,
            "integration_mode": "api",
        },
    )


def unseed(apps, schema_editor):
    apps.get_model("shipping", "DeliveryService").objects.filter(code="yalidine").delete()
    apps.get_model("shipping", "Commune").objects.all().delete()
    apps.get_model("shipping", "Wilaya").objects.all().delete()


class Migration(migrations.Migration):
    dependencies = [("shipping", "0001_initial")]

    operations = [migrations.RunPython(seed, unseed)]
