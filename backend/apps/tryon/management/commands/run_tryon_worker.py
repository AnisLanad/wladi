"""Worker de l'essayage virtuel : genere les rendus `pending` (file en base).

Un processus Django unique (service `tryon-worker`) : il reserve les rendus avec
`SELECT ... FOR UPDATE SKIP LOCKED` (plusieurs workers possibles), en genere
`TRYON_WORKER_CONCURRENCY` en parallele (threads : le temps est passe a attendre
OpenRouter), reprend les rendus abandonnes par un worker tue, signale sa presence a
l'admin et purge les vieux rendus. SIGTERM : plus de nouvelle reservation, les
rendus en cours se terminent (prevoir `stop_grace_period` >= 2 x TRYON_TIMEOUT).
"""
import logging
import signal
import threading
import time
from concurrent.futures import ThreadPoolExecutor

from django.conf import settings
from django.core.management.base import BaseCommand
from django.db import close_old_connections, connection

from apps.tryon import services

logger = logging.getLogger("lajouzi.tryon")

MAINTENANCE_SECONDS = 30
CLEANUP_SECONDS = 3600
# Base injoignable : nouvelle tentative apres 1, 2, 4... s (plafond), pour ne pas
# remplir les journaux (et le disque) d'une trace par seconde pendant une coupure.
MAX_BACKOFF_SECONDS = 30


class Command(BaseCommand):
    help = "Genere les rendus d'essayage virtuel en attente (worker)."

    def add_arguments(self, parser):
        parser.add_argument("--once", action="store_true",
                            help="traite les rendus en attente puis s'arrete (tests, cron)")
        parser.add_argument("--concurrency", type=int, default=None,
                            help="rendus generes en parallele (defaut : TRYON_WORKER_CONCURRENCY)")
        parser.add_argument("--poll", type=float, default=None,
                            help="pause en secondes quand la file est vide (defaut : 1)")

    def handle(self, *args, **options):
        self._stop = threading.Event()
        self._failures = 0
        for sig in (signal.SIGTERM, signal.SIGINT):
            try:
                signal.signal(sig, self._request_stop)
            except ValueError:  # hors thread principal (tests)
                pass
        concurrency = max(options["concurrency"] or settings.TRYON_WORKER_CONCURRENCY, 1)
        poll = options["poll"] if options["poll"] is not None else settings.TRYON_WORKER_POLL_SECONDS
        if not services.is_configured():
            logger.warning("Essayage : OPENROUTER_API_KEY absente, les rendus echoueront.")

        if options["once"]:
            self.run_once()
            return

        logger.info("Worker d'essayage demarre (%s en parallele)", concurrency)
        slots = threading.BoundedSemaphore(concurrency)
        last_maintenance = last_cleanup = 0.0
        with ThreadPoolExecutor(max_workers=concurrency, thread_name_prefix="tryon") as pool:
            while not self._stop.is_set():
                now = time.monotonic()
                if now - last_maintenance >= MAINTENANCE_SECONDS:
                    self._maintenance()
                    last_maintenance = now
                if now - last_cleanup >= CLEANUP_SECONDS:
                    self._safe(services.cleanup, "purge")
                    last_cleanup = now
                if not slots.acquire(timeout=poll):
                    continue  # tous les threads sont occupes
                result = self._safe(services.claim_next, "reservation")
                if result is None:
                    slots.release()
                    close_old_connections()
                    self._stop.wait(max(poll, self.backoff_seconds()))
                    continue
                pool.submit(self._run, result, slots)
        logger.info("Worker d'essayage arrete")

    def run_once(self):
        self._maintenance()
        while True:
            result = services.claim_next()
            if result is None:
                break
            self._process(result)

    def _run(self, result, slots):
        try:
            self._process(result)
        finally:
            slots.release()
            connection.close()  # une connexion par thread : la rendre au serveur

    def _process(self, result):
        try:
            services.process(result)
        except Exception:  # noqa: BLE001 - un rendu en erreur ne doit pas arreter le worker
            logger.exception("Essayage %s : erreur inattendue", result.pk)
            try:
                result.refresh_from_db()
                if result.status == result.Status.PROCESSING:
                    result.status = result.Status.FAILED
                    result.error_code = "TRYON_PROVIDER_ERROR"
                    result.save(update_fields=["status", "error_code", "updated_at"])
            except Exception:  # noqa: BLE001
                logger.exception("Essayage %s : statut non enregistre", result.pk)

    def _maintenance(self):
        self._safe(services.heartbeat, "battement")
        recovered = self._safe(services.recover_stale, "reprise")
        if recovered and any(recovered):
            logger.warning("Essayage : %s rendu(s) remis en file, %s abandonne(s)", *recovered)

    def _safe(self, func, label):
        """Appel en base du thread principal ; une erreur ne tue pas le worker.

        Trace complete au premier echec, puis une ligne par tentative (espacees par
        `backoff_seconds`) jusqu'au retour de la base."""
        try:
            value = func()
        except Exception as exc:  # noqa: BLE001 - base indisponible un instant : on reessaie
            self._failures += 1
            if self._failures == 1:
                logger.exception("Worker d'essayage : %s impossible", label)
            else:
                logger.warning("Worker d'essayage : %s impossible (%s echecs de suite, %s)",
                               label, self._failures, exc.__class__.__name__)
            close_old_connections()
            return None
        if self._failures:
            logger.info("Worker d'essayage : base de nouveau joignable apres %s echec(s)",
                        self._failures)
            self._failures = 0
        return value

    def backoff_seconds(self):
        if not self._failures:
            return 0
        return min(2 ** (self._failures - 1), MAX_BACKOFF_SECONDS)

    def _request_stop(self, signum, frame):
        logger.info("Worker d'essayage : arret demande (signal %s)", signum)
        self._stop.set()
