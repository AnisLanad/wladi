"""Indexe les photos produits pour la recherche par image (lancee chaque minute par le
`scheduler`). Sans photo en attente : une requete, aucun appel OpenRouter.

`--all` : traite toute la file (indexation initiale apres deploiement).
"""
from django.core.cache import cache
from django.core.management.base import BaseCommand
from django.utils import timezone

from apps.imagesearch import services

# Lots par modele et par passage : borne la duree d'un cycle du scheduler (~10 s).
MAX_BATCHES_PER_RUN = 4


class Command(BaseCommand):
    help = "Vectorise les photos produits en attente (recherche par image)."

    def add_arguments(self, parser):
        parser.add_argument("--all", action="store_true",
                            help="traite toute la file au lieu de quelques lots")

    def handle(self, *args, **options):
        summary = services.index_pending(max_batches=None if options["all"] else MAX_BATCHES_PER_RUN)
        indexed = {model: count for model, count in summary.items()
                   if isinstance(count, int) and count}
        if indexed or options["all"] or "stopped" in summary:
            self.stdout.write(f"Recherche par image : {summary}")
        today = timezone.localdate()
        if cache.add(f"imagesearch:cleanup:{today}", 1, 86400):
            services.cleanup()
