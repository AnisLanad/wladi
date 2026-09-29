from django.core.management.base import BaseCommand

from apps.orders.services import sync_carrier_statuses


class Command(BaseCommand):
    help = "Synchronise le statut des colis Yalidine (expediee -> en livraison -> livree)."

    def handle(self, *args, **options):
        count = sync_carrier_statuses()
        if count:
            self.stdout.write(f"{count} commande(s) mise(s) a jour depuis Yalidine.")
