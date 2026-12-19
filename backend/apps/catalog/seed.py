"""Donnees de demo du catalogue Wladi, enfants 0-18 ans (`manage.py seed_dev`, idempotent).

Les images sont generees (aplats de couleur) pour ne dependre d'aucun fichier externe.
"""
import io
from datetime import timedelta
from decimal import Decimal

from django.core.files.base import ContentFile
from django.utils import timezone
from django.utils.text import slugify
from PIL import Image, ImageDraw

from .models import (
    Banner,
    Brand,
    Category,
    Color,
    Product,
    ProductAttribute,
    ProductImage,
    ProductVariant,
    PromoStrip,
)

COLORS = [
    ("Noir", "#1A1A1A"), ("Blanc", "#FAFAFA"), ("Bleu", "#2AA4E7"), ("Rouge", "#E53935"),
    ("Vert", "#43A047"), ("Rose", "#F48FB1"), ("Jaune", "#F2C94C"), ("Gris", "#9E9E9E"),
    ("Beige", "#D7C4A3"), ("Marron", "#6D4C41"),
]

BRANDS = ["LEGO", "Playmobil", "Kiabi", "Okaïdi", "Decathlon", "Nike Kids", "Maped",
          "Faber-Castell", "Chicco", "Usborne"]

# Categories racines Wladi (slugs references par les centres d'interet, `apps.kids`).
# (slug, nom, mise en avant, [(slug, nom), ...])
CATEGORIES = [
    ("clothing", "Vêtements", True, [("clothing-baby", "Bébé"),
                                     ("clothing-tshirts", "T-shirts & polos"),
                                     ("clothing-pants", "Pantalons & jeans"),
                                     ("clothing-dresses", "Robes & jupes"),
                                     ("clothing-jackets", "Vestes & manteaux")]),
    ("shoes", "Chaussures", True, [("shoes-sneakers", "Baskets"), ("shoes-boots", "Bottes")]),
    ("school", "École", True, [("school-bags", "Cartables & sacs à dos"),
                               ("school-supplies", "Fournitures scolaires")]),
    ("toys", "Jouets & jeux", True, [("toys-building", "Construction"),
                                     ("toys-plush", "Peluches"),
                                     ("toys-games", "Jeux de société & puzzles")]),
    ("sports", "Sport", True, [("sports-football", "Football"),
                               ("sports-bikes", "Vélos & trottinettes")]),
    ("arts-crafts", "Arts & loisirs créatifs", True, [("arts-drawing", "Dessin & coloriage")]),
    ("books", "Livres", True, [("books-picture", "Albums & imagiers")]),
    ("music", "Musique", False, [("music-instruments", "Instruments")]),
    ("baby-care", "Puériculture", True, [("baby-strollers", "Poussettes"),
                                         ("baby-feeding", "Repas")]),
    ("tech", "High-tech", False, [("tech-audio", "Casques & audio")]),
    ("outdoor", "Plein air", False, [("outdoor-play", "Jeux d'extérieur")]),
]

KID_SIZES = ["4 ans", "6 ans", "8 ans", "10 ans", "12 ans"]

