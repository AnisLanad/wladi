#!/usr/bin/env python3
"""Génère guide.html (pages A4 absolues) puis guide.pdf via Chrome headless."""
import html, json, os, re, subprocess

S = os.path.dirname(os.path.abspath(__file__))  # dossier contenant final/ (captures de capture.mjs)
ROOT = os.path.abspath(os.path.join(S, "..", ".."))
FONTS = f"{ROOT}/ecomm/assets/fonts"
OUT_HTML = f"{S}/guide.html"
OUT_PDF = f"{ROOT}/docs/Guide_utilisation_app_mobile.pdf"
VERSION = "VERSION 2.0"
DATE = "NOVEMBRE 2026"

# ----------------------------------------------------------------------------- géométrie (mm)
PW, PH = 210, 297
MX = 14                      # marge horizontale
FW = PW - 2 * MX             # largeur zone figure (182)
RATIO = 2400 / 1080
BEZEL = 2.4

LAYOUTS = {
    # phone width, badge x (L), badge x (R), text width, min gap, font scale
    "one": dict(wp=63, badge_l=52, badge_r=130, tw=47, gap=15, fs=1.0),
    "two": dict(wp=50, badge_l=31, badge_r=151, tw=26.5, gap=13.5, fs=0.88),
}


def esc(t):
    return html.escape(t, quote=False)


def rich(t):
    """**gras** → <b>, (n) → chiffre en gras."""
    t = esc(t)
    out, bold = [], False
    for part in t.split("**"):
        out.append(part if not bold else f"<b>{part}</b>")
        bold = not bold
    return "".join(out)


def frame_geom(layout, count):
    L = LAYOUTS[layout]
    wp = L["wp"]
    hp = wp * RATIO
    fw, fh = wp + 2 * BEZEL, hp + 2 * BEZEL
    if count == 1:
        xs = [(FW - fw) / 2]
    else:
        gap = 3.6
        total = 2 * fw + gap
        x0 = (FW - total) / 2
        xs = [x0, x0 + fw + gap]
    return wp, hp, fw, fh, xs


def figure(shots, callouts, layout="one", y_top=56):
    """Retourne (html, hauteur_mm)."""
    L = LAYOUTS[layout]
    wp, hp, fw, fh, xs = frame_geom(layout, len(shots))
    FH = fh + 4
    parts = [f'<div class="figure" style="top:{y_top}mm;height:{FH}mm">']
    # téléphones
    for i, shot in enumerate(shots):
        x = xs[i]
        parts.append(
            f'<div class="phone" style="left:{x}mm;top:2mm;width:{fw}mm;height:{fh}mm">'
            f'<img src="final/{shot}.png" style="left:{BEZEL}mm;top:{BEZEL}mm;width:{wp}mm;height:{hp}mm">'
            f'</div>'
        )
    # annotations : calcul des positions
    items = []
    for c in callouts:
        idx = c.get("shot", 0)
        if "lab" in c:  # position lue dans final/<capture>.json (sémantique Flutter, px CSS 360×800)
            c = dict(c, **dict(zip(("x", "y"), locate(shots[idx], c["lab"], c.get("nth", 0)))))
        tx = xs[idx] + BEZEL + c["x"] / 360 * wp
        ty = 2 + BEZEL + c["y"] / 800 * hp
        side = c.get("side", "L")
        items.append(dict(c, tx=tx, ty=ty, side=side))
    for side in ("L", "R"):
        group = sorted([it for it in items if it["side"] == side], key=lambda it: it["ty"])
        gap = L["gap"]
        ys = []
        for it in group:
            y = it["ty"]
            if ys and y < ys[-1] + gap:
                y = ys[-1] + gap
            ys.append(y)
        if ys and ys[-1] > FH - 7:
            shift = ys[-1] - (FH - 7)
            ys = [y - shift for y in ys]
            # re-clamp haut
            if ys and ys[0] < 6:
                base = 6
                ys = [base + i * gap for i in range(len(ys))]
        for it, y in zip(group, ys):
            it["by"] = y
            it["bx"] = L["badge_l"] if side == "L" else L["badge_r"]
    # svg lignes
    svg = [f'<svg class="lines" viewBox="0 0 {FW} {FH}" width="{FW}mm" height="{FH}mm">']
    for it in items:
        svg.append(
            f'<line x1="{it["bx"]:.2f}" y1="{it["by"]:.2f}" x2="{it["tx"]:.2f}" y2="{it["ty"]:.2f}"/>'
            f'<circle cx="{it["tx"]:.2f}" cy="{it["ty"]:.2f}" r="1.2"/>'
        )
    svg.append("</svg>")
    parts.append("".join(svg))
    # badges + textes
    fs = L["fs"]
    tw = L["tw"]
    for it in items:
        bx, by = it["bx"], it["by"]
        parts.append(
            f'<div class="badge" style="left:{bx - 3.2}mm;top:{by - 3.2}mm">{it["n"]}</div>'
        )
        if it["side"] == "L":
            style = f"left:{bx - 4.6 - tw}mm;width:{tw}mm;text-align:right"
        else:
            style = f"left:{bx + 4.6}mm;width:{tw}mm;text-align:left"
        parts.append(
            f'<div class="ann" style="{style};top:{by - 3.4}mm;font-size:{fs:.2f}em">'
            f'<div class="ann-t">{rich(it["t"])}</div><div class="ann-d">{rich(it["d"])}</div></div>'
        )
    parts.append("</div>")
    return "".join(parts), FH


_JSON = {}
MISSING = []


def locate(shot, label, nth=0):
    """Centre (x, y) du plus petit nœud de sémantique dont le libellé vaut / commence par / contient `label`."""
    if shot not in _JSON:
        _JSON[shot] = json.load(open(f"{S}/final/{shot}.json"))
    norm = lambda v: re.sub(r"\s+", " ", v).strip().lower()
    k = norm(label)
    nodes = [n for n in _JSON[shot] if n["t"] and n["w"] < 360 * 0.98 or (n["t"] and n["h"] < 400)]
    for test in (lambda t: t == k, lambda t: t.startswith(k), lambda t: k in t):
        c = sorted([n for n in nodes if test(norm(n["t"]))], key=lambda n: (n["y"], n["x"]))
        if c:
            break
    uniq = []
    for n in c:
        if not any(abs(u["x"] - n["x"]) < 3 and abs(u["y"] - n["y"]) < 3 for u in uniq):
            uniq.append(n)
    if len(uniq) <= nth:
        MISSING.append(f"[{shot}] introuvable : {label!r}")
        return 180, 400
    n = uniq[nth]
    x = n["x"] + min(n["w"], 360 - n["x"]) / 2
    return x, n["y"] + n["h"] / 2


def box(kind, label, items=None, text=None):
    cls = {"steps": "box-steps", "important": "box-important", "tip": "box-tip", "how": "box-how"}[kind]
    h = [f'<div class="box {cls}"><div class="box-label">{esc(label)}</div>']
    if items:
        h.append('<ol class="steps">')
        for i, it in enumerate(items, 1):
            h.append(f'<li><span class="num">{i}</span><span>{rich(it)}</span></li>')
        h.append("</ol>")
    if text:
        h.append(f'<p>{rich(text)}</p>')
    h.append("</div>")
    return "".join(h)


PAGES = []


def add_page(section, body, part_label=None):
    PAGES.append(dict(section=section, body=body, part=part_label))


def screen_page(section, title, intro, shots, callouts, boxes, layout="one", part_label=None, part_pill=None):
    y = 24
    head = []
    if part_pill:
        head.append(f'<div class="pill">{esc(part_pill)}</div>')
    head.append(f'<h1>{esc(title)}</h1><p class="intro">{rich(intro)}</p>')
    y_fig = 57 if part_pill else 52
    fig, fh = figure(shots, callouts, layout, y_top=y_fig)
    boxes_html = "".join(boxes)
    body = (
        f'<div class="head" style="top:{y}mm">{"".join(head)}</div>'
        f"{fig}"
        f'<div class="boxes" style="top:{y_fig + fh + 4}mm">{boxes_html}</div>'
    )
    add_page(section, body, part_label)


# ============================================================================= CONTENU
S_PREM = "PREMIERS PAS"
S_P1 = "PARTIE 1 · DÉCOUVRIR"
S_P2 = "PARTIE 2 · COMMANDER"
S_P3 = "PARTIE 3 · SUIVRE"
S_P4 = "PARTIE 4 · MON COMPTE"
S_HOW = "COMMENT ÇA MARCHE"

# ---------------------------------------------------------------- Comment ça marche (page 2)
STATUS_STEPS = [
    ("Commande reçue", "Votre commande est enregistrée avec un numéro CMD-….",
     "Vous pouvez encore l'annuler. Si vous payez par reçu, envoyez-le maintenant."),
    ("Confirmée par téléphone", "Notre équipe vous appelle pour vérifier l'adresse et les articles.",
     "Gardez votre téléphone à portée de main : sans réponse, nous réessayons."),
    ("En préparation", "Les articles sont rassemblés et emballés (1 à 2 jours).",
     "L'annulation reste possible jusqu'à l'expédition."),
    ("Expédiée via Yalidine", "Le colis est remis au transporteur avec un numéro de suivi.",
     "Touchez « Ouvrir Yalidine » dans le suivi pour voir le colis en temps réel."),
    ("En cours de livraison", "Le livreur est en route vers votre domicile ou le bureau choisi.",
     "Préparez le montant exact si vous avez choisi le paiement à la livraison."),
    ("Livrée", "Le colis vous a été remis. La commande passe dans « Terminées ».",
     "Vous pouvez noter les produits et commander à nouveau en un geste."),
]

