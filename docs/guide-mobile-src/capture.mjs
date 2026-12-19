// Captures du guide mobile : node docs/guide-mobile-src/capture.mjs [nom1 nom2 ...] [--dump]
// Prérequis : build web Flutter servi sur WEB (flutter build web --dart-define=API_BASE_URL=<API>),
// API Django sur API, données `manage.py seed_demo --password motdepasse123` (+ enfants et centres
// d'intérêt de Yacine ajoutés via l'API). Les captures (360×800 CSS, ×3 = 1080×2400) vont dans final/,
// la position des nœuds de sémantique Flutter (aria-label, rôle, boîte en px CSS) dans final/<nom>.json :
// elle sert à placer les annotations de build_guide.py (coordonnées 360×800).
// Le code de vérification d'email est lu dans le journal de l'API (EmailBackend console) : API_LOG.
import { chromium } from "../../admin/node_modules/playwright/index.mjs";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";

const WEB = process.env.WEB || "http://localhost:8080";
const API_LOG = process.env.API_LOG || "";
const OUT = new URL("./final/", import.meta.url).pathname;
mkdirSync(OUT, { recursive: true });
const args = process.argv.slice(2);
const DUMP = args.includes("--dump");
const only = args.filter((a) => !a.startsWith("--"));
const PASSWORD = "motdepasse123";
const PARENT = "yacine.beloufa@wladi.app"; // email du compte de démo renommé en @wladi.app pour les captures
const STAMP = Date.now() % 100000;
const NEW_EMAIL = `nadia.${STAMP}@wladi.app`;
const NEW_PHONE = `0661 ${String(STAMP).padStart(6, "0").replace(/(..)(..)(..)/, "$1 $2 $3")}`;