# nom, sous-categorie, marque, prix, prix barre, vendus, note, (tailles, couleurs),
# stock par variante, tranches d'age, public, extras
PRODUCTS = [
    ("Body bébé coton bio", "clothing-baby", "Kiabi", 900, 1200, 640, "4.7",
     (["3 mois", "6 mois", "12 mois", "24 mois"], ["Blanc"]), 6, ["0-2"], "unisex",
     {"fit": "Confort"}),
    ("Polo piqué garçon", "clothing-tshirts", "Okaïdi", 1900, 2300, 430, "4.5",
     (KID_SIZES, ["Blanc", "Bleu"]), 4, ["6-9", "10-13"], "boy",
     {"fit": "Regular", "season": "Summer"}),
    ("T-shirt imprimé dinosaure", "clothing-tshirts", "Kiabi", 1200, None, 820, "4.4",
     (["3 ans", "4 ans", "6 ans", "8 ans"], ["Vert", "Gris"]), 6, ["3-5", "6-9"], "boy",
     {"fit": "Regular", "season": "Summer"}),
    ("Jean slim fille", "clothing-pants", "Kiabi", 2800, None, 380, "4.3",
     (KID_SIZES, ["Bleu"]), 4, ["6-9", "10-13"], "girl", {"fit": "Slim", "season": "All"}),
    ("Robe fleurie à volants", "clothing-dresses", "Okaïdi", 3200, 3900, 290, "4.8",
     (["3 ans", "4 ans", "6 ans", "8 ans"], ["Rose", "Jaune"]), 3, ["3-5", "6-9"], "girl",
     {"fit": "Évasée", "season": "Summer"}),
    ("Doudoune à capuche", "clothing-jackets", "Decathlon", 5900, 6900, 150, "4.6",
     (KID_SIZES, ["Rouge"]), 2, ["6-9", "10-13"], "unisex",
     {"fit": "Regular", "season": "Winter"}),
    ("Sweat à capuche ado", "clothing-jackets", "Kiabi", 3500, None, 360, "4.5",
     (["12 ans", "14 ans", "16 ans"], ["Gris", "Noir"]), 4, ["10-13", "14-18"], "unisex",
     {"fit": "Oversize", "season": "Winter"}),
    ("Baskets running Nike Kids", "shoes-sneakers", "Nike Kids", 7900, 8900, 340, "4.7",
     (["28", "30", "32", "34", "36"], ["Blanc", "Noir"]), 2, ["6-9", "10-13"], "boy", {}),
    ("Bottes de pluie", "shoes-boots", "Decathlon", 1900, None, 170, "4.2",
     (["22", "24", "26", "28"], ["Jaune"]), 2, ["3-5"], "unisex", {"season": "Winter"}),
    ("Cartable primaire", "school-bags", "Maped", 5500, 6500, 520, "4.8",
     ([], ["Bleu", "Rose"]), 5, ["6-9"], "unisex", {"attributes": [
         ("Dimensions", "38 × 30 × 14 cm"), ("Bretelles", "Rembourrées et réglables")]}),
    ("Sac à dos collège", "school-bags", "Decathlon", 4200, None, 410, "4.6",
     ([], ["Noir", "Gris"]), 5, ["10-13", "14-18"], "unisex",
     {"attributes": [("Volume", "25 L")]}),
    ("24 crayons de couleur", "school-supplies", "Faber-Castell", 950, None, 880, "4.8",
     ([], []), 30, ["3-5", "6-9"], "unisex", {}),
    ("LEGO Classic briques créatives", "toys-building", "LEGO", 6900, 7900, 450, "4.9",
     ([], []), 8, ["6-9", "10-13"], "unisex", {"attributes": [("Pièces", "484")]}),
    ("Ours en peluche 35 cm", "toys-plush", None, 2500, None, 530, "4.9",
     ([], ["Marron", "Beige"]), 6, ["0-2", "3-5"], "unisex", {}),
    ("Puzzle 100 pièces", "toys-games", None, 1900, None, 310, "4.6", ([], []), 10,
     ["6-9", "10-13"], "unisex", {}),
    ("Ballon de football taille 4", "sports-football", "Decathlon", 1600, None, 760, "4.5",
     ([], []), 20, ["6-9", "10-13", "14-18"], "unisex", {}),
    ("Vélo enfant 16 pouces", "sports-bikes", "Decathlon", 24000, 27000, 90, "4.8",
     ([], ["Rouge", "Bleu"]), 2, ["3-5", "6-9"], "unisex", {"attributes": [
         ("Roues", "16 pouces + stabilisateurs")]}),
    ("Feutres lavables x24", "arts-drawing", "Maped", 1400, None, 540, "4.6", ([], []), 20,
     ["3-5", "6-9"], "unisex", {}),
    ("Imagier mes premiers mots", "books-picture", "Usborne", 1500, None, 230, "4.8",
     ([], []), 10, ["0-2"], "unisex", {}),
    ("Ukulélé soprano", "music-instruments", None, 5500, 6200, 85, "4.4", ([], []), 4,
     ["6-9", "10-13", "14-18"], "unisex", {}),
    ("Poussette compacte", "baby-strollers", "Chicco", 38000, 42000, 60, "4.8",
     ([], ["Gris"]), 2, ["0-2"], "unisex", {"attributes": [("Poids", "6,9 kg")]}),
    ("Biberons anti-colique x2", "baby-feeding", "Chicco", 1900, None, 410, "4.6", ([], []),
     15, ["0-2"], "unisex", {}),
    ("Casque audio enfant", "tech-audio", None, 5900, None, 210, "4.4",
     ([], ["Bleu", "Rose"]), 5, ["6-9", "10-13", "14-18"], "unisex",
     {"attributes": [("Volume", "Limité à 85 dB")]}),
    ("Cerf-volant", "outdoor-play", "Decathlon", 1500, None, 150, "4.3", ([], []), 8,
     ["6-9", "10-13"], "unisex", {"season": "Summer"}),
]

def _image(label, rgb, size=(800, 800)):
    img = Image.new("RGB", size, rgb)
    draw = ImageDraw.Draw(img)
    draw.text((40, size[1] - 80), label[:40], fill=(255, 255, 255))
    buffer = io.BytesIO()
    img.save(buffer, format="JPEG", quality=80)
    return ContentFile(buffer.getvalue())


def _thumb(content):
    img = Image.open(io.BytesIO(content.read()))
    content.seek(0)
    img.thumbnail((400, 400))
    buffer = io.BytesIO()
    img.save(buffer, format="WEBP", quality=80)
    return ContentFile(buffer.getvalue())


def _rgb(hex_value):
    hex_value = hex_value.lstrip("#")
    return tuple(int(hex_value[i:i + 2], 16) for i in (0, 2, 4))


PALETTE = [_rgb(h) for _, h in COLORS if h not in ("#FAFAFA", "#D7C4A3")] + [(42, 164, 231)]


