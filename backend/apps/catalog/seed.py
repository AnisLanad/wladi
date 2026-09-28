"""Donnees de demo du catalogue (appelees par `manage.py seed_dev`, idempotent).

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
    ("Vert", "#43A047"), ("Beige", "#D7C4A3"), ("Gris", "#9E9E9E"), ("Marron", "#6D4C41"),
]

BRANDS = ["Lacoste", "Levi's", "Zara", "Nike", "Samsung", "Apple", "Xiaomi", "Swarovski"]

# (racine, mise en avant, [sous-categories])
CATEGORIES = [
    ("Women's", True, ["Dresses", "Tops", "Jeans", "Skirts"]),
    ("Men's", True, ["T-shirts", "Polos", "Jeans", "Pants", "Jackets"]),
    ("Electronics", True, ["Smartphones", "Laptops", "Headphones", "Accessories"]),
    ("Jewelry & Accessories", True, ["Necklaces", "Watches", "Bags"]),
    ("Shoes", True, ["Sneakers", "Boots", "Sandals"]),
    ("Home", False, ["Decor", "Kitchen"]),
]

CLOTHING_SIZES = ["XS", "S", "M", "L", "XL", "XXL"]

# nom, (racine, sous-categorie), marque, prix, prix barre, vendus, note, (tailles, couleurs),
# stock par variante, extras
PRODUCTS = [
    ("Polo classique piqué", ("Men's", "Polos"), "Lacoste", 3500, 3900, 620, "4.5",
     (CLOTHING_SIZES, ["Noir", "Blanc", "Bleu"]), 4, {"fit": "Regular", "season": "Summer"}),
    ("T-shirt coton bio", ("Men's", "T-shirts"), "Zara", 1800, None, 340, "4.2",
     (CLOTHING_SIZES, ["Blanc", "Gris"]), 6, {"fit": "Slim", "season": "Summer"}),
    ("Jean 501 original", ("Men's", "Jeans"), "Levi's", 7200, 8500, 910, "4.7",
     (["28", "30", "32", "34", "36"], ["Bleu", "Noir"]), 3, {"fit": "Straight", "season": "All"}),
    ("Chino slim stretch", ("Men's", "Pants"), "Zara", 4200, None, 120, "4.0",
     (["S", "M", "L", "XL"], ["Beige", "Noir"]), 5, {"fit": "Slim", "season": "All"}),
    ("Veste en jean", ("Men's", "Jackets"), "Levi's", 9800, 11500, 75, "4.6",
     (["M", "L", "XL"], ["Bleu"]), 2, {"fit": "Regular", "season": "Autumn"}),
    ("Robe fluide imprimée", ("Women's", "Dresses"), "Zara", 5400, 6000, 280, "4.4",
     (["XS", "S", "M", "L"], ["Rouge", "Bleu"]), 4, {"fit": "Regular", "season": "Summer"}),
    ("Top en lin", ("Women's", "Tops"), "Zara", 2600, None, 190, "4.1",
     (["S", "M", "L"], ["Blanc", "Beige"]), 5, {"fit": "Loose", "season": "Summer"}),
    ("Jean mom taille haute", ("Women's", "Jeans"), "Levi's", 6800, None, 430, "4.5",
     (["26", "28", "30", "32"], ["Bleu"]), 4, {"fit": "Mom", "season": "All"}),
    ("Jupe plissée midi", ("Women's", "Skirts"), "Zara", 3900, 4500, 60, "3.9",
     (["S", "M", "L"], ["Noir", "Vert"]), 3, {"fit": "Regular", "season": "Spring"}),
    ("Galaxy S24 128 Go", ("Electronics", "Smartphones"), "Samsung", 129000, 139000, 210, "4.8",
     ([], ["Noir", "Gris"]), 5, {"attributes": [
         ("Écran", "6,2 pouces AMOLED"), ("Processeur", "Exynos 2400"), ("RAM", "8 Go"),
         ("Stockage", "128 Go"), ("Batterie", "4000 mAh"), ("Charge", "25 W")]}),
    ("Redmi Note 13", ("Electronics", "Smartphones"), "Xiaomi", 42000, 46000, 1200, "4.4",
     ([], ["Noir", "Bleu"]), 8, {"attributes": [
         ("Écran", "6,67 pouces AMOLED"), ("RAM", "8 Go"), ("Stockage", "256 Go"),
         ("Batterie", "5000 mAh"), ("Charge", "33 W")]}),
    ("MacBook Air M3", ("Electronics", "Laptops"), "Apple", 245000, None, 45, "4.9",
     ([], ["Gris"]), 2, {"attributes": [
         ("Écran", "13,6 pouces Liquid Retina"), ("Processeur", "Apple M3"), ("RAM", "16 Go"),
         ("Stockage", "512 Go SSD")]}),
    ("Écouteurs sans fil Buds", ("Electronics", "Headphones"), "Samsung", 14500, 17000, 530,
     "4.3", ([], ["Blanc", "Noir"]), 10, {"attributes": [("Autonomie", "30 h"),
                                                          ("Réduction de bruit", "Active")]}),
    ("Chargeur rapide 65 W", ("Electronics", "Accessories"), "Xiaomi", 3900, None, 800, "4.6",
     ([], []), 25, {}),
    ("Collier cristal", ("Jewelry & Accessories", "Necklaces"), "Swarovski", 18500, 21000, 90,
     "4.7", ([], ["Gris"]), 3, {}),
    ("Montre sport", ("Jewelry & Accessories", "Watches"), "Nike", 12500, None, 150, "4.2",
     ([], ["Noir", "Rouge"]), 4, {}),
    ("Sac cabas cuir", ("Jewelry & Accessories", "Bags"), "Zara", 7900, 8900, 110, "4.4",
     ([], ["Marron", "Noir"]), 3, {}),
    ("Sneakers Air Run", ("Shoes", "Sneakers"), "Nike", 16500, 18500, 720, "4.6",
     (["39", "40", "41", "42", "43", "44"], ["Blanc", "Noir"]), 2, {}),
    ("Bottines en daim", ("Shoes", "Boots"), "Zara", 9900, None, 85, "4.1",
     (["37", "38", "39", "40", "41"], ["Marron"]), 2, {"season": "Winter"}),
    ("Vase céramique", ("Home", "Decor"), None, 2900, None, 40, "4.0", ([], []), 12, {}),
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
    for position, (root_name, featured, children) in enumerate(CATEGORIES):
        root = Category(name=root_name, slug=slugify(root_name), position=position,
                        is_featured=featured)
        root.image.save(f"{root.slug}.jpg", _image(root_name, PALETTE[position % len(PALETTE)]),
                        save=False)
        root.save()
        categories[root_name] = root
        for child_position, child_name in enumerate(children):
            child = Category(parent=root, name=child_name,
                             slug=slugify(f"{root_name}-{child_name}"), position=child_position,
                             is_featured=featured and child_position < 2)
            child.image.save(f"{child.slug}.jpg",
                             _image(child_name, PALETTE[(position + child_position + 1)
                                                        % len(PALETTE)]), save=False)
            child.save()
            categories[(root_name, child_name)] = child

    now = timezone.now()
    for index, row in enumerate(PRODUCTS):
        name, cat_key, brand, price, compare, sold, rating, (sizes, colors), stock, extras = row
        product = Product.objects.create(
            name=name,
            slug=slugify(name),
            category=categories[cat_key],
            brand=brands.get(brand),
            description=(f"{name} — sélectionné par Lajouzi. Matières de qualité, finitions "
                         "soignées et livraison partout en Algérie."),
            price=Decimal(price),
            compare_at_price=Decimal(compare) if compare else None,
            sku=f"LJZ-{index + 1:04d}",
            status=Product.Status.PUBLISHED,
            published_at=now - timedelta(days=index),
            sold_count=sold,
            rating_avg=Decimal(rating),
            rating_count=sold // 3,
            fit=extras.get("fit", ""),
            season=extras.get("season", ""),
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
    out = Product.objects.get(slug=slugify("Veste en jean"))
    out.variants.update(stock=0)
    out.stock = 0
    out.save(update_fields=["stock"])
    backorder = Product.objects.get(slug=slugify("Bottines en daim"))
    backorder.variants.update(stock=0)
    backorder.stock = 0
    backorder.allow_backorder = True
    backorder.backorder_lead_time = 10
    backorder.save(update_fields=["stock", "allow_backorder", "backorder_lead_time"])
    draft = Product.objects.get(slug=slugify("Vase céramique"))
    draft.status = Product.Status.DRAFT
    draft.published_at = None
    draft.save(update_fields=["status", "published_at"])
    Product.objects.create(name="Casque Pro (lancement)", slug="casque-pro-lancement",
                           category=categories[("Electronics", "Headphones")],
                           brand=brands["Samsung"], price=Decimal("24000"),
                           planned_launch_at=now + timedelta(days=7))

    for position, (title, subtitle, tab) in enumerate([
        ("Back to school", "Jusqu'à -50 % sur une sélection", ""),
        ("Nouvelle collection", "Printemps / été", ""),
        ("Smartphones", "Les meilleurs prix du moment", "electronics"),
    ]):
        banner = Banner(title=title, subtitle=subtitle, tab=tab, position=position,
                        link="category:electronics" if tab else "")
        banner.image.save(f"banner-{position}.jpg",
                          _image(title, PALETTE[position], size=(1200, 600)), save=False)
        banner.save()
    PromoStrip.objects.get_or_create(text="Back to school discount, up to 50% off")

    return [
        f"catalogue : {Category.objects.count()} categories, {Brand.objects.count()} marques, "
        f"{Product.objects.count()} produits, {Banner.objects.count()} bannieres"
    ]
