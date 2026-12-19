#!/usr/bin/env python3
"""Guide d'utilisation du back-office (A4 paysage) : guide.html puis guide.pdf via Chrome headless.

Les captures (raw/*.png, 1440×900 CSS, ×2) et la position de chaque texte (raw/*.json) sont
produites par capture.mjs. Une annotation vise un élément par son libellé : le point d'arrivée de
la flèche et le cadre de surbrillance sont calculés à partir du JSON.
"""
import html
import json
import os
import re
import subprocess

S = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(S, "..", ".."))
FONTS = f"{ROOT}/ecomm/assets/fonts"
OUT_HTML = f"{S}/guide.html"
OUT_PDF = f"{ROOT}/docs/Guide_utilisation_admin.pdf"
VERSION = "VERSION 2.0"
DATE = "NOVEMBRE 2026"

# ----------------------------------------------------------------------------- géométrie (mm)
PW, PH = 297, 210
MX = 14
FIG_MAXW = 172          # largeur max des captures (hors colonnes d'annotations)
FIG_MAXH = 106          # hauteur max d'une capture (hors barre de navigateur)
BAR = 5.2               # barre de fenêtre du navigateur
GAP_SHOTS = 5
TW = 37                 # largeur du texte d'annotation
CALL_GAP = 10.6         # écart vertical minimal entre deux pastilles
SCREEN_W, SCREEN_H = 1440, 900


def esc(t):
    return html.escape(t, quote=False)


def rich(t):
    """**gras** -> <b>."""
    t = esc(t)
    out, bold = [], False
    for part in t.split("**"):
        out.append(part if not bold else f"<b>{part}</b>")
        bold = not bold
    return "".join(out)


_JSON = {}
MISSING = []


def boxes_of(shot):
    if shot not in _JSON:
        _JSON[shot] = json.load(open(f"{S}/raw/{shot}.json"))
    return _JSON[shot]


def find(shot, text, nth=0, within=None):
    """Boîte (x, y, w, h) du n-ième élément dont le texte (ou placeholder / aria-label) vaut `text`."""
    items = boxes_of(shot)
    norm = lambda v: re.sub(r"\s+", "", v)
    key = norm(text)
    exact = [b for b in items if norm(b["t"]) == key or norm(b["a"]) == key]
    cands = exact or [b for b in items if norm(b["t"]).startswith(key) or norm(b["a"]).startswith(key)]
    cands = cands or [b for b in items if key in norm(b["t"]) or key in norm(b["a"])]
    if within:
        x0, y0, w0, h0 = within
        cands = [b for b in cands if x0 <= b["x"] + b["w"] / 2 <= x0 + w0 and y0 <= b["y"] + b["h"] / 2 <= y0 + h0]
    if len(cands) <= nth:
        near = sorted({b["t"] or b["a"] for b in items if text[:4].lower() in (b["t"] + b["a"]).lower()})[:12]
        MISSING.append(f"[{shot}] introuvable : {text!r} (nth={nth}). Proches : {near}")
        return 0, 0, 10, 10
    b = cands[nth]
    return b["x"], b["y"], b["w"], b["h"]


def dialog_crop(shot, pad=22, kind="__dialog"):
    x, y, w, h = find(shot, kind)
    x0, y0 = max(0, x - pad), max(0, y - pad)
    return (x0, y0, min(SCREEN_W, x + w + pad) - x0, min(SCREEN_H, y + h + pad) - y0)


def C(n, target, side, t, d, shot=0, nth=0, at="c", hl=True, dx=0, dy=0, pad=4, within=None):
    """Annotation : pastille n°n, côté L/R, visant `target` (libellé ou (x, y) en px CSS)."""
    return dict(n=n, target=target, side=side, t=t, d=d, shot=shot, nth=nth, at=at, hl=hl, dx=dx, dy=dy,
                pad=pad, within=within)


def shot_html(s):
    cx, cy = s["crop"][0], s["crop"][1]
    bar = BAR if s["full"] else 0
    cls = "win" if s["full"] else "zoom"
    img_w, img_h = SCREEN_W * s["scale"], SCREEN_H * s["scale"]
    return (
        f'<div class="{cls}" style="left:{s["x"]:.2f}mm;top:{s["y"] - bar:.2f}mm;width:{s["w"]:.2f}mm;'
        f'height:{s["h"] + bar:.2f}mm">'
        + ('<div class="bar"><i></i><i></i><i></i><span>admin.wladi · back-office</span></div>' if bar else
           '<div class="zoom-tag">Zoom</div>')
        + f'<div class="shot" style="top:{bar}mm;width:{s["w"]:.2f}mm;height:{s["h"]:.2f}mm">'
          f'<img src="raw/{s["name"]}.png" style="left:{-cx * s["scale"]:.2f}mm;top:{-cy * s["scale"]:.2f}mm;'
          f'width:{img_w:.2f}mm;height:{img_h:.2f}mm"></div></div>'
    )


def figure(shots, callouts, y_top, area_h):
    """shots : [(nom, crop|None[, opts])] ; opts = {"inset": (fx, fy), "w": mm} pose une loupe sur la 1re capture."""
    specs = []
    for entry in shots:
        name, crop = entry[0], entry[1] or (0, 0, SCREEN_W, SCREEN_H)
        opts = entry[2] if len(entry) > 2 else {}
        specs.append(dict(name=name, crop=crop, full=crop == (0, 0, SCREEN_W, SCREEN_H), opts=opts))
    flow = [s for s in specs if "inset" not in s["opts"]]
    total_w = sum(s["crop"][2] for s in flow)
    gaps = GAP_SHOTS * (len(flow) - 1)
    scale = min((FIG_MAXW - gaps) / total_w, min(FIG_MAXH / s["crop"][3] for s in flow))
    x = (PW - (total_w * scale + gaps)) / 2
    for s in flow:
        w, h = s["crop"][2] * scale, s["crop"][3] * scale
        bar = BAR if s["full"] else 0
        s.update(x=x, y=(area_h - (h + bar)) / 2 + bar, w=w, h=h, scale=scale)
        x += w + GAP_SHOTS
    main = flow[0]
    for s in specs:
        if "inset" in s["opts"]:
            fx, fy = s["opts"]["inset"]
            w = s["opts"]["w"]
            sc = w / s["crop"][2]
            h = s["crop"][3] * sc
            y = min(main["y"] + fy * main["h"], area_h - h - 1)
            s.update(x=main["x"] + fx * main["w"], y=y, w=w, h=h, scale=sc)
    parts = [f'<div class="figure" style="top:{y_top}mm;height:{area_h}mm">']
    parts += [shot_html(s) for s in flow] + [shot_html(s) for s in specs if "inset" in s["opts"]]
    left_edge = min(s["x"] for s in specs)
    right_edge = max(s["x"] + s["w"] for s in specs)
    # points visés
    items = []
    for c in callouts:
        s = specs[c["shot"]]
        cx, cy, cw, ch = s["crop"]
        box = None
        if isinstance(c["target"], str):
            bx, by, bw, bh = find(s["name"], c["target"], c["nth"], c["within"] or s["crop"])
            box = (bx, by, bw, bh)
            px = {"c": bx + bw / 2, "l": bx + 6, "r": bx + bw - 6}[c["at"]]
            py = by + bh / 2
        else:
            px, py = c["target"]
        px, py = px + c["dx"], py + c["dy"]
        tx = s["x"] + (px - cx) * s["scale"]
        ty = s["y"] + (py - cy) * s["scale"]
        rect = None
        if box and c["hl"] and box[2] < 700 and box[3] < 260:
            p = c["pad"]
            rect = (s["x"] + (box[0] - p - cx) * s["scale"], s["y"] + (box[1] - p - cy) * s["scale"],
                    (box[2] + 2 * p) * s["scale"], (box[3] + 2 * p) * s["scale"])
        items.append(dict(c, tx=tx, ty=ty, rect=rect))
    for side in ("L", "R"):
        group = sorted([it for it in items if it["side"] == side], key=lambda it: it["ty"])
        ys = []
        lo, hi = 4.0, area_h - 4.0
        for it in group:
            y = max(it["ty"], lo)
            if ys and y < ys[-1] + CALL_GAP:
                y = ys[-1] + CALL_GAP
            ys.append(y)
        if ys and ys[-1] > hi:
            shift = ys[-1] - hi
            ys = [y - shift for y in ys]
            for i in range(len(ys)):
                if ys[i] < lo + i * CALL_GAP:
                    ys[i] = lo + i * CALL_GAP
        bx = left_edge - 6.5 if side == "L" else right_edge + 6.5
        for it, y in zip(group, ys):
            it["bx"], it["by"] = bx, y
    svg = [f'<svg class="lines" viewBox="0 0 {PW} {area_h}" width="{PW}mm" height="{area_h}mm">']
    for it in items:
        if it["rect"]:
            rx, ry, rw, rh = it["rect"]
            svg.append(f'<rect class="hl" x="{rx:.2f}" y="{ry:.2f}" width="{rw:.2f}" height="{rh:.2f}" rx="0.9"/>')
    for it in items:
        tx, ty = it["tx"], it["ty"]
        if it["rect"]:  # la flèche s'arrête sur le bord du cadre, côté pastille
            rx, ry, rw, rh = it["rect"]
            tx = rx if it["side"] == "L" else rx + rw
            ty = min(max(it["by"], ry + 0.6), ry + rh - 0.6) if rh > 3 else ry + rh / 2
            if it["side"] == "L" and it["bx"] > rx or it["side"] == "R" and it["bx"] < rx + rw:
                tx, ty = it["tx"], it["ty"]
        svg.append(f'<line x1="{it["bx"]:.2f}" y1="{it["by"]:.2f}" x2="{tx:.2f}" y2="{ty:.2f}"/>'
                   f'<circle cx="{tx:.2f}" cy="{ty:.2f}" r="0.95"/>')
    svg.append("</svg>")
    parts.append("".join(svg))
    for it in items:
        bx, by = it["bx"], it["by"]
        parts.append(f'<div class="badge" style="left:{bx - 3}mm;top:{by - 3}mm">{it["n"]}</div>')
        if it["side"] == "L":
            style = f"left:{bx - 4.4 - TW}mm;width:{TW}mm;text-align:right"
        else:
            style = f"left:{bx + 4.4}mm;width:{TW}mm;text-align:left"
        parts.append(f'<div class="ann" style="{style};top:{by - 3.1}mm">'
                     f'<div class="ann-t">{rich(it["t"])}</div><div class="ann-d">{rich(it["d"])}</div></div>')
    parts.append("</div>")
    return "".join(parts)


def crop_around(shot, label, w, h, nth=0, dx=0, dy=0):
    """Cadre de w×h px centré sur un libellé (décalable)."""
    bx, by, bw, bh = find(shot, label, nth)
    x = min(max(0, bx + bw / 2 - w / 2 + dx), SCREEN_W - w)
    y = min(max(0, by + bh / 2 - h / 2 + dy), SCREEN_H - h)
    return (x, y, w, h)


def pic(shot, crop, width_mm, caption=None):
    """Capture recadrée sans annotation, pour les pages explicatives."""
    cx, cy, cw, ch = crop
    sc = width_mm / cw
    cap = f'<div class="pic-cap">{rich(caption)}</div>' if caption else ""
    return (f'<figure class="pic"><div class="pic-frame" style="width:{width_mm:.2f}mm;height:{ch * sc:.2f}mm">'
            f'<img src="raw/{shot}.png" style="left:{-cx * sc:.2f}mm;top:{-cy * sc:.2f}mm;'
            f'width:{SCREEN_W * sc:.2f}mm;height:{SCREEN_H * sc:.2f}mm"></div>{cap}</figure>')


def box(kind, label, items=None, text=None, cols=1):
    h = [f'<div class="box box-{kind}"><div class="box-label">{esc(label)}</div>']
    if items:
        h.append(f'<ol class="steps" style="columns:{cols}">')
        for i, it in enumerate(items, 1):
            h.append(f'<li><span class="num">{i}</span><span>{rich(it)}</span></li>')
        h.append("</ol>")
    if text:
        h.append(f"<p>{rich(text)}</p>")
    h.append("</div>")
    return "".join(h)


PAGES = []


def add_page(section, title, body):
    PAGES.append(dict(section=section, title=title, body=body))


def head(title, intro, pill=None):
    p = f'<div class="pill">{esc(pill)}</div>' if pill else ""
    return f'<div class="head" style="top:18mm">{p}<h1>{esc(title)}</h1><p class="intro">{rich(intro)}</p></div>'


def screen(section, title, intro, shots, callouts, boxes, pill=None, grid=None):
    y_fig = 43 if pill else 37.5
    area = 113
    boxes_html = "".join(boxes)
    cols = grid or " ".join(["1fr"] * len(boxes))
    body = (head(title, intro, pill) + figure(shots, callouts, y_fig, area)
            + f'<div class="boxes" style="top:{y_fig + area + 2.5}mm;grid-template-columns:{cols}">{boxes_html}</div>')
    add_page(section, title, body)


def free(section, title, intro, inner, pill=None):
    top = 43 if pill else 37.5
    add_page(section, title, head(title, intro, pill) + f'<div class="free" style="top:{top}mm">{inner}</div>')


# ============================================================================= CONTENU
S0 = "PREMIERS PAS"
SH = "COMMENT ÇA MARCHE"
S1 = "PARTIE 1 · COMMANDES"
S2 = "PARTIE 2 · CONFIRMER ET VALIDER"
S3 = "PARTIE 3 · CATALOGUE"
S4 = "PARTIE 4 · CLIENTS ET MARKETING"
S5 = "PARTIE 5 · RÉGLAGES"
SQ = "QUESTIONS FRÉQUENTES"

# ---------------------------------------------------------------- Premiers pas
screen(
    S0, "Se connecter",
    "Le back-office est une application web, pensée pour un ordinateur (écran de 1280 px ou plus). "
    "Il s’ouvre dans le navigateur, avec un compte administrateur.",
    [("01_login", (360, 230, 720, 440))],
    [
        C(1, "Wladi", "L", "Logo de la boutique", "Vous êtes bien sur le back-office, pas sur la boutique."),
        C(2, "admin@wladi.app", "L", "Email", "L’adresse de votre compte administrateur."),
        C(3, "Mot de passe", "R", "Mot de passe", "L’œil à droite affiche ou masque la saisie.", nth=0, hl=False,
          dy=36),
        C(4, "Se connecter", "R", "Se connecter", "Ouvre le tableau de bord."),
    ],
    [
        box("steps", "ÉTAPES", [
            "Ouvrez l’adresse du back-office dans Chrome, Edge ou Firefox.",
            "Saisissez votre **email (2)** et votre **mot de passe (3)**, puis **Se connecter (4)**.",
        ]),
        box("important", "IMPORTANT",
            text="Seuls les comptes administrateurs entrent ici : un compte client est refusé (« Ce compte n’a pas accès au "
                 "back-office »). Après plusieurs erreurs, attendez une minute avant de réessayer."),
        box("tip", "BON À SAVOIR",
            text="La session reste ouverte : inutile de vous reconnecter à chaque visite. Sur un poste partagé, pensez à "
                 "**Déconnexion** dans le menu de votre compte (en haut à droite)."),
    ],
    pill="PREMIERS PAS",
)

