#!/usr/bin/env python3
"""Guide de connexion des services (A4 paysage) : guide.html puis PDF via Chrome headless.

Les captures (raw/{off,filled,on}.png, pleine page 1440 px CSS, ×2) et la position de chaque texte
(raw/*.json) sont produites par capture.mjs. Une pastille vise un libellé de la carte.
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
OUT_PDF = f"{ROOT}/docs/Guide_integrations.pdf"
VERSION = "VERSION 2.0"
DATE = "NOVEMBRE 2026"

PW, PH = 297, 210
MX = 14
LEFT_W = 94             # colonne « à faire »
GAP = 8
RIGHT_W = PW - 2 * MX - LEFT_W - GAP
SCREEN_W = 1440

_JSON = {}
MISSING = []


def esc(t):
    return html.escape(t, quote=False)


def rich(t):
    """**gras** -> <b>, `code` -> <code>."""
    t = esc(t)
    out, bold = [], False
    for part in t.split("**"):
        out.append(part if not bold else f"<b>{part}</b>")
        bold = not bold
    return re.sub(r"`([^`]+)`", r"<code>\1</code>", "".join(out))


def boxes_of(shot):
    if shot not in _JSON:
        _JSON[shot] = json.load(open(f"{S}/raw/{shot}.json"))
    return _JSON[shot]


def find(shot, text, within=None, nth=0):
    cands = [b for b in boxes_of(shot) if b["t"] == text or b["a"] == text]
    if within:
        x0, y0, w0, h0 = within
        cands = [b for b in cands if x0 <= b["x"] + b["w"] / 2 <= x0 + w0 and y0 <= b["y"] + b["h"] / 2 <= y0 + h0]
    if len(cands) <= nth:
        MISSING.append(f"[{shot}] introuvable : {text!r}")
        return 0, 0, 10, 10
    b = cands[nth]
    return b["x"], b["y"], b["w"], b["h"]


def card(shot, title):
    return find(shot, "__card:" + title)


def crop(shot, box, width, marks=(), cls="zoom", pad=0):
    """Capture recadrée sur `box` (px CSS), large de `width` mm ; marks = [(n, libellé | (x, y))]."""
    x, y, w, h = box
    x, y, w, h = x - pad, y - pad, w + 2 * pad, h + 2 * pad
    sc = width / w
    page_h = find(shot, "__page")[3]
    out = [f'<div class="{cls}" style="width:{width:.2f}mm;height:{h * sc:.2f}mm">'
           f'<img src="raw/{shot}.png" style="left:{-x * sc:.2f}mm;top:{-y * sc:.2f}mm;width:{SCREEN_W * sc:.2f}mm;'
           f'height:{page_h * sc:.2f}mm">']
    for n, target in marks:
        if isinstance(target, tuple):
            bx, by = target
        else:
            lx, ly, lw, lh = find(shot, target, within=box)
            is_button = any(b["t"] == target and b["tag"] == "button" for b in boxes_of(shot))
            bx, by = (lx - 2, ly + lh / 2) if is_button else (lx - 20, ly + lh / 2)
        out.append(f'<span class="badge" style="left:{(bx - x) * sc:.2f}mm;top:{(by - y) * sc:.2f}mm">{n}</span>')
    out.append("</div>")
    return "".join(out)


def steps(items, kind="num"):
    lis = "".join(f'<li><span class="{kind}">{i}</span><div>{rich(t)}</div></li>' for i, t in enumerate(items, 1))
    return f'<ol class="steps">{lis}</ol>'


def needs(items):
    return '<ul class="needs">' + "".join(f"<li>{rich(t)}</li>" for t in items) + "</ul>"


def box(label, body, kind=""):
    return f'<div class="box {kind}"><div class="box-label">{esc(label)}</div>{body}</div>'


def head(pill, title, intro):
    return (f'<div class="head"><span class="pill">{esc(pill)}</span><h1>{esc(title)}</h1>'
            f'<p class="intro">{rich(intro)}</p></div>')


def service_page(pill, title, intro, need, where, get_steps, app_steps, name, marks, after, note=None):
    off_marks = [(n, t) for n, t in marks]
    left = (box("CE QU’IL VOUS FAUT", needs(need))
            + box(f"A · {where}", steps(get_steps))
            + box("B · DANS L’APP : PARAMÈTRES › INTÉGRATIONS", steps(app_steps, "dot"), "box-how"))
    if note:
        left += box(note[0], f"<p>{rich(note[1])}</p>", note[2])
    right = ('<div class="sub">B · CE QUE VOUS REMPLISSEZ</div>'
             + crop("filled", card("filled", name), RIGHT_W, off_marks, pad=16)
             + '<div class="sub" style="margin-top:4.5mm">RÉSULTAT : LE STATUT PASSE À « CONNECTÉ »</div>'
             + crop("on", card("on", name), RIGHT_W, cls="zoom ok", pad=16)
             + f'<p class="after">{rich(after)}</p>')
    return (head(pill, title, intro)
            + f'<div class="cols"><div class="col" style="width:{LEFT_W}mm">{left}</div>'
              f'<div class="col" style="width:{RIGHT_W}mm;gap:0">{right}</div></div>')


# ----------------------------------------------------------------------------- pages
def cover():
    return (
        '<div class="cover"><div class="cover-left">'
        '<div class="cover-mark"><img src="../brand/wladi-logo.png"></div>'
        '<div class="cover-kicker">GUIDE DE MISE EN SERVICE · INTÉGRATIONS</div>'
        '<h1 class="cover-title">Connecter<br>vos services<br>à la boutique</h1>'
        '<p class="cover-sub">Ce que vous devez créer, où trouver vos identifiants, et où les saisir dans '
        'l’app. Pas à pas.</p>'
        '<div class="cover-chips"><span>Yalidine</span><span>Email</span><span>SMS</span></div>'
        '</div>'
        '<div class="cover-shot"><div class="win" style="position:absolute;inset:0">'
        '<div class="bar"><i></i><i></i><i></i><span>admin.wladi · back-office</span></div>'
        '<div class="shot"><img src="raw/on.png" style="position:absolute;left:0;top:0;width:100%"></div></div></div>'
        f'<div class="cover-foot"><span>{VERSION}</span><span>POUR LE PROPRIÉTAIRE DE LA BOUTIQUE</span><span>{DATE}</span></div>'
        '</div>'
    )


def overview():
    services = [
        ("1", "Yalidine", "Livraison", "Indispensable", "chip-err",
         "Crée les colis, donne le numéro de suivi, propose les bureaux Yalidine aux clients.",
         "Un compte Yalidine e-commerçant.", "Compte gratuit, vous payez les livraisons."),
        ("2", "Email (SMTP)", "Emails", "Indispensable", "chip-err",
         "Envoie les codes de vérification et les emails de commande.",
         "Un compte Brevo et une adresse d’expédition.", "Gratuit jusqu’à 300 emails / jour."),
        ("3", "SMS", "SMS aux clients", "Optionnel", "chip-ok",
         "Envoie des SMS aux clients qui les ont acceptés.",
         "Un compte Twilio rechargé.", "Payant, à chaque SMS."),
    ]
    cards = "".join(
        f'<div class="svc"><div class="svc-top"><span class="svc-n">{n}</span><span class="chip {cls}">{lvl}</span></div>'
        f'<div class="svc-t">{esc(t)}</div><div class="svc-k">{esc(k)}</div>'
        f'<p>{esc(d)}</p><p><b>Il vous faut :</b> {esc(need)}</p><p class="muted">{esc(cost)}</p></div>'
        for n, t, k, lvl, cls, d, need, cost in services)
    shot_w = 128
    tab = find("off", "Intégrations")
    side = find("off", "Paramètres")
    yal = card("off", "Yalidine Express")
    shot = crop("off", (0, 0, SCREEN_W, 880), shot_w, cls="win-lite",
                marks=[(1, (side[0] + side[2] - 24, side[1] + side[3] / 2)), (2, (tab[0] + tab[2] + 16, tab[1] + tab[3] / 2)),
                       (3, (yal[0], yal[1] + 60))])
    how = steps([
        "Ouvrez **Paramètres** dans le menu de gauche.",
        "Cliquez sur l’onglet **Intégrations**.",
        "Chaque service a sa carte : remplissez-la, puis cliquez sur **Connecter**. Le statut passe de "
        "« Non connecté » à **« Connecté »**.",
    ], "dot")
    right = (box("OÙ ÇA SE PASSE DANS L’APP", how, "box-how")
             + box("À NOUS ENVOYER AVANT DE COMMENCER", needs([
                 "Votre **wilaya d’expédition** : d’où partent vos colis (réglée une seule fois).",
             ]))
             + box("SÉCURITÉ", "<p>Vos clés sont chiffrées et ne sont plus jamais affichées. Ne les envoyez à "
                   "personne par message : saisissez-les vous-même dans l’app.</p>", "box-important"))
    return (head("VUE D’ENSEMBLE", "3 services à connecter",
                 "Chaque service se prépare en deux temps : **A.** vous créez le compte et récupérez vos identifiants, "
                 "**B.** vous les saisissez dans l’app. Comptez 10 à 15 minutes par service.")
            + f'<div class="cols" style="flex-direction:column;gap:5mm"><div class="svcs">{cards}</div>'
              f'<div style="display:flex;gap:{GAP}mm"><div>{shot}</div>'
              f'<div class="col" style="flex:1">{right}</div></div></div>')


def yalidine():
    return service_page(
        "ÉTAPE 1 · LIVRAISON", "Yalidine Express",
        "L’app crée vos colis chez Yalidine et suit leur livraison toute seule.",
        ["Un **compte Yalidine e-commerçant actif** (inscription sur yalidine.app ou en agence Yalidine).",
         "Vos **2 clés API** : `API ID` et `API TOKEN`."],
        "CHEZ YALIDINE : RÉCUPÉRER VOS CLÉS",
        ["Connectez-vous à votre compte sur **yalidine.app**.",
         "Dans le menu, ouvrez **Développement › Gérer les clés API**.",
         "Créez une clé si la liste est vide.",
         "Copiez l’**API ID** et l’**API TOKEN**."],
        ["Collez l’**API ID** dans « Identifiant API ».",
         "Collez l’**API TOKEN** dans « Jeton API ».",
         "Cliquez sur **Connecter**."],
        "Yalidine Express",
        [(1, "Identifiant API (X-API-ID)"), (2, "Jeton API (X-API-TOKEN)"), (3, "Connecter")],
        "**Ensuite :** dans une commande, le bouton **« Expédier via Yalidine »** crée le colis et son numéro de "
        "suivi. Le statut du colis se met à jour tout seul. Les clients peuvent choisir un bureau Yalidine.",
        ("BON À SAVOIR", "Sans Yalidine connecté, la boutique fonctionne quand même : vous saisissez le numéro de "
         "suivi à la main.", "box-tip"))


def email():
    return service_page(
        "ÉTAPE 2 · EMAILS", "Email (SMTP)",
        "Sans email connecté, vos clients ne reçoivent pas leur code de vérification. Nous conseillons **Brevo**.",
        ["Un **compte Brevo** (gratuit jusqu’à 300 emails par jour).",
         "Une **adresse d’expédition**, de préférence à votre nom de domaine (ex. contact@votreboutique.dz)."],
        "CHEZ BREVO : RÉCUPÉRER VOS ACCÈS",
        ["Créez votre compte sur **brevo.com**.",
         "Menu en haut à droite › **Expéditeurs, domaines et IP dédiées** › ajoutez votre adresse d’expédition "
         "et validez-la avec le code reçu.",
         "Menu en haut à droite › **SMTP et API** › onglet **SMTP**.",
         "Notez le **serveur**, le **port** et l’**identifiant**.",
         "Cliquez sur **Générer une nouvelle clé SMTP** et copiez-la tout de suite : elle n’est affichée "
         "qu’une fois."],
        ["Serveur : `smtp-relay.brevo.com`",
         "Port : `587`, chiffrement **STARTTLS**.",
         "Identifiant Brevo (finit par `@smtp-brevo.com`).",
         "La **clé SMTP** (pas le mot de passe de votre compte).",
         "Adresse validée chez Brevo, et le nom vu par vos clients.",
         "Cliquez sur **Connecter**."],
        "Email (SMTP)",
        [(1, "Serveur SMTP"), (2, "Port"), (3, "Identifiant"), (4, "Mot de passe / clé SMTP"),
         (5, "Adresse d'expédition"), (6, "Connecter")],
        "**Ensuite :** cliquez sur **Tester la connexion**. Un email de test arrive dans votre boîte.")


def sms():
    return service_page(
        "ÉTAPE 3 · SMS (OPTIONNEL)", "Fournisseur SMS : Twilio",
        "À connecter seulement si vous voulez envoyer des SMS. La boutique fonctionne très bien sans.",
        ["Un **compte Twilio rechargé** (payant, à chaque SMS).",
         "Un **expéditeur** : un numéro Twilio, ou un nom comme « Wladi »."],
        "CHEZ TWILIO : RÉCUPÉRER VOS ACCÈS",
        ["Créez votre compte sur **twilio.com** (email et téléphone à vérifier).",
         "Rechargez le compte (**Upgrade**). En essai gratuit, les SMS ne partent que vers vos propres numéros.",
         "Sur la page d’accueil de la console, bloc **Account Info** : copiez l’**Account SID** et l’**Auth Token**.",
         "Choisissez votre expéditeur : achetez un numéro (**Phone Numbers › Buy a number**) ou utilisez un nom."],
        ["Fournisseur : **Twilio**.",
         "Votre expéditeur (numéro ou nom).",
         "Collez l’**Account SID**.",
         "Collez l’**Auth Token**.",
         "Cliquez sur **Connecter**."],
        "Fournisseur SMS (optionnel)",
        [(1, "Fournisseur"), (2, "Expéditeur"), (3, "Identifiant du compte (Account SID)"),
         (4, "Jeton d'authentification"), (5, "Connecter")],
        "**Ensuite :** les SMS partent uniquement vers les clients qui les ont acceptés.",
        ("BON À SAVOIR", "Pour l’Algérie, Twilio peut demander d’enregistrer le nom d’expéditeur avant l’envoi. "
         "Vérifiez dans votre console Twilio.", "box-tip"))


def wrapup():
    checks = [
        ("Yalidine", "Statut « Connecté ». **Tester la connexion** répond « Connexion à Yalidine réussie »."),
        ("Email", "Statut « Connecté ». **Tester la connexion** : l’email de test est bien reçu."),
        ("SMS", "Statut « Connecté » (seulement si vous utilisez les SMS)."),
    ]
    rows = "".join(f'<div class="chk"><span class="tick"></span><div><b>{esc(t)}</b><br>{rich(d)}</div></div>'
                   for t, d in checks)
    issues = [
        ("Yalidine refuse la connexion", "Recopiez l’API ID et l’API TOKEN sans espace. Vérifiez que votre compte "
         "Yalidine est bien activé."),
        ("L’email de test n’arrive pas", "Vérifiez que l’adresse d’expédition est validée chez Brevo, et que vous "
         "avez collé la **clé SMTP**. Regardez aussi dans les spams."),
        ("Les emails arrivent en spam", "Utilisez une adresse à votre nom de domaine et authentifiez le domaine "
         "chez Brevo, plutôt qu’une adresse Gmail."),
        ("Les SMS ne partent pas", "Compte Twilio encore en essai, ou expéditeur non validé."),
    ]
    trs = "".join(f"<tr><td><b>{esc(a)}</b></td><td>{rich(b)}</td></tr>" for a, b in issues)
    left = box("VÉRIFICATION FINALE", f'<div class="chks">{rows}</div>')
    right = (box("EN CAS DE PROBLÈME", f'<table class="tbl">{trs}</table>'
                 '<p class="muted" style="margin-top:2mm">Si une connexion échoue, la raison s’affiche en rouge '
                 'dans la carte : « Dernière erreur : … ».</p>')
             + box("CHANGER OU RETIRER UNE CLÉ", "<p>Cliquez sur <b>Déconnecter</b>, puis reconnectez avec la "
                   "nouvelle clé. Si une clé a été partagée par erreur, créez-en une nouvelle chez le fournisseur.</p>",
                   "box-tip"))
    return (head("POUR FINIR", "Tout est connecté ?", "Trois contrôles rapides, et quoi faire si ça bloque.")
            + f'<div class="cols"><div class="col" style="width:{LEFT_W + 14}mm">{left}</div>'
              f'<div class="col" style="flex:1">{right}</div></div>')


CSS = f"""
@font-face {{ font-family: 'Nunito Sans'; src: url('file://{FONTS}/NunitoSans-Regular.ttf'); font-weight: 400; }}
@font-face {{ font-family: 'Nunito Sans'; src: url('file://{FONTS}/NunitoSans-Medium.ttf'); font-weight: 500; }}
@font-face {{ font-family: 'Nunito Sans'; src: url('file://{FONTS}/NunitoSans-Bold.ttf'); font-weight: 700; }}
@font-face {{ font-family: 'Nunito Sans'; src: url('file://{FONTS}/NunitoSans-Black.ttf'); font-weight: 900; }}
:root {{
  --blue:#3585EB; --blue50:#F6FAFF; --blue100:#E7F1FF; --blue600:#2E72CC; --blue700:#275EAC;
  --g50:#FDFDFC; --g100:#F6F4F0; --g200:#EAE8E5; --g300:#D8D6D5; --g400:#AEABAF; --g500:#87858C; --g700:#585562; --g900:#292638;
  --green50:#F3F9F8; --green600:#588F7E; --green700:#457869; --yellow50:#FEFCEE; --yellow600:#B5A539;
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
.hdr .brand {{ display: flex; align-items: center; gap: 2.4mm; font-weight: 700; color: var(--g700); }}
.hdr .brand img {{ height: 3mm; }}
.hdr .sec {{ color: var(--blue600); font-weight: 700; }}
.ftr {{ position: absolute; left: {MX}mm; right: {MX}mm; bottom: 6mm; display: flex; justify-content: space-between; font-size: 6.2pt;
  letter-spacing: 0.12em; color: var(--g400); text-transform: uppercase; }}
.ftr .pn {{ color: var(--blue600); font-weight: 700; }}
.head {{ position: absolute; left: {MX}mm; right: {MX}mm; top: 19mm; }}
.pill {{ display: inline-block; font-size: 6.2pt; letter-spacing: 0.14em; font-weight: 700; color: var(--blue700); background: var(--blue100);
  border-radius: 4mm; padding: 1.1mm 2.8mm; margin-bottom: 2mm; }}
h1 {{ font-size: 18pt; font-weight: 700; margin: 0 0 1.2mm; line-height: 1.1; }}
.intro {{ margin: 0; font-size: 9.4pt; color: var(--g500); line-height: 1.35; }}
.intro b {{ color: var(--g700); }}
.cols {{ position: absolute; left: {MX}mm; right: {MX}mm; top: 43mm; display: flex; gap: {GAP}mm; align-items: flex-start; }}
.col {{ display: flex; flex-direction: column; gap: 3mm; }}
.box {{ border: 0.25mm solid var(--g200); border-radius: 3mm; padding: 2.8mm 3.6mm 3mm; font-size: 8.5pt; line-height: 1.36; background: #fff; }}
.box p {{ margin: 0; }}
.box-label {{ font-size: 6.2pt; letter-spacing: 0.14em; font-weight: 700; color: var(--blue700); margin-bottom: 1.6mm; }}
.box-important {{ background: var(--red50); border-color: transparent; border-left: 1mm solid var(--red600); border-radius: 1.4mm 3mm 3mm 1.4mm; }}
.box-important .box-label {{ color: var(--red600); }}
.box-tip {{ background: var(--yellow50); border-color: transparent; border-left: 1mm solid var(--yellow600); border-radius: 1.4mm 3mm 3mm 1.4mm; }}
.box-tip .box-label {{ color: #8a7400; }}
.box-how {{ background: var(--blue50); border-color: transparent; border-left: 1mm solid var(--blue); border-radius: 1.4mm 3mm 3mm 1.4mm; }}
code {{ font-family: Menlo, monospace; font-size: 0.86em; letter-spacing: 0; background: var(--g100); border-radius: 0.8mm; padding: 0.1mm 1mm; }}
.box-how code {{ background: #fff; }}
ol.steps, ul.needs {{ list-style: none; margin: 0; padding: 0; }}
ol.steps li {{ display: flex; gap: 2.2mm; align-items: flex-start; margin: 0 0 1.3mm; }}
ol.steps li:last-child, ul.needs li:last-child {{ margin-bottom: 0; }}
ol.steps .num, ol.steps .dot {{ flex: 0 0 4.6mm; height: 4.6mm; background: var(--g100); color: var(--g700); font-weight: 700; font-size: 6.8pt;
  display: flex; align-items: center; justify-content: center; margin-top: 0.1mm; border-radius: 1.3mm; }}
ol.steps .dot {{ border-radius: 50%; background: var(--blue600); color: #fff; }}
ul.needs li {{ position: relative; padding-left: 5.4mm; margin-bottom: 1.3mm; }}
ul.needs li::before {{ content: ""; position: absolute; left: 0.4mm; top: 0.7mm; width: 3mm; height: 3mm; border-radius: 0.8mm;
  box-shadow: inset 0 0 0 0.35mm var(--blue600); }}
.sub {{ font-size: 6.4pt; letter-spacing: 0.14em; font-weight: 700; color: var(--blue700); margin-bottom: 2mm; }}
.after {{ margin: 3.5mm 0 0; font-size: 8.6pt; line-height: 1.38; color: var(--g700); }}
.muted {{ color: var(--g500); }}
/* captures */
.zoom, .win-lite {{ position: relative; background: #fff; border-radius: 2.4mm; box-shadow: 0 0 0 0.3mm var(--g300); overflow: hidden; }}
.zoom.ok {{ box-shadow: 0 0 0 0.35mm var(--green600); }}
.zoom img, .win-lite img {{ position: absolute; max-width: none; }}
.badge {{ position: absolute; width: 5mm; height: 5mm; margin: -2.5mm 0 0 -2.5mm; border-radius: 50%; background: var(--blue600); color: #fff;
  font-weight: 700; font-size: 6.8pt; display: flex; align-items: center; justify-content: center; border: 0.4mm solid #fff;
  box-shadow: 0 0 0 0.3mm var(--blue600); z-index: 3; letter-spacing: 0; }}
.win {{ position: absolute; background: #fff; border-radius: 2.4mm; box-shadow: 0 0 0 0.25mm var(--g300); overflow: hidden; }}
.win .bar {{ height: 5.2mm; background: var(--g100); border-bottom: 0.25mm solid var(--g200); display: flex; align-items: center; gap: 1.1mm; padding: 0 2.4mm; }}
.win .bar i {{ width: 1.7mm; height: 1.7mm; border-radius: 50%; display: block; }}
.win .bar i:nth-child(1) {{ background: #FF6159; }} .win .bar i:nth-child(2) {{ background: #FFBF2F; }} .win .bar i:nth-child(3) {{ background: #2ACB42; }}
.win .bar span {{ margin-left: 3mm; flex: 1; max-width: 60mm; height: 3.2mm; border-radius: 1.6mm; background: #fff; font-size: 5pt; color: var(--g500);
  display: flex; align-items: center; padding-left: 2mm; letter-spacing: 0; }}
.win .shot {{ position: absolute; top: 5.2mm; left: 0; right: 0; bottom: 0; overflow: hidden; }}
/* vue d'ensemble */
.svcs {{ display: grid; grid-template-columns: repeat(3, 1fr); gap: 3.6mm; }}
.svc {{ border: 0.25mm solid var(--g200); border-radius: 3mm; padding: 3.2mm 3.6mm; font-size: 8.2pt; line-height: 1.36; }}
.svc p {{ margin: 0 0 1.3mm; }} .svc p:last-child {{ margin: 0; }}
.svc-top {{ display: flex; justify-content: space-between; align-items: center; margin-bottom: 2mm; }}
.svc-n {{ width: 6mm; height: 6mm; border-radius: 50%; background: var(--g900); color: #fff; font-weight: 700; font-size: 8pt; display: flex;
  align-items: center; justify-content: center; }}
.svc-t {{ font-weight: 700; font-size: 11pt; }}
.svc-k {{ font-size: 6.4pt; letter-spacing: 0.14em; text-transform: uppercase; font-weight: 700; color: var(--blue700); margin: 0.4mm 0 1.8mm; }}
.chip {{ display: inline-block; border-radius: 1.6mm; padding: 0.7mm 2mm; font-size: 6.8pt; font-weight: 700; white-space: nowrap; }}
.chip-info {{ background: var(--blue50); color: var(--blue600); box-shadow: inset 0 0 0 0.25mm var(--blue100); }}
.chip-ok {{ background: var(--g100); color: var(--g500); }}
.chip-err {{ background: var(--g900); color: #fff; }}
/* fin */
.chks {{ display: flex; flex-direction: column; gap: 2.6mm; }}
.chk {{ display: flex; gap: 2.6mm; align-items: flex-start; }}
.tick {{ flex: 0 0 4.4mm; height: 4.4mm; border-radius: 1mm; box-shadow: inset 0 0 0 0.4mm var(--blue600); margin-top: 0.3mm; }}
.tbl {{ width: 100%; border-collapse: collapse; }}
.tbl td {{ padding: 1.7mm 0; border-bottom: 0.25mm solid var(--g200); vertical-align: top; }}
.tbl td:first-child {{ width: 46mm; padding-right: 4mm; }}
.tbl tr:last-child td {{ border-bottom: 0; }}
/* couverture */
.cover {{ position: absolute; inset: 0; background: linear-gradient(135deg, #E7F1FF 0%, #FFFFFF 55%); overflow: hidden; }}
.cover-left {{ position: absolute; left: 18mm; top: 24mm; width: 118mm; }}
.cover-mark img {{ height: 11mm; }}
.cover-kicker {{ margin-top: 22mm; font-size: 7.2pt; letter-spacing: 0.16em; font-weight: 700; color: var(--blue600); }}
.cover-kicker::before {{ content: ""; display: block; width: 14mm; height: 0.9mm; background: var(--pink); margin-bottom: 4mm; border-radius: 1mm; }}
.cover-title {{ font-size: 31pt; line-height: 1.04; margin: 4mm 0 0; }}
.cover-sub {{ margin: 6mm 0 0; font-size: 10.5pt; color: var(--g500); line-height: 1.42; }}
.cover-chips {{ margin-top: 8mm; display: flex; flex-wrap: wrap; gap: 2mm; }}
.cover-chips span {{ font-size: 7.4pt; font-weight: 500; color: var(--blue700); background: #fff; border: 0.25mm solid var(--blue100); border-radius: 3mm; padding: 1.2mm 3mm; }}
.cover-shot {{ position: absolute; left: 146mm; top: 30mm; width: 200mm; height: 130.2mm; }}
.cover-foot {{ position: absolute; left: 18mm; right: 18mm; bottom: 11mm; display: flex; justify-content: space-between; font-size: 6.6pt; letter-spacing: 0.14em;
  color: var(--g400); border-top: 0.25mm solid var(--g200); padding-top: 3mm; }}
"""


def render():
    pages = [("Vue d’ensemble", overview()), ("1 · Yalidine", yalidine()),
             ("2 · Email", email()), ("3 · SMS", sms()), ("Vérification", wrapup())]
    out = ['<!doctype html><html lang="fr"><head><meta charset="utf-8"><title>Guide des intégrations</title>'
           f"<style>{CSS}</style></head><body>", f'<div class="page">{cover()}</div>']
    for n, (section, body) in enumerate(pages, 2):
        out.append(f'<div class="page"><div class="hdr"><div class="brand"><img src="../brand/wladi-logo.png">'
                   f'Guide de mise en service · Intégrations</div><div class="sec">{esc(section)}</div></div>{body}'
                   f'<div class="ftr"><span>{VERSION} · {DATE}</span><span class="pn">{n:02d}</span></div></div>')
    out.append("</body></html>")
    if MISSING:
        raise SystemExit("\n".join(MISSING))
    open(OUT_HTML, "w").write("".join(out))
    print("html ok, pages:", len(pages) + 1)


def to_pdf():
    chrome = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    cmd = [chrome, "--headless=new", "--disable-gpu", "--no-pdf-header-footer", "--virtual-time-budget=20000",
           "--allow-file-access-from-files", f"--print-to-pdf={OUT_PDF}", f"file://{OUT_HTML}"]
    subprocess.run(cmd, check=True, capture_output=True)
    print("pdf ok:", os.path.getsize(OUT_PDF) // 1024, "KB")


if __name__ == "__main__":
    render()
    to_pdf()