how1 = ['<div class="head" style="top:24mm"><div class="pill">COMMENT ÇA MARCHE</div>'
        '<h1>La vie d’une commande</h1>'
        '<p class="intro">Chaque commande suit toujours le même chemin, en six étapes. '
        'L’application vous montre où elle en est et vous prévient à chaque changement.</p></div>']
how1.append('<div class="flow" style="top:58mm">')
for i, (t, a, b) in enumerate(STATUS_STEPS, 1):
    how1.append(
        f'<div class="step"><div class="step-n">{i}</div><div class="step-body">'
        f'<div class="step-t">{esc(t)}</div><div class="step-a">{esc(a)}</div>'
        f'<div class="step-b"><b>Pour vous :</b> {esc(b)}</div></div></div>'
    )
how1.append("</div>")
how1.append(
    '<div class="boxes" style="top:178mm">'
    + box("how", "CE QUI SE PASSE EN COULISSES",
          text="La boutique ne prépare jamais un colis sans avoir confirmé la commande avec vous. "
               "Tant que l’appel n’a pas eu lieu, la commande reste « reçue » et un bandeau "
               "« Nous allons vous appeler » s’affiche dans le suivi. Si vous demandez un rappel, "
               "l’heure convenue y apparaît.")
    + box("important", "IMPORTANT",
          text="Une commande annulée (par vous ou faute de confirmation) libère immédiatement les articles "
               "pour les autres clients : le stock est réservé dès la commande, pas à la livraison.")
    + '</div>'
)
add_page(S_HOW, "".join(how1))

# ---------------------------------------------------------------- Comment ça marche (page 3)
how2 = ['<div class="head" style="top:24mm"><div class="pill">COMMENT ÇA MARCHE</div>'
        '<h1>Payer, se faire livrer, économiser</h1>'
        '<p class="intro">Les règles simples que l’application applique à chaque commande.</p></div>']
how2.append('<div class="cards2" style="top:55mm">')
how2.append(
    '<div class="card"><div class="card-t">Paiement à la livraison</div>'
    '<p>Vous ne payez rien dans l’application. Le montant total (articles + frais de livraison, '
    'remise déduite) est réglé <b>en espèces au livreur</b>, à domicile ou au bureau Yalidine.</p>'
    '<p class="muted">Le plus simple : aucune démarche avant l’appel de confirmation.</p></div>'
    '<div class="card"><div class="card-t">Paiement par reçu</div>'
    '<p>Vous faites un <b>virement CCP, BaridiMob ou bancaire</b> vers le compte affiché, puis vous '
    'envoyez la photo ou le PDF du reçu depuis l’application.</p>'
    '<p class="muted">Un membre de l’équipe vérifie le reçu (24 h ouvrées). Approuvé : la commande '
    'est préparée. Refusé : le motif s’affiche et vous pouvez renvoyer un reçu.</p></div>'
)
how2.append("</div>")
how2.append('<div class="cards2" style="top:112mm">')
how2.append(
    '<div class="card"><div class="card-t">Livraison Yalidine</div>'
    '<p><b>À domicile</b> : 2 à 4 jours ouvrés, livré à l’adresse choisie.<br>'
    '<b>En bureau Yalidine</b> : 2 à 3 jours ouvrés, vous retirez le colis au point relais choisi, '
    'souvent moins cher.</p>'
    '<p class="muted">Les frais dépendent de la <b>wilaya</b> de l’adresse et du mode choisi : ils sont '
    'affichés avant de confirmer. Certaines wilayas ne sont pas desservies, l’application vous le dit '
    'dès la saisie de l’adresse.</p></div>'
    '<div class="card"><div class="card-t">Stock et précommande</div>'
    '<p><b>Disponible</b> : l’article part immédiatement.<br>'
    '<b>Rupture de stock</b> : impossible à commander pour le moment.<br>'
    '<b>Précommande</b> : l’article est en réapprovisionnement ; un délai est indiqué et vous pouvez '
    'le commander quand même.</p>'
    '<p class="muted">Le prix et la disponibilité sont revérifiés au moment de confirmer : si un article '
    'vient de partir, l’application vous le signale plutôt que d’accepter une commande impossible.</p></div>'
)
how2.append("</div>")
how2.append('<div class="cards2" style="top:169mm">')
how2.append(
    '<div class="card"><div class="card-t">Codes promo et offres</div>'
    '<p>Un code se saisit sur l’écran de confirmation. Il peut offrir un <b>montant fixe</b>, un '
    '<b>pourcentage</b> ou la <b>livraison</b>. Chaque code a des conditions : minimum d’achat, date '
    'de fin, nombre d’utilisations par personne.</p>'
    '<p class="muted">Un seul code par commande. Les remises « -10 % » affichées sur les produits sont '
    'déjà comprises dans le prix affiché en rose.</p></div>'
    '<div class="card"><div class="card-t">Sans compte ou connecté ?</div>'
    '<p>Sans compte, vous parcourez tout le catalogue, remplissez un panier et gardez des favoris '
    '<b>sur ce téléphone</b>. Commander demande un compte : à la connexion, panier et favoris sont '
    '<b>fusionnés</b> avec ceux de votre compte, rien n’est perdu.</p>'
    '<p class="muted">Votre session reste ouverte d’un lancement à l’autre, jusqu’à ce que vous vous '
    'déconnectiez.</p></div>'
)
how2.append("</div>")
add_page(S_HOW, "".join(how2))

# ---------------------------------------------------------------- Premiers pas
screen_page(
    S_PREM, "Première ouverture",
    "Quatre écrans présentent Wladi, la boutique des enfants de 0 à 18 ans : vêtements, école, jouets, sport… "
    "Aucun compte n’est nécessaire pour découvrir le catalogue.",
    ["01_onboarding", "01d_onboarding4"],
    [
        dict(n=1, shot=0, lab="Passer", side="L", t="Passer", d="Va directement à l’accueil, en invité."),
        dict(n=2, shot=0, x=180, y=530, side="L", t="Repères", d="Quatre écrans : bienvenue, âge des enfants, goûts, livraison."),
        dict(n=3, shot=0, lab="Suivant", side="L", t="Suivant", d="Écran suivant."),
        dict(n=4, shot=1, x=180, y=660, side="R", t="Livré chez vous", d="Paiement à la livraison et suivi du colis."),
        dict(n=5, shot=1, lab="Commencer", side="R", t="Commencer", d="Ouvre la création de compte (étape 1 sur 4)."),
    ],
    [
        box("steps", "ÉTAPES", [
            "Faites défiler les quatre écrans avec **Suivant (3)**, ou touchez **Passer (1)** pour visiter en invité.",
            "Sur le dernier écran, **Commencer (5)** lance l’inscription en quatre étapes.",
        ]),
        box("tip", "BON À SAVOIR",
            text="Cette présentation ne s’affiche qu’à la première ouverture. Vous pouvez parcourir toute la "
                 "boutique sans compte : la connexion n’est demandée qu’au moment de commander."),
    ],
    layout="two", part_label=S_PREM, part_pill="PREMIERS PAS",
)

screen_page(
    S_PREM, "Créer un compte (étapes 1 et 2)",
    "L’inscription se fait en quatre étapes ; le compteur « Étape n sur 4 » en haut à droite indique où vous en êtes. "
    "Les deux premières créent le compte et vérifient l’adresse email.",
    ["38c_register_filled", "40_verify"],
    [
        dict(n=1, shot=0, x=296, y=28, side="L", t="Étape 1 sur 4", d="Le compteur du parcours."),
        dict(n=2, shot=0, x=103, y=192, side="L", t="Prénom et nom", d="Ceux qui figureront sur le colis."),
        dict(n=3, shot=0, x=184, y=271, side="L", t="Adresse email", d="Votre identifiant de connexion."),
        dict(n=4, shot=0, x=184, y=350, side="L", t="Téléphone", d="Obligatoire : il sert à l’appel de confirmation."),
        dict(n=5, shot=0, x=180, y=468, side="L", t="Mot de passe", d="8 caractères minimum, à confirmer en dessous."),
        dict(n=6, shot=0, x=34, y=561, side="L", t="Conditions", d="À accepter pour créer le compte."),
        dict(n=7, shot=0, x=180, y=685, side="L", t="Créer mon compte", d="Envoie le code de vérification."),
        dict(n=8, shot=1, x=184, y=195, side="R", t="Code à 6 chiffres", d="Reçu par email, valable 10 minutes."),
        dict(n=9, shot=1, x=180, y=267, side="R", t="Vérifier", d="Active le compte et passe à l’étape 3."),
        dict(n=10, shot=1, x=180, y=348, side="R", t="Renvoyer le code", d="Possible après 60 secondes."),
    ],
    [
        box("steps", "ÉTAPES", [
            "Touchez **Commencer** (dernier écran de présentation) ou **S’inscrire** sur l’écran de connexion.",
            "Remplissez le formulaire **(2–5)**, cochez les conditions **(6)** et touchez **Créer mon compte (7)**.",
            "Saisissez le code reçu par email **(8)** et touchez **Vérifier (9)**.",
        ]),
        box("important", "IMPORTANT",
            text="Sans vérification, le compte ne peut pas se connecter. Rien reçu ? Vérifiez vos spams, puis touchez "
                 "**Renvoyer le code (10)**. Un email ou un numéro déjà utilisé est signalé en rouge sous le champ."),
    ],
    layout="two", part_label=S_PREM,
)