screen(
    S0, "Se repérer dans l’admin",
    "Toutes les pages partagent la même structure : le menu à gauche, le bandeau en haut, le contenu au centre.",
    [("02_dashboard", None)],
    [
        C(1, (123, 43), "L", "Logo", "Revient au tableau de bord depuis n’importe quelle page."),
        C(2, "Tableau de bord", "L", "Tableau de bord", "Chiffres du jour, commandes récentes et alertes."),
        C(3, "Commandes", "L", "Commandes", "Toutes les commandes et leur fiche détaillée.", nth=0),
        C(4, "Confirmations", "L", "Confirmations", "La file d’appels pour confirmer les commandes."),
        C(5, "Validations", "L", "Validations", "Les reçus de virement à vérifier."),
        C(6, "Paramètres", "L", "Aide et Paramètres", "Réglages de la boutique, guide rapide, messages clients."),
        C(7, "Vue d'ensemble", "R", "Titre de la page", "Et le fil d’Ariane pour revenir en arrière."),
        C(8, "Menu du compte", "R", "Votre compte", "Profil, journal d’activité, langue, déconnexion."),
        C(9, (1320, 42), "R", "Cloche", "Les alertes de la boutique ; la pastille compte les non lues.", hl=False),
    ],
    [
        box("steps", "LE MENU EN UN COUP D’ŒIL", [
            "**Catalogue** — produits, catégories, marques, couleurs, bannières.",
            "**Commandes** — suivre, préparer, expédier, annuler.",
            "**Confirmations** — appeler les clients avant préparation.",
            "**Validations** — approuver ou rejeter les reçus de virement.",
            "**Avis** — modérer les notes laissées par les clients.",
            "**Promotions** — codes promo et remises sur produits.",
            "**Clients** — fiches, historique, désactivation.",
            "**Notifications** — campagnes push et messages automatiques.",
        ], cols=2),
    ],
)

screen(
    S0, "Le tableau de bord",
    "La page d’accueil résume l’activité et, surtout, liste ce qui attend une action. Elle se met à jour toute seule "
    "chaque minute.",
    [("02_dashboard", None)],
    [
        C(1, "7 derniers jours", "L", "Période", "7 jours, 30 jours ou dates personnalisées."),
        C(2, "Chiffre d'affaires", "L", "Chiffre d’affaires", "Argent réellement acquis sur la période (voir p. « Les chiffres »)."),
        C(3, "Commandes du jour", "L", "Commandes du jour", "Comparées à la même heure hier."),
        C(4, "Commandes récentes", "L", "Commandes récentes", "Les 6 dernières ; cliquez un numéro pour ouvrir la fiche."),
        C(5, "Taux de confirmation", "R", "Taux de confirmation", "Part des commandes confirmées au téléphone."),
        C(6, "Total des transactions", "R", "Total des transactions", "Toutes les commandes non annulées, payées ou non."),
        C(7, "Alertes en attente", "R", "Alertes en attente", "Votre liste de tâches : chaque ligne ouvre la bonne page."),
        C(8, "3 produits en rupture de stock", "R", "Une alerte", "Cliquez : la liste concernée s’ouvre, déjà filtrée."),
    ],
    [
        box("how", "LES FLÈCHES VERTES ET ROUGES",
            text="Sous chaque chiffre, la variation compare la période choisie à la **période précédente de même durée** "
                 "(7 jours contre les 7 jours d’avant). Vert : en hausse ; rouge : en baisse. Pour le taux de confirmation, "
                 "l’écart est en points (« -11,4 pts »)."),
        box("tip", "BON À SAVOIR",
            text="Commencez chaque session par **Alertes en attente** : commandes à appeler, reçus à valider, "
                 "produits en rupture ou en stock faible. Quand tout est traité, l’encart affiche « Aucune alerte »."),
    ],
)

screen(
    S0, "La cloche et votre compte",
    "La cloche reçoit les alertes de la boutique en direct ; le menu du compte donne accès à vos réglages personnels.",
    [("03_bell", dialog_crop("03_bell", 3, "__dialog")), ("04_usermenu", dialog_crop("04_usermenu", 3, "__menu"))],
    [
        C(1, "Notifications", "L", "Le panneau", "S’ouvre au clic sur la cloche ; « Tout marquer comme lu » en haut à droite.",
          nth=0),
        C(2, "Nouvelle commande CMD-2026-", "L", "Une alerte", "Cliquez : elle est marquée lue et la page concernée s’ouvre."),
        C(3, (1276, 494), "L", "Point bleu", "L’alerte n’est pas encore lue.", hl=False),
        C(4, "Mon profil", "R", "Mon profil", "Nom, photo, mot de passe, préférences d’alertes.", shot=1),
        C(5, "Journal d'activité", "R", "Journal d’activité", "Qui a fait quoi, et quand.", shot=1),
        C(6, "Langue", "R", "Langue", "Français ou English, pour vous seul.", shot=1),
        C(7, "Déconnexion", "R", "Déconnexion", "Ferme la session sur ce poste.", shot=1),
    ],
    [
        box("how", "QU’EST-CE QUI FAIT SONNER LA CLOCHE ?",
            text="Une nouvelle commande, une commande pas confirmée depuis 24 h, un reçu envoyé ou en retard, une rupture ou "
                 "un stock faible, un nouvel avis, un message client et, le lundi à 8 h, le rapport de la semaine. "
                 "Le détail est page « Ce que l’admin fait tout seul »."),
        box("tip", "BON À SAVOIR",
            text="Trop d’alertes ? Dans **Mon profil → Préférences de notification**, coupez les familles qui ne vous "
                 "concernent pas (nouvelles commandes, reçus, stock, rapport hebdomadaire). La pastille se met à jour chaque minute."),
    ],
)

# une journée type
DAY = [
    ("09:00", "Ouvrir le tableau de bord", "Lisez **Alertes en attente** : c’est la liste des choses à faire.", "Tableau de bord"),
    ("09:05", "Appeler les nouvelles commandes", "**Confirmations → Lancer la file d’appels** : l’admin vous donne les commandes dans le bon ordre.", "Confirmations"),
    ("10:00", "Valider les reçus", "Comparez le montant et la référence du reçu à la commande, puis **Approuver** ou **Rejeter**.", "Validations"),
    ("11:00", "Préparer les colis", "Onglet **Confirmées** : **Passer en préparation**, emballez, **Exporter le bon** pour le colis.", "Commandes"),
    ("14:00", "Expédier", "**Expédier via Yalidine** : le colis est créé et le numéro de suivi apparaît.", "Commandes"),
    ("16:00", "Rappels et imprévus", "Les rappels échus reviennent en tête de file. Traitez aussi avis et messages clients.", "Confirmations · Avis · Aide"),
    ("17:30", "Stock et catalogue", "Réapprovisionnez les produits signalés en rupture ou en stock faible.", "Catalogue"),
]
day = ['<div class="day">']
for i, (h, t, d, where) in enumerate(DAY):
    day.append(f'<div class="day-row"><div class="day-h">{h}</div><div class="day-dot"><span>{i + 1}</span></div>'
               f'<div class="day-body"><div class="day-t">{esc(t)}</div><div class="day-d">{rich(d)}</div></div>'
               f'<div class="day-where">{esc(where)}</div></div>')
day.append("</div>")
day.append('<div class="side-cards">'
           + box("how", "POURQUOI CET ORDRE ?",
                 text="Une commande n’est **jamais préparée sans appel** : plus vite vous appelez, plus vite le colis part. "
                      "Les reçus bloquent aussi la préparation des commandes payées par virement : les valider tôt évite "
                      "qu’elles attendent.")
           + box("tip", "TRAVAILLER À PLUSIEURS",
                 text="Chacun peut ouvrir la file d’appels en même temps : une commande ouverte par un collègue lui est "
                      "réservée 10 minutes, vous ne l’appellerez pas en double. Toutes les actions sont signées dans le "
                      "**Journal d’activité**.")
           + "</div>")
free(S0, "Une journée type",
     "Pas besoin de tout connaître pour bien démarrer : voici l’enchaînement qui couvre 90 % du travail quotidien.",
     "".join(day))

# ---------------------------------------------------------------- Comment ça marche
FLOW = [
    ("Reçue", "warn", "Le client a validé son panier. Le stock est déjà réservé.", "Équipe : appeler",
     "« … a bien été reçue. Notre équipe vous contactera bientôt. »"),
    ("Confirmée", "info", "Le client a confirmé au téléphone.", "Équipe : Passer en préparation",
     "« Bonne nouvelle : votre commande est confirmée. »"),
    ("En préparation", "info", "Les articles sont rassemblés et emballés.", "Équipe : Expédier via Yalidine",
     "« … est en cours de préparation. »"),
    ("Expédiée", "info", "Le colis est chez Yalidine, avec un n° de suivi.", "Suivi automatique ou équipe",
     "« … a été expédiée via Yalidine (suivi : YAL-…). »"),
    ("En livraison", "info", "Le livreur est en route (étape facultative).", "Suivi automatique ou équipe",
     "« … est en cours de livraison. »"),
    ("Livrée", "ok", "Colis remis : le paiement passe à « Payée ».", "Fin du parcours",
     "« … a été livrée. Merci pour votre confiance ! »"),
]
fl = ['<div class="pipe">']
for i, (t, tone, d, who, msg) in enumerate(FLOW):
    fl.append(f'<div class="pipe-step"><div class="chip chip-{tone}">{esc(t)}</div><div class="pipe-d">{esc(d)}</div>'
              f'<div class="pipe-who">{esc(who)}</div><div class="pipe-msg"><span>Le client reçoit</span>{esc(msg)}</div></div>')
    if i < len(FLOW) - 1:
        fl.append('<div class="pipe-arrow">›</div>')
fl.append("</div>")
fl.append(
    '<div class="bands">'
    '<div class="band band-red" style="left:0;width:47%"><b>Annulation par l’équipe</b> possible de « Reçue » à « En préparation » — motif obligatoire</div>'
    '<div class="band band-red2" style="left:0;width:30%"><b>Annulation par le client</b> jusqu’à « Confirmée »</div>'
    '<div class="gate" style="left:31.5%"><b>Paiement par reçu</b><br>reçu approuvé obligatoire<br>avant la préparation</div>'
    '<div class="band band-blue" style="left:52.5%;width:47.5%"><b>Suivi Yalidine</b> : mis à jour tout seul toutes les 30 min si Yalidine est connecté</div>'
    '</div>')
fl.append('<div class="pics pics-status">'
          + pic("14_order_bank", (1058, 188, 346, 180), 56, "**Reçue** : confirmer ou annuler.")
          + pic("12_order_confirmed", (1058, 188, 346, 180), 56, "**Confirmée** : passer en préparation ou annuler.")
          + pic("13_order_shipped", (1058, 188, 346, 180), 56, "**Expédiée** : en livraison ou livrée ; plus d’annulation.")
          + '<div class="pics-note"><p><b>Le panneau « Statut »</b> de chaque commande ne montre que les boutons '
            'possibles à son étape : pas de risque de sauter une étape ou d’annuler un colis déjà parti.</p></div>'
          + '</div>')
fl.append('<div class="cards3" style="margin-top:auto">'
          '<div class="card"><div class="card-t">Quand on annule</div><p>Le stock est <b>rendu</b> tout de suite, le rappel prévu '
          'est effacé, un reçu en attente est rejeté (« Commande annulée ») et le code promo redevient utilisable par le client.</p></div>'
          '<div class="card"><div class="card-t">Quand c’est livré</div><p>Le paiement passe à <b>« Payée »</b> (paiement à la '
          'livraison) : la commande entre dans le chiffre d’affaires. On peut passer directement d’« Expédiée » à « Livrée ».</p></div>'
          '<div class="card"><div class="card-t">Confirmation automatique</div><p>Réglage <b>Workflow</b>, désactivé par défaut. '
          'Activé, chaque commande passe seule en « Confirmée », sans appel. Déconseillé : plus de colis refusés.</p></div>'
          '</div>')
free(SH, "Le parcours d’une commande",
     "Toute commande suit le même chemin, toujours dans cet ordre. L’admin n’affiche que les boutons autorisés à "
     "l’étape en cours : impossible de sauter une étape par erreur.",
     "".join(fl), pill="COMMENT ÇA MARCHE")

# file d'appels
queue = ('<div class="two">'
         '<div><div class="sub">QUI PASSE EN PREMIER ?</div>'
         '<div class="qstack">'
         '<div class="q q1"><span>1</span><div><b>Les rappels arrivés à échéance</b><br>le plus ancien d’abord — un client qui attend '
         'votre rappel passe devant tout le monde.</div></div>'
         '<div class="q q2"><span>2</span><div><b>Les nouvelles commandes « Reçues »</b><br>de la plus ancienne à la plus récente : '
         'premier arrivé, premier appelé.</div></div>'
         '<div class="q q3"><span>–</span><div><b>Hors de la file</b><br>les commandes dont le rappel est prévu plus tard : elles '
         'reviennent seules à l’heure dite.</div></div>'
         '</div>'
         '<div class="sub" style="margin-top:4mm">UN APPEL, UNE PERSONNE</div>'
         '<p class="p">Ouvrir une commande la <b>réserve 10 minutes</b> à votre nom : un collègue voit « En cours de traitement '
         'par… » et la file la saute. Si deux personnes enregistrent quand même, la seconde est prévenue au lieu d’écraser.</p>'
         '</div>'
         '<div><div class="sub">CE QUE DÉCLENCHE CHAQUE RÉSULTAT</div>'
         '<table class="res">'
         '<tr><td><span class="chip chip-ok">Confirmée par le client</span></td><td>→ la commande passe en <b>Confirmée</b>.</td></tr>'
         '<tr><td><span class="chip chip-err">Annulée par le client</span></td><td>→ <b>annulée</b>, stock rendu.</td></tr>'
         '<tr><td><span class="chip chip-warn">Injoignable</span> <span class="chip chip-warn">Mauvais numéro</span></td>'
         '<td>→ tentative +1 et <b>rappel dans 30 min</b>. À la <b>3<sup>e</sup></b> : annulée « Client injoignable ».</td></tr>'
         '<tr><td><span class="chip chip-info">Rappel demandé</span></td><td>→ sort de la file jusqu’à la <b>date et l’heure choisies</b>.</td></tr>'
         '<tr><td><span class="chip chip-info">Changement d’adresse</span></td><td>→ adresse corrigée, <b>frais de livraison recalculés</b>, '
         'puis confirmée (sauf si vous décochez la case).</td></tr>'
         '</table>'
         '<div class="timeline"><div class="sub">EXEMPLE</div>'
         '<div class="tl"><b>10:00</b> commande reçue</div><div class="tl"><b>10:05</b> injoignable (1/3)</div>'
         '<div class="tl"><b>10:35</b> revient en file · injoignable (2/3)</div><div class="tl"><b>11:05</b> injoignable (3/3)</div>'
         '<div class="tl tl-end"><b>→</b> annulée, stock rendu</div></div>'
         '</div></div>'
         + '<div class="pics">'
         + pic("43_confirmations_pending", (276, 400, 1164, 250), 132,
               "**Confirmations** : les rappels échus sont signalés, chaque ligne affiche son nombre de tentatives.")
         + pic("44_call_unreachable", (868, 124, 532, 500), 56, "**Fiche d’appel** : le compteur « Tentative 2 sur 3 ».")
         + '</div>'
         + '<div class="boxes-inline">'
         + box("tip", "RÉGLABLE", text="Délai avant rappel (30 min), nombre de tentatives (3) et délai d’alerte (24 h) se "
                                       "changent dans **Paramètres → Workflow**.")
         + box("important", "ALERTE 24 H", text="Une commande encore « Reçue » 24 h après son arrivée déclenche une alerte "
                                                "dans la cloche (une seule fois par commande).")
         + "</div>")
