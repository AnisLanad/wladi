from django.core.management.base import BaseCommand

from apps.orders import services


class Command(BaseCommand):
    help = (
        "File d'appels : alerte des commandes non confirmees dans le delai, annulation "
        "apres le nombre max d'appels sans reponse et des precommandes non reapprovisionnees."
    )

    def handle(self, *args, **options):
        late = services.notify_confirmation_deadline()
        unreachable = services.cancel_unreachable_orders()
        stalled = services.cancel_stalled_backorders()
        if late or unreachable or stalled:
            self.stdout.write(
                f"{late} commande(s) en retard, {unreachable} annulee(s) (injoignables), "
                f"{stalled} annulee(s) (rupture)."
            )
