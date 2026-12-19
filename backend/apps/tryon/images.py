"""Traitement des images de l'essayage : references envoyees au modele et rendu stocke.

Les references sont reduites (<= 1024 px, JPEG) : envoi plus rapide, cout d'entree minimal
(FLUX : entrees gratuites ; modeles factures au token : moins de tuiles). Le rendu est
re-encode en WebP (~80 Ko au lieu de ~200 Ko a 2 Mo) avant stockage.
"""
import io
from functools import lru_cache
from pathlib import Path

from PIL import Image, ImageOps, UnidentifiedImageError, features

REFERENCE_MAX_SIDE = 1024
# FLUX refuse les references dont un cote fait moins de 256 px.
REFERENCE_MIN_SIDE = 256
RESULT_MAX_SIDE = 1200

MANNEQUIN_DIR = Path(__file__).resolve().parent / "static" / "tryon" / "mannequins"


class ImageError(Exception):
    """Image source absente ou illisible."""


def _flatten(image):
    """RGB sur fond blanc (les PNG transparents des packshots deviendraient noirs en JPEG)."""
    image = ImageOps.exif_transpose(image)
    if image.mode in ("RGBA", "LA") or (image.mode == "P" and "transparency" in image.info):
        rgba = image.convert("RGBA")
        background = Image.new("RGB", rgba.size, (255, 255, 255))
        background.paste(rgba, mask=rgba.getchannel("A"))
        return background
    return image.convert("RGB")


def prepare_reference(source):
    """Octets JPEG prets a envoyer, depuis un chemin, des octets ou un fichier ouvert."""
    try:
        if isinstance(source, (bytes, bytearray)):
            image = Image.open(io.BytesIO(source))
        else:
            image = Image.open(source)
        image.load()
    except (OSError, UnidentifiedImageError, ValueError) as exc:
        raise ImageError(str(exc)) from exc
    image = _flatten(image)
    image.thumbnail((REFERENCE_MAX_SIDE, REFERENCE_MAX_SIDE), Image.LANCZOS)
    short_side = min(image.size)
    if short_side < REFERENCE_MIN_SIDE:
        ratio = REFERENCE_MIN_SIDE / short_side
        image = image.resize((round(image.width * ratio), round(image.height * ratio)),
                             Image.LANCZOS)
    buffer = io.BytesIO()
    image.save(buffer, "JPEG", quality=88, optimize=True)
    return buffer.getvalue()


def prepare_field(field_file):
    """Reference depuis un `ImageField` (disque local ou S3)."""
    if not field_file:
        raise ImageError("Photo manquante")
    try:
        with field_file.open("rb") as handle:
            return prepare_reference(handle.read())
    except (OSError, ValueError) as exc:
        raise ImageError(str(exc)) from exc


def mannequin_path(age_range):
    return MANNEQUIN_DIR / f"{age_range}.jpg"


@lru_cache(maxsize=8)
def mannequin_reference(age_range):
    """Reference du mannequin (memoisee par processus : fichiers fixes du depot)."""
    path = mannequin_path(age_range)
    if not path.is_file():
        raise ImageError(f"Mannequin introuvable : {age_range}")
    return prepare_reference(path)


def encode_result(raw):
    """Rendu du modele -> (octets, extension) en WebP (JPEG si Pillow sans WebP)."""
    try:
        image = Image.open(io.BytesIO(raw))
        image.load()
    except (OSError, UnidentifiedImageError, ValueError) as exc:
        raise ImageError(str(exc)) from exc
    image = _flatten(image)
    image.thumbnail((RESULT_MAX_SIDE, RESULT_MAX_SIDE), Image.LANCZOS)
    buffer = io.BytesIO()
    if features.check("webp"):
        image.save(buffer, "WEBP", quality=84, method=4)
        return buffer.getvalue(), "webp"
    image.save(buffer, "JPEG", quality=86, optimize=True, progressive=True)
    return buffer.getvalue(), "jpg"