free(SH, "La file d’appels : qui appeler, et ensuite ?",
     "La file d’appels décide pour vous de l’ordre des appels, puis applique automatiquement la conséquence du résultat "
     "que vous enregistrez.", queue)

screen(
    SH, "Le paiement par reçu",
    "Le client paie par virement (CCP, BaridiMob, banque) puis envoie la photo ou le PDF du reçu. Rien n’est encaissé "
    "par l’application : c’est votre œil qui valide.",
    [("47_receipt_view", dialog_crop("47_receipt_view", 10))],
    [
        C(1, "Reçu de la commande #CMD-2026-000017", "L", "Commande concernée", "Ouvrez sa fiche en parallèle pour comparer.",
          at="l", hl=False, dx=-8),
        C(5, (600, 503), "R", "Date", "Postérieure à la commande, pas un vieux reçu.", hl=False),
        C(2, (615, 299), "R", "Bénéficiaire et compte", "Ceux de la boutique (Paramètres → Paiement).", hl=False),
        C(4, (630, 409), "R", "Référence", "Le n° de commande, s’il a été indiqué.", hl=False),
        C(3, (600, 377), "R", "Montant", "Égal au **total** de la commande, livraison comprise.", hl=False),
        C(6, "Ouvrir dans un onglet", "L", "Ouvrir dans un onglet", "Pour zoomer sur un reçu peu lisible.", at="l"),
    ],
    [
        box("how", "LE CIRCUIT D’UN REÇU", [
            "Le client envoie son reçu : il apparaît dans **Validations → À valider** et la cloche sonne.",
            "**Approuver** : le paiement est validé, la commande peut passer en préparation.",
            "**Rejeter** avec un motif : le client le voit et peut renvoyer un reçu.",
        ]),
        box("important", "IMPORTANT",
            text="Tant que le reçu n’est pas approuvé, **« Passer en préparation » est bloqué**. Un reçu non traité après "
                 "24 h déclenche une alerte (délai réglable dans Paramètres → Paiement)."),
    ],
)

stock = ('<div class="gauge-wrap">'
         '<div class="sub">UN PRODUIT, SON STOCK</div>'
         '<div class="gauge"><div class="g g-ok" style="width:62%">En stock</div><div class="g g-low" style="width:23%">Stock faible<br><small>5 ou moins</small></div>'
         '<div class="g g-out" style="width:15%">Rupture<br><small>0</small></div></div>'
         '<div class="gauge-legend"><span>Le stock d’un produit = la somme de ses variantes (taille × couleur)</span>'
         '<span>Alerte dans la cloche à chaque passage de seuil</span></div>'
         '</div>'
         '<div class="cards3">'
         '<div class="card"><div class="card-t">Réservé dès la commande</div><p>Le stock baisse au moment où le client '
         'commande, pas à la livraison : deux clients ne peuvent pas acheter la dernière pièce. En cas d’annulation, '
         'la quantité revient <b>immédiatement</b>.</p><p class="muted">Un même client est limité à 10 exemplaires par article.</p></div>'
         '<div class="card"><div class="card-t">Précommande</div><p>Case <b>« Autoriser la précommande »</b> sur la fiche '
         'produit : le client peut commander au-delà du stock. On déduit ce qui existe, le reste est marqué '
         '<b>« Précommande »</b> sur la commande.</p><p class="muted">Exemple : stock 3, commande de 5 → stock 0, 3 servis, 2 en précommande.</p></div>'
         '<div class="card"><div class="card-t">Si le stock ne revient pas</div><p>Une précommande non couverte par le stock '
         'au bout de <b>48 h</b> est annulée automatiquement (« Rupture de stock non réapprovisionnée ») et vous êtes prévenu.</p>'
         '<p class="muted">Réglable dans Workflow ; 0 = jamais d’annulation automatique.</p></div>'
         '</div>'
         '<div class="pics">'
         + pic("02_dashboard", (1060, 448, 352, 354), 58, "**Tableau de bord** : ruptures et stocks faibles dans les alertes.")
         + pic("05_products", (380, 340, 1040, 132), 104, "**Catalogue** : badges « Rupture de stock », « Précommande » et colonne QTÉ.")
         + pic("08_product_variants", (296, 240, 800, 170), 86, "**Fiche produit** : le stock se règle variante par variante.")
         + '</div>'
         + '<div class="boxes-inline">'
         + box("tip", "DÉPUBLICATION AUTOMATIQUE",
               text="Option de **Paramètres → Workflow** (désactivée par défaut) : un produit publié qui tombe à 0, sans "
                    "précommande, repasse seul en **Brouillon** et disparaît de la boutique.")
         + box("how", "PUBLICATION PLANIFIÉE",
               text="Une **date de lancement** sur la fiche produit publie le produit à l’heure dite, à condition que sa "
                    "fiche soit complète à 100 %.")
         + "</div>")
free(SH, "Stock, précommande et alertes",
     "Le stock est tenu tout seul à chaque commande et à chaque annulation. Votre rôle : le réapprovisionner quand "
     "l’admin vous le signale.", stock)

total = ('<div class="two">'
         '<div><div class="sub">EXEMPLE DE CALCUL</div>'
         '<div class="ticket">'
         '<div class="tk"><span>1 × Cartable primaire 2 compartiments</span><span>5 500,00</span></div>'
         '<div class="tk"><span>2 × Lot de 10 cahiers 96 pages</span><span>2 400,00</span></div>'
         '<div class="tk tk-sub"><span>Sous-total</span><span>7 900,00</span></div>'
         '<div class="tk"><span>Livraison à domicile (Alger)</span><span>+ 600,00</span></div>'
         '<div class="tk tk-disc"><span>Code BACK2SCHOOL · 1 000 DZD dès 5 000 DZD d’achat</span><span>− 1 000,00</span></div>'
         '<div class="tk tk-tot"><span>Total à payer</span><span>7 500,00 DZD</span></div>'
         '</div>'
         '<p class="p muted">Le total est toujours recalculé par le serveur au moment de commander : prix, stock et code sont '
         'revérifiés, jamais repris d’un ancien panier.</p>'
         '<div class="sub" style="margin-top:3mm">LES FRAIS DE LIVRAISON</div>'
         '<p class="p"><b>Domicile 600 DA</b> (2-4 jours) ou <b>bureau Yalidine 400 DA</b> (2-3 jours) par défaut. '
         '<b>Offerte</b> dès que le sous-total atteint le seuil choisi (vide = jamais). Une <b>wilaya exclue</b> est refusée '
         'dès la saisie de l’adresse.</p>'
         '</div>'
         '<div><div class="sub">UN CODE PROMO EST ACCEPTÉ SI…</div>'
         '<ol class="checks">'
         '<li><span><b>il est actif</b> (pas désactivé)</span></li>'
         '<li><span><b>sa date de début</b> est passée</span></li>'
         '<li><span><b>sa date de fin</b> n’est pas dépassée</span></li>'
         '<li><span><b>le minimum d’achat</b> est atteint — sinon le client lit « il manque X DZD »</span></li>'
         '<li><span><b>le nombre total d’utilisations</b> n’est pas épuisé</span></li>'
         '<li><span><b>ce client</b> ne l’a pas déjà utilisé (1 fois par défaut)</span></li>'
         '</ol>'
         '<p class="p muted">Contrôles faits dans cet ordre : le client voit la première raison qui bloque.</p>'
         '<div class="sub" style="margin-top:3mm">LES TROIS TYPES DE REMISE</div>'
         '<div class="kinds"><div><b>Pourcentage</b><br>du sous-total, plafonné par « Remise maximale »</div>'
         '<div><b>Montant fixe</b><br>jamais plus que le sous-total</div>'
         '<div><b>Livraison offerte</b><br>remise = frais de livraison</div></div>'
         '</div></div>'
         '<div class="pics">'
         + pic("14_order_bank", (290, 636, 720, 160), 100, "**Fiche commande** : sous-total, livraison, remise du code, total.")
         + pic("19_promo_codes", (276, 300, 860, 230), 112, "**Promotions → Codes promo** : chaque code, son avantage et ses utilisations.")
         + '</div>'
         + '<div class="boxes-inline">'
         + box("tip", "CODE PROMO OU PROMOTION PRODUIT ?",
               text="Le **code** se saisit par le client et s’applique à toute la commande (un seul par commande). La "
                    "**promotion produit** baisse directement le prix affiché de produits choisis, avec prix barré, sans code.")
         + box("important", "UN CODE UTILISÉ SE DÉSACTIVE",
               text="Dès sa première utilisation, un code ne peut plus être supprimé ni renommé : désactivez-le. Une "
                    "commande annulée rend l’utilisation au client.")
         + "</div>")
free(SH, "Le calcul d’un total : livraison et codes promo",
     "Articles, livraison et remise : le montant affiché au client et sur la commande suit toujours la même formule.",
     total)

screen(
    SH, "Les chiffres du tableau de bord",
    "Quatre indicateurs, une seule règle : les commandes comptent à leur date de création, à l’heure d’Alger.",
    [("02b_dashboard_chart", (276, 340, 1164, 440))],
    [
        C(1, "Chiffre d'affaires par jour", "L", "Chiffre d’affaires par jour", "Une barre par jour de la période."),
        C(2, "Total de la période", "L", "Total de la période", "La somme des barres affichées."),
        C(3, "CA encaissé", "R", "CA encaissé", "Commandes livrées, ou payées par reçu approuvé."),
        C(4, "Transactions", "R", "Transactions", "Toutes les commandes non annulées."),
        C(5, (1000, 600), "R", "Une barre = un jour", "Sa hauteur : le montant encaissé ce jour-là.", hl=False),
    ],
    [
        box("how", "CE QUE MESURE CHAQUE CARTE", [
            "**Chiffre d’affaires** : l’argent acquis — commandes livrées (payées au livreur) ou reçu de virement approuvé.",
            "**Total des transactions** : toutes les commandes passées, sauf annulées, payées ou non.",
            "**Taux de confirmation** : commandes confirmées au téléphone ÷ commandes reçues.",
            "**Commandes du jour** : depuis minuit, comparées à hier.",
        ], cols=2),
        box("tip", "LIRE L’ÉCART",
            text="Un gros écart entre transactions et chiffre d’affaires est normal : il correspond aux commandes "
                 "pas encore livrées. Un taux de confirmation qui baisse signale souvent des numéros erronés."),
    ],
    grid="1.7fr 1fr",
)

AUTO = [
    ("Chaque minute", [
        "**Commandes à confirmer** : alerte si « Reçue » depuis plus de 24 h ; annulation après 3 appels sans réponse.",
        "**Précommandes** : annulation si le stock n’est pas revenu après 48 h.",
        "**Reçus en retard** : alerte si un reçu attend depuis plus de 24 h.",
        "**Promotions produit** : début et fin appliqués à l’heure près (prix barré posé puis retiré).",
        "**Produits planifiés** et **campagnes push programmées** : publiés ou envoyés à l’heure dite.",
    ]),
    ("Toutes les 30 min", [
        "**Suivi Yalidine** : « Sorti en livraison » → En livraison ; « Livré » → Livrée (si Yalidine est connecté).",
    ]),
    ("Chaque lundi, 8 h", [
        "**Rapport de la semaine** envoyé par email aux admins abonnés, avec une alerte dans la cloche.",
    ]),
    ("À chaque événement", [
        "**Message au client** (push, email) à chaque changement de statut et décision sur un reçu.",
        "**Alerte admin** : nouvelle commande, rupture / stock faible, nouvel avis, message client.",
        "**Journal d’activité** : chaque action d’un admin est enregistrée (qui, quoi, avant / après).",
    ]),
]
auto = ['<div class="auto">']
for when, items in AUTO:
    auto.append(f'<div class="auto-row"><div class="auto-when">{esc(when)}</div><ul>'
                + "".join(f"<li>{rich(i)}</li>" for i in items) + "</ul></div>")
auto.append("</div>")
auto.append('<div class="boxes-inline">'
            + box("how", "RIEN À LANCER À LA MAIN",
                  text="Ces tâches tournent en permanence sur le serveur. Vous n’avez qu’à traiter ce qu’elles vous signalent : "
                       "la cloche et l’encart **Alertes en attente** du tableau de bord.")
            + box("tip", "LES SEUILS SE RÈGLENT",
                  text="24 h, 3 tentatives, 30 min de rappel, 48 h de précommande, seuil de stock faible : tout se change dans "
                       "**Paramètres → Workflow** et **Paiement**.")
            + "</div>")
auto.insert(0, '<div class="auto-wrap">')
auto.insert(len(auto) - 1, pic("03_bell", dialog_crop("03_bell", 0), 70, "Ce qu’elles signalent arrive dans **la cloche**.") + "</div>")
free(SH, "Ce que l’admin fait tout seul",
     "Une partie du travail est automatique. Savoir ce qui se passe en coulisses évite les surprises (« pourquoi "
     "cette commande est-elle annulée ? »).", "".join(auto))