screen_page(
    S_PREM, "Vos enfants et leurs goûts (étapes 3 et 4)",
    "Deux étapes facultatives, pour que Wladi vous propose d’abord ce qui convient à vos enfants. "
    "Tout reste modifiable plus tard depuis votre profil.",
    ["41b_children_filled", "42b_interests_selected"],
    [
        dict(n=1, shot=0, lab="Pour qui achetons-nous ?", side="L", t="Pour qui achetons-nous ?", d="Une fiche par enfant."),
        dict(n=2, shot=0, x=184, y=328, side="L", t="Prénom", d="Facultatif."),
        dict(n=3, shot=0, lab="Fille", side="L", t="Genre", d="Garçon ou Fille."),
        dict(n=4, shot=0, lab="6–9 ans", side="L", t="Tranche d’âge", d="0-2, 3-5, 6-9, 10-13 ou 14-18 ans."),
        dict(n=5, shot=0, lab="Ajouter un enfant", side="L", t="Ajouter un enfant", d="Jusqu’à 10 enfants."),
        dict(n=6, shot=1, lab="Qu’est-ce qui leur plaît ?", side="R", t="Qu’est-ce qui leur plaît ?", d="Les centres d’intérêt."),
        dict(n=7, shot=1, lab="École", side="R", t="Puces de couleur", d="Touchez pour choisir ; touchez encore pour retirer."),
        dict(n=8, shot=1, lab="Continuer", side="R", t="Continuer", d="Enregistre et passe à la suite."),
        dict(n=9, shot=1, lab="Passer", side="R", t="Passer", d="Étape facultative, à faire plus tard."),
    ],
    [
        box("steps", "ÉTAPES", [
            "Pour chaque enfant, choisissez le **genre (3)** et la **tranche d’âge (4)** ; le prénom est facultatif.",
            "**Continuer**, puis touchez les **centres d’intérêt (7)** de la famille et **Continuer (8)**.",
        ]),
        box("how", "À QUOI ÇA SERT ?",
            text="L’accueil affiche une section **« Pour vos enfants »** avec les produits adaptés à leur âge, à leur genre "
                 "et à vos centres d’intérêt. Rien n’est obligatoire : sans enfant renseigné, l’accueil reste général."),
    ],
    layout="two", part_label=S_PREM,
)

screen_page(
    S_PREM, "Notifications et adresse",
    "Deux invitations terminent l’inscription : recevoir les notifications et enregistrer votre adresse de livraison. "
    "Chacune peut être remise à plus tard.",
    ["43_notifications", "44_address"],
    [
        dict(n=1, shot=0, lab="Ne ratez aucune bonne affaire", side="L", t="Notifications", d="Suivi des commandes, offres de la rentrée, nouveautés."),
        dict(n=2, shot=0, lab="Activer les notifications", side="L", t="Activer", d="Le téléphone demande votre autorisation."),
        dict(n=3, shot=0, lab="Plus tard", side="L", t="Plus tard", d="Activables ensuite dans Profil → Paramètres."),
        dict(n=4, shot=1, lab="Où devons-nous livrer ?", side="R", t="Où devons-nous livrer ?", d="Pour connaître délais et frais de livraison."),
        dict(n=5, shot=1, lab="Ajouter mon adresse", side="R", t="Ajouter mon adresse", d="Ouvre le formulaire d’adresse (wilaya, commune, rue)."),
        dict(n=6, shot=1, lab="Plus tard", side="R", t="Plus tard", d="L’adresse sera demandée à la première commande."),
    ],
    [
        box("steps", "ÉTAPES", [
            "Touchez **Activer les notifications (2)** puis acceptez la demande du téléphone, ou **Plus tard (3)**.",
            "Touchez **Ajouter mon adresse (5)**, remplissez et enregistrez, ou **Plus tard (6)**.",
        ]),
        box("tip", "BON À SAVOIR",
            text="Les notifications vous préviennent à chaque étape de votre commande (confirmation, expédition, "
                 "livraison). Vous pouvez les couper à tout moment, canal par canal (push, email, SMS)."),
    ],
    layout="two", part_label=S_PREM,
)

screen_page(
    S_PREM, "Tout est prêt !",
    "L’inscription est terminée. L’accueil s’ouvre, avec une section qui vous est propre : « Pour vos enfants ».",
    ["45_done", "02d_home_kids"],
    [
        dict(n=1, shot=0, lab="Tout est prêt !", side="L", t="Tout est prêt !", d="Votre compte est créé et vérifié."),
        dict(n=2, shot=0, lab="C’est parti", side="L", t="C’est parti", d="Ouvre l’accueil (ou l’écran que vous visitiez)."),
        dict(n=3, shot=1, lab="Pour vos enfants", side="R", t="Pour vos enfants", d="Produits choisis d’après l’âge et le genre de vos enfants et vos centres d’intérêt."),
        dict(n=4, shot=1, x=90, y=330, side="R", t="Carte produit", d="Touchez pour ouvrir la fiche ; faites glisser pour voir la suite."),
        dict(n=5, shot=1, lab="Nouveautés", side="R", t="Les autres sections", d="Nouveautés, Offres du jour, Meilleures ventes…"),
    ],
    [
        box("how", "UNE SÉLECTION QUI ÉVOLUE",
            text="« Pour vos enfants » apparaît sur l’onglet principal de l’accueil quand vous êtes connecté et que vous "
                 "avez renseigné au moins un enfant ou un centre d’intérêt. Modifiez-les dans **Profil → Mes enfants** "
                 "ou **Centres d’intérêt** : la sélection suit."),
        box("tip", "BON À SAVOIR",
            text="Tirez l’accueil vers le bas pour l’actualiser, par exemple juste après vous être connecté."),
    ],
    layout="two", part_label=S_PREM,
)

screen_page(
    S_PREM, "Se connecter",
    "Un seul écran de connexion. Il s’ouvre depuis l’onglet Profil, ou automatiquement quand une action "
    "demande un compte (commander, voir ses commandes).",
    ["06_profile_guest", "39_forgot"],
    [
        dict(n=1, shot=0, lab="votre@email.com", side="L", t="Adresse email", d="Celle utilisée à l’inscription."),
        dict(n=2, shot=0, lab="Votre mot de passe", side="L", t="Mot de passe", d="L’œil affiche ou masque la saisie."),
        dict(n=3, shot=0, lab="Se connecter", side="L", t="Se connecter", d="Ouvre votre espace et récupère vos données."),
        dict(n=4, shot=0, lab="Continuer avec Google", side="L", t="Continuer avec Google", d="Connexion avec votre compte Google."),
        dict(n=5, shot=0, lab="S'inscrire", side="L", t="S’inscrire", d="Créer un compte (pages précédentes)."),
        dict(n=6, shot=0, lab="Continuer sans compte", nth=1, side="L", t="Continuer sans compte", d="Parcourir la boutique en invité."),
        dict(n=7, shot=1, lab="votre@email.com", side="R", t="Mot de passe oublié", d="Saisissez l’email du compte."),
        dict(n=8, shot=1, lab="Envoyer le code", side="R", t="Envoyer le code", d="Un code arrive par email ; choisissez ensuite un nouveau mot de passe."),
    ],
    [
        box("steps", "POUR VOUS CONNECTER", [
            "Saisissez votre **adresse email (1)** et votre **mot de passe (2)**.",
            "Touchez **Se connecter (3)**. Votre panier et vos favoris d’invité sont fusionnés avec votre compte.",
        ]),
        box("tip", "BON À SAVOIR",
            text="Mot de passe oublié ? Touchez le lien sous le champ : un code vous est envoyé, puis vous choisissez "
                 "un nouveau mot de passe. Votre session reste ouverte entre deux lancements de l’application."),
    ],
    layout="two", part_label=S_PREM,
)

# ---------------------------------------------------------------- Partie 1 · Découvrir
screen_page(
    S_P1, "L’accueil",
    "L’accueil rassemble les opérations du moment, les catégories et les sélections. "
    "La barre du bas donne accès aux cinq sections de l’application.",
    ["02_home_loggedin"],
    [
        dict(n=1, lab="Favoris", side="L", t="Favoris", d="Les produits que vous avez marqués d’un cœur."),
        dict(n=2, lab="Notifications", side="R", t="Notifications", d="La pastille indique le nombre de messages non lus."),
        dict(n=3, x=150, y=70, side="L", t="Recherche", d="Par mots-clés, ou par photo avec l’icône appareil photo."),
        dict(n=4, lab="Chaussures", side="R", t="Univers", d="Filtrent tout l’accueil : vêtements, école, jouets…"),
        dict(n=5, x=120, y=230, side="L", t="Bannières", d="Les opérations en cours, comme la rentrée scolaire."),
        dict(n=6, lab="Puériculture", side="R", t="Catégories", d="Touchez une bulle pour ouvrir la liste des produits."),
        dict(n=7, x=90, y=640, side="L", t="Sections", d="Pour vos enfants, Nouveautés, Offres du jour, Meilleures ventes, Découvrir."),
        dict(n=8, x=252, y=760, side="R", t="Barre du bas", d="Accueil, Catégories, Recherche, Panier (avec compteur) et Profil."),
    ],
    [
        box("steps", "LES CINQ SECTIONS", [
            "**Accueil** — sélections du moment et promotions.",
            "**Catégories** — tout le catalogue, univers par univers.",
            "**Recherche** — mots-clés, filtres (dont l’âge) et tri.",
            "**Panier** — vos articles et le bouton Commander.",
            "**Profil** — commandes, enfants, favoris, adresses, paramètres.",
        ]),
        box("tip", "BON À SAVOIR",
            text="Tirez l’écran vers le bas pour actualiser. Le bouton « + » d’une carte produit l’ajoute au panier "
                 "en un geste (taille et couleur par défaut) ; ouvrez la fiche pour choisir."),
    ],
    layout="one", part_label=S_P1, part_pill="PARTIE 1 — DÉCOUVRIR",
)