// ------------------------------------------------------------------------------------- outils
const wait = (ms) => (p) => p.waitForTimeout(ms);
const sem = (p) => p.evaluate(() => {
  const out = [];
  for (const e of document.querySelectorAll("flt-semantics, [role], input, textarea")) {
    const r = e.getBoundingClientRect();
    if (!r.width || !r.height || r.bottom < 0 || r.top > innerHeight) continue;
    const leaf = !e.querySelector("flt-semantics");
    const label = (e.getAttribute("aria-label") || (leaf ? e.textContent : "") || e.value
      || e.getAttribute("placeholder") || "").replace(/\s+/g, " ").trim();
    out.push({ t: label, role: e.getAttribute("role") || e.tagName.toLowerCase(), x: Math.round(r.x), y: Math.round(r.y),
      w: Math.round(r.width), h: Math.round(r.height) });
  }
  return out;
});
let semOn = true; // désactivée pendant l'inscription : le champ OTP ne reçoit pas la saisie avec la sémantique
async function enableSemantics(p) {
  if (!semOn) return;
  await p.evaluate(() => document.querySelector("flt-semantics-placeholder")?.click());
  await p.waitForTimeout(400);
}
// Repère un nœud par son libellé (exact, puis préfixe, puis inclusion) et renvoie son centre.
async function locate(p, label, nth = 0) {
  const nodes = await sem(p);
  const norm = (v) => v.toLowerCase().replace(/\s+/g, " ").trim();
  const k = norm(label);
  const pick = (f) => nodes.filter((n) => f(norm(n.t)));
  // les nœuds les plus petits d'abord (le texte plutôt que son conteneur)
  const sorted = (l) => l.sort((a, b) => a.w * a.h - b.w * b.h);
  let c = sorted(pick((t) => t === k));
  if (!c.length) c = sorted(pick((t) => t.startsWith(k)));
  if (!c.length) c = sorted(pick((t) => t.includes(k)));
  if (c.length <= nth) throw new Error(`introuvable : ${label}`);
  // dédoublonne les nœuds superposés (Flutter imbrique plusieurs flt-semantics au même endroit)
  const uniq = [];
  for (const n of c.sort((a, b) => a.y - b.y || a.x - b.x)) if (!uniq.some((u) => Math.abs(u.x - n.x) < 3 && Math.abs(u.y - n.y) < 3)) uniq.push(n);
  const n = uniq[nth] || uniq[0];
  return { x: n.x + n.w / 2, y: n.y + n.h / 2 };
}
const tap = (label, nth = 0, after = 900) => async (p) => {
  const { x, y } = typeof label === "string" ? await locate(p, label, nth) : { x: label[0], y: label[1] };
  await p.mouse.click(x, y);
  await p.waitForTimeout(after);
};
const type = (label, text, nth = 0) => async (p) => {
  await tap(label, nth, 350)(p);
  await p.keyboard.press("Meta+A").catch(() => {});
  await p.keyboard.type(text, { delay: 8 });
  await p.waitForTimeout(250);
};
const scroll = (dy, x = 180, y = 420) => async (p) => {
  await p.mouse.move(x, y);
  for (let left = dy; Math.abs(left) > 0;) {
    const step = Math.sign(left) * Math.min(Math.abs(left), 200);
    await p.mouse.wheel(0, step);
    left -= step;
    await p.waitForTimeout(60);
  }
  await p.waitForTimeout(900);
};
// Navigation : l'app est chargée une fois, puis on change de route sans recharger (pushState +
// popstate, écouté par go_router) ; un rechargement à froid sur une adresse profonde ouvre l'accueil.
const go = (path) => async (p) => {
  if (!p.url().startsWith(WEB)) {
    await p.goto(WEB + "/", { waitUntil: "networkidle", timeout: 60000 });
    await p.waitForTimeout(3000);
    await enableSemantics(p);
  }
  await p.evaluate((path) => {
    // même format d'état que l'historique de Flutter web (sinon la route lue est « / »)
    const st = { serialCount: (history.state?.serialCount || 0) + 1,
      state: { location: path, state: { codec: "json", encoded: "null" }, imperativeMatches: [] } };
    history.pushState(st, "", path);
    dispatchEvent(new PopStateEvent("popstate", { state: st }));
  }, path);
  await p.waitForTimeout(2200);
  await enableSemantics(p);
};
// Fait défiler jusqu'à ce que `label` soit entre les ordonnées lo et hi (px CSS).
const scrollTo = (label, lo = 70, hi = 260) => async (p) => {
  for (let i = 0; i < 25; i++) {
    let y = null;
    try { y = (await locate(p, label)).y; } catch { /* pas encore à l'écran */ }
    if (y !== null && y >= lo && y <= hi) return;
    await scroll(y === null ? 300 : Math.max(-400, Math.min(400, y - (lo + hi) / 2)))(p);
  }
  throw new Error(`défilement : ${label}`);
};
const key = (k) => async (p) => { await p.keyboard.press(k); await p.waitForTimeout(600); };
const seq = (...fns) => async (p) => { for (const f of fns) await f(p); };
const unfocus = async (p) => { await p.evaluate(() => document.activeElement?.blur()); await p.waitForTimeout(400); };
// Code à 6 chiffres envoyé par email (dernier code du journal de l'API).
function lastCode() {
  const log = readFileSync(API_LOG, "utf8");
  const codes = [...log.matchAll(/code\s*:\s*(\d{6})\b/gi)].map((m) => m[1]);
  return codes.at(-1);
}
// La vue Flutter est dessinée sur un canvas : impossible de réécrire le texte affiché. Les emails visibles
// sont donc ceux des comptes : avant la capture, l'email de Yacine est passé en @wladi.app dans la base
// jetable (UPDATE accounts_user), et le compte créé à l'inscription utilise @wladi.app.

async function shoot(p, name) {
  await p.waitForTimeout(700);
  await p.screenshot({ path: OUT + name + ".png" });
  const nodes = await sem(p);
  writeFileSync(OUT + name + ".json", JSON.stringify(nodes));
  if (DUMP) console.log(nodes.filter((n) => n.t).map((n) => `  ${n.role.padEnd(10)} ${n.x},${n.y} ${n.w}x${n.h}  ${n.t.slice(0, 70)}`).join("\n"));
  console.log("ok ", name);
}