# ---------------------------------------------------------------- Partie 1 · Commandes
screen(
    S1, "La liste des commandes",
    "Toutes les commandes, de la plus récente à la plus ancienne. Onglets, recherche, tri et filtres se combinent, "
    "et l’adresse de la page les garde : vous pouvez la partager à un collègue.",
    [("11_orders", None)],
    [
        C(1, "Toutes", "L", "Onglets", "À confirmer, Confirmées (jusqu’à l’expédition), Livrées, Annulées.", hl=False, dx=160),
        C(2, "N° de commande, client, téléphone…", "L", "Recherche", "Numéro, nom ou téléphone du client."),
        C(3, "#CMD-2026-000026", "L", "N° de commande", "Cliquez pour ouvrir la fiche."),
        C(4, "Trier", "R", "Trier", "Récentes, anciennes, montant, client, wilaya."),
        C(5, "Filtrer", "R", "Filtrer", "Par wilaya, mode de paiement ou dates."),
        C(6, "Exporter", "R", "Exporter", "Fichier Excel (CSV) de la liste filtrée."),
        C(7, "Reçu bancaire", "R", "Paiement", "« À la livraison » ou « Reçu bancaire ».", nth=0),
        C(8, "Confirmée", "R", "Statut", "Jaune reçue, bleu en cours, vert livrée, rouge annulée.", nth=0),
    ],
    [
        box("steps", "RETROUVER UNE COMMANDE", [
            "Tapez le **numéro** (CMD-2026-…), le **nom** ou le **téléphone** dans la recherche **(2)**.",
            "Ou choisissez un **onglet (1)** puis affinez avec **Filtrer (5)**.",
        ]),
        box("tip", "BON À SAVOIR",
            text="L’export **(6)** reprend exactement ce que vous voyez (onglet, recherche, filtres, tri), sur toutes les pages. "
                 "Il s’ouvre directement dans Excel."),
    ],
    pill="PARTIE 1 — COMMANDES",
)

screen(
    S1, "La fiche d’une commande",
    "Tout ce qu’il faut pour traiter une commande sur une seule page : le client, l’adresse, les articles, les montants "
    "et les actions possibles à cette étape.",
    [("12_order_confirmed", None)],
    [
        C(1, "Commandes", "L", "Retour", "Revient à la liste, avec vos filtres.", within=(276, 110, 300, 30)),
        C(2, "+213555123456", "L", "Téléphone", "Cliquable pour appeler depuis un poste équipé."),
        C(3, "Historique client", "L", "Historique client", "Commandes passées, livrées, annulées : repérez les habitués.", at="l"),
        C(4, "Rue des frères Bouchkara, Bât. B, Apt 12, Bab El Oued, Alger, 16020", "L", "Adresse et livraison", "Domicile ou bureau Yalidine, frais inclus."),
        C(5, "7500,00 DZD", "L", "Total", "Articles + livraison − remise.", nth=0),
        C(6, "Exporter le bon", "R", "Exporter le bon", "Bon de commande PDF, à glisser dans le colis."),
        C(7, "Passer en préparation", "R", "Étape suivante", "Seuls les boutons permis à cette étape s’affichent."),
        C(8, "Annuler la commande", "R", "Annuler", "Possible jusqu’à la préparation, motif obligatoire."),
        C(9, "Progression", "R", "Progression", "Chaque étape franchie, datée à la minute.", at="l"),
    ],
    [
        box("steps", "TRAITER UNE COMMANDE CONFIRMÉE", [
            "Vérifiez articles et adresse, puis **Passer en préparation (7)**.",
            "**Exporter le bon (6)**, emballez, puis expédiez (page suivante).",
        ]),
        box("tip", "BON À SAVOIR",
            text="Les articles en **Précommande** portent une mention sous leur nom. Une remise de code promo apparaît sur une "
                 "ligne « Remise (nom de l’offre) » au-dessus du total."),
    ],
)

screen(
    S1, "Expédier et suivre le colis",
    "Une fois le colis prêt, l’expédition le confie à Yalidine. Le numéro de suivi s’affiche ensuite sur la fiche et "
    "dans l’application du client.",
    [("13_order_shipped", None), ("42_order_ship", dialog_crop("42_order_ship", 3), {"inset": (0.0, 0.5), "w": 72})],
    [
        C(1, "Expédier la commande", "L", "Expédier la commande", "S’ouvre avec « Expédier via Yalidine ».", shot=1),
        C(2, "Ex. YAL-2024-88412", "L", "Numéro de suivi", "Laissez vide : le colis est créé chez Yalidine.", shot=1, dy=-14),
        C(3, "Marquer en cours de livraison", "R", "Étapes suivantes", "À la main, ou automatiquement par le suivi."),
        C(4, "YAL-2024-88412", "R", "N° de suivi", "Remis par Yalidine, visible par le client.", at="r"),
        C(5, "Expédiée via Yalidine", "R", "Progression", "L’étape Expédiée est cochée et datée.", nth=0),
    ],
    [
        box("steps", "EXPÉDIER", [
            "Sur une commande **En préparation**, cliquez **Expédier via Yalidine**.",
            "Laissez le numéro vide pour créer le colis automatiquement, ou collez le numéro d’un colis déjà créé **(2)**.",
            "Cliquez **Expédier** : la commande passe « Expédiée » et le client est prévenu.",
        ]),
        box("how", "LE SUIVI SE FAIT TOUT SEUL",
            text="Si Yalidine est connecté (**Paramètres → Intégrations**), l’admin interroge le transporteur toutes les "
                 "30 min : « Sorti en livraison » passe la commande en livraison, « Livré » la passe en Livrée."),
        box("important", "YALIDINE NON CONNECTÉ ?",
            text="La création automatique est impossible : saisissez le numéro de suivi à la main, puis faites avancer "
                 "les étapes **(3)** vous-même."),
    ],
)

screen(
    S1, "Annuler une commande",
    "L’annulation se fait depuis la fiche, tant que le colis n’est pas parti. Elle est définitive et prévient le client.",
    [("14_order_bank", None), ("41_order_cancel", dialog_crop("41_order_cancel", 3), {"inset": (0.66, 0.5), "w": 70})],
    [
        C(1, "Reçu bancaire", "L", "Paiement par reçu", "Payée par virement : un reçu est attendu."),
        C(2, "Paiement par reçu", "R", "Suivi du reçu", "Date d’envoi, motif d’un rejet, « Voir le reçu ».", at="r"),
        C(3, "Remise (Rentrée scolaire)", "L", "Remise", "Le code promo utilisé et son montant."),
        C(4, "Annuler la commande", "R", "Annuler la commande", "Ouvre la fenêtre de confirmation (loupe).", nth=0),
        C(5, "Annuler la commande CMD-2026-000018 ?", "R", "Confirmation", "Le numéro rappelle quelle commande vous annulez.", shot=1, at="r"),
        C(6, "Motif de l'annulation", "R", "Motif", "Obligatoire : gardé dans l’historique et envoyé au client.", shot=1, dy=24, hl=False),
        C(7, "Annuler la commande", "R", "Valider l’annulation", "Le bouton rouge ; « Annuler » ferme sans rien changer.", shot=1),
    ],
    [
        box("how", "CE QUI SE PASSE", [
            "Le **stock** des articles est restitué immédiatement.",
            "Un **reçu en attente** est rejeté, le **code promo** redevient disponible.",
            "Le client reçoit une **notification** avec votre motif.",
        ]),
        box("important", "IMPORTANT",
            text="Après « En préparation », le bouton disparaît : un colis expédié ne s’annule plus depuis l’admin. "
                 "Gérez le retour avec Yalidine et le client."),
    ],
)

# ---------------------------------------------------------------- Partie 2 · Confirmer et valider
screen(
    S2, "Les confirmations",
    "Toutes les commandes à appeler, avec leurs tentatives et leurs rappels. Le plus simple : lancer la file d’appels "
    "et se laisser guider.",
    [("43_confirmations_pending", None)],
    [
        C(1, "En attente", "L", "Compteurs", "En attente, confirmées, annulées, rappels prévus.", nth=0),
        C(2, "En attente -(5)", "L", "Onglets", "Filtrent la liste ; le chiffre = nombre de commandes."),
        C(3, "rappels à effectuer maintenant.", "L", "Rappels échus", "Des clients attendent votre rappel."),
        C(4, "#CMD-2026-000019", "L", "Une commande", "Numéro, client, téléphone, wilaya, total."),
        C(5, "Lancer la file d'appels", "R", "Lancer la file d’appels", "Ouvre la prochaine commande à appeler."),
        C(6, "Traitées aujourd'hui", "R", "Traitées aujourd’hui", "Vos appels enregistrés depuis minuit."),
        C(7, "Appeler", "R", "Appeler", "Ouvre la fiche d’appel de cette commande.", nth=0),
        C(8, "En attente", "R", "Statut", "En attente, Rappel (avec nb de tentatives), Confirmée, Annulée.", nth=2),
    ],
    [
        box("steps", "UNE SÉANCE D’APPELS", [
            "Cliquez **Lancer la file d’appels (5)** : la commande prioritaire s’ouvre.",
            "Appelez, enregistrez le résultat avec **Enregistrer et passer au suivant**.",
            "Continuez jusqu’à « file vide ». **Passer** laisse une commande pour plus tard.",
        ]),
        box("tip", "BON À SAVOIR",
            text="L’ordre de la file n’est pas celui du tableau : rappels échus d’abord, puis les plus anciennes commandes. "
                 "Voir « La file d’appels : qui appeler, et ensuite ? »."),
    ],
    pill="PARTIE 2 — CONFIRMER ET VALIDER",
)

screen(
    S2, "La fiche d’appel",
    "L’écran à garder sous les yeux pendant l’appel : ce que le client a commandé, son historique, et les six résultats "
    "possibles.",
    [("44_call_unreachable", None)],
    [
        C(1, "Sara Meziane", "L", "Client à appeler", "Nom et numéro ; le montant total à droite."),
        C(2, "5 Rue Didouche Mourad, Alger Centre, 16000", "L", "Adresse et articles", "À relire avec le client."),
        C(3, "Historique client", "L", "Historique client", "Commandes, livrées, annulées : beaucoup d’annulations ? Un avertissement orange s’affiche."),
        C(4, "1 appel", "L", "Appels précédents", "Résultat, date, auteur et notes de chaque tentative."),
        C(5, "Confirmée par le client", "R", "Résultat de l’appel", "Six choix ; un seul à cocher."),
        C(6, "Injoignable", "R", "Injoignable", "Rappel programmé dans 30 min.", nth=1),
        C(7, "Tentative 2 sur 3 : la commande est annulée au-delà.", "R", "Compteur de tentatives", "Vous savez ce qui arrivera."),
        C(8, "Notes (facultatif)", "R", "Notes", "Visibles des collègues au prochain appel.", at="l"),
    ],
    [
        box("steps", "PENDANT L’APPEL", [
            "Présentez-vous, relisez **articles et adresse (2)**.",
            "Cochez le **résultat (5)**, ajoutez une note si utile.",
            "**Enregistrer et passer au suivant** (en bas).",
        ]),
        box("important", "DEUX COLLÈGUES, UNE COMMANDE",
            text="Si la fiche est ouverte par quelqu’un d’autre, un bandeau « Cette commande est ouverte par… » s’affiche : "
                 "n’appelez pas en même temps. La réservation expire après 10 minutes."),
    ],
)

screen(
    S2, "Rappel demandé et changement d’adresse",
    "Deux résultats demandent une information en plus : l’heure du rappel, ou la nouvelle adresse du client.",
    [("45_call_callback", (860, 60, 580, 640)), ("46_call_address", (860, 170, 580, 730))],
    [
        C(1, "Rappel demandé", "L", "Rappel demandé", "Le client préfère être rappelé."),
        C(2, "Date et heure du rappel", "L", "Date et heure", "Obligatoires, dans le futur.", dy=26, hl=False),
        C(3, "Notes (facultatif)", "L", "Notes", "Ex. « rappeler après 18 h ».", at="l"),
        C(4, "Changement d'adresse demandé", "R", "Changement d’adresse", "Ouvre le formulaire d’adresse.", shot=1),
        C(5, "Prénom", "R", "Destinataire", "Prénom, nom, téléphone de la personne qui reçoit.", shot=1, dy=20, hl=False),
        C(6, "Wilaya", "R", "Wilaya puis commune", "La liste des communes suit la wilaya.", shot=1, dy=20, hl=False),
    ],
    [
        box("how", "CE QUI SE PASSE AVEC UNE NOUVELLE ADRESSE", [
            "L’adresse de la commande est remplacée et les **frais de livraison recalculés** selon la nouvelle wilaya.",
            "Si la wilaya change et que le client avait choisi un bureau Yalidine, la livraison passe **à domicile**.",
            "La commande est **confirmée** dans la foulée, sauf si vous décochez « Confirmer la commande avec la nouvelle adresse ».",
        ]),
        box("tip", "LE RAPPEL",
            text="La commande quitte la file et y revient **toute seule** à l’heure choisie, en tête de liste. "
                 "L’onglet **Rappels** des confirmations montre ceux qui sont prévus."),
    ],
    grid="1.6fr 1fr",
)

screen(
    S2, "Valider les reçus",
    "Chaque reçu de virement envoyé par un client arrive ici. Le vérifier prend moins d’une minute.",
    [("17_validations", None), ("48_receipt_reject", crop_around("48_receipt_reject", "Motif du rejet", 330, 110, dy=14),
                                 {"inset": (0.55, 0.62), "w": 72})],
    [
        C(1, "À valider -(3)", "L", "À valider", "Les reçus en attente ; Approuvés et Rejetés pour l’historique."),
        C(2, "#CMD-2026-000021", "L", "Commande", "Cliquez pour ouvrir la fiche et comparer le total."),
        C(3, "38600,00 DZD", "L", "Total attendu", "Le montant que doit porter le reçu.", at="l"),
        C(4, "Voir le reçu", "L", "Voir le reçu", "Ouvre l’image ou le PDF envoyé.", nth=2, at="l"),
        C(5, "Approuver", "R", "Approuver", "Le paiement est validé, le client est prévenu.", nth=0),
        C(6, "Rejeter", "R", "Rejeter", "Ouvre le champ du motif (loupe).", nth=0),
        C(7, "Motif du rejet", "R", "Motif du rejet", "Obligatoire, lu par le client. Puis **Confirmer**.", shot=1),
    ],
    [
        box("steps", "VALIDER UN REÇU", [
            "**Voir le reçu (4)** et comparez montant, bénéficiaire et date au **total (3)**.",
            "Conforme : **Approuver (5)**. Sinon **Rejeter (6)** avec un motif clair.",
        ]),
        box("tip", "DES MOTIFS UTILES",
            text="« Montant différent du total (27 888 DZD) », « Reçu illisible, merci d’envoyer une photo nette », "
                 "« Virement vers un autre compte ». Le client peut aussitôt renvoyer un reçu."),
    ],
)

