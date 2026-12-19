"""Compose les visuels Play Store Wladi (image de présentation + 8 captures 1080x1920)."""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

S = Path(__file__).parent
REPO = Path("/Users/anislanad/Active/Zidny/laajouzi")
FONTS = REPO / "ecomm/assets/fonts"
OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)
(OUT / "phone").mkdir(exist_ok=True)

BLUE = (53, 133, 235)
BLUE_D = (31, 92, 184)
PINK = (253, 114, 161)
YELLOW = (255, 209, 72)
INK = (41, 38, 56)
WHITE = (255, 255, 255)
CREAM = (253, 253, 252)


def font(w, size):
    return ImageFont.truetype(str(FONTS / f"NunitoSans-{w}.ttf"), size)


def logo(kind, color, width):
    im = Image.open(S / f"{kind}-{color}.png").convert("RGBA")
    return im.resize((width, round(im.height * width / im.width)), Image.LANCZOS)


def rounded_mask(size, r):
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, size[0] - 1, size[1] - 1), r, fill=255)
    return m


def confetti(draw, box, seed, colors, n=26):
    rnd = random.Random(seed)
    x0, y0, x1, y1 = box
    placed = 0
    while placed < n:
        x, y = rnd.uniform(x0, x1), rnd.uniform(y0, y1)
        if 110 < x < 970 and y > 120:
            continue  # garder la zone du titre libre
        placed += 1
        c = rnd.choice(colors)
        k = rnd.random()
        if k < 0.5:
            r = rnd.uniform(6, 13)
            draw.ellipse((x - r, y - r, x + r, y + r), fill=c)
        elif k < 0.8:
            star(draw, x, y, rnd.uniform(14, 24), c, rnd.uniform(0, 1))
        else:
            a = rnd.uniform(0, math.pi)
            L = rnd.uniform(14, 22)
            draw.line((x - L * math.cos(a), y - L * math.sin(a), x + L * math.cos(a), y + L * math.sin(a)),
                      fill=c, width=9)


def star(draw, cx, cy, r, color, rot=0.0):
    pts = []
    for i in range(10):
        rr = r if i % 2 == 0 else r * 0.48
        a = rot + math.pi / 2 + i * math.pi / 5
        pts.append((cx + rr * math.cos(a), cy - rr * math.sin(a)))
    draw.polygon(pts, fill=color)


def blob(size, color, seed, alpha=255):
    """Forme organique douce (cercle déformé) façon charte Wladi."""
    w, h = size
    rnd = random.Random(seed)
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx, cy, R = w / 2, h / 2, min(w, h) / 2 * 0.86
    ph = [rnd.uniform(0, 6.28) for _ in range(3)]
    pts = []
    for i in range(180):
        a = i / 180 * 2 * math.pi
        r = R * (1 + 0.08 * math.sin(2 * a + ph[0]) + 0.06 * math.sin(3 * a + ph[1]) + 0.04 * math.sin(5 * a + ph[2]))
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    d.polygon(pts, fill=color + (alpha,))
    return im


def clean_status_bar(img):
    """Remplace la barre d'état de l'émulateur (3G, bouclier) par une barre propre 9:41."""
    img = img.convert("RGB")
    row = [img.getpixel((x, 4)) for x in range(0, img.width, 20)]
    row += [img.getpixel((x, 80)) for x in range(0, img.width, 20)]
    var = max(max(abs(a - b) for a, b in zip(p, row[0])) for p in row)
    if var > 18:
        return img  # fond photo : on garde tel quel
    bg = img.getpixel((540, 6))
    d = ImageDraw.Draw(img)
    d.rectangle((0, 0, img.width, 86), fill=bg)
    fg = INK
    d.text((60, 44), "9:41", font=font("Bold", 40), fill=fg, anchor="lm")
    # batterie
    x = img.width - 60
    d.rounded_rectangle((x - 62, 28, x - 6, 60), 9, outline=fg, width=4)
    d.rounded_rectangle((x - 56, 34, x - 18, 54), 5, fill=fg)
    d.rounded_rectangle((x - 4, 38, x, 50), 2, fill=fg)
    # réseau
    bx = x - 170
    for i in range(4):
        h = 10 + i * 7
        d.rounded_rectangle((bx + i * 13, 60 - h, bx + i * 13 + 8, 60), 2, fill=fg)
    # wifi
    wx, wy = x - 98, 60
    for r in (30, 20, 10):
        d.pieslice((wx - r, wy - r, wx + r, wy + r), 225, 315, fill=fg)
        if r > 10:
            d.pieslice((wx - r + 6, wy - r + 6, wx + r - 6, wy + r - 6), 225, 315, fill=bg)
    return img


