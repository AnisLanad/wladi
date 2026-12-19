"""Centres d'interet de l'ecran Figma 173:6990 (« What are they into? »).

`category_slug` = slug de la categorie racine correspondante du catalogue Wladi
(cf. `apps/core/demo/data.py`). Idempotent : met a jour les interets existants.
"""

from django.db import migrations

INTERESTS = [
    # slug, FR, EN, AR, couleur, categorie
    ("clothing", "Vêtements", "Clothing", "ملابس", "pink", "clothing"),
    ("school", "École", "School", "المدرسة", "blue", "school"),
    ("sports", "Sport", "Sports", "رياضة", "green", "sports"),
    ("toys-games", "Jouets & jeux", "Toys & games", "ألعاب", "yellow", "toys"),
    ("arts-crafts", "Arts & loisirs créatifs", "Art & crafts", "فنون وأشغال يدوية", "green", "arts-crafts"),
    ("music", "Musique", "Music", "موسيقى", "pink", "music"),
    ("books", "Livres", "Books", "كتب", "blue", "books"),
    ("baby-care", "Puériculture", "Baby care", "رعاية الرضع", "pink", "baby-care"),
    ("tech-gadgets", "High-tech", "Tech & gadgets", "تكنولوجيا", "blue", "tech"),
    ("outdoor", "Plein air", "Outdoor", "الهواء الطلق", "yellow", "outdoor"),
]


def seed(apps, schema_editor):
    Interest = apps.get_model("kids", "Interest")
    for position, (slug, name, name_en, name_ar, tone, category) in enumerate(INTERESTS):
        Interest.objects.update_or_create(
            slug=slug,
            defaults={
                "name": name, "name_en": name_en, "name_ar": name_ar, "tone": tone,
                "category_slug": category, "position": position, "is_active": True,
            },
        )


class Migration(migrations.Migration):

    dependencies = [("kids", "0001_initial")]

    operations = [migrations.RunPython(seed, migrations.RunPython.noop)]