# ---------------------------------------------------------------- Partie 3 · Catalogue
screen(
    S3, "Les produits",
    "Le catalogue rassemble les produits et tout ce qui les organise : catégories, marques, couleurs, bannières et "
    "bandeaux de l’application.",
    [("05_products", None)],
    [
        C(1, "Produits", "L", "Sous-onglets", "Produits, Catégories, Marques, Couleurs, Bannières, Bandeaux.", nth=0),
        C(2, "Tous", "L", "Statut", "Publiés, En rupture, Brouillons, Archivés."),
        C(3, "Rechercher dans le tableau de bord", "L", "Recherche", "Nom ou référence (SKU)."),
        C(4, "Cartable lumineux LED", "L", "Un produit", "Photo, nom et référence.", at="l"),
        C(5, "Créer un produit", "R", "Créer un produit", "Ouvre une fiche vide."),
        C(6, "Filtrer", "R", "Trier, filtrer, exporter", "Catégorie, marque, statut, stock…"),
        C(7, "Rupture de stock", "R", "Badges", "Publié, Brouillon, Rupture, Précommande, Planifié.", nth=0),
        C(8, (1408, 324), "R", "Actions", "Crayon : modifier. Corbeille : supprimer (après confirmation).", hl=False),
    ],
    [
        box("steps", "ACTIONS GROUPÉES", [
            "Cochez plusieurs produits dans la première colonne.",
            "Une barre apparaît : **Publier**, **Archiver** ou **Supprimer** d’un coup.",
        ]),
        box("tip", "BRUILLON, PUBLIÉ, ARCHIVÉ",
            text="**Brouillon** : invisible des clients, en cours de saisie. **Publié** : en vente. **Archivé** : retiré de la "
                 "vente mais conservé (historique des commandes intact). Préférez archiver plutôt que supprimer."),
    ],
    pill="PARTIE 3 — CATALOGUE",
)

screen(
    S3, "Créer ou modifier un produit",
    "La fiche produit est découpée en quatre onglets. La jauge de complétion vous dit ce qu’il manque avant de pouvoir "
    "publier.",
    [("06_product_info", None)],
    [
        C(1, "Information", "L", "Quatre onglets", "Information, Médias, Caractéristiques, Variantes & stock.", nth=0),
        C(2, "Titre du produit", "L", "Titre, marque, catégorie", "Le titre est celui vu par le client.", at="l"),
        C(3, "Prix barré (DZD)", "L", "Prix et prix barré", "Le prix barré doit être supérieur au prix.", at="l"),
        C(4, "Autoriser la précommande", "L", "Précommande", "Vendre au-delà du stock, avec un délai.", at="l"),
        C(5, "Date de lancement planifiée", "R", "Lancement planifié", "Publication automatique à la date choisie.", at="l"),
        C(6, "Enregistrer en brouillon", "R", "Brouillon", "Enregistre sans mettre en vente."),
        C(7, "Publier", "R", "Publier", "Actif seulement à 100 % de complétion.", nth=0),
        C(8, "Complétion", "R", "Complétion", "Six points : titre, catégorie, description, photo, variantes, stock.", at="l"),
    ],
    [
        box("steps", "CRÉER UN PRODUIT", [
            "**Catalogue → Créer un produit**, remplissez l’onglet **Information**, enregistrez.",
            "Ajoutez **photos**, **caractéristiques** et **variantes** (page suivante).",
            "À 100 %, **Publier (7)** — ou choisissez une **date de lancement (5)**.",
        ]),
        box("tip", "BON À SAVOIR",
            text="Les autres onglets s’ouvrent une fois la fiche créée. Changer d’onglet **enregistre automatiquement** : "
                 "un message « Modifications enregistrées » le confirme."),
    ],
)

screen(
    S3, "Photos et variantes",
    "Les photos font vendre, les variantes font le stock : chaque combinaison taille × couleur a sa propre quantité.",
    [("07_product_media", (290, 170, 800, 740)), ("08_product_variants", (290, 170, 800, 740))],
    [
        C(1, "Glissez vos images ici, ou", "L", "Déposer des photos", "PNG, JPG ou WebP, 5 Mo maximum chacune."),
        C(2, "Image principale", "L", "Image principale", "La première : celle des listes et du panier."),
        C(3, (412, 574), "L", "Réordonner", "Flèches ou glisser-déposer ; corbeille pour retirer.", hl=False),
        C(4, "Ajouter une variante", "R", "Ajouter une variante", "Une ligne par taille × couleur.", shot=1),
        C(5, "Taille / option", "R", "Taille et couleur", "Couleurs issues du référentiel Couleurs.", shot=1, at="l"),
        C(6, "Stock", "R", "Stock", "Quantité disponible de cette variante.", shot=1, nth=0),
        C(7, "Vendus", "R", "Vendus", "Mis à jour à chaque commande.", shot=1, nth=0),
    ],
    [
        box("how", "LE STOCK DU PRODUIT",
            text="Le stock affiché dans la liste est la **somme des variantes**. Quand une variante tombe à 0, le client ne "
                 "peut plus la choisir ; quand toutes y sont, le produit passe « Rupture de stock »."),
        box("tip", "PRIX PAR VARIANTE",
            text="Laissez le prix d’une variante vide pour reprendre le prix du produit. Renseignez-le seulement si cette "
                 "taille ou couleur coûte plus cher."),
    ],
)

screen(
    S3, "Âge et public d’un produit",
    "Wladi vend pour les enfants de 0 à 18 ans : chaque produit indique les âges et le public auxquels il convient. "
    "Ces deux champs se trouvent en bas de l’onglet **Information**.",
    [("06c_product_kids", (290, 450, 830, 420))],
    [
        C(1, "Tranches d'âge", "L", "Tranches d’âge", "Cinq boutons : 0-2, 3-5, 6-9, 10-13 et 14-18 ans.", at="l"),
        C(2, "3-5 ans", "L", "Bouton actif", "En rose : la tranche est choisie. Un clic l’active ou la retire."),
        C(3, "14-18 ans", "R", "Plusieurs choix", "Cochez toutes les tranches qui conviennent."),
        C(4, "Aucune sélection = tous âges. Utilisé pour l'accueil « Pour vos enfants » et le filtre par âge.", "L",
          "Aucune tranche", "Le produit convient à tous les âges.", at="l"),
        C(5, "Public", "R", "Public", "Mixte, Garçon ou Fille.", at="l"),
        C(6, "Fille", "R", "Valeur choisie", "Ici, une robe réservée aux filles."),
    ],
    [
        box("how", "À QUOI ÇA SERT ?", [
            "Section **« Pour vos enfants »** de l’accueil : le parent voit d’abord les produits adaptés à l’âge et au "
            "genre des enfants qu’il a déclarés à l’inscription.",
            "Filtre **« Âge »** de la recherche dans l’application.",
        ]),
        box("tip", "BON À SAVOIR",
            text="Un produit **Mixte** est proposé à tous les enfants. Pour un jouet ou un cahier, laissez **Mixte** et "
                 "choisissez seulement les âges. Les réglages s’enregistrent avec le reste de la fiche."),
    ],
)

screen(
    S3, "Catégories, marques et bannières",
    "Les référentiels organisent la boutique : ce que vous créez ici apparaît dans l’application, dans les menus et "
    "sur l’accueil.",
    [("09_categories", None)],
    [
        C(1, "Nouvelle catégorie", "R", "Nouvelle catégorie", "Nom, image, catégorie parente, ordre."),
        C(2, "Vêtements", "L", "Catégorie principale", "Un univers de l’application (Vêtements, École, Jouets…)."),
        C(3, "Bébé", "L", "Sous-catégorie", "Deux niveaux maximum.", nth=0),
        C(4, "Ordre", "R", "Ordre", "Position dans l’application (0 = en premier)."),
        C(5, "Actif", "R", "Actif", "Désactivée, elle disparaît de l’application.", nth=0),
        C(6, "Mise en avant", "R", "Mise en avant", "Affichée en bulle sur l’accueil (étoile).", nth=0),
    ],
    [
        box("steps", "LES AUTRES RÉFÉRENTIELS", [
            "**Marques** : nom et logo, filtre de la recherche.",
            "**Couleurs** : nom et code couleur, proposés dans les variantes.",
            "**Bannières** : images de l’accueil, avec un lien vers un produit, une catégorie ou une page.",
            "**Bandeaux promo** : court message en haut de l’application.",
        ], cols=2),
        box("important", "IMPORTANT",
            text="Une catégorie qui contient des produits ne peut pas être supprimée : déplacez d’abord ses produits, "
                 "ou désactivez-la."),
    ],
    grid="1.7fr 1fr",
)

# ---------------------------------------------------------------- Partie 4 · Clients et marketing
screen(
    S4, "La fiche client",
    "Chaque client a sa fiche : ses chiffres, ses coordonnées, ses adresses et toutes ses commandes. Elle s’ouvre depuis "
    "la liste **Clients**.",
    [("22_customer", None)],
    [
        C(1, "Statistiques", "L", "Statistiques", "Commandes, livrées, annulées, en cours."),
        C(2, "5440,00 DZD", "L", "Total dépensé", "Et le panier moyen à côté."),
        C(3, "Historique des commandes", "L", "Historique", "Chaque numéro ouvre la commande."),
        C(4, "Désactiver le compte", "R", "Désactiver le compte", "Bloque la connexion ; réversible."),
        C(5, "Informations", "R", "Informations", "Email vérifié, inscription, dernière connexion.", at="l"),
        C(6, "Adresses", "R", "Adresses", "L’adresse « Par défaut » est proposée à chaque commande.", at="l"),
    ],
    [
        box("steps", "DANS LA LISTE DES CLIENTS", [
            "Recherchez par **nom, email ou téléphone**.",
            "Triez par **Plus gros acheteurs** ou **Plus de commandes** pour repérer vos meilleurs clients.",
        ]),
        box("important", "DÉSACTIVER UN COMPTE",
            text="Le client ne peut plus se connecter, ses commandes en cours restent traitées. Un motif facultatif est "
                 "gardé dans le journal. **Réactiver le compte** annule l’opération."),
    ],
    pill="PARTIE 4 — CLIENTS ET MARKETING",
)

screen(
    S4, "Enfants et centres d’intérêt d’un client",
    "Plus bas sur la fiche client, ce que le parent a déclaré dans l’application : ses enfants et ce qui leur plaît.",
    [("22b_customer_kids", (1050, 350, 370, 520))],
    [
        C(1, "Enfants", "R", "Enfants", "Saisis à l’étape « Pour qui achetons-nous ? » ou dans « Mes enfants ».", at="l"),
        C(2, "Rayan", "L", "Prénom", "Facultatif ; « Enfant 1 » s’il n’est pas renseigné."),
        C(3, "Garçon · 0-2 ans", "R", "Genre et tranche d’âge", "Ce qui personnalise l’accueil du parent."),
        C(4, "Centres d'intérêt", "R", "Centres d’intérêt", "Choisis à l’étape « Qu’est-ce qui leur plaît ? ».", at="l"),
        C(5, "Jouets & jeux", "L", "Un centre d’intérêt", "Relié à une catégorie du catalogue."),
        C(6, "Adresses", "L", "Adresses", "Juste au-dessus, l’adresse par défaut.", at="l"),
    ],
    [
        box("how", "D’OÙ VIENNENT CES INFORMATIONS ?",
            text="Le parent les donne à l’inscription (étapes 3 et 4) puis peut les modifier à tout moment depuis son "
                 "profil. L’admin les affiche en lecture seule ; les noms sont traduits selon la langue choisie."),
        box("tip", "BON À SAVOIR",
            text="« Aucun enfant renseigné » : le parent a passé l’étape. Ces informations aident à préparer une campagne "
                 "ou à conseiller un client au téléphone (taille, âge). Elles sont supprimées avec le compte."),
    ],
)

screen(
    S4, "Modérer les avis",
    "Les clients notent les produits reçus. Chaque avis passe par vous avant d’apparaître sur la fiche produit.",
    [("18_reviews", None), ("52_review_detail", dialog_crop("52_review_detail", 3), {"inset": (0.5, 0.5), "w": 92})],
    [
        C(1, "À modérer -(1)", "L", "À modérer", "Les avis en attente de votre décision."),
        C(2, "Toutes les notes", "L", "Filtrer par note", "Pour lire d’abord les avis négatifs."),
        C(3, "Coton doux et imprimé qui tient au lavage.", "L", "L’avis", "Titre, texte et nombre de photos ; cliquez pour tout lire.", nth=0),
        C(4, "#CMD-2026-000008", "R", "Commande liée", "L’avis vient d’un achat réel, livré.", shot=1),
        C(5, "Supprimer", "R", "Supprimer", "Définitif, photos comprises.", shot=1),
        C(6, "Refuser", "R", "Refuser", "Motif facultatif, visible par le client.", shot=1, nth=0),
        C(7, "Approuver", "R", "Approuver", "Publié sur la fiche produit.", shot=1, nth=0),
    ],
    [
        box("how", "LA NOTE MOYENNE",
            text="Seuls les avis **approuvés** comptent dans la note du produit, recalculée à chaque décision. Un client ne "
                 "note qu’un produit **reçu**, une fois par commande ; s’il modifie son avis, celui-ci repasse « À modérer »."),
        box("tip", "BON À SAVOIR",
            text="Chaque nouvel avis fait sonner la cloche. Refusez les avis hors sujet ou injurieux, mais gardez les critiques "
                 "honnêtes : elles rendent les bons avis crédibles."),
    ],
)

screen(
    S4, "Les codes promo",
    "Un code promo offre une remise sur toute la commande quand le client le saisit à l’étape de confirmation.",
    [("19_promo_codes", None), ("49_promo_new", (464, 75, 512, 540), {"inset": (0.66, 0.40), "w": 62})],
    [
        C(1, "Codes promo", "L", "Codes ou promotions produit", "Deux sous-onglets.", nth=0),
        C(2, "BACK2SCHOOL", "L", "Un code", "Son type, son avantage, sa période, ses utilisations.", at="l"),
        C(3, "Nouveau code promo", "R", "Nouveau code", "Bouton « Nouveau code » en haut à droite.", shot=1, at="r"),
        C(4, "Type de remise", "R", "Type de remise", "Pourcentage, montant fixe ou livraison offerte.", shot=1, at="l"),
        C(5, "Montant minimum d'achat (DZD)", "R", "Conditions", "Minimum d’achat, remise maximale.", shot=1, at="r"),
        C(6, "Utilisations max par client", "R", "Limites", "Au total et par client (1 par défaut).", shot=1, at="r"),
    ],
    [
        box("steps", "CRÉER UN CODE", [
            "**Promotions → Nouveau code** : code (ex. ETE2026), nom affiché, type et valeur.",
            "Fixez conditions, limites et dates, cochez **Afficher dans l’app** pour le montrer dans l’écran « Offres » du client, puis **Enregistrer**.",
            "Cliquez l’icône de la colonne **Utilisations** pour voir les statistiques du code.",
        ]),
        box("tip", "PROMOTIONS PRODUIT",
            text="Onglet **Promotions produit** : une remise (-30 %…) sur une sélection de produits pour une période. Le prix "
                 "baisse tout seul au début et revient à la fin, avec prix barré. Un produit ne peut pas être dans deux "
                 "promotions en même temps."),
    ],
)

