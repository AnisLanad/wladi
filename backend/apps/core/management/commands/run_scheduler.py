"""Boucle unique des taches periodiques (remplace `while true; do manage.py ...; done`).

Un seul processus Django charge une fois le code et enchaine, a chaque cycle, les
commandes de `SCHEDULER_COMMANDS` (memes commandes, meme ordre, meme cadence que
l'ancien script shell). Une commande qui echoue est journalisee sans interrompre
les autres ; les connexions DB obsoletes sont fermees entre deux cycles.
"""
import logging
import signal
import time

from django.core.management import call_command
from django.core.management.base import BaseCommand
from django.db import close_old_connections

logger = logging.getLogger("lajouzi.scheduler")

SCHEDULER_COMMANDS = (
    "publish_scheduled_products",
    "check_payment_receipts",
    "check_confirmations",
    "sync_yalidine",
    "send_scheduled_campaigns",
    "apply_promotions",
    "send_weekly_report",
    "index_product_images",
)


class Command(BaseCommand):
    help = "Execute en boucle les commandes periodiques (un seul processus Django)."

    def add_arguments(self, parser):
        parser.add_argument("--interval", type=int, default=60,
                            help="pause en secondes entre deux cycles (defaut : 60)")
        parser.add_argument("--once", action="store_true",
                            help="un seul cycle puis sortie (tests, cron externe)")

    def handle(self, *args, **options):
        self._stop = False
        for sig in (signal.SIGTERM, signal.SIGINT):
            try:
                signal.signal(sig, self._request_stop)
            except ValueError:  # hors thread principal (tests)
                pass

        while True:
            started = time.monotonic()
            self.run_cycle()
            if options["once"] or self._stop:
                break
            elapsed = time.monotonic() - started
            self._sleep(max(options["interval"] - elapsed, 1))
            if self._stop:
                break

    def run_cycle(self):
        for name in SCHEDULER_COMMANDS:
            try:
                call_command(name, stdout=self.stdout, stderr=self.stderr)
            except Exception:  # noqa: BLE001 - une tache ne doit pas bloquer les autres
                logger.exception("[scheduler] %s a echoue", name)
            finally:
                close_old_connections()

    def _sleep(self, seconds):
        deadline = time.monotonic() + seconds
        while not self._stop and time.monotonic() < deadline:
            time.sleep(min(1, deadline - time.monotonic()))

    def _request_stop(self, *_):
        self._stop = True
