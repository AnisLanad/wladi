from datetime import date

from django.core.management.base import BaseCommand, CommandError

from apps.dashboard import services


class Command(BaseCommand):
    help = (
        "Envoie le rapport hebdomadaire (semaine complete precedente) aux admins abonnes "
        "(« Weekly reports »). Idempotent : une seule fois par semaine, a partir du lundi 8 h."
    )

    def add_arguments(self, parser):
        parser.add_argument("--week", help="Lundi de la semaine a envoyer (YYYY-MM-DD).")
        parser.add_argument(
            "--force", action="store_true", help="Renvoie meme si deja envoye / avant lundi 8 h."
        )

    def handle(self, *args, **options):
        week_start = None
        if options["week"]:
            try:
                week_start = date.fromisoformat(options["week"])
            except ValueError as exc:
                raise CommandError("--week attend une date YYYY-MM-DD.") from exc
            if week_start.weekday() != 0:
                raise CommandError("--week doit etre un lundi.")
        report = services.send_weekly_report(week_start=week_start, force=options["force"])
        if report is not None:
            self.stdout.write(f"{report} : envoye a {report.recipients} admin(s).")