screen(
    S4, "Envoyer une notification push",
    "Une campagne envoie un message sur le téléphone des clients, maintenant ou à une date programmée.",
    [("50_push_filled", None)],
    [
        C(1, "Tous les utilisateurs", "L", "Audience", "Tous, par wilaya, par catégorie, actifs, inactifs, nouveaux."),
        C(2, "Estimation : 8 utilisateurs", "L", "Estimation", "Combien de clients recevront le message."),
        C(3, "Titre (35/65 caractères)", "L", "Titre", "65 caractères maximum.", at="l"),
        C(4, "Message (95/178 caractères)", "L", "Message", "178 caractères maximum.", at="l"),
        C(5, "Aperçu", "R", "Aperçu", "Le rendu sur le téléphone, en direct.", at="l"),
        C(6, "Résumé de l'envoi", "R", "Résumé", "Destinataires, segment, moment d’envoi.", at="l"),
        C(7, "Connecter Firebase", "R", "Firebase non connecté", "Le message n’arrive alors que dans l’app : cliquez pour connecter."),
    ],
    [
        box("steps", "ENVOYER UNE CAMPAGNE", [
            "Choisissez l’**audience (1)**, écrivez **titre (3)** et **message (4)**.",
            "Plus bas : langue, **Envoyer maintenant** ou **Programmer l’envoi**, puis confirmez.",
        ]),
        box("how", "QUI LA REÇOIT ?",
            text="Seuls les clients **actifs** (connectés dans les 30 derniers jours pour « Actifs ») qui acceptent les "
                 "notifications push. Une campagne programmée peut être annulée tant qu’elle n’est pas partie."),
    ],
)

screen(
    S4, "Les messages automatiques",
    "À chaque étape d’une commande, le client reçoit un message. Vous en choisissez le texte, en français et en anglais.",
    [("24_templates", None), ("51_template_edit", (336, 117, 768, 560), {"inset": (0.44, 0.47), "w": 100})],
    [
        C(1, "Push", "L", "Canal", "Push (téléphone) ou SMS.", nth=0),
        C(2, "Reçue", "L", "Événement", "Reçue, confirmée… livrée, annulée, reçu approuvé ou refusé.", nth=0),
        C(3, "Titre (FR)", "R", "Titres et messages", "Une version par langue ; le client reçoit la sienne.", shot=1, at="l"),
        C(4, "{tracking_number}", "R", "Variables", "Remplacées à l’envoi : n° de commande, nom, suivi, total, motif.", shot=1),
        C(5, "Aperçu", "R", "Aperçu", "Le message tel qu’il partira.", shot=1, at="l"),
    ],
    [
        box("steps", "MODIFIER UN MESSAGE", [
            "Cliquez le **crayon** de la ligne (colonne Action) : la fenêtre ci-dessus s’ouvre.",
            "Modifiez titres et messages, **Enregistrer**. L’interrupteur **Actif** coupe un message sans le supprimer.",
        ]),
        box("tip", "LES VARIABLES",
            text="Écrivez-les entre accolades : **{order_id}** (numéro), **{client_name}** (nom), **{tracking_number}** "
                 "(suivi Yalidine), **{total}**, **{reason}** (motif d’annulation ou de refus)."),
        box("how", "EN PLUS DES MODÈLES",
            text="Deux emails partent toujours, quels que soient les modèles : la confirmation « Commande reçue » et le résultat "
                 "de la validation d’un reçu."),
    ],
)

# ---------------------------------------------------------------- Partie 5 · Réglages
screen(
    S5, "Paramètres : livraison",
    "Les tarifs et délais affichés aux clients, et les wilayas que vous ne livrez pas. Tout changement s’applique "
    "aux nouvelles commandes.",
    [("29_settings_delivery", None)],
    [
        C(1, "Général", "L", "Cinq onglets", "Général, Livraison, Paiement, Workflow, Intégrations.", nth=0),
        C(2, "Livraison à domicile (DA)", "L", "Tarifs", "Domicile et retrait en bureau (stop-desk).", at="l"),
        C(3, "Livraison offerte à partir de (DA) — laisser vide pour désactiver", "L", "Livraison offerte",
          "Dès ce sous-total ; vide = jamais.", at="l"),
        C(4, "Délai de livraison à domicile", "L", "Délais", "Au format « 2-4 » (jours ouvrés).", at="l"),
        C(5, "Ajouter une wilaya", "L", "Wilayas exclues", "Refusées dès la saisie de l’adresse."),
        C(6, "Résumé des tarifs", "R", "Résumé", "Ce que voient les clients, en un coup d’œil.", at="l"),
        C(7, "Enregistrer", "R", "Enregistrer", "Rien n’est pris en compte avant."),
    ],
    [
        box("tip", "L’ONGLET GÉNÉRAL",
            text="Nom de la boutique, email et téléphone de contact, **fuseau horaire** (il fixe le début de la journée pour "
                 "les chiffres), devise, langue par défaut et **logo** (menu de l’admin et bon de commande PDF)."),
        box("important", "IMPORTANT",
            text="Les commandes déjà passées gardent leurs frais d’origine : un changement de tarif ne modifie jamais une "
                 "commande existante."),
    ],
    pill="PARTIE 5 — RÉGLAGES",
)

screen(
    S5, "Paramètres : paiement",
    "Choisissez les moyens de paiement proposés et les coordonnées bancaires affichées aux clients qui paient par reçu.",
    [("30_settings_payment", None)],
    [
        C(1, "Paiement à la livraison", "L", "Paiement à la livraison", "Espèces au livreur.", nth=0, at="l"),
        C(2, "Paiement par reçu (virement / CCP)", "L", "Paiement par reçu", "Virement puis envoi du reçu.", nth=0, at="l"),
        C(3, "Coordonnées bancaires (affichées au client)", "L", "Coordonnées bancaires", "Banque, CCP, RIB, titulaire.", at="l"),
        C(4, "Délai de validation des reçus (heures)", "L", "Délai de validation", "Au-delà : alerte « reçu en retard ».", at="l"),
        C(5, "Aperçu client — paiement", "R", "Aperçu client", "Exactement ce que lit le client.", at="l"),
        C(6, "Modes actifs", "R", "Modes actifs", "Résumé des moyens proposés.", at="l"),
    ],
    [
        box("important", "IMPORTANT",
            text="Au moins un moyen de paiement doit rester actif. Vérifiez les coordonnées **deux fois** : une erreur envoie "
                 "l’argent des clients sur le mauvais compte."),
        box("tip", "BON À SAVOIR",
            text="Désactiver le paiement par reçu ne touche pas les commandes en cours : leurs reçus restent à valider dans "
                 "**Validations**."),
    ],
)

screen(
    S5, "Paramètres : workflow",
    "Les règles de la file d’appels et du stock. Les valeurs par défaut conviennent à la plupart des boutiques : "
    "changez-les en connaissance de cause.",
    [("31_settings_workflow", None)],
    [
        C(1, "Confirmation automatique", "L", "Confirmation automatique", "Confirme sans appel. Déconseillé.", at="l"),
        C(2, "Délai avant rappel (min)", "L", "Délai avant rappel", "Après un appel sans réponse (30 min).", at="l"),
        C(3, "Délai de confirmation (h)", "L", "Délai de confirmation", "Au-delà : alerte « délai dépassé » (24 h).", at="l"),
        C(4, "Seuil d'alerte de stock (unités)", "L", "Seuil de stock faible", "Alerte à ce niveau (5).", at="l"),
        C(5, "Tentatives max avant annulation", "R", "Tentatives max", "Appels sans réponse avant annulation (3).", at="l"),
        C(6, "Annulation auto si stock non réapprovisionné (h)", "R", "Précommandes", "Annulées après ce délai (48 h ; 0 = jamais).", at="l"),
        C(7, "Dépublication automatique en cas de rupture totale", "R", "Dépublication auto", "Produit à 0 → Brouillon.", at="l"),
        C(8, "Résumé", "R", "Résumé", "Les règles en français courant.", at="l"),
    ],
    [
        box("how", "CHAQUE RÉGLAGE, SON EFFET", [
            "Plus de **tentatives** = moins d’annulations, mais des colis qui attendent plus longtemps.",
            "Un **délai de rappel** court = des clients rappelés plus vite, et des appels plus nombreux.",
            "Un **seuil de stock** plus haut = des alertes plus tôt pour commander.",
        ]),
        box("tip", "BON À SAVOIR",
            text="Les limites : rappel de 1 min à 24 h, 1 à 20 tentatives, délai de confirmation jusqu’à 30 jours. "
                 "Chaque modification est tracée dans le journal d’activité."),
    ],
)

screen(
    S5, "Paramètres : intégrations",
    "Brancher les services externes : Yalidine pour les colis, Firebase pour les notifications push, et un "
    "fournisseur SMS en option.",
    [("32_settings_integrations", None)],
    [
        C(1, "Yalidine Express", "L", "Yalidine Express", "Création des colis et suivi automatique."),
        C(2, "Identifiant API (X-API-ID)", "L", "Identifiants API", "Fournis par votre espace Yalidine.", at="l"),
        C(3, "Non connecté", "R", "État", "Connecté / Non connecté ; « Tester la connexion ».", nth=0),
        C(4, "Connecter", "R", "Connecter", "Teste les identifiants avant de les enregistrer.", nth=0),
        C(5, "Firebase Cloud Messaging", "L", "Firebase", "Indispensable aux notifications push."),
        C(6, "Importer le fichier JSON", "R", "Fichier du compte de service", "Importé depuis la console Firebase."),
    ],
    [
        box("how", "UNE FOIS CONNECTÉ",
            text="**Yalidine** : le bouton « Expédier » crée le colis et le suivi fait avancer les commandes tout seul ; "
                 "le bloc affiche les colis du mois (livrés, retournés). **Firebase** : les campagnes arrivent sur les téléphones."),
        box("important", "SÉCURITÉ",
            text="Les clés sont chiffrées et ne sont plus jamais réaffichées, ni écrites dans le journal. Pour les changer, "
                 "déconnectez puis reconnectez."),
    ],
)

screen(
    S5, "Aide et messages clients",
    "Le formulaire « Nous contacter » de l’application arrive ici, avec les pages de contenu (FAQ, conditions…) que "
    "vous pouvez modifier.",
    [("26_support", None)],
    [
        C(1, "Accueil", "L", "Trois sous-onglets", "Accueil (guide rapide), Pages de contenu, Messages clients.", nth=0),
        C(2, "À traiter-(2)", "L", "À traiter", "Les messages sans réponse."),
        C(3, "Paiement", "L", "Sujet", "Commande, paiement, livraison, produit, compte, autre.", nth=0),
        C(4, (760, 368), "L", "Message", "Début du texte ; « Voir » pour tout lire.", hl=False),
        C(5, "Voir", "R", "Voir", "Lire, ajouter une note interne, marquer comme traité.", nth=0),
        C(6, "À traiter", "R", "Statut", "À traiter ou Traité.", nth=1),
        C(7, "Exporter", "R", "Exporter", "Tous les messages en CSV."),
    ],
    [
        box("steps", "RÉPONDRE À UN CLIENT", [
            "**Voir (5)** : lisez le message et le numéro de commande éventuel.",
            "Répondez par email à l’adresse du client, notez-le en **note interne**, puis **Marquer comme traité**.",
        ]),
        box("tip", "PAGES DE CONTENU",
            text="FAQ, À propos, CGU, confidentialité, retours, mentions légales : modifiables en français et en anglais. "
                 "Les pages système (cadenas) ne peuvent pas être supprimées."),
    ],
)

screen(
    S5, "Mon profil",
    "Vos informations, votre mot de passe et les appareils connectés à votre compte. Il s’ouvre depuis le menu de "
    "votre compte, en haut à droite.",
    [("33_profile", None)],
    [
        C(1, "Informations personnelles", "L", "Informations", "Prénom, nom, téléphone. L’email ne change pas.", at="l"),
        C(2, "Changer la photo de profil", "L", "Photo", "Remplace les initiales dans le bandeau."),
        C(3, "Mot de passe", "L", "Mot de passe", "Actuel, nouveau, confirmation.", nth=0, at="l"),
        C(4, "Double authentification (2FA)", "R", "Double authentification", "Bientôt disponible.", at="r"),
        C(5, "Sessions actives", "R", "Sessions actives", "Chaque navigateur connecté à votre compte.", at="r"),
        C(6, "Actuelle", "R", "Session actuelle", "Celle que vous utilisez en ce moment."),
        C(7, "Révoquer", "R", "Révoquer", "Déconnecte cet appareil à distance.", nth=0),
    ],
    [
        box("important", "UN APPAREIL INCONNU ?",
            text="**Révoquez (7)** la session puis **changez votre mot de passe (3)** : toutes vos autres sessions sont "
                 "déconnectées d’un coup."),
        box("tip", "VOS ALERTES",
            text="Plus bas sur la page, **Préférences de notification** : choisissez les alertes que vous recevez (nouvelles "
                 "commandes, reçus en attente, stock, rapport hebdomadaire du lundi)."),
    ],
)

screen(
    S5, "Le journal d’activité",
    "Chaque action faite dans l’admin est enregistrée : qui, quoi, sur quel élément, et ce qui a changé. On l’ouvre "
    "depuis le menu du compte.",
    [("34_activity", (276, 100, 1164, 320))],
    [
        C(1, "11/11/2026 16:12", "L", "Date", "À la minute près, la plus récente en haut.", nth=0, at="l", hl=False),
        C(2, "admin@wladi.app", "L", "Qui", "L’admin qui a agi.", nth=1, at="l", hl=False),
        C(3, "Produit modifié", "L", "Quoi", "Le type d’action, ex. modification d’un produit.", nth=1, at="l", hl=False),
        C(4, "Filtrer", "R", "Filtrer", "Par domaine, action, administrateur ou dates."),
        C(5, "Exporter", "R", "Exporter", "Le journal filtré en CSV."),
        C(6, "price", "R", "Avant / après", "Les champs changés ; survolez pour les valeurs.", nth=0),
        C(7, "Robe fleurie à volants", "R", "Sur quoi", "Le produit, la commande ou le réglage concerné.", nth=1, at="r", hl=False),
    ],
    [
        box("how", "TOUS LES ADMINS ONT LES MÊMES DROITS",
            text="Il n’existe qu’un niveau d’administrateur : chacun a accès à tout. Seule garde-fou : le dernier compte "
                 "administrateur ne peut pas être supprimé. Le journal permet donc de savoir qui a fait quoi."),
        box("tip", "BON À SAVOIR",
            text="Les actions automatiques (publication planifiée, dépublication en rupture) y figurent aussi, sans auteur. "
                 "Les clés d’intégration ne sont jamais écrites dans le journal."),
    ],
)

