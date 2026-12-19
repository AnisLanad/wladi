"""Preparation des photos (client et catalogue) avant vectorisation.

Meme traitement des deux cotes : orientation EXIF appliquee, fond blanc sous la
transparence, plus grand cote ramene a 512 px (taille utile des modeles d'embedding : envoi
rapide, cout minimal), JPEG re-encode **sans metadonnees** (GPS, appareil, date...).
"""
import io

from PIL import Image, ImageOps, UnidentifiedImageError

MAX_SIDE = 512
ACCEPTED_FORMATS = {"JPEG", "PNG", "WEBP"}
# Au-dela, refus avant decodage (une petite image compressee peut declarer des dimensions
# enormes et saturer la memoire).
MAX_PIXELS = 50_000_000


class ImageError(Exception):
    """Photo absente, illisible ou d'un format non accepte."""


def prepare_image(raw):
    """Octets JPEG (<= 512 px, sans metadonnees) depuis les octets d'une photo."""
    try:
        image = Image.open(io.BytesIO(raw))
        if image.format not in ACCEPTED_FORMATS:
            raise ImageError("Formats acceptés : JPG, PNG, WebP.")
        width, height = image.size
        if width * height > MAX_PIXELS:
            raise ImageError("Photo trop grande.")
        # JPEG : decodage direct a une taille reduite (beaucoup plus rapide et econome).
        image.draft("RGB", (MAX_SIDE * 2, MAX_SIDE * 2))
        image.load()
    except ImageError:
        raise
    except (OSError, UnidentifiedImageError, ValueError, Image.DecompressionBombError) as exc:
        raise ImageError("Photo illisible.") from exc
    image = _flatten(image)
    image.thumbnail((MAX_SIDE, MAX_SIDE), Image.LANCZOS)
    buffer = io.BytesIO()
    image.save(buffer, "JPEG", quality=85, optimize=True)
    return buffer.getvalue()


def prepare_field(field_file):
    """Photo produit depuis un `ImageField` (disque local ou S3)."""
    if not field_file:
        raise ImageError("Photo manquante.")
    try:
        with field_file.open("rb") as handle:
            raw = handle.read()
    except (OSError, ValueError) as exc:
        raise ImageError("Photo introuvable.") from exc
    return prepare_image(raw)


def _flatten(image):
    image = ImageOps.exif_transpose(image)
    if image.mode in ("RGBA", "LA") or (image.mode == "P" and "transparency" in image.info):
        rgba = image.convert("RGBA")
        background = Image.new("RGB", rgba.size, (255, 255, 255))
        background.paste(rgba, mask=rgba.getchannel("A"))
        return background
    return image.convert("RGB")