// ------------------------------------------------------------------------------------- scénarios
// Chaque groupe s'exécute dans son propre contexte (invité, nouvel inscrit ou parent connecté) ;
// ses captures sont prises dans l'ordre : [nom, action avant la capture].
const GROUPS = [
  { ctx: "fresh", shots: [
    ["01_onboarding", go("/onboarding")],
    ["01b_onboarding2", tap("Suivant")],
    ["01c_onboarding3", tap("Suivant")],
    ["01d_onboarding4", tap("Suivant")],
  ] },
  { ctx: "guest", shots: [
    ["02_home", go("/")],
    ["07_favorites_guest", go("/favorites")],
    ["06_profile_guest", go("/login")],
    ["39_forgot", go("/forgot-password")],
  ] },
  { ctx: "new", shots: [
    ["38_register", async (p) => { semOn = false; await go("/register")(p); }],
    // sans sémantique : saisie aux coordonnées des champs (px CSS, relevées avec --dump)
    ["38c_register_filled", seq(
      type([100, 192], "Nadia"), type([262, 192], "Belkacem"), type([180, 271], NEW_EMAIL),
      type([180, 350], NEW_PHONE), type([160, 429], PASSWORD), type([160, 508], PASSWORD),
      unfocus)],
    ["40_verify", seq(tap([44, 561], 0, 500), tap([180, 685], 0, 3500))],
    ["41_children", async (p) => {
      await p.waitForTimeout(1500); // le journal de l'API doit contenir le nouveau code
      const code = lastCode();
      await p.mouse.click(184, 195);
      await p.waitForTimeout(500);
      for (const d of code) { await p.keyboard.press(d); await p.waitForTimeout(120); }
      await p.waitForTimeout(1500);
      await p.mouse.click(180, 267);
      await p.waitForTimeout(4000);
      semOn = true;
      await enableSemantics(p);
      await p.waitForTimeout(800);
    }],
    ["41b_children_filled", seq(type("ex. Yacine", "Inès"), unfocus, tap("Fille", 0, 500), tap("6–9 ans", 0, 500))],
    ["42_interests", tap("Continuer", 0, 2500)],
    ["42b_interests_selected", seq(tap("École", 0, 400), tap("Jouets & jeux", 0, 400), tap("Vêtements", 0, 400), tap("Arts & loisirs créatifs", 0, 400))],
    ["43_notifications", tap("Continuer", 0, 2500)],
    ["44_address", tap("Plus tard", 0, 2500)],
    ["45_done", tap("Plus tard", 0, 2500)],
  ] },
  { ctx: "parent", shots: [
    ["02_home_loggedin", go("/")],
    ["02d_home_kids", scrollTo("Pour vos enfants")],
    ["03_categories", go("/category")],
    ["08d_category_results", tap("Tout voir", 0, 2500)],
    ["08_results", go("/search/results?q=t-shirt")],
    ["08b_filters", tap("Filtrer", 0, 1500)],
    ["13_favorites", go("/favorites")],
    ["19_product_top", go("/product/robe-fleurie-a-volants")],
    ["19b_product_mid", scroll(650)],
    ["20_added_sheet", seq(scroll(-2000), tap("6 ans", 0, 500), tap("Rouge", 0, 500), tap("Ajouter au panier", 0, 2000))],
    ["18b_cart3", seq(tap("Continuer mes achats", 0, 800), go("/product/t-shirt-imprime-manches-courtes"), tap("8 ans", 0, 500),
      tap("Bleu marine", 0, 500), tap("Ajouter au panier", 0, 2000), tap("Continuer mes achats", 0, 800), go("/cart"))],
    ["21_delivery", tap("Commander", 0, 3000)],
    ["21c_payment_info", seq(tap("Paiement par reçu", 0, 1000), scroll(500))],
    ["22_summary", tap("Continuer", 0, 3000)],
    ["22d_coupon_applied", seq(scrollTo("Code promo", 250, 450), type("Votre code", "WLADI10"), unfocus, tap("Appliquer", 0, 2000))],
    ["23_placed", tap("Confirmer la commande", 0, 4000)],
    ["24_receipt_screen", tap("Envoyer mon reçu", 0, 2500)],
    ["26_cancel_popup", async (p) => { await go(`/orders/${ORDERS.received}`)(p); await scroll(2500)(p); await tap("Annuler la commande", 0, 1500)(p); }],
    ["14_orders", go("/orders")],
    ["31_tracking_shipped", async (p) => go(`/orders/${ORDERS.shipped}`)(p)],
    ["29_review_choice", async (p) => { await go(`/orders/${ORDERS.delivered}`)(p); await scrollTo("Voir / modifier mes avis", 300, 700)(p); await tap("Voir / modifier mes avis", 0, 1500)(p); }],
    ["29b_write_review", seq(tap("Robe fleurie", 0, 2500))],
    ["16_notifications", go("/notifications")],
    ["11_profile", go("/profile")],
    ["46_my_children", go("/profile/children")],
    ["47_my_interests", go("/profile/interests")],
    ["17b_settings_low", seq(go("/profile/settings"), scroll(2000))],
    ["33_addresses", go("/addresses")],
    ["34_address_form", go("/addresses/new")],
    ["15_offers", go("/offers")],
    ["36_help", go("/help")],
    ["37_contact", go("/contact")],
  ] },
];

