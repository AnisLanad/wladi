"""Reporting du back-office (Module 13)."""
from django.db import models


class WeeklyReport(models.Model):
    """Rapport hebdomadaire envoye aux admins abonnes (une ligne par semaine ISO).

    Sert de verrou d'idempotence a la commande `send_weekly_report`, lancee en boucle
    par le service `scheduler`, et garde une copie des chiffres envoyes.
    """

    week_start = models.DateField("debut de semaine (lundi)", unique=True)
    week_end = models.DateField("fin de semaine (dimanche)")
    data = models.JSONField(default=dict, blank=True)
    recipients = models.PositiveIntegerField("destinataires email", default=0)
    sent_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = "rapport hebdomadaire"
        verbose_name_plural = "rapports hebdomadaires"
        ordering = ("-week_start",)

    def __str__(self):
        return f"Semaine du {self.week_start:%d/%m/%Y}"