screen_page(
    S_P1, "Les catégories",
    "L’onglet Catégories présente le catalogue par univers, puis par sous-catégorie. "
    "Chaque liste de produits se filtre et se trie.",
    ["03_categories", "08d_category_results"],
    [
        dict(n=1, shot=0, x=180, y=135, side="L", t="Bandeau", d="Message promotionnel du moment."),
        dict(n=2, shot=0, x=45, y=330, side="L", t="Univers", d="Vêtements, Chaussures, École, Jouets… et l’entrée Marques."),
        dict(n=3, shot=0, lab="Bébé", side="L", t="Sous-catégories", d="Touchez une image pour voir ses produits."),
        dict(n=4, shot=0, lab="Tout voir", side="L", t="Tout voir", d="Tous les produits de l’univers."),
        dict(n=5, shot=1, lab="Filtrer", side="R", t="Filtrer", d="Le chiffre indique le nombre de filtres actifs."),
        dict(n=6, shot=1, lab="Trier", side="R", t="Trier", d="Pertinence, nouveautés, prix, popularité, notes."),
        dict(n=7, shot=1, x=265, y=300, side="R", t="Carte produit", d="Remise, cœur, ajout rapide « + », ventes, note et prix."),
    ],
    [
        box("steps", "ÉTAPES", [
            "Touchez un **univers (2)** dans la colonne de gauche.",
            "Touchez une **sous-catégorie (3)** ou **Tout voir (4)** : la liste s’ouvre.",
            "Affinez avec **Filtrer (5)** et **Trier (6)**.",
        ]),
        box("tip", "BON À SAVOIR",
            text="Le prix en rose est le prix actuel ; le prix barré est l’ancien prix. La mention "
                 "« Rupture de stock » apparaît sur l’image quand un article n’est plus disponible."),
    ],
    layout="two", part_label=S_P1,
)

screen_page(
    S_P1, "Rechercher et filtrer par âge",
    "Tapez un mot, choisissez une suggestion ou photographiez un article. Les filtres se combinent, dont "
    "l’**âge** de l’enfant, et le compteur rappelle combien sont actifs.",
    ["08_results", "08b_filters"],
    [
        dict(n=1, shot=0, x=150, y=49, side="L", t="Champ de recherche", d="Modifiable à tout moment. L’appareil photo lance la recherche par image."),
        dict(n=2, shot=0, lab="1 résultat", side="L", t="Résultats", d="Nombre d’articles trouvés."),
        dict(n=3, shot=0, lab="Trier", side="L", t="Trier", d="Pertinence, nouveautés, prix, popularité, mieux notés."),
        dict(n=4, shot=0, x=94, y=300, side="L", t="Carte produit", d="Touchez pour ouvrir la fiche."),
        dict(n=5, shot=1, lab="Tout effacer", side="R", t="Tout effacer", d="Retire tous les filtres."),
        dict(n=6, shot=1, lab="Prix", side="R", t="Prix, disponibilité, marque", d="Minimum et maximum, articles en stock, marques."),
        dict(n=7, shot=1, lab="Tailles", side="R", t="Tailles et couleurs", d="Plusieurs choix possibles (« 4 ans », « 6 ans »…)."),
        dict(n=8, shot=1, lab="Âge", side="R", t="Âge", d="Les tranches d’âge des produits : 3-5 ans, 6-9 ans…"),
        dict(n=9, shot=1, lab="Appliquer les filtres", side="R", t="Appliquer les filtres", d="Met la liste à jour."),
    ],
    [
        box("steps", "ÉTAPES", [
            "Onglet Recherche : tapez un mot dans le **champ (1)** et validez, ou touchez une suggestion.",
            "Touchez **Filtrer**, choisissez par exemple l’**âge (8)** de votre enfant, puis **Appliquer (9)**.",
            "Touchez **Trier (3)** pour changer l’ordre.",
        ]),
        box("tip", "BON À SAVOIR",
            text="Un produit sans tranche d’âge convient à tous les âges : il reste affiché quel que soit le filtre. "
                 "Vos dernières recherches restent sur l’écran Recherche pour les relancer d’un geste."),
    ],
    layout="two", part_label=S_P1,
)

screen_page(
    S_P1, "La fiche produit",
    "Photos, prix, tailles, couleurs, frais de livraison, description et avis : tout ce qu’il faut pour "
    "décider, puis un bouton pour ajouter au panier.",
    ["19_product_top", "19b_product_mid"],
    [
        dict(n=1, shot=0, lab="Retour", side="L", t="Retour / Partager", d="L’icône en haut à droite partage le lien du produit."),
        dict(n=2, shot=0, lab="Retirer des favoris", side="L", t="Cœur", d="Ajoute aux favoris (plein : déjà en favori)."),
        dict(n=3, shot=0, lab="Robe fleurie à volants", side="L", t="Nom, catégorie, note", d="« Disponible » ou « Précommande » à droite."),
        dict(n=4, shot=0, lab="3200.00 DZD", side="L", t="Prix", d="Prix actuel, remise et ancien prix barré."),
        dict(n=5, shot=0, lab="Taille", side="L", t="Taille et couleur", d="Obligatoires avant l’ajout au panier."),
        dict(n=6, shot=0, lab="Ajouter au panier", side="L", t="Quantité et Ajouter", d="Choisissez la quantité puis touchez Ajouter au panier."),
        dict(n=7, shot=1, lab="Livraison Yalidine", side="R", t="Livraison", d="Frais à domicile et en bureau, délai, paiement à la livraison possible."),
        dict(n=8, shot=1, lab="Description", side="R", t="Description", d="Matière, conseil de taille selon l’âge, entretien."),
        dict(n=9, shot=1, lab="Détails", side="R", t="Détails et plus bas", d="Marque, coupe, saison ; puis avis clients et produits similaires."),
    ],
    [
        box("steps", "AJOUTER AU PANIER", [
            "Choisissez la **taille et la couleur (5)**, puis la **quantité (6)**.",
            "Touchez **Ajouter au panier** : une fenêtre confirme et propose **Voir le panier**.",
        ]),
        box("important", "IMPORTANT",
            text="Les tailles enfant sont exprimées en âge (« 4 ans », « 12 mois ») : en cas de doute, lisez le conseil "
                 "de taille de la description. Un article en **précommande** affiche son délai ; il partira dès son retour en stock."),
    ],
    layout="two", part_label=S_P1,
)

screen_page(
    S_P1, "Les favoris",
    "Le cœur des cartes et des fiches met un produit de côté. Retrouvez-les depuis l’icône cœur de l’accueil "
    "ou depuis votre profil.",
    ["13_favorites", "07_favorites_guest"],
    [
        dict(n=1, shot=0, lab="Retirer des favoris", side="L", t="Cœur plein", d="Produit en favori. Touchez-le à nouveau pour le retirer."),
        dict(n=2, shot=0, lab="Ajouter au panier", side="L", t="Ajout rapide", d="Le « + » met le produit au panier sans ouvrir la fiche."),
        dict(n=3, shot=0, x=60, y=342, side="L", t="Prix et remise", d="Toujours à jour, même si le prix a changé."),
        dict(n=4, shot=1, lab="Se connecter", side="R", t="Sans compte", d="Les favoris restent sur ce téléphone. « Se connecter » les rattache à votre compte."),
        dict(n=5, shot=1, lab="Aucun favori", side="R", t="Liste vide", d="Touchez le cœur d’un produit pour le retrouver ici."),
    ],
    [
        box("steps", "ÉTAPES", [
            "Touchez le **cœur** d’une carte ou d’une fiche produit.",
            "Ouvrez la liste depuis l’**icône cœur** en haut de l’accueil ou **Profil → Favoris**.",
        ]),
        box("tip", "BON À SAVOIR",
            text="Un produit retiré du catalogue disparaît de vos favoris. À la connexion, les favoris enregistrés "
                 "en invité sont ajoutés à ceux de votre compte."),
    ],
    layout="two", part_label=S_P1,
)

# ---------------------------------------------------------------- Partie 2 · Commander
screen_page(
    S_P2, "Le panier",
    "Le panier garde vos articles, même entre deux visites. Seuls les articles cochés sont comptés dans "
    "le total et envoyés à la commande.",
    ["20_added_sheet", "18b_cart3"],
    [
        dict(n=1, shot=0, lab="Ajouté au panier", side="L", t="Ajouté au panier", d="Confirmation avec la taille, la couleur et la quantité."),
        dict(n=2, shot=0, lab="Voir le panier", side="L", t="Voir le panier", d="Ouvre l’onglet Panier."),
        dict(n=3, shot=0, lab="Continuer mes achats", side="L", t="Continuer mes achats", d="Referme la fenêtre."),
        dict(n=4, shot=1, lab="Tout", side="R", t="Tout", d="Coche ou décoche tous les articles."),
        dict(n=5, shot=1, x=22, y=230, side="R", t="Case", d="Un article décoché reste au panier mais n’est pas commandé."),
        dict(n=6, shot=1, x=310, y=245, side="R", t="Quantité", d="− et + ; la corbeille rouge retire la ligne."),
        dict(n=7, shot=1, x=60, y=675, side="R", t="Total", d="Des articles cochés, avec l’économie réalisée."),
        dict(n=8, shot=1, lab="Commander (2)", side="R", t="Commander (n)", d="Lance la commande des articles cochés."),
    ],
    [
        box("steps", "ÉTAPES", [
            "Vérifiez les **quantités (6)** et cochez les articles à commander **(4–5)**.",
            "Touchez **Commander (8)**. Sans compte, l’écran de connexion s’ouvre d’abord.",
        ]),
        box("important", "IMPORTANT",
            text="Un article devenu indisponible ou dont le stock est insuffisant est signalé sur sa ligne et bloque "
                 "le bouton Commander : baissez la quantité ou décochez-le. Un même article est limité à 10 exemplaires."),
    ],
    layout="two", part_label=S_P2, part_pill="PARTIE 2 — COMMANDER",
)

