"""Publie les produits planifies arrives a echeance.

A lancer periodiquement (service `scheduler` de docker-compose, ou cron :
`* * * * * python manage.py publish_scheduled_products`).
"""
from django.core.management.base import BaseCommand

from apps.catalog.services import publish_due_products


class Command(BaseCommand):
    help = "Publie les produits dont la date de lancement planifiee est atteinte."

    def handle(self, *args, **options):
        published = publish_due_products()
        for product in published:
            self.stdout.write(f"  - publie : {product.name}")
        self.stdout.write(self.style.SUCCESS(f"{len(published)} produit(s) publie(s)."))