// ------------------------------------------------------------------------------------- exécution
// Commandes de Yacine (jeu de démo) retrouvées par l'API.
const API = process.env.API || "http://localhost:3010";
const ORDERS = {};
{
  const tok = await (await fetch(API + "/api/auth/login", { method: "POST", headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ email: PARENT, password: PASSWORD }) })).json();
  const access = tok.access || tok.data?.access;
  const list = (await (await fetch(API + "/api/orders?limit=50", { headers: { Authorization: "Bearer " + access } })).json()).data;
  const find = (st, pred = () => true) => list.find((o) => o.status === st && pred(o))?.id;
  ORDERS.shipped = find("shipped");
  ORDERS.received = find("received", (o) => o.payment_method === "bank_transfer") || find("received");
  ORDERS.delivered = list.filter((o) => o.status === "delivered").find((o) => (o.items || []).length > 1 || o.item_count > 1)?.id || find("delivered");
  console.log("orders", JSON.stringify(ORDERS));
}
const browser = await chromium.launch({ args: ["--lang=fr-FR"] });
const newCtx = () => browser.newContext({ viewport: { width: 360, height: 800 }, deviceScaleFactor: 3, locale: "fr-FR",
  isMobile: true, hasTouch: false });

async function login(p, email) {
  await go("/login")(p);
  await type("votre@email.com", email)(p);
  await type("Votre mot de passe", PASSWORD)(p);
  await tap("Se connecter", 0, 3500)(p);
}

for (const g of GROUPS) {
  if (only.length && !g.shots.some(([n]) => only.some((o) => n.startsWith(o)))) continue;
  const ctx = await newCtx();
  // onboarding de première ouverture déjà vu (shared_preferences web = localStorage « flutter.* »)
  if (g.ctx !== "fresh") await ctx.addInitScript(() => localStorage.setItem("flutter.onboarding_done", "true"));
  const p = await ctx.newPage();
  p.on("pageerror", (e) => console.log("pageerror:", String(e).slice(0, 160)));
  if (g.ctx === "parent") {
    await login(p, PARENT);
    // recharge : l'accueil est relu avec la session (sinon il garde le flux invité, sans « Pour vos enfants »)
    await p.reload({ waitUntil: "networkidle" });
    await p.waitForTimeout(3000);
    await enableSemantics(p);
  }
  for (const [name, act] of g.shots) {
    try {
      await act(p);
      // en mode sélectif, les étapes intermédiaires sont jouées mais seules les captures demandées sont prises
      if (!only.length || only.some((o) => name.startsWith(o))) await shoot(p, name);
    } catch (e) {
      console.log("ERR", name, String(e).split("\n")[0]);
      await p.screenshot({ path: OUT + "_err_" + name + ".png" }).catch(() => {});
    }
  }
  await ctx.close();
}
await browser.close();
