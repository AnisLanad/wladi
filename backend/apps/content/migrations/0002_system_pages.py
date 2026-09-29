"""Pages systeme referencees par l'app mobile (contenu provisoire a remplacer dans l'admin)."""
from django.db import migrations

PLACEHOLDER_FR = "Contenu à rédiger depuis le back-office (Aide › Pages de contenu)."
PLACEHOLDER_EN = "Content to be written from the back-office (Help › Content pages)."

SYSTEM_PAGES = (
    ("faq", "Questions fréquentes", "FAQ"),
    ("about", "À propos", "About us"),
    ("terms", "Conditions générales d'utilisation", "Terms of use"),
    ("privacy-policy", "Politique de confidentialité", "Privacy policy"),
    ("return-refund-policy", "Politique de retour et de remboursement", "Return & refund policy"),
    ("safety-privacy", "Sécurité et confidentialité des paiements", "Safety & privacy"),
    ("legal-notice", "Mentions légales", "Legal notice"),
)


def create_pages(apps, schema_editor):
    Page = apps.get_model("content", "Page")
    for position, (slug, title_fr, title_en) in enumerate(SYSTEM_PAGES):
        Page.objects.update_or_create(
            slug=slug,
            defaults={"is_system": True, "position": position},
            create_defaults={
                "title_fr": title_fr,
                "title_en": title_en,
                "body_fr": PLACEHOLDER_FR,
                "body_en": PLACEHOLDER_EN,
                "is_system": True,
                "position": position,
            },
        )


class Migration(migrations.Migration):
    dependencies = [("content", "0001_initial")]

    operations = [migrations.RunPython(create_pages, migrations.RunPython.noop)]