def seed_catalog():
    if Product.objects.exists():
        return ["catalogue : deja present"]

    for position, (name, hex_value) in enumerate(COLORS):
        Color.objects.get_or_create(name=name, defaults={"hex": hex_value, "position": position})
    brands = {
        name: Brand.objects.get_or_create(name=name, defaults={"slug": slugify(name)})[0]
        for name in BRANDS
    }

    categories = {}
    for position, (root_slug, root_name, featured, children) in enumerate(CATEGORIES):
        root = Category(name=root_name, slug=root_slug, position=position,
                        is_featured=featured)
        root.image.save(f"{root.slug}.jpg", _image(root_name, PALETTE[position % len(PALETTE)]),
                        save=False)
        root.save()
        categories[root_slug] = root
        for child_position, (child_slug, child_name) in enumerate(children):
            child = Category(parent=root, name=child_name, slug=child_slug,
                             position=child_position, is_featured=False)
            child.image.save(f"{child.slug}.jpg",
                             _image(child_name, PALETTE[(position + child_position + 1)
                                                        % len(PALETTE)]), save=False)
            child.save()
            categories[child_slug] = child

    now = timezone.now()
    for index, row in enumerate(PRODUCTS):
        (name, cat_key, brand, price, compare, sold, rating, (sizes, colors), stock, ages,
         audience, extras) = row
        product = Product.objects.create(
            name=name,
            slug=slugify(name),
            category=categories[cat_key],
            brand=brands.get(brand),
            description=(f"{name} — sélectionné par Wladi pour vos enfants. Matières "
                         "sûres, finitions soignées et livraison partout en Algérie."),
            price=Decimal(price),
            compare_at_price=Decimal(compare) if compare else None,
            sku=f"WLD-{index + 1:04d}",
            status=Product.Status.PUBLISHED,
            published_at=now - timedelta(days=index),
            sold_count=sold,
            rating_avg=Decimal(rating),
            rating_count=sold // 3,
            fit=extras.get("fit", ""),
            season=extras.get("season", ""),
            age_ranges=ages,
            audience=audience,
        )
        for position in range(3):
            content = _image(name, PALETTE[(index + position) % len(PALETTE)])
            image = ProductImage(product=product, position=position)
            image.image.save(f"{product.slug}-{position}.jpg", content, save=False)
            content.seek(0)
            image.thumbnail.save(f"{product.slug}-{position}.webp", _thumb(content), save=False)
            image.save()
        for position, (attr, value) in enumerate(extras.get("attributes", [])):
            ProductAttribute.objects.create(product=product, name=attr, value=value,
                                            position=position)
        combos = [{"size": s, "color": c} for s in sizes for c in colors] if sizes else [
            {"color": c} for c in colors
        ] or [{}]
        for n, options in enumerate(combos):
            ProductVariant.objects.create(product=product, options=options,
                                          sku=f"{product.sku}-{n + 1:02d}", stock=stock)
        product.stock = stock * len(combos)
        product.save(update_fields=["stock"])

    # Cas limites attendus par les ecrans : rupture, precommande, brouillon, planifie.
    out = Product.objects.get(slug=slugify("Doudoune à capuche"))
    out.variants.update(stock=0)
    out.stock = 0
    out.save(update_fields=["stock"])
    backorder = Product.objects.get(slug=slugify("Bottes de pluie"))
    backorder.variants.update(stock=0)
    backorder.stock = 0
    backorder.allow_backorder = True
    backorder.backorder_lead_time = 10
    backorder.save(update_fields=["stock", "allow_backorder", "backorder_lead_time"])
    draft = Product.objects.get(slug=slugify("Cerf-volant"))
    draft.status = Product.Status.DRAFT
    draft.published_at = None
    draft.save(update_fields=["status", "published_at"])
    Product.objects.create(name="LEGO Technic (lancement)", slug="lego-technic-lancement",
                           category=categories["toys-building"], brand=brands["LEGO"],
                           price=Decimal("12900"), age_ranges=["10-13", "14-18"],
                           planned_launch_at=now + timedelta(days=7))

    for position, (title, subtitle, tab) in enumerate([
        ("Rentrée des classes", "Jusqu'à -30 % sur les fournitures", ""),
        ("Nouvelle collection enfants", "Vêtements de 0 à 18 ans", ""),
        ("Jouets & jeux", "LEGO, peluches et jeux de société", "toys"),
    ]):
        banner = Banner(title=title, subtitle=subtitle, tab=tab, position=position,
                        link=f"category:{tab}" if tab else "")
        banner.image.save(f"banner-{position}.jpg",
                          _image(title, PALETTE[position], size=(1200, 600)), save=False)
        banner.save()
    PromoStrip.objects.get_or_create(
        text="Rentrée scolaire : jusqu'à -30 % sur les cartables et fournitures")

    return [
        f"catalogue : {Category.objects.count()} categories, {Brand.objects.count()} marques, "
        f"{Product.objects.count()} produits, {Banner.objects.count()} bannieres"
    ]