# ---------------------------------------------------------------- FAQ
FAQ = [
    ("Une commande a été annulée toute seule. Pourquoi ?",
     "Trois causes possibles : 3 appels sans réponse (« Client injoignable »), une précommande dont le stock n’est pas revenu "
     "en 48 h, ou le client lui-même depuis l’application. Le motif est sur la fiche."),
    ("Je ne peux pas passer une commande en préparation.",
     "Elle est payée par reçu et le reçu n’est pas encore approuvé. Ouvrez Validations, vérifiez-le et approuvez-le."),
    ("Le client veut changer d’adresse après confirmation.",
     "Si la commande n’est pas expédiée, annulez-la et demandez-lui de recommander, ou corrigez-la lors d’un appel "
     "(« Changement d’adresse demandé ») tant qu’elle est « Reçue »."),
    ("Le bouton Publier reste grisé.",
     "La fiche n’est pas complète à 100 % : regardez l’encart Complétion, le point manquant n’est pas coché "
     "(souvent l’image principale ou le stock)."),
    ("« Expédier » refuse de créer le colis.",
     "Yalidine n’est pas connecté ou ses identifiants ont changé. Saisissez le numéro de suivi à la main, puis vérifiez "
     "Paramètres → Intégrations."),
    ("Je ne peux pas supprimer un code promo.",
     "Il a déjà servi : il reste dans l’historique des commandes. Désactivez-le (il ne sera plus accepté)."),
    ("Deux collègues appellent le même client.",
     "Utilisez la file d’appels : elle réserve la commande 10 minutes à celui qui l’ouvre. Un bandeau prévient l’autre."),
    ("Le chiffre d’affaires semble bas.",
     "Il ne compte que l’argent acquis (livré ou reçu approuvé). Regardez le Total des transactions pour tout ce qui est commandé."),
    ("Un client ne reçoit pas les notifications push.",
     "Firebase doit être connecté, et le client doit avoir accepté les notifications. Il retrouve malgré tout ses messages "
     "dans l’application."),
    ("Comment ajouter un administrateur ?",
     "Les comptes admin sont créés sur le serveur par la personne technique (commande « create-admin »). Demandez-le-lui "
     "avec l’email à autoriser."),
]
faq = ['<div class="faq">']
for q, a in FAQ:
    faq.append(f'<div class="qa"><div class="qa-q">{esc(q)}</div><div class="qa-a">{esc(a)}</div></div>')
faq.append("</div>")
free(SQ, "En cas de doute",
     "Les réponses courtes aux situations qui reviennent le plus souvent.", "".join(faq), pill="QUESTIONS FRÉQUENTES")


# ============================================================================= COUVERTURE + SOMMAIRE
def cover():
    return (
        '<div class="cover">'
        '<div class="cover-left">'
        '<div class="cover-mark"><img src="wladi-logo.svg" alt="Wladi"></div>'
        '<div class="cover-kicker">GUIDE D’UTILISATION · BACK-OFFICE</div>'
        '<h1 class="cover-title">Piloter la boutique,<br>de la commande<br>à la livraison</h1>'
        '<p class="cover-sub">Le guide de l’équipe Wladi : chaque écran de l’admin expliqué pas à pas, '
        'et les règles qui tournent en coulisses, en mots simples.</p>'
        '<div class="cover-chips"><span>Commandes</span><span>Confirmations</span><span>Reçus</span>'
        '<span>Catalogue</span><span>Promotions</span><span>Réglages</span></div>'
        '</div>'
        '<div class="cover-shot"><div class="win" style="position:absolute;inset:0">'
        '<div class="bar"><i></i><i></i><i></i><span>admin.wladi · back-office</span></div>'
        '<div class="shot" style="top:5.2mm;left:0;right:0;bottom:0"><img src="raw/02_dashboard.png" '
        'style="position:absolute;left:0;top:0;width:100%"></div></div></div>'
        f'<div class="cover-foot"><span>{VERSION}</span><span>POUR LES ADMINISTRATEURS DE LA BOUTIQUE</span><span>{DATE}</span></div>'
        '</div>'
    )


def toc(numbered):
    groups = [
        ("PREMIERS PAS", [S0]), ("COMMENT ÇA MARCHE", [SH]), ("1 · COMMANDES", [S1]),
        ("2 · CONFIRMER ET VALIDER", [S2]), ("3 · CATALOGUE", [S3]),
        ("4 · CLIENTS ET MARKETING", [S4]), ("5 · RÉGLAGES", [S5, SQ]),
    ]
    cols = []
    for label, secs in groups:
        rows = "".join(f'<div class="toc-row"><span>{esc(p["title"])}</span><span class="toc-n">{n:02d}</span></div>'
                       for p, n in numbered if p["section"] in secs)
        cols.append(f'<div class="toc-col"><div class="toc-h">{esc(label)}</div>{rows}</div>')
    legend = (
        '<div class="legend"><div class="legend-t">COMMENT LIRE CE GUIDE</div><div class="legend-row">'
        '<div class="lg"><div class="badge" style="position:static">1</div><span>Un numéro sur une capture renvoie '
        'à son explication et aux étapes.</span></div>'
        '<div class="lg"><div class="lg-box box-steps"></div><span><b>Étapes</b> : la marche à suivre.</span></div>'
        '<div class="lg"><div class="lg-box box-how"></div><span><b>Comment ça marche</b> : ce que fait l’admin en coulisses.</span></div>'
        '<div class="lg"><div class="lg-box box-tip"></div><span><b>Bon à savoir</b> : astuces et raccourcis.</span></div>'
        '<div class="lg"><div class="lg-box box-important"></div><span><b>Important</b> : ce qu’il ne faut pas manquer.</span></div>'
        '</div></div>'
    )
    return (f'<div class="head" style="top:18mm"><div class="pill">SOMMAIRE</div><h1>Dans ce guide</h1>'
            '<p class="intro">Commencez par <b>Premiers pas</b> et <b>Une journée type</b>. Les pages <b>Comment ça marche</b> '
            'expliquent les règles automatiques ; les parties 1 à 5 détaillent chaque écran.</p></div>'
            f'<div class="toc">{"".join(cols)}</div>{legend}')


