"""Prompt de l'essayage virtuel (valide par le banc d'essai du 2026-12-19).

Changer le texte => incrementer `PROMPT_VERSION` : la version fait partie de la cle de
cache, les anciens rendus ne sont donc plus servis pour les nouvelles demandes.
"""
import re

PROMPT_VERSION = "1"

SLOT_INSTRUCTIONS = {
    "top": "as the top (upper body)",
    "bottom": "as the bottom (trousers, shorts or skirt on the legs)",
    "full_body": "as a one-piece garment (dress, romper or pyjamas)",
    "outerwear": "as outerwear worn over the other garments",
    "shoes": "on the feet",
}

# Ordre de description = ordre d'habillage (vetement porte dessous d'abord).
SLOT_ORDER = ("full_body", "top", "bottom", "outerwear", "shoes")

NAME_MAX_LENGTH = 80


def clean_label(text):
    """Nom de produit sur une ligne, sans guillemets (le texte vient de l'admin)."""
    text = re.sub(r"[\"“”«»\r\n\t]+", " ", text or "")
    text = re.sub(r"\s{2,}", " ", text).strip()
    return text[:NAME_MAX_LENGTH] or "garment"


def build_prompt(items):
    """`items` : [{name, slot}] dans l'ordre des references ; l'image 1 est le mannequin."""
    lines = ["Image 1 is a child-size retail display mannequin."]
    dress = []
    for index, item in enumerate(items, start=2):
        label = clean_label(item["name"])
        lines.append(f'Image {index} shows the shop product "{label}".')
        dress.append(f"the product from image {index} {SLOT_INSTRUCTIONS[item['slot']]}")
    lines.append("Dress the mannequin from image 1 with exactly these garments: "
                 + "; ".join(dress) + ".")
    lines.append(
        "Reproduce each garment faithfully: same colors, fabric texture, prints, graphics, "
        "logos, stitching, pockets and cut as in its product photo. If a product photo shows "
        "a person wearing the garment, take only that garment and ignore the person, their "
        "other clothes and the background. Keep the mannequin exactly as in image 1 (white "
        "faceless head, pose, base, framing) and keep the plain studio background. Natural "
        "child-size fit with realistic folds and soft shadows. Do not add people, faces, other "
        "clothing, accessories, text or watermarks. Photorealistic e-commerce product photo, "
        "full body visible."
    )
    return " ".join(lines)