screen_page(
    S_P2, "Livraison et paiement",
    "Choisissez où le colis sera livré, comment, et comment vous réglez. Les frais s’affichent avant "
    "de continuer.",
    ["21_delivery", "21c_payment_info"],
    [
        dict(n=1, shot=0, lab="Yacine Beloufa", side="L", t="Adresse", d="Celle par défaut. « Changer d’adresse » pour en choisir ou en créer une autre."),
        dict(n=2, shot=0, lab="Livraison à domicile", side="L", t="À domicile", d="2 à 4 jours ouvrés, livraison Yalidine."),
        dict(n=3, shot=0, lab="Retrait en bureau Yalidine", side="L", t="Bureau Yalidine", d="Retrait en point relais, moins cher ; choisissez ensuite le bureau."),
        dict(n=4, shot=0, lab="Paiement à la livraison", side="L", t="Paiement à la livraison", d="Vous payez en espèces à la réception."),
        dict(n=5, shot=0, lab="Continuer", side="L", t="Continuer", d="Passe au récapitulatif."),
        dict(n=6, shot=1, lab="Paiement par reçu", side="R", t="Paiement par reçu", d="BaridiMob, CCP ou virement bancaire."),
        dict(n=7, shot=1, x=180, y=690, side="R", t="Informations de virement", d="Le compte à créditer. Faites le virement du montant total."),
        dict(n=8, shot=1, lab="Continuer", side="R", t="Reçu", d="Il sera demandé juste après la commande."),
    ],
    [
        box("steps", "ÉTAPES", [
            "Vérifiez l’**adresse (1)**, puis choisissez **domicile (2)** ou **bureau Yalidine (3)**.",
            "Choisissez le **paiement (4 ou 6)** et touchez **Continuer (5)**.",
        ]),
        box("how", "COMMENT LES FRAIS SONT CALCULÉS",
            text="Le montant dépend de la wilaya de l’adresse et du mode choisi ; il est recalculé si vous changez "
                 "d’adresse. Le délai indiqué est une estimation : le suivi précis se fait via le numéro Yalidine."),
    ],
    layout="two", part_label=S_P2,
)

screen_page(
    S_P2, "Confirmer la commande",
    "Le dernier écran avant l’envoi : relisez l’adresse et les articles, ajoutez un code promo, puis confirmez.",
    ["22_summary", "22d_coupon_applied"],
    [
        dict(n=1, shot=0, lab="Adresse de livraison", side="L", t="Adresse de livraison", d="« Ajouter une adresse de livraison » pour en changer."),
        dict(n=2, shot=0, lab="Articles", side="L", t="Articles", d="Taille, couleur, quantité et prix. Le crayon renvoie au panier."),
        dict(n=3, shot=0, lab="Votre code", side="L", t="Code promo", d="Saisissez le code puis touchez Appliquer."),
        dict(n=4, shot=0, lab="Confirmer la commande", side="L", t="Confirmer la commande", d="Envoie la commande. Aucun paiement n’est pris dans l’application."),
        dict(n=5, shot=1, lab="Code « WLADI10 » appliqué", side="R", t="Code appliqué", d="Le nom de l’offre s’affiche ; « Retirer » l’enlève."),
        dict(n=6, shot=1, lab="Retirer", side="R", t="Retirer", d="Enlève le code ; plus bas, le récapitulatif montre la remise et le total."),
        dict(n=7, shot=1, lab="Confirmer la commande", side="R", t="Confirmer", d="Le total tient compte de la remise."),
    ],
    [
        box("steps", "UTILISER UN CODE PROMO", [
            "Saisissez le code dans le champ **Code promo (3)** et touchez **Appliquer**.",
            "Vérifiez la remise affichée sous le code **(5)** et dans le récapitulatif, puis **Confirmer la commande (4)**.",
        ]),
        box("tip", "BON À SAVOIR",
            text="Un code refusé affiche la raison sous le champ : inconnu, expiré, minimum d’achat non atteint ou déjà "
                 "utilisé. Vos codes disponibles sont listés dans **Profil → Offres et codes promo**."),
    ],
    layout="two", part_label=S_P2,
)

screen_page(
    S_P2, "Commande passée et envoi du reçu",
    "Votre commande a un numéro. Si vous avez choisi le paiement par reçu, envoyez-le tout de suite : "
    "la préparation commence après sa validation.",
    ["23_placed", "24_receipt_screen"],
    [
        dict(n=1, shot=0, x=180, y=120, side="L", t="Numéro de commande", d="À conserver ; il apparaît dans toutes les notifications."),
        dict(n=2, shot=0, x=180, y=260, side="L", t="Validation du paiement", d="Affiché seulement pour le paiement par reçu."),
        dict(n=3, shot=0, lab="Envoyer mon reçu", side="L", t="Envoyer mon reçu", d="Ouvre l’écran de droite."),
        dict(n=4, shot=0, x=180, y=600, side="L", t="Et maintenant ?", d="Les étapes qui suivent."),
        dict(n=5, shot=0, lab="Suivre ma commande", side="L", t="Suivre ma commande", d="Ouvre le suivi détaillé."),
        dict(n=6, shot=1, lab="Informations de virement", side="R", t="Informations de virement", d="Rappel du compte à créditer."),
        dict(n=7, shot=1, lab="Ajoutez la photo ou le PDF de votre reçu", side="R", t="Aperçu", d="Votre reçu s’affiche ici avant l’envoi."),
        dict(n=8, shot=1, lab="Galerie", side="R", t="Photo, Galerie, PDF", d="Prenez une photo ou importez un fichier (5 Mo max)."),
        dict(n=9, shot=1, lab="Envoyer le reçu", side="R", t="Envoyer le reçu", d="Actif dès qu’un fichier est choisi."),
    ],
    [
        box("steps", "ENVOYER UN REÇU", [
            "Touchez **Envoyer mon reçu (3)**, puis **Photo, Galerie ou PDF (8)**.",
            "Vérifiez l’**aperçu (7)** et touchez **Envoyer le reçu (9)**. Le statut passe à « en attente de validation ».",
        ]),
        box("important", "IMPORTANT",
            text="La validation est faite par une personne, sous 24 h ouvrées. Reçu refusé ? Le motif s’affiche dans le "
                 "suivi et vous pouvez en renvoyer un. Le reçu peut aussi être envoyé plus tard depuis le suivi de la commande."),
    ],
    layout="two", part_label=S_P2,
)

# ---------------------------------------------------------------- Partie 3 · Suivre
screen_page(
    S_P3, "Mes achats et suivi",
    "Toutes vos commandes, classées En cours, Terminées ou Annulées. Le suivi montre l’avancement étape "
    "par étape et le numéro de colis.",
    ["14_orders", "31_tracking_shipped"],
    [
        dict(n=1, shot=0, lab="En cours", side="L", t="Onglets", d="En cours, Terminées (livrées) et Annulées."),
        dict(n=2, shot=0, x=150, y=200, side="L", t="Une commande", d="Numéro, date, articles et total. Touchez pour ouvrir le suivi."),
        dict(n=3, shot=0, x=300, y=150, side="L", t="Statut", d="L’étape en cours : reçue, confirmée, expédiée, livrée…"),
        dict(n=4, shot=1, lab="Numéro de commande", side="R", t="Statut actuel", d="Numéro et étape de la commande."),
        dict(n=5, shot=1, lab="Ouvrir Yalidine →", side="R", t="N° de suivi Yalidine", d="« Ouvrir Yalidine » affiche le colis chez le transporteur."),
        dict(n=6, shot=1, x=180, y=400, side="R", t="Progression", d="Six étapes horodatées ; les étapes à venir sont grisées."),
        dict(n=7, shot=1, x=180, y=700, side="R", t="Articles et adresse", d="Puis les boutons Commander à nouveau, Annuler ou Laisser un avis."),
    ],
    [
        box("steps", "SUIVRE UNE COMMANDE", [
            "**Profil → Mes achats**, puis touchez la **commande (2)**.",
            "Lisez la **progression (6)** ; après expédition, touchez **Ouvrir Yalidine (5)**.",
        ]),
        box("tip", "BON À SAVOIR",
            text="Tirez l’écran vers le bas pour actualiser. Tant que la commande est « reçue », un bandeau rappelle "
                 "que nous allons vous appeler ; pour un paiement par reçu, un bandeau rappelle d’envoyer le reçu."),
    ],
    layout="two", part_label=S_P3, part_pill="PARTIE 3 — SUIVRE",
)