def phone(screen_path, width):
    """Téléphone : écran arrondi dans un cadre sombre, avec ombre portée."""
    scr = clean_status_bar(Image.open(screen_path))
    bezel = round(width * 0.028)
    sw = width - 2 * bezel
    sh = round(scr.height * sw / scr.width)
    scr = scr.resize((sw, sh), Image.LANCZOS)
    H = sh + 2 * bezel
    R = round(width * 0.11)
    body = Image.new("RGBA", (width, H), (0, 0, 0, 0))
    ImageDraw.Draw(body).rounded_rectangle((0, 0, width - 1, H - 1), R, fill=(28, 27, 38, 255))
    ImageDraw.Draw(body).rounded_rectangle((3, 3, width - 4, H - 4), R - 3, outline=(70, 68, 86, 255), width=3)
    body.paste(scr, (bezel, bezel), rounded_mask((sw, sh), R - bezel))
    # caméra poinçon
    d = ImageDraw.Draw(body)
    cx, cy, cr = width // 2, bezel + round(sw * 0.035), round(sw * 0.014)
    d.ellipse((cx - cr, cy - cr, cx + cr, cy + cr), fill=(18, 18, 24, 255))
    pad = 80
    out = Image.new("RGBA", (width + 2 * pad, H + 2 * pad), (0, 0, 0, 0))
    sh_ = Image.new("RGBA", out.size, (0, 0, 0, 0))
    ImageDraw.Draw(sh_).rounded_rectangle((pad, pad + 30, pad + width, pad + H + 30), R, fill=(10, 20, 60, 120))
    out = Image.alpha_composite(out, sh_.filter(ImageFilter.GaussianBlur(36)))
    out.alpha_composite(body, (pad, pad))
    return out, pad


def draw_rich_line(d, cx, y, parts, fnt):
    """Ligne centrée composée de segments (texte, couleur)."""
    total = sum(fnt.size * 0.85 if t == "<3" else d.textlength(t, font=fnt) for t, _ in parts)
    x = cx - total / 2
    for t, c in parts:
        if t == "<3":
            heart(d, x + fnt.size * 0.42, y - fnt.size * 0.36, fnt.size * 0.40, c)
            x += fnt.size * 0.85
            continue
        d.text((x, y), t, font=fnt, fill=c, anchor="ls")
        x += d.textlength(t, font=fnt)


def heart(d, cx, cy, r, c):
    pts = []
    for i in range(120):
        t = i / 120 * 2 * math.pi
        hx = 16 * math.sin(t) ** 3
        hy = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        pts.append((cx + hx * r / 16, cy - hy * r / 16))
    d.polygon(pts, fill=c)


# --------------------------------------------------------------------------
# Image de présentation 1024 x 500
# --------------------------------------------------------------------------
def feature_graphic():
    W, H = 1024, 500
    ban = Image.open(S / "ai/banner.png").convert("RGB")
    bg = ban.getpixel((200, 430))
    canvas = Image.new("RGB", (W, H), bg)
    scale = H / ban.height * 1.04
    bw, bh = round(ban.width * scale), round(ban.height * scale)
    b = ban.resize((bw, bh), Image.LANCZOS)
    ox, oy = W - bw + 70, (H - bh) // 2
    # fondu à gauche pour raccorder au fond uni
    mask = Image.new("L", (bw, bh), 255)
    md = ImageDraw.Draw(mask)
    for i in range(160):
        md.line((i, 0, i, bh), fill=round(255 * i / 160))
    canvas.paste(b, (ox, oy), mask)
    d = ImageDraw.Draw(canvas)
    lg = logo("logo", "white", 330)
    canvas.paste(lg, (64, 118), lg)
    d.text((66, 118 + lg.height + 62), "Tout pour vos enfants", font=font("Black", 44), fill=WHITE, anchor="ls")
    d.text((66, 118 + lg.height + 112), "de 0 à 18 ans", font=font("Black", 44), fill=YELLOW, anchor="ls")
    chips = ["Vêtements", "École", "Jouets", "Sport"]
    f = font("Bold", 21)
    x, y = 66, 118 + lg.height + 150
    for c in chips:
        tw = d.textlength(c, font=f)
        d.rounded_rectangle((x, y, x + tw + 32, y + 40), 20, fill=WHITE)
        d.text((x + 16, y + 20), c, font=f, fill=BLUE, anchor="lm")
        x += tw + 32 + 10
    canvas.save(OUT / "feature-graphic-1024x500.png", optimize=True)


# --------------------------------------------------------------------------
# Captures téléphone 1080 x 1920
# --------------------------------------------------------------------------
W, H = 1080, 1920