# ============================================================================= CSS
CSS = f"""
@font-face {{ font-family: 'Nunito Sans'; src: url('file://{FONTS}/NunitoSans-Regular.ttf'); font-weight: 400; }}
@font-face {{ font-family: 'Nunito Sans'; src: url('file://{FONTS}/NunitoSans-Medium.ttf'); font-weight: 500; }}
@font-face {{ font-family: 'Nunito Sans'; src: url('file://{FONTS}/NunitoSans-Bold.ttf'); font-weight: 700; }}
@font-face {{ font-family: 'Nunito Sans'; src: url('file://{FONTS}/NunitoSans-Black.ttf'); font-weight: 900; }}
:root {{
  --blue:#3585EB; --blue50:#F6FAFF; --blue100:#E7F1FF; --blue600:#2E72CC; --blue700:#275EAC;
  --g50:#FDFDFC; --g100:#F6F4F0; --g200:#EAE8E5; --g300:#D8D6D5; --g400:#AEABAF; --g500:#87858C; --g700:#585562; --g900:#292638;
  --green50:#F3F9F8; --green600:#588F7E; --green700:#457869; --yellow50:#FEFCEE; --yellow500:#E2C730; --yellow600:#B5A539;
  --red50:#FFECEC; --pink:#FD72A1; --pink50:#FFF5F8; --pink100:#FFE8F0; --pink600:#DD5E8A; --red500:#E53935; --red600:#C62828;
}}
@page {{ size: A4 landscape; margin: 0; }}
* {{ box-sizing: border-box; }}
html, body {{ margin: 0; padding: 0; }}
body {{ font-family: 'Nunito Sans', sans-serif; color: var(--g900); letter-spacing: -0.01em; -webkit-print-color-adjust: exact; print-color-adjust: exact; }}
.page {{ position: relative; width: {PW}mm; height: {PH}mm; overflow: hidden; background: #fff; break-after: page; }}
.page:last-child {{ break-after: auto; }}
.hdr {{ position: absolute; left: {MX}mm; right: {MX}mm; top: 7mm; height: 7mm; display: flex; align-items: center; justify-content: space-between;
  border-bottom: 0.25mm solid var(--g200); font-size: 6.2pt; letter-spacing: 0.12em; text-transform: uppercase; color: var(--g500); }}
.hdr .brand {{ display: flex; align-items: center; gap: 2mm; font-weight: 700; color: var(--g700); }}
.hdr .brand img {{ height: 3.4mm; }}
.hdr .brand .sep {{ width: 0.25mm; height: 3.2mm; background: var(--g300); }}
.hdr .sec {{ color: var(--blue600); font-weight: 700; }}
.ftr {{ position: absolute; left: {MX}mm; right: {MX}mm; bottom: 6mm; display: flex; justify-content: space-between; font-size: 6.2pt;
  letter-spacing: 0.12em; color: var(--g400); text-transform: uppercase; }}
.ftr .pn {{ color: var(--blue600); font-weight: 700; }}
.head {{ position: absolute; left: {MX}mm; right: {MX}mm; }}
.pill {{ display: inline-block; font-size: 6.2pt; letter-spacing: 0.14em; font-weight: 700; color: var(--blue700); background: var(--blue100);
  border-radius: 4mm; padding: 1.1mm 2.8mm; margin-bottom: 2mm; }}
h1 {{ font-size: 18pt; font-weight: 700; margin: 0 0 1.2mm; line-height: 1.1; }}
.intro {{ margin: 0; font-size: 8.8pt; color: var(--g500); line-height: 1.35; max-width: 215mm; }}
/* figures */
.figure {{ position: absolute; left: 0; width: {PW}mm; }}
.win {{ position: absolute; background: #fff; border-radius: 2.4mm; box-shadow: 0 0 0 0.25mm var(--g300); overflow: hidden; }}
.win .bar {{ height: {BAR}mm; background: var(--g100); border-bottom: 0.25mm solid var(--g200); display: flex; align-items: center; gap: 1.1mm; padding: 0 2.4mm; }}
.win .bar i {{ width: 1.7mm; height: 1.7mm; border-radius: 50%; background: var(--g300); display: block; }}
.win .bar i:nth-child(1) {{ background: #FF6159; }} .win .bar i:nth-child(2) {{ background: #FFBF2F; }} .win .bar i:nth-child(3) {{ background: #2ACB42; }}
.win .bar span {{ margin-left: 3mm; flex: 1; max-width: 60mm; height: 3.2mm; border-radius: 1.6mm; background: #fff; font-size: 5pt; color: var(--g500);
  display: flex; align-items: center; padding-left: 2mm; letter-spacing: 0; }}
.zoom {{ position: absolute; background: #fff; border-radius: 2.4mm; box-shadow: 0 0 0 0.35mm var(--blue); overflow: hidden; }}
.zoom-tag {{ position: absolute; right: 1.6mm; top: 1.6mm; z-index: 2; font-size: 5.2pt; font-weight: 700; letter-spacing: 0.12em; text-transform: uppercase;
  color: #fff; background: var(--blue); border-radius: 1.4mm; padding: 0.5mm 1.4mm; }}
.shot {{ position: absolute; left: 0; overflow: hidden; }}
.shot img {{ position: absolute; }}
.lines {{ position: absolute; left: 0; top: 0; overflow: visible; }}
.lines line {{ stroke: var(--blue600); stroke-width: 0.3; }}
.lines circle {{ fill: var(--blue600); stroke: #fff; stroke-width: 0.4; }}
.lines rect.hl {{ fill: rgba(53,133,235,0.07); stroke: var(--blue600); stroke-width: 0.35; }}
.badge {{ position: absolute; width: 6mm; height: 6mm; border-radius: 50%; background: var(--blue600); color: #fff; font-weight: 700; font-size: 7.2pt;
  display: flex; align-items: center; justify-content: center; border: 0.5mm solid #fff; box-shadow: 0 0 0 0.3mm var(--blue600); z-index: 3; }}
.ann {{ position: absolute; line-height: 1.2; }}
.ann-t {{ font-weight: 700; font-size: 7.6pt; }}
.ann-d {{ font-size: 6.7pt; color: var(--g500); margin-top: 0.3mm; }}
/* encadrés */
.boxes {{ position: absolute; left: {MX}mm; right: {MX}mm; display: grid; gap: 3.2mm; align-items: stretch; }}
.box {{ border: 0.25mm solid var(--g200); border-radius: 3mm; padding: 2.8mm 3.6mm 3mm; font-size: 8pt; line-height: 1.33; background: #fff; }}
.box p {{ margin: 0; }}
.box-label {{ font-size: 6.2pt; letter-spacing: 0.14em; font-weight: 700; color: var(--blue700); margin-bottom: 1.4mm; }}
.box-important {{ background: var(--red50); border-color: transparent; border-left: 1mm solid var(--red600); border-radius: 1.4mm 3mm 3mm 1.4mm; }}
.box-important .box-label {{ color: var(--red600); }}
.box-tip {{ background: var(--yellow50); border-color: transparent; border-left: 1mm solid var(--yellow600); border-radius: 1.4mm 3mm 3mm 1.4mm; }}
.box-tip .box-label {{ color: #8a7400; }}
.box-how {{ background: var(--blue50); border-color: transparent; border-left: 1mm solid var(--blue); border-radius: 1.4mm 3mm 3mm 1.4mm; }}
ol.steps {{ list-style: none; margin: 0; padding: 0; column-gap: 6mm; }}
ol.steps li {{ display: flex; gap: 2.2mm; align-items: flex-start; margin: 0 0 1.2mm; break-inside: avoid; }}
ol.steps li:last-child {{ margin-bottom: 0; }}
ol.steps .num {{ flex: 0 0 4.6mm; height: 4.6mm; border-radius: 1.3mm; background: var(--g100); color: var(--g700); font-weight: 700; font-size: 6.6pt;
  display: flex; align-items: center; justify-content: center; margin-top: 0.1mm; }}
.box-how ol.steps .num {{ background: #fff; color: var(--blue700); }}
/* pages libres */
.free {{ position: absolute; left: {MX}mm; right: {MX}mm; bottom: 13mm; display: flex; flex-direction: column; gap: 4mm; }}
.sub {{ font-size: 6.4pt; letter-spacing: 0.14em; font-weight: 700; color: var(--blue700); margin-bottom: 2mm; }}
.p {{ font-size: 8.2pt; line-height: 1.38; margin: 0; color: var(--g700); }}
.muted {{ color: var(--g500) !important; }}
.two {{ display: grid; grid-template-columns: 1fr 1.25fr; gap: 9mm; }}
.boxes-inline {{ display: grid; grid-template-columns: 1fr 1fr; gap: 3.2mm; margin-top: auto; }}
.chip {{ display: inline-block; border-radius: 1.6mm; padding: 0.8mm 2mm; font-size: 7.4pt; font-weight: 700; white-space: nowrap; }}
.chip-warn {{ background: var(--yellow50); color: var(--yellow600); box-shadow: inset 0 0 0 0.25mm #F4E27A; }}
.chip-info {{ background: var(--blue50); color: var(--blue600); box-shadow: inset 0 0 0 0.25mm var(--blue100); }}
.chip-ok {{ background: var(--green50); color: var(--green700); box-shadow: inset 0 0 0 0.25mm #B7F5CF; }}
.chip-err {{ background: var(--red50); color: var(--red500); box-shadow: inset 0 0 0 0.25mm #FFC9C9; }}
/* parcours */
.pipe {{ display: flex; align-items: stretch; gap: 1.2mm; }}
.pipe-step {{ flex: 1; border: 0.25mm solid var(--g200); border-radius: 3mm; padding: 3mm; background: #fff; display: flex; flex-direction: column; gap: 1.8mm; }}
.pipe-step .chip {{ align-self: flex-start; font-size: 8pt; }}
.pipe-d {{ font-size: 7.6pt; color: var(--g700); line-height: 1.33; flex: 1; }}
.pipe-who {{ font-size: 6.6pt; color: var(--blue700); font-weight: 700; border-top: 0.25mm solid var(--g200); padding-top: 1.5mm; }}
.pipe-arrow {{ align-self: center; color: var(--blue); font-size: 16pt; font-weight: 700; }}
.bands {{ position: relative; height: 25mm; }}
.band {{ position: absolute; height: 7mm; border-radius: 1.6mm; font-size: 7pt; display: flex; align-items: center; padding: 0 2.6mm; }}
.band-red {{ top: 0; background: var(--red50); color: var(--red600); }}
.band-red2 {{ top: 8.5mm; background: #FFF4F4; color: var(--red600); box-shadow: inset 0 0 0 0.25mm #FFC9C9; }}
.band-blue {{ top: 0; background: var(--blue50); color: var(--blue700); box-shadow: inset 0 0 0 0.25mm var(--blue100); }}
.band b {{ margin-right: 1.2mm; }}
.gate {{ position: absolute; top: 8.5mm; width: 40mm; font-size: 6.8pt; line-height: 1.25; background: var(--yellow50); color: #7A6600;
  border-left: 1mm solid var(--yellow600); border-radius: 1mm 2mm 2mm 1mm; padding: 1.4mm 2.4mm; margin-left: 11mm; }}
.cards3 {{ display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 3.6mm; }}
.card {{ border: 0.25mm solid var(--g200); border-radius: 3mm; padding: 3.2mm 3.6mm; font-size: 7.9pt; line-height: 1.38; background: #fff; }}
.card-t {{ font-weight: 700; font-size: 9.6pt; margin-bottom: 1.6mm; }}
.card p {{ margin: 0 0 1.4mm; }} .card p:last-child {{ margin: 0; }}
/* file d'appels */
.qstack {{ display: flex; flex-direction: column; gap: 2.2mm; }}
.q {{ display: flex; gap: 3mm; align-items: flex-start; border-radius: 2.6mm; padding: 2.6mm 3.2mm; font-size: 7.9pt; line-height: 1.35; }}
.q span {{ flex: 0 0 6mm; height: 6mm; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: 700; color: #fff; font-size: 8pt; }}
.q1 {{ background: var(--blue50); }} .q1 span {{ background: var(--blue600); }}
.q2 {{ background: var(--g100); }} .q2 span {{ background: var(--g700); }}
.q3 {{ background: #fff; border: 0.25mm dashed var(--g300); color: var(--g500); }} .q3 span {{ background: var(--g300); }}
table.res {{ width: 100%; border-collapse: collapse; font-size: 7.8pt; }}
table.res td {{ padding: 1.8mm 1.2mm; border-bottom: 0.25mm solid var(--g200); vertical-align: middle; line-height: 1.3; }}
table.res td:first-child {{ width: 46%; }}
table.res .chip {{ font-size: 6.9pt; margin: 0.3mm 0; }}
.timeline {{ margin-top: 3.4mm; display: flex; flex-wrap: wrap; align-items: center; gap: 1.4mm; }}
.timeline .sub {{ margin: 0 1.6mm 0 0; }}
.tl {{ font-size: 7pt; background: var(--g100); border-radius: 1.4mm; padding: 1mm 2mm; color: var(--g700); }}
.tl-end {{ background: var(--red50); color: var(--red600); }}
/* stock */
.gauge {{ display: flex; height: 12mm; border-radius: 2.4mm; overflow: hidden; font-size: 7.6pt; font-weight: 700; }}
.g {{ display: flex; flex-direction: column; justify-content: center; padding-left: 3mm; line-height: 1.1; }}
.g small {{ font-weight: 400; font-size: 6.4pt; }}
.g-ok {{ background: var(--green50); color: var(--green700); }} .g-low {{ background: var(--yellow50); color: #8a7400; }} .g-out {{ background: var(--red50); color: var(--red600); }}
.gauge-legend {{ display: flex; justify-content: space-between; font-size: 6.8pt; color: var(--g500); margin-top: 1.6mm; }}
/* total */
.ticket {{ border: 0.25mm solid var(--g200); border-radius: 3mm; padding: 2.6mm 3.6mm; background: #fff; font-size: 8pt; }}
.tk {{ display: flex; justify-content: space-between; padding: 1.3mm 0; color: var(--g700); }}
.tk-sub {{ border-top: 0.25mm solid var(--g200); margin-top: 0.8mm; font-weight: 500; color: var(--g900); }}
.tk-disc span:last-child {{ color: var(--red500); }} .tk-disc span:first-child {{ color: var(--green700); }}
.tk-tot {{ border-top: 0.4mm solid var(--g900); margin-top: 0.8mm; font-weight: 700; font-size: 9.6pt; color: var(--g900); }}
.tk-tot span:last-child {{ color: var(--blue600); }}
ol.checks {{ margin: 0; padding: 0; list-style: none; counter-reset: c; display: grid; gap: 1.5mm; }}
ol.checks li {{ counter-increment: c; display: flex; gap: 2.4mm; align-items: center; font-size: 7.9pt; color: var(--g700); }}
ol.checks li::before {{ content: counter(c); flex: 0 0 5mm; height: 5mm; border-radius: 50%; background: var(--green50); color: var(--green700);
  font-weight: 700; font-size: 7pt; display: flex; align-items: center; justify-content: center; box-shadow: inset 0 0 0 0.25mm #B7F5CF; }}
.kinds {{ display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 2.4mm; }}
.kinds div {{ background: var(--blue50); border-radius: 2.2mm; padding: 2.2mm 2.6mm; font-size: 7.2pt; line-height: 1.3; color: var(--g700); }}
.kinds b {{ color: var(--blue700); font-size: 7.8pt; }}
/* automatismes */
.auto {{ display: flex; flex-direction: column; gap: 2.4mm; }}
.auto-row {{ display: grid; grid-template-columns: 34mm 1fr; gap: 4mm; border: 0.25mm solid var(--g200); border-radius: 3mm; padding: 2.8mm 3.6mm; }}
.auto-when {{ font-weight: 700; font-size: 9pt; color: var(--blue700); }}
.auto ul {{ margin: 0; padding-left: 4mm; font-size: 7.9pt; line-height: 1.38; color: var(--g700); }}
.auto li {{ margin-bottom: 0.6mm; }}
/* journée type */
.day {{ display: flex; flex-direction: column; width: 172mm; }}
.day-row {{ display: grid; grid-template-columns: 13mm 9mm 1fr 42mm; align-items: center; gap: 2.6mm; position: relative; padding: 1.7mm 0; }}
.day-row:not(:last-child)::after {{ content: ""; position: absolute; left: 19.9mm; top: 8.5mm; bottom: -3mm; width: 0.35mm; background: var(--blue100); }}
.day-h {{ font-weight: 700; font-size: 9pt; color: var(--g500); text-align: right; }}
.day-dot span {{ width: 7mm; height: 7mm; border-radius: 50%; background: var(--blue600); color: #fff; font-weight: 700; font-size: 8pt; display: flex;
  align-items: center; justify-content: center; position: relative; z-index: 2; box-shadow: 0 0 0 0.8mm #fff; }}
.day-body {{ border: 0.25mm solid var(--g200); border-radius: 2.6mm; padding: 2mm 3.2mm; }}
.day-t {{ font-weight: 700; font-size: 9pt; }}
.day-d {{ font-size: 7.8pt; color: var(--g700); line-height: 1.33; margin-top: 0.4mm; }}
.day-where {{ font-size: 6.6pt; letter-spacing: 0.08em; text-transform: uppercase; font-weight: 700; color: var(--blue700); }}
.free:has(.day) {{ flex-direction: row; }}
.side-cards {{ flex: 1; display: flex; flex-direction: column; gap: 3.2mm; justify-content: center; }}

.pics {{ display: flex; gap: 5mm; align-items: flex-start; justify-content: center; }}
.pics-status {{ justify-content: flex-start; align-items: center; }}
.pics-note {{ flex: 1; font-size: 8pt; line-height: 1.4; color: var(--g700); background: var(--blue50); border-left: 1mm solid var(--blue);
  border-radius: 1.4mm 3mm 3mm 1.4mm; padding: 3mm 3.6mm; align-self: stretch; display: flex; align-items: center; }}
.pics-note p {{ margin: 0; }}
.pic {{ margin: 0; }}
.pic-frame {{ position: relative; overflow: hidden; border-radius: 2.2mm; box-shadow: 0 0 0 0.25mm var(--g300); background: #fff; }}
.pic-frame img {{ position: absolute; }}
.pic-cap {{ font-size: 6.9pt; color: var(--g500); margin-top: 1.6mm; line-height: 1.3; max-width: 100mm; }}
.auto-wrap {{ display: grid; grid-template-columns: 1fr 70mm; gap: 7mm; align-items: start; }}
.pipe-msg {{ font-size: 6.8pt; color: var(--g500); line-height: 1.3; background: var(--g100); border-radius: 1.6mm; padding: 1.4mm 1.8mm; font-style: italic; }}
.pipe-msg span {{ display: block; font-style: normal; font-weight: 700; font-size: 5.8pt; letter-spacing: 0.1em; text-transform: uppercase; color: var(--g400); margin-bottom: 0.5mm; }}
/* faq */
.faq {{ display: grid; grid-template-columns: 1fr 1fr; gap: 3mm 4mm; }}
.qa {{ border: 0.25mm solid var(--g200); border-radius: 3mm; padding: 2.8mm 3.6mm; }}
.qa-q {{ font-weight: 700; font-size: 9pt; margin-bottom: 1.2mm; color: var(--blue700); }}
.qa-a {{ font-size: 8.2pt; color: var(--g700); line-height: 1.4; }}
/* couverture */
.cover {{ position: absolute; inset: 0; background: linear-gradient(135deg, #E7F1FF 0%, #FFFFFF 55%); overflow: hidden; }}
.cover-left {{ position: absolute; left: 18mm; top: 22mm; width: 118mm; }}
.cover-mark img {{ height: 13mm; display: block; margin-left: -1.6mm; }}
.cover-kicker {{ margin-top: 16mm; font-size: 7.2pt; letter-spacing: 0.16em; font-weight: 700; color: var(--blue600); }}
.cover-kicker::before {{ content: ""; display: block; width: 14mm; height: 0.9mm; background: var(--pink); margin-bottom: 4mm; border-radius: 1mm; }}
.cover-title {{ font-size: 31pt; line-height: 1.04; margin: 4mm 0 0; }}
.cover-sub {{ margin: 6mm 0 0; font-size: 10.5pt; color: var(--g500); line-height: 1.42; }}
.cover-chips {{ margin-top: 8mm; display: flex; flex-wrap: wrap; gap: 2mm; }}
.cover-chips span {{ font-size: 7.4pt; font-weight: 500; color: var(--blue700); background: #fff; border: 0.25mm solid var(--blue100); border-radius: 3mm; padding: 1.2mm 3mm; }}
.cover-shot {{ position: absolute; left: 146mm; top: 30mm; width: 200mm; height: 130.2mm; }}
.cover-shot .win {{ box-shadow: 0 0 0 0.3mm var(--g300); }}
.cover-foot {{ position: absolute; left: 18mm; right: 18mm; bottom: 11mm; display: flex; justify-content: space-between; font-size: 6.6pt; letter-spacing: 0.14em;
  font-weight: 700; color: var(--blue700); border-top: 0.25mm solid var(--g200); padding-top: 3mm; }}
/* sommaire */
.toc {{ position: absolute; left: {MX}mm; right: {MX}mm; top: 47mm; display: grid; grid-template-columns: repeat(4, 1fr); gap: 5mm 7mm; }}
.toc-col {{ break-inside: avoid; }}
.toc-h {{ font-size: 6.2pt; letter-spacing: 0.14em; font-weight: 700; color: var(--blue700); margin-bottom: 1.6mm; }}
.toc-row {{ display: flex; justify-content: space-between; gap: 2mm; font-size: 7.8pt; padding: 1.25mm 0; border-bottom: 0.2mm solid var(--g200); color: var(--g700); }}
.toc-row:last-child {{ border-bottom: 0; }}
.toc-n {{ font-weight: 700; color: var(--blue600); }}
.legend {{ position: absolute; left: {MX}mm; right: {MX}mm; bottom: 14mm; border: 0.25mm solid var(--g200); border-radius: 3mm; padding: 3mm 4mm; background: var(--g50); }}
.legend-t {{ font-size: 6.2pt; letter-spacing: 0.14em; font-weight: 700; color: var(--blue700); margin-bottom: 2mm; }}
.legend-row {{ display: grid; grid-template-columns: 1.4fr 1fr 1.3fr 1fr 1.1fr; gap: 4mm; }}
.lg {{ display: flex; gap: 2mm; align-items: center; font-size: 7.2pt; color: var(--g700); line-height: 1.3; }}
.lg .badge {{ flex: 0 0 6mm; }}
.lg-box {{ flex: 0 0 7mm; height: 5mm; padding: 0; border-radius: 1mm; }}
.lg-box.box-steps {{ border: 0.25mm solid var(--g300); background: #fff; }}
"""


def render():
    numbered = [(p, i + 3) for i, p in enumerate(PAGES)]  # 1 = couverture, 2 = sommaire
    out = ["<!doctype html><html lang='fr'><head><meta charset='utf-8'><title>Guide d’utilisation · Back-office</title>",
           f"<style>{CSS}</style></head><body>"]
    out.append(f'<div class="page">{cover()}</div>')

    def framed(section, n, body):
        return ('<div class="page">'
                f'<div class="hdr"><div class="brand"><img src="wladi-logo.svg" alt="Wladi"><span class="sep"></span>Guide d’utilisation · Back-office</div>'
                f'<div class="sec">{esc(section)}</div></div>{body}'
                f'<div class="ftr"><span>{VERSION} · {DATE}</span><span class="pn">{n:02d}</span></div></div>')

    out.append(framed("SOMMAIRE", 2, toc(numbered)))
    for p, n in numbered:
        out.append(framed(p["section"], n, p["body"]))
    out.append("</body></html>")
    open(OUT_HTML, "w").write("".join(out))
    print("html ok, pages:", len(numbered) + 2)


def to_pdf():
    chrome = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    cmd = [chrome, "--headless=new", "--disable-gpu", "--no-pdf-header-footer", "--virtual-time-budget=20000",
           "--allow-file-access-from-files", f"--print-to-pdf={OUT_PDF}", f"file://{OUT_HTML}"]
    subprocess.run(cmd, check=True, capture_output=True)
    print("pdf ok:", os.path.getsize(OUT_PDF) // 1024, "KB")


if __name__ == "__main__":
    if MISSING:
        raise SystemExit("\n".join(MISSING))
    render()
    to_pdf()