screen_page(
    S_P3, "Annuler, recommander, donner son avis",
    "Depuis le suivi : annulez tant que le colis n’est pas parti, recommandez les mêmes articles en un geste, "
    "ou notez un produit livré.",
    ["26_cancel_popup", "29b_write_review"],
    [
        dict(n=1, shot=0, lab="Commande passée par erreur", side="L", t="Motif", d="Choisissez la raison de l’annulation."),
        dict(n=2, shot=0, x=180, y=625, side="L", t="Commentaire", d="Facultatif, utile pour nous aider à progresser."),
        dict(n=3, shot=0, lab="Continuer", side="L", t="Continuer", d="Une confirmation est demandée avant d’annuler."),
        dict(n=4, shot=0, lab="Garder ma commande", side="L", t="Garder ma commande", d="Referme sans rien changer."),
        dict(n=5, shot=1, lab="Note 5.0 sur 5", side="R", t="Note", d="De 1 à 5 étoiles."),
        dict(n=6, shot=1, lab="Titre (facultatif)", side="R", t="Titre et commentaire", d="Facultatifs : qualité, taille, livraison…"),
        dict(n=7, shot=1, lab="Ajouter des photos", side="R", t="Photos", d="Jusqu’à 4 photos du produit reçu."),
        dict(n=8, shot=1, lab="Enregistrer", side="R", t="Publier / Enregistrer", d="L’avis est relu avant d’apparaître sur la fiche."),
    ],
    [
        box("steps", "DONNER SON AVIS", [
            "Ouvrez une commande **livrée** et touchez **Laisser un avis** (ou **Voir / modifier mes avis**) ; choisissez le produit.",
            "Donnez une **note (5)**, un commentaire **(6)**, des photos **(7)**, puis **Publier (8)**.",
        ]),
        box("important", "IMPORTANT",
            text="L’annulation n’est possible que **jusqu’à l’expédition** ; ensuite, contactez-nous. « Commander à nouveau » "
                 "remet les articles au panier avec les prix du jour. Seuls les produits reçus peuvent être notés, une fois par commande."),
    ],
    layout="two", part_label=S_P3,
)

screen_page(
    S_P3, "Notifications",
    "Chaque changement de statut, chaque reçu validé ou refusé et les offres importantes arrivent ici, "
    "et sur votre téléphone si les notifications push sont activées.",
    ["16_notifications"],
    [
        dict(n=1, lab="Tout marquer comme lu", side="R", t="Tout marquer comme lu", d="Retire les pastilles d’un coup."),
        dict(n=2, x=336, y=80, side="R", t="Non lue", d="Point bleu et fond clair."),
        dict(n=3, x=37, y=90, side="L", t="Type", d="Commande, promotion, produit ou information."),
        dict(n=4, x=180, y=230, side="L", t="Une notification", d="Touchez-la : la commande ou le produit concerné s’ouvre directement."),
        dict(n=5, x=180, y=480, side="R", t="Historique", d="Les plus récentes en haut ; la liste se charge en défilant."),
    ],
    [
        box("steps", "ÉTAPES", [
            "Touchez la **cloche** de l’accueil ou **Profil → Notifications**.",
            "Touchez une notification pour ouvrir l’élément concerné, ou **Tout marquer comme lu (1)**.",
        ]),
        box("tip", "BON À SAVOIR",
            text="Dans **Profil → Paramètres**, choisissez de recevoir les alertes par push, email ou SMS, et la langue des "
                 "messages. La cloche affiche le nombre de notifications non lues."),
    ],
    layout="one", part_label=S_P3,
)

# ---------------------------------------------------------------- Partie 4 · Mon compte
screen_page(
    S_P4, "Profil et paramètres",
    "L’onglet Profil regroupe vos informations, vos enfants, vos commandes et tous les réglages du compte.",
    ["11_profile", "17b_settings_low"],
    [
        dict(n=1, shot=0, x=150, y=130, side="L", t="Vous", d="Nom et téléphone ; « Modifier le profil » pour la photo, la date de naissance…"),
        dict(n=2, shot=0, x=180, y=215, side="L", t="Compteurs", d="Commandes, articles au panier et favoris."),
        dict(n=3, shot=0, lab="Mes enfants", side="L", t="Mes enfants, Centres d’intérêt", d="Ce qui personnalise votre accueil (page suivante)."),
        dict(n=4, shot=0, lab="Mes achats", side="L", t="Menu", d="Favoris, Mes achats, Offres, Notifications, Paramètres."),
        dict(n=5, shot=1, lab="Notifications par email", side="R", t="Notifications", d="Push, email, SMS : activez ce que vous voulez recevoir."),
        dict(n=6, shot=1, lab="Aide et FAQ", side="R", t="Aide et informations", d="FAQ, contact, conditions, confidentialité, mentions légales."),
        dict(n=7, shot=1, lab="Se déconnecter", side="R", t="Se déconnecter", d="Utile sur un téléphone partagé."),
        dict(n=8, shot=1, lab="Supprimer mon compte", side="R", t="Supprimer mon compte", d="Définitif, après confirmation."),
    ],
    [
        box("steps", "PARAMÈTRES", [
            "**Changer le mot de passe** : ancien, nouveau (8 caractères min.) et confirmation ; vos autres appareils sont déconnectés.",
            "**Mes adresses** : voir plus loin.",
            "**Langue des communications** : celle des emails et notifications.",
        ]),
        box("important", "IMPORTANT",
            text="La suppression du compte efface vos informations personnelles, vos adresses, vos enfants et vos centres "
                 "d’intérêt. Vos commandes passées restent traitées normalement."),
    ],
    layout="two", part_label=S_P4, part_pill="PARTIE 4 — MON COMPTE",
)

screen_page(
    S_P4, "Mes enfants et centres d’intérêt",
    "Les réponses des étapes 3 et 4 de l’inscription, modifiables à tout moment depuis le profil.",
    ["46_my_children", "47_my_interests"],
    [
        dict(n=1, shot=0, lab="Enfant 1", side="L", t="Une fiche par enfant", d="La croix retire l’enfant."),
        dict(n=2, shot=0, x=184, y=311, side="L", t="Prénom", d="Facultatif."),
        dict(n=3, shot=0, lab="Fille", side="L", t="Genre", d="Garçon ou Fille."),
        dict(n=4, shot=0, lab="6–9 ans", side="L", t="Tranche d’âge", d="À mettre à jour quand votre enfant grandit."),
        dict(n=5, shot=0, lab="Enregistrer", side="L", t="Enregistrer", d="Plus bas : « Ajouter un enfant »."),
        dict(n=6, shot=1, lab="Vêtements", side="R", t="Centre choisi", d="En couleur : sélectionné."),
        dict(n=7, shot=1, lab="Musique", side="R", t="Non choisi", d="Touchez pour l’ajouter."),
        dict(n=8, shot=1, lab="Enregistrer", side="R", t="Enregistrer", d="L’accueil est mis à jour."),
    ],
    [
        box("steps", "MODIFIER", [
            "**Profil → Mes enfants** : modifiez une fiche, ajoutez ou retirez un enfant, puis **Enregistrer**.",
            "**Profil → Centres d’intérêt** : touchez les puces puis **Enregistrer**.",
        ]),
        box("how", "CE QUE ÇA CHANGE",
            text="La section **« Pour vos enfants »** de l’accueil suit ces réglages (âge, genre, centres d’intérêt). "
                 "Ces informations restent privées : elles servent uniquement à vous proposer des produits adaptés."),
    ],
    layout="two", part_label=S_P4,
)

screen_page(
    S_P4, "Mes adresses",
    "Enregistrez une ou plusieurs adresses de livraison. Celle « Par défaut » est proposée automatiquement "
    "à chaque commande.",
    ["33_addresses", "34_address_form"],
    [
        dict(n=1, shot=0, lab="Par défaut", side="L", t="Par défaut", d="Proposée en premier au moment de commander."),
        dict(n=2, shot=0, x=325, y=112, side="L", t="Menu ⋮", d="Modifier, définir par défaut ou supprimer."),
        dict(n=3, shot=0, lab="Ajouter une adresse", side="L", t="Ajouter une adresse", d="Ouvre le formulaire de droite."),
        dict(n=4, shot=1, lab="Pays / région", side="R", t="Pays", d="Algérie uniquement."),
        dict(n=5, shot=1, lab="Coordonnées", side="R", t="Coordonnées", d="Prénom, nom et téléphone de la personne qui reçoit le colis."),
        dict(n=6, shot=1, lab="Wilaya", side="R", t="Wilaya puis commune", d="La liste des communes dépend de la wilaya choisie."),
        dict(n=7, shot=1, lab="Enregistrer", side="R", t="Enregistrer", d="L’adresse est disponible pour toutes vos commandes."),
    ],
    [
        box("steps", "AJOUTER UNE ADRESSE", [
            "**Profil → Paramètres → Mes adresses**, puis **Ajouter une adresse (3)**.",
            "Remplissez les champs marqués d’une étoile **(5–6)** et touchez **Enregistrer (7)**.",
        ]),
        box("tip", "BON À SAVOIR",
            text="Si la wilaya choisie n’est pas desservie, un message l’indique immédiatement. Le même formulaire "
                 "s’ouvre depuis l’étape « Où devons-nous livrer ? » de l’inscription et lors de votre première commande."),
    ],
    layout="two", part_label=S_P4,
)

screen_page(
    S_P4, "Offres et codes promo",
    "Vos codes promo disponibles et les opérations en cours, réunis sur un seul écran.",
    ["15_offers"],
    [
        dict(n=1, x=45, y=130, side="L", t="Valeur", d="Montant, pourcentage ou livraison offerte."),
        dict(n=2, x=140, y=110, side="R", t="Conditions", d="Minimum d’achat et date de fin."),
        dict(n=3, lab="Copier", side="R", t="Copier", d="Copie le code pour le coller à l’étape de confirmation."),
        dict(n=4, lab="Soldes de la rentrée", side="L", t="Opération", d="« Soldes de la rentrée » : les produits concernés et leur remise."),
        dict(n=5, lab="Voir tout", side="R", t="Voir tout", d="Tous les produits de l’opération."),
    ],
    [
        box("steps", "ÉTAPES", [
            "**Profil → Offres et codes promo**.",
            "Touchez **Copier (3)**, puis collez le code sur l’écran de confirmation de commande.",
        ]),
        box("how", "COMMENT UN CODE EST ACCEPTÉ",
            text="Au moment d’appliquer, l’application vérifie que le code est actif, que la date n’est pas dépassée, que "
                 "le montant minimum est atteint et que vous ne l’avez pas déjà utilisé. Un seul code par commande ; la "
                 "remise est recalculée si vous modifiez les articles."),
    ],
    layout="one", part_label=S_P4,
)

