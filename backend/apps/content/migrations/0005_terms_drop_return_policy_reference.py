"""CGU : retire le renvoi a la page « Politique de retour et de remboursement »,
encore vide (demande du client, 2026-11-11). Sans effet si la phrase a deja ete
modifiee ou supprimee dans le back-office.
"""
from django.db import migrations

REFERENCE_FR = "\n\nLes conditions détaillées (délais, état des articles, frais de retour) figurent dans la page « Politique de retour et de remboursement » de l'application."
REFERENCE_EN = '\n\nThe detailed conditions (time limits, condition of items, return costs) are set out in the "Return & refund policy" page of the app.'


def forwards(apps, schema_editor):
    Page = apps.get_model("content", "Page")
    for page in Page.objects.filter(slug="terms"):
        page.body_fr = page.body_fr.replace(REFERENCE_FR, "")
        page.body_en = page.body_en.replace(REFERENCE_EN, "")
        page.save(update_fields=["body_fr", "body_en"])


class Migration(migrations.Migration):
    dependencies = [("content", "0004_terms_first_draft")]

    operations = [migrations.RunPython(forwards, migrations.RunPython.noop)]
