from django.core.management.base import BaseCommand

from apps.notifications.services import send_due_campaigns


class Command(BaseCommand):
    help = "Envoie les campagnes push programmees arrivees a echeance (conteneur scheduler)."

    def handle(self, *args, **options):
        sent = send_due_campaigns()
        if sent:
            self.stdout.write(f"{sent} campagne(s) envoyee(s).")