def slide_cover():
    photo = Image.open(S / "ai/famille.png").convert("RGB")
    sc = max(W / photo.width, H / photo.height)
    photo = photo.resize((round(photo.width * sc), round(photo.height * sc)), Image.LANCZOS)
    x0 = (photo.width - W) // 2
    canvas = photo.crop((x0, photo.height - H, x0 + W, photo.height)).convert("RGBA")
    # voile bleu dégradé en haut pour le titre
    ov = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    od = ImageDraw.Draw(ov)
    for y in range(900):
        a = round(255 * max(0.0, 1 - y / 900) ** 1.25)
        od.line((0, y, W, y), fill=BLUE + (a,))
    canvas = Image.alpha_composite(canvas, ov)
    d = ImageDraw.Draw(canvas)
    lg = logo("logo", "white", 430)
    canvas.alpha_composite(lg, ((W - lg.width) // 2, 130))
    f = font("Black", 92)
    y = 130 + lg.height + 160
    draw_rich_line(d, W / 2, y, [("Tout pour vos enfants", WHITE)], f)
    draw_rich_line(d, W / 2, y + 104, [("de 0 à 18 ans", YELLOW)], f)
    # puces catégories en bas
    chips = ["Vêtements", "École", "Jouets", "Sport"]
    fc = font("Bold", 38)
    widths = [d.textlength(c, font=fc) + 64 for c in chips]
    gap = 16
    x = (W - sum(widths) - gap * (len(chips) - 1)) / 2
    yb = H - 150
    for c, cw in zip(chips, widths):
        d.rounded_rectangle((x, yb, x + cw, yb + 84), 42, fill=WHITE)
        d.text((x + cw / 2, yb + 42), c, font=fc, fill=BLUE, anchor="mm")
        x += cw + gap
    return canvas.convert("RGB")


def slide_phone(screen, bg, title, sub, accent, seed, text=WHITE, blobs=None, phone_w=800, tilt=0):
    canvas = Image.new("RGBA", (W, H), bg + (255,))
    for (bx, by, bs, bc, ba) in (blobs or []):
        bl = blob((bs, bs), bc, seed + bs, ba)
        canvas.alpha_composite(bl, (bx, by))
    d = ImageDraw.Draw(canvas)
    confetti(d, (40, 40, W - 40, 560), seed, [c for c in (PINK, YELLOW, WHITE, BLUE) if c != bg], n=14)
    f = font("Black", 84)
    y = 210
    for line in title:
        draw_rich_line(d, W / 2, y, line, f)
        y += 98
    d.text((W / 2, y + 6), sub, font=font("Medium", 40), fill=text, anchor="ma")
    ph, pad = phone(screen, phone_w)
    if tilt:
        ph = ph.rotate(tilt, resample=Image.BICUBIC, expand=True)
    px = (W - ph.width) // 2
    py = y + 120 - pad
    canvas.alpha_composite(ph, (px, py))
    # petit autocollant étoile qui chevauche le téléphone
    d2 = ImageDraw.Draw(canvas)
    star(d2, px + pad + phone_w - 10, py + pad + 40, 46, accent, 0.2)
    return canvas.convert("RGB")


RAW = REPO / "docs/play-store/raw-screenshots"
EMU = S / "emu"


def main():
    feature_graphic()
    slides = [
        ("01-bienvenue", slide_cover()),
        ("02-accueil", slide_phone(RAW / "02-accueil.png", BLUE,
            [[("Toute la boutique", WHITE)], [("de vos enfants", YELLOW)]],
            "Nouveautés et promos chaque semaine", YELLOW, 2,
            blobs=[(-260, 1150, 760, PINK, 255), (640, 520, 620, YELLOW, 255)])),
        ("03-categories", slide_phone(RAW / "04-categories.png", PINK,
            [[("Vêtements, école,", WHITE)], [("jouets, sport…", INK)]],
            "Tout trouver, de la naissance à l'ado", YELLOW, 3,
            blobs=[(560, 980, 820, YELLOW, 255), (-300, 420, 700, BLUE, 255)])),
        ("04-produit", slide_phone(EMU / "produit.png", YELLOW,
            [[("Des petits prix,", INK)], [("des grandes ", INK), ("promos", PINK)]],
            "Remises affichées, avis des autres parents", PINK, 4, text=INK,
            blobs=[(-280, 900, 820, PINK, 255), (650, 560, 600, BLUE, 255)])),
        ("05-favoris", slide_phone(EMU / "favoris.png", BLUE_D,
            [[("Gardez vos", WHITE)], [("coups de cœur ", WHITE), ("<3", PINK)]],
            "Retrouvez-les à tout moment, en un clic", PINK, 5,
            blobs=[(580, 1000, 760, PINK, 255), (-320, 600, 720, BLUE, 255)])),
        ("06-enfants", slide_phone(EMU / "enfants.png", PINK,
            [[("Des idées selon", WHITE)], [("l'âge de vos enfants", INK)]],
            "Ajoutez vos enfants, on s'occupe du reste", BLUE, 6,
            blobs=[(-300, 1000, 800, BLUE, 255), (620, 520, 640, YELLOW, 255)])),
        ("07-panier", slide_phone(EMU / "panier.png", BLUE,
            [[("Commandez en", WHITE)], [("quelques secondes", YELLOW)]],
            "Paiement à la livraison, livré par Yalidine", PINK, 7,
            blobs=[(600, 1050, 760, YELLOW, 255), (-300, 520, 680, PINK, 255)])),
        ("08-suivi", slide_phone(EMU / "suivi.png", YELLOW,
            [[("Suivez votre colis", INK)], [("jusqu'à ", INK), ("chez vous", BLUE)]],
            "Chaque étape, de la confirmation à la livraison", BLUE, 8, text=INK,
            blobs=[(-300, 950, 800, BLUE, 255), (640, 540, 620, PINK, 255)])),
    ]
    for name, im in slides:
        im.save(OUT / "phone" / f"{name}.png", optimize=True)
    print("ok")


main()
