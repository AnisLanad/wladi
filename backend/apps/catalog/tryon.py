"""Essayage virtuel (Module 15) : type de vetement effectif d'un produit.

Regle (« auto par categorie + reglage admin ») :

1. `Product.tryon_mode` force un type, ou `none` desactive le produit ;
2. sinon (`auto`), type de la categorie : `Category.tryon_mode` force / desactive, ou
   `auto` = deduit des mots du slug et du nom de la categorie, puis de sa categorie parente ;
3. le premier mot significatif du nom du produit (« Jupe plissee » dans « Robes & jupes »)
   est prioritaire sur la categorie, et sert seul quand la categorie ne dit rien.

Un produit n'est essayable que s'il a aussi une photo (`tryon_image` ou photo principale).
Fonctions pures, sans requete si `category__parent` et `images` sont precharges.
"""
import re
import unicodedata

from .models import TryOnMode, TryOnSlot

# Radicaux (texte normalise : minuscules, sans accents) : un mot correspond s'il commence
# par l'un d'eux ; `EXACT` = mots courts ou ambigus reconnus tels quels (« tee » mais pas
# « teepee », « polo » mais pas une voiture). Ordre = priorite (« pantoufle » : chaussure).
KEYWORDS = (
    (TryOnSlot.SHOES, ("chaussure", "chausson", "basket", "sneaker", "sandale", "sandal", "botte",
                       "bottine", "espadrille", "mocassin", "ballerine", "pantoufle", "slipper",
                       "trainer")),
    (TryOnSlot.OUTERWEAR, ("veste", "jacket", "manteau", "doudoune", "blouson", "parka",
                           "impermeable", "anorak", "cardigan", "gilet", "coupe-vent")),
    (TryOnSlot.FULL_BODY, ("robe", "dress", "pyjama", "combinaison", "barboteuse", "grenouillere",
                           "jumpsuit", "salopette", "romper", "survetement", "tracksuit")),
    (TryOnSlot.BOTTOM, ("pantalon", "jupe", "skirt", "legging", "jogging", "jogger", "bermuda",
                        "trouser", "sarouel")),
    (TryOnSlot.TOP, ("tshirt", "teeshirt", "shirt", "chemise", "chemisier", "sweat", "hoodie",
                     "debardeur", "blouse", "tunique", "maillot", "brassiere")),
)
EXACT = {
    "boot": TryOnSlot.SHOES, "boots": TryOnSlot.SHOES, "shoe": TryOnSlot.SHOES,
    "shoes": TryOnSlot.SHOES, "tong": TryOnSlot.SHOES, "tongs": TryOnSlot.SHOES,
    "coat": TryOnSlot.OUTERWEAR, "coats": TryOnSlot.OUTERWEAR,
    "body": TryOnSlot.FULL_BODY, "bodies": TryOnSlot.FULL_BODY, "bodys": TryOnSlot.FULL_BODY,
    "jean": TryOnSlot.BOTTOM, "jeans": TryOnSlot.BOTTOM, "pant": TryOnSlot.BOTTOM,
    "pants": TryOnSlot.BOTTOM, "short": TryOnSlot.BOTTOM, "shorts": TryOnSlot.BOTTOM,
    "tee": TryOnSlot.TOP, "tees": TryOnSlot.TOP, "top": TryOnSlot.TOP, "tops": TryOnSlot.TOP,
    "polo": TryOnSlot.TOP, "polos": TryOnSlot.TOP, "pull": TryOnSlot.TOP, "pulls": TryOnSlot.TOP,
}

# Mots ignores en tete d'un nom de produit (« Lot de 2 bodies » reste non deduit : prudence).
STOPWORDS = {"le", "la", "les", "l", "un", "une", "des", "de", "du", "d", "mon", "ma", "mes",
             "nouveau", "nouvelle", "new", "the", "a"}


def _words(text):
    normalized = unicodedata.normalize("NFKD", text or "")
    ascii_text = normalized.encode("ascii", "ignore").decode().lower()
    # « t-shirt » / « tee-shirt » -> « tshirt » / « teeshirt » ; puis decoupage.
    ascii_text = re.sub(r"\b(t|tee)[\s-]+shirts?\b", "tshirt", ascii_text)
    return [w for w in re.split(r"[^a-z0-9]+", ascii_text) if len(w) > 1]


def _match(word):
    if word in EXACT:
        return EXACT[word]
    for slot, stems in KEYWORDS:
        if any(word.startswith(stem) for stem in stems):
            return slot
    return None


def guess_slot(*texts):
    """Type deduit du premier mot reconnu dans `texts` (slug, nom...), ou None."""
    for text in texts:
        for word in _words(text):
            slot = _match(word)
            if slot:
                return slot.value
    return None


def guess_slot_from_product_name(name):
    """Type deduit du premier mot significatif du nom (« Baskets running » -> shoes)."""
    words = [w for w in _words(name) if w not in STOPWORDS]
    if not words:
        return None
    slot = _match(words[0])
    return slot.value if slot else None


def category_slot(category, _depth=0):
    if category is None or _depth > 3:
        return None
    mode = category.tryon_mode
    if mode == TryOnMode.NONE:
        return None
    if mode != TryOnMode.AUTO:
        return mode
    guessed = guess_slot(category.slug, category.name)
    if guessed:
        return guessed
    if category.parent_id:
        return category_slot(category.parent, _depth + 1)
    return None


def declared_slot(product):
    """Type du produit d'apres les reglages et deductions (photo non verifiee)."""
    mode = product.tryon_mode
    if mode == TryOnMode.NONE:
        return None
    if mode != TryOnMode.AUTO:
        return mode
    category = product.category if product.category_id else None
    if category is not None and category.tryon_mode == TryOnMode.NONE:
        return None
    # Le nom du produit est plus precis qu'une categorie mixte (« Robes & jupes »).
    return guess_slot_from_product_name(product.name) or category_slot(category)


def reference_image(product):
    """Photo envoyee au modele : `tryon_image` si elle appartient encore au produit,
    sinon la photo principale."""
    if product.tryon_image_id:
        images = getattr(product, "_prefetched_objects_cache", {}).get("images")
        if images is not None:
            for image in images:
                if image.pk == product.tryon_image_id:
                    return image
        elif product.tryon_image is not None and product.tryon_image.product_id == product.pk:
            return product.tryon_image
    return product.main_image


def effective_slot(product):
    """Type de vetement essayable du produit, ou None (non essayable / sans photo)."""
    slot = declared_slot(product)
    if slot is None:
        return None
    return slot if reference_image(product) is not None else None