screen_page(
    S_P4, "Aide et contact",
    "Les réponses aux questions courantes, les documents légaux, et un formulaire pour joindre l’équipe.",
    ["36_help", "37_contact"],
    [
        dict(n=1, shot=0, lab="Questions fréquentes", side="L", t="Questions fréquentes", d="Livraison, paiement, retours…"),
        dict(n=2, shot=0, lab="Politique de retour et de remboursement", side="L", t="Politiques", d="Retours et remboursements, confidentialité, mentions légales."),
        dict(n=3, shot=0, lab="Nous contacter", side="L", t="Nous contacter", d="Réponse par email sous 48 h."),
        dict(n=4, shot=1, lab="Sujet", side="R", t="Sujet", d="Commande, paiement, livraison, produit, compte ou autre."),
        dict(n=5, shot=1, lab="Numéro de commande", side="R", t="Numéro de commande", d="Facultatif, mais il accélère la réponse."),
        dict(n=6, shot=1, lab="Message", side="R", t="Message", d="Décrivez votre demande."),
        dict(n=7, shot=1, lab="Envoyer", side="R", t="Envoyer", d="Vous recevez la réponse à l’adresse de votre compte."),
    ],
    [
        box("steps", "NOUS ÉCRIRE", [
            "**Profil → Paramètres → Nous contacter** (ou depuis l’écran Aide).",
            "Choisissez un **sujet (4)**, indiquez le **numéro de commande (5)** si besoin, rédigez votre **message (6)** et **Envoyez (7)**.",
        ]),
        box("tip", "BON À SAVOIR",
            text="Avant d’écrire, jetez un œil aux **Questions fréquentes (1)** : les délais, les frais de livraison et la "
                 "marche à suivre pour un reçu y sont expliqués."),
    ],
    layout="two", part_label=S_P4,
)

# ---------------------------------------------------------------- FAQ finale
FAQ = [
    ("Pourquoi indiquer l’âge de mes enfants ?",
     "Pour que l’accueil vous propose d’abord ce qui leur convient (section « Pour vos enfants »). C’est facultatif et modifiable dans Profil → Mes enfants."),
    ("Je n’ai pas reçu le code de vérification.",
     "Vérifiez le dossier spam, puis touchez « Renvoyer le code » (possible toutes les 60 secondes). Le code reste valable 10 minutes."),
    ("Puis-je commander sans compte ?",
     "Non : le compte sert à vous appeler, vous livrer et vous prévenir. Mais vous pouvez tout parcourir, remplir un panier et garder des favoris avant de le créer."),
    ("Quand suis-je débité ?",
     "Jamais dans l’application. Avec le paiement à la livraison, vous payez au livreur. Avec le paiement par reçu, vous faites le virement vous-même puis envoyez le reçu."),
    ("Mon reçu a été refusé, que faire ?",
     "Le motif s’affiche dans le suivi de la commande (montant, lisibilité…). Touchez « Envoyer mon reçu » pour en envoyer un nouveau."),
    ("Puis-je annuler ma commande ?",
     "Oui, depuis le suivi, tant qu’elle n’est pas expédiée. Après l’expédition, écrivez-nous via Nous contacter."),
    ("Comment suivre mon colis ?",
     "Dès l’expédition, un numéro Yalidine apparaît dans le suivi : « Ouvrir Yalidine » affiche sa position. Vous êtes aussi prévenu par notification."),
    ("Un produit est en « précommande », c’est quoi ?",
     "Il est en cours de réapprovisionnement. Vous pouvez le commander ; le délai affiché est le temps estimé avant son départ."),
    ("Le code promo est refusé.",
     "Lisez le message sous le champ : code expiré, minimum d’achat non atteint ou déjà utilisé. Vos codes valides sont dans Profil → Offres et codes promo."),
    ("Je change de téléphone.",
     "Connectez-vous avec le même email : commandes, adresses, favoris et panier vous suivent."),
]
faq = ['<div class="head" style="top:24mm"><div class="pill">QUESTIONS FRÉQUENTES</div>'
       '<h1>En cas de doute</h1><p class="intro">Les réponses courtes aux questions que l’on nous pose le plus.</p></div>',
       '<div class="faq" style="top:56mm">']
for q, a in FAQ:
    faq.append(f'<div class="qa"><div class="q">{esc(q)}</div><div class="a">{esc(a)}</div></div>')
faq.append('</div>')
add_page("QUESTIONS FRÉQUENTES", "".join(faq))

# ============================================================================= COUVERTURE + SOMMAIRE
def toc_column(title, entries):
    rows = "".join(f'<div class="toc-row"><span>{esc(t)}</span><span class="toc-n">{n:02d}</span></div>' for t, n in entries)
    return f'<div class="toc-col"><div class="toc-h">{esc(title)}</div>{rows}</div>'


def build_cover(page_numbers):
    def entries(section):
        return [(p["title"], n) for p, n in page_numbers if p["section"] == section]
    cols = [
        toc_column("COMMENT ÇA MARCHE", entries(S_HOW)) if False else "",
    ]
    how_entries = [(t, n) for (t, n) in [("La vie d’une commande", 2), ("Payer, se faire livrer, économiser", 3)]]
    cols = [
        toc_column("PREMIERS PAS", how_entries + entries(S_PREM)),
        toc_column("PARTIE 1 · DÉCOUVRIR", entries(S_P1)),
        toc_column("PARTIE 2 · COMMANDER", entries(S_P2)),
        toc_column("PARTIES 3 ET 4 · SUIVRE, MON COMPTE", entries(S_P3) + entries(S_P4) + entries("QUESTIONS FRÉQUENTES")),
    ]
    return (
        '<div class="cover">'
        '<div class="cover-mark"><img src="wladi-logo.svg" alt="Wladi"></div>'
        '<div class="cover-kicker">GUIDE D’UTILISATION · APPLICATION MOBILE</div>'
        '<h1 class="cover-title">Découvrir, commander<br>et suivre vos achats</h1>'
        '<p class="cover-sub">L’essentiel pour prendre en main Wladi, la boutique des enfants de 0 à 18 ans : '
        'inscription, achats et suivi, écran par écran.</p>'
        f'<div class="toc">{"".join(cols)}</div>'
        f'<div class="cover-foot"><span>{VERSION}</span><span>{DATE}</span></div>'
        '</div>'
    )


