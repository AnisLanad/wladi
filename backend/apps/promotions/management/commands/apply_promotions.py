"""Applique les promotions produit commencees et restaure les prix des terminees.

A lancer periodiquement (service `scheduler` de docker-compose, ou cron :
`* * * * * python manage.py apply_promotions`).
"""
from django.core.management.base import BaseCommand

from apps.promotions.services import sync_promotions


class Command(BaseCommand):
    help = "Applique / restaure les prix des promotions produit selon leurs dates."

    def handle(self, *args, **options):
        applied, reverted = sync_promotions()
        for promotion in applied:
            self.stdout.write(f"  - appliquee : {promotion.name}")
        for promotion in reverted:
            self.stdout.write(f"  - terminee : {promotion.name}")
        self.stdout.write(self.style.SUCCESS(
            f"{len(applied)} promotion(s) appliquee(s), {len(reverted)} restauree(s)."
        ))
