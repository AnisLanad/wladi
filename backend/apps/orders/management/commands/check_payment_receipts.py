from django.core.management.base import BaseCommand

from apps.orders.services import notify_overdue_receipts


class Command(BaseCommand):
    help = "Alerte les admins des recus en attente au-dela du delai de validation."

    def handle(self, *args, **options):
        count = notify_overdue_receipts()
        if count:
            self.stdout.write(f"{count} recu(s) en retard signale(s).")