# ============================================================================= HTML
CSS = f"""
@font-face {{ font-family: 'Nunito Sans'; src: url('file://{FONTS}/NunitoSans-Regular.ttf'); font-weight: 400; }}
@font-face {{ font-family: 'Nunito Sans'; src: url('file://{FONTS}/NunitoSans-Medium.ttf'); font-weight: 500; }}
@font-face {{ font-family: 'Nunito Sans'; src: url('file://{FONTS}/NunitoSans-Bold.ttf'); font-weight: 700; }}
@font-face {{ font-family: 'Nunito Sans'; src: url('file://{FONTS}/NunitoSans-Black.ttf'); font-weight: 900; }}
:root {{
  --blue:#3585EB; --blue50:#F6FAFF; --blue100:#E7F1FF; --blue600:#2E72CC; --blue700:#275EAC;
  --g50:#FDFDFC; --g100:#F6F4F0; --g200:#EAE8E5; --g300:#D8D6D5; --g400:#AEABAF; --g500:#87858C; --g700:#585562; --g900:#292638;
  --green50:#F3F9F8; --green700:#457869; --yellow50:#FEFCEE; --yellow600:#B5A539; --red50:#FFECEC; --pink:#FD72A1; --pink50:#FFF5F8; --pink100:#FFE8F0; --pink600:#DD5E8A; --red600:#C62828;
}}
@page {{ size: A4; margin: 0; }}
* {{ box-sizing: border-box; }}
html, body {{ margin: 0; padding: 0; }}
body {{ font-family: 'Nunito Sans', sans-serif; color: var(--g900); letter-spacing: -0.01em; -webkit-print-color-adjust: exact; print-color-adjust: exact; }}
.page {{ position: relative; width: {PW}mm; height: {PH}mm; overflow: hidden; background: #fff; page-break-after: always; break-after: page; }}
.page:last-child {{ page-break-after: auto; break-after: auto; }}
.hdr {{ position: absolute; left: {MX}mm; right: {MX}mm; top: 9mm; height: 8mm; display: flex; align-items: center; justify-content: space-between;
  border-bottom: 0.25mm solid var(--g200); font-size: 6.6pt; letter-spacing: 0.12em; text-transform: uppercase; color: var(--g500); }}
.hdr .brand {{ display: flex; align-items: center; gap: 2.2mm; font-weight: 700; color: var(--g700); }}
.hdr .brand img {{ height: 3.4mm; }}
.hdr .brand .sep {{ width: 0.25mm; height: 3.4mm; background: var(--g300); }}
.hdr .sec {{ color: var(--blue600); font-weight: 700; }}
.ftr {{ position: absolute; left: {MX}mm; right: {MX}mm; bottom: 8mm; display: flex; justify-content: space-between; font-size: 6.6pt; letter-spacing: 0.12em;
  color: var(--g400); text-transform: uppercase; }}
.ftr .pn {{ color: var(--blue600); font-weight: 700; }}
.head {{ position: absolute; left: {MX}mm; right: {MX}mm; }}
.pill {{ display: inline-block; font-size: 6.6pt; letter-spacing: 0.14em; font-weight: 700; color: var(--blue700); background: var(--blue100);
  border-radius: 4mm; padding: 1.2mm 3mm; margin-bottom: 2.4mm; }}
h1 {{ font-size: 20pt; font-weight: 700; margin: 0 0 1.6mm; line-height: 1.1; }}
.intro {{ margin: 0; font-size: 9.2pt; color: var(--g500); line-height: 1.35; max-width: 165mm; }}
.figure {{ position: absolute; left: {MX}mm; width: {FW}mm; }}
.phone {{ position: absolute; background: var(--g900); border-radius: 7.5mm; }}
.phone img {{ position: absolute; border-radius: 5.4mm; object-fit: cover; }}
.lines {{ position: absolute; left: 0; top: 0; }}
.lines line {{ stroke: var(--blue600); stroke-width: 0.35; }}
.lines circle {{ fill: var(--blue600); stroke: #fff; stroke-width: 0.45; }}
.badge {{ position: absolute; width: 6.4mm; height: 6.4mm; border-radius: 50%; background: var(--blue600); color: #fff; font-weight: 700; font-size: 7.6pt;
  display: flex; align-items: center; justify-content: center; border: 0.5mm solid #fff; box-shadow: 0 0 0 0.3mm var(--blue600); }}
.ann {{ position: absolute; line-height: 1.22; }}
.ann-t {{ font-weight: 700; font-size: 8pt; }}
.ann-d {{ font-size: 7pt; color: var(--g500); margin-top: 0.4mm; }}
.boxes {{ position: absolute; left: {MX}mm; right: {MX}mm; display: flex; flex-direction: column; gap: 3mm; }}
.box {{ border: 0.25mm solid var(--g200); border-radius: 3.5mm; padding: 3.4mm 4.2mm 3.6mm; font-size: 9pt; line-height: 1.35; background: #fff; }}
.box p {{ margin: 0; }}
.box-label {{ font-size: 6.6pt; letter-spacing: 0.14em; font-weight: 700; color: var(--blue700); margin-bottom: 1.6mm; }}
.box-important {{ background: var(--red50); border-color: transparent; border-left: 1mm solid var(--red600); border-radius: 1.5mm 3.5mm 3.5mm 1.5mm; }}
.box-important .box-label {{ color: var(--red600); }}
.box-tip {{ background: var(--yellow50); border-color: transparent; border-left: 1mm solid var(--yellow600); border-radius: 1.5mm 3.5mm 3.5mm 1.5mm; }}
.box-tip .box-label {{ color: #8a7400; }}
.box-how {{ background: var(--blue50); border-color: transparent; border-left: 1mm solid var(--blue); border-radius: 1.5mm 3.5mm 3.5mm 1.5mm; }}
ol.steps {{ list-style: none; margin: 0; padding: 0; }}
ol.steps li {{ display: flex; gap: 2.4mm; align-items: flex-start; margin: 0 0 1.4mm; }}
ol.steps li:last-child {{ margin-bottom: 0; }}
ol.steps .num {{ flex: 0 0 5mm; height: 5mm; border-radius: 1.4mm; background: var(--g100); color: var(--g700); font-weight: 700; font-size: 7pt;
  display: flex; align-items: center; justify-content: center; margin-top: 0.3mm; }}
/* comment ça marche */
.flow {{ position: absolute; left: {MX}mm; width: {FW}mm; display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 4mm; }}
.step {{ border: 0.25mm solid var(--g200); border-radius: 3.5mm; padding: 3.5mm; display: flex; gap: 3mm; min-height: 52mm; background: #fff; }}
.step-n {{ flex: 0 0 8mm; height: 8mm; border-radius: 50%; background: var(--blue600); color: #fff; font-weight: 700; font-size: 10pt; display: flex; align-items: center; justify-content: center; }}
.step-t {{ font-weight: 700; font-size: 9.6pt; margin-bottom: 1.6mm; line-height: 1.15; }}
.step-a {{ font-size: 8pt; color: var(--g700); line-height: 1.35; margin-bottom: 2mm; }}
.step-b {{ font-size: 7.6pt; color: var(--g500); line-height: 1.35; border-top: 0.25mm solid var(--g200); padding-top: 1.8mm; }}
.step-b b {{ color: var(--blue700); }}
.cards2 {{ position: absolute; left: {MX}mm; width: {FW}mm; display: grid; grid-template-columns: 1fr 1fr; gap: 4mm; }}
.card {{ border: 0.25mm solid var(--g200); border-radius: 3.5mm; padding: 3.6mm 4mm; font-size: 8.2pt; line-height: 1.38; min-height: 48mm; background: #fff; }}
.card-t {{ font-weight: 700; font-size: 10.5pt; margin-bottom: 1.8mm; color: var(--g900); }}
.card p {{ margin: 0 0 1.6mm; }}
.card .muted {{ color: var(--g500); font-size: 7.8pt; margin: 0; }}
.faq {{ position: absolute; left: {MX}mm; width: {FW}mm; display: grid; grid-template-columns: 1fr 1fr; gap: 3.6mm; }}
.qa {{ border: 0.25mm solid var(--g200); border-radius: 3.5mm; padding: 3.4mm 4mm; }}
.q {{ font-weight: 700; font-size: 9pt; margin-bottom: 1.4mm; color: var(--blue700); }}
.a {{ font-size: 8.2pt; color: var(--g700); line-height: 1.38; }}
/* couverture */
.cover {{ position: absolute; inset: 0; background: linear-gradient(180deg, #E7F1FF 0%, #FFFFFF 42%); }}
.cover-mark {{ position: absolute; left: {MX}mm; top: 30mm; }}
.cover-mark img {{ height: 15mm; display: block; }}
.cover-kicker {{ position: absolute; left: {MX}mm; top: 92mm; font-size: 7.4pt; letter-spacing: 0.16em; font-weight: 700; color: var(--blue600); }}
.cover-kicker::before {{ content: ""; display: block; width: 14mm; height: 0.9mm; background: var(--pink); margin-bottom: 4mm; border-radius: 1mm; }}
.cover-title {{ position: absolute; left: {MX}mm; top: 104mm; font-size: 34pt; line-height: 1.05; margin: 0; width: 170mm; }}
.cover-sub {{ position: absolute; left: {MX}mm; top: 140mm; width: 150mm; font-size: 11pt; color: var(--g500); line-height: 1.4; margin: 0; }}
.toc {{ position: absolute; left: {MX}mm; right: {MX}mm; top: 172mm; border: 0.25mm solid var(--g200); border-radius: 4mm; background: #fff; padding: 6mm 7mm;
  display: grid; grid-template-columns: 1fr 1fr 1fr 1.15fr; gap: 6mm; }}
.toc-h {{ font-size: 6.6pt; letter-spacing: 0.14em; font-weight: 700; color: var(--blue700); margin-bottom: 2.4mm; }}
.toc-row {{ display: flex; justify-content: space-between; gap: 2mm; font-size: 8pt; padding: 1.5mm 0; border-bottom: 0.2mm solid var(--g200); color: var(--g700); }}
.toc-row:last-child {{ border-bottom: 0; }}
.toc-n {{ font-weight: 700; color: var(--blue600); }}
.cover-foot {{ position: absolute; left: {MX}mm; right: {MX}mm; bottom: 12mm; display: flex; justify-content: space-between; font-size: 6.8pt; letter-spacing: 0.14em;
  font-weight: 700; color: var(--blue700); border-top: 0.25mm solid var(--g200); padding-top: 3mm; }}
"""


def render():
    # numérotation : couverture = 1
    numbered = [(p, i + 2) for i, p in enumerate(PAGES)]
    for p, _ in numbered:
        # titre pour sommaire
        import re
        m = re.search(r"<h1>(.*?)</h1>", p["body"])
        p["title"] = html.unescape(re.sub(r"<.*?>", "", m.group(1))) if m else "?"
    out = ["<!doctype html><html lang='fr'><head><meta charset='utf-8'><title>Guide d’utilisation</title>",
           f"<style>{CSS}</style></head><body>"]
    out.append(f'<div class="page">{build_cover(numbered)}</div>')
    for p, n in numbered:
        out.append(
            '<div class="page">'
            f'<div class="hdr"><div class="brand"><img src="wladi-logo.svg" alt="Wladi"><span class="sep"></span>Guide d’utilisation</div><div class="sec">{esc(p["section"])}</div></div>'
            f'{p["body"]}'
            f'<div class="ftr"><span>{VERSION} · {DATE}</span><span class="pn">{n:02d}</span></div>'
            '</div>'
        )
    out.append("</body></html>")
    open(OUT_HTML, "w").write("".join(out))
    print("html ok, pages:", len(numbered) + 1)


def to_pdf():
    chrome = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    cmd = [chrome, "--headless=new", "--disable-gpu", "--no-pdf-header-footer", "--virtual-time-budget=15000",
           "--allow-file-access-from-files", f"--print-to-pdf={OUT_PDF}", f"file://{OUT_HTML}"]
    subprocess.run(cmd, check=True, capture_output=True)
    print("pdf ok:", os.path.getsize(OUT_PDF) // 1024, "KB")


if __name__ == "__main__":
    if MISSING:
        raise SystemExit("\n".join(MISSING))
    render()
    to_pdf()
