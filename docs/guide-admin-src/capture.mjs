// Captures du guide admin : node docs/guide-admin-src/capture.mjs [nom1 nom2 ...]
// Prérequis : API Django, admin (npm run dev) sur :3001, données de démo `manage.py seed_demo --password motdepasse123`
// (+ enfants / centres d'intérêt d'Amira Kaci ajoutés via l'API, voir README du rapport).
import { chromium } from "../../admin/node_modules/playwright/index.mjs";
import { mkdirSync, writeFileSync } from "node:fs";

const BASE = "http://localhost:3001";
const OUT = new URL("./raw/", import.meta.url).pathname;
mkdirSync(OUT, { recursive: true });

// Identifiants résolus après connexion (jeu `manage.py seed_demo`, catalogue Wladi) :
// voir resolveIds() plus bas. Clé -> critère lisible.
const ID = {};

const click = (name, opts = {}) => async (p) => {
  await p.getByRole(opts.role || "button", { name, exact: !!opts.exact }).first().click();
  await p.waitForTimeout(700);
};
const clickText = (text) => async (p) => { await p.getByText(text, { exact: true }).first().click(); await p.waitForTimeout(700); };
const scroll = (y) => async (p) => { await p.evaluate((y) => window.scrollTo(0, y), y); await p.waitForTimeout(600); };
const seq = (...fns) => async (p) => { for (const f of fns) await f(p); };

const shots = () => [
  { n: "01_login", url: "/login", guest: true },
  { n: "02_dashboard", url: "/dashboard" },
  { n: "02b_dashboard_chart", url: "/dashboard?period=month", act: scroll(560) },
  { n: "03_bell", url: "/dashboard", act: async (p) => { await p.locator("header button").filter({ has: p.locator("svg") }).first().click(); await p.waitForTimeout(800); } },
  { n: "04_usermenu", url: "/dashboard", act: click("Menu du compte") },
  { n: "05_products", url: "/catalogue" },
  { n: "06_product_info", url: `/catalogue/${ID.polo}` },
  { n: "06b_product_info_low", url: `/catalogue/${ID.polo}`, act: scroll(600) },
  { n: "06c_product_kids", url: `/catalogue/${ID.polo}`, act: async (p) => {
      await p.getByText("Tranches d'âge", { exact: true }).first().scrollIntoViewIfNeeded();
      await p.evaluate(() => window.scrollBy(0, 160)); await p.waitForTimeout(600); } },
  { n: "07_product_media", url: `/catalogue/${ID.polo}`, act: clickText("Médias") },
  { n: "08_product_variants", url: `/catalogue/${ID.polo}`, act: clickText("Variantes & stock") },
  { n: "09_categories", url: "/catalogue/categories" },
  { n: "10_banners", url: "/catalogue/banners" },
  { n: "11_orders", url: "/orders" },
  { n: "12_order_confirmed", url: `/orders/${ID.confirmed}` },
  { n: "12b_order_confirmed_low", url: `/orders/${ID.confirmed}`, act: scroll(600) },
  { n: "13_order_shipped", url: `/orders/${ID.shipped}` },
  { n: "14_order_bank", url: `/orders/${ID.bank}` },
  { n: "15_confirmations", url: "/confirmations" },
  { n: "16_call_sheet", url: `/confirmations/${ID.received}` },
  { n: "16b_call_sheet_low", url: `/confirmations/${ID.received}`, act: scroll(600) },
  { n: "17_validations", url: "/validations" },
  { n: "18_reviews", url: "/reviews" },
  { n: "19_promo_codes", url: "/promotions" },
  { n: "20_promo_products", url: "/promotions/products" },
  { n: "21_customers", url: "/customers" },
  { n: "22_customer", url: `/customers/${ID.amira}` },
  { n: "22b_customer_kids", url: `/customers/${ID.amira}`, act: async (p) => {
      await p.getByText("Enfants", { exact: true }).first().scrollIntoViewIfNeeded();
      await p.evaluate(() => window.scrollBy(0, 200)); await p.waitForTimeout(600); } },
  { n: "23_push", url: "/notifications" },
  { n: "23b_push_low", url: "/notifications", act: scroll(600) },
  { n: "24_templates", url: "/notifications/templates" },
  { n: "25_help", url: "/help" },
  { n: "26_support", url: "/help/support" },
  { n: "27_pages", url: "/help/pages" },
  { n: "28_settings_general", url: "/settings/general" },
  { n: "29_settings_delivery", url: "/settings/delivery" },
  { n: "30_settings_payment", url: "/settings/payment" },
  { n: "31_settings_workflow", url: "/settings/workflow" },
  { n: "32_settings_integrations", url: "/settings/integrations" },
  { n: "33_profile", url: "/profile" },
  { n: "34_activity", url: "/activity" },
  // fenêtres d'action
  { n: "40_products_filter", url: "/catalogue", act: click("Filtrer") },
  { n: "41_order_cancel", url: `/orders/${ID.confirmed}`, act: click("Annuler la commande") },
  { n: "42_order_ship", url: `/orders/${ID.preparing}`, act: click("Expédier via Yalidine") },
  { n: "43_confirmations_pending", url: "/confirmations", act: async (p) => { await p.locator("button, [role=tab]").filter({ hasText: /^En attente/ }).first().click(); await p.waitForTimeout(700); } },
  { n: "44_call_unreachable", url: `/confirmations/${ID.received}`, act: async (p) => { await p.getByText("Injoignable", { exact: true }).last().click(); await p.waitForTimeout(700); await scroll(400)(p); } },
  { n: "45_call_callback", url: `/confirmations/${ID.received}`, act: seq(clickText("Rappel demandé"), scroll(400)) },
  { n: "46_call_address", url: `/confirmations/${ID.received}`, act: clickText("Changement d'adresse demandé") },
  { n: "47_receipt_view", url: "/validations", act: async (p) => { await p.getByText("Voir le reçu").nth(1).click();
      await p.waitForFunction(() => [...document.querySelectorAll("[role=dialog] img")].some((i) => i.complete && i.naturalWidth > 0), null, { timeout: 15000 });
      await p.waitForTimeout(500); } },
  { n: "48_receipt_reject", url: "/validations", act: click("Rejeter") },
  { n: "49_promo_new", url: "/promotions", act: click("Nouveau code") },
  { n: "50_push_filled", url: "/notifications", act: async (p) => {
      await p.getByPlaceholder(/Ventes flash/).fill("Rentrée : -30 % sur les fournitures");
      await p.getByPlaceholder(/Découvrez notre sélection/).fill("Cartables, trousses et cahiers à prix doux jusqu'à dimanche soir. Livraison partout en Algérie.");
      await p.waitForTimeout(500); } },
  { n: "51_template_edit", url: "/notifications/templates", act: async (p) => { await p.locator("table tbody tr").nth(3).locator("button").last().click(); await p.waitForTimeout(800); } },
  { n: "52_review_detail", url: "/reviews", act: async (p) => { await p.locator("table tbody tr").first().locator("td").nth(3).click(); await p.waitForTimeout(800); } },
];
export { shots, ID, click, clickText, scroll, seq };

const only = process.argv.slice(2);
// Emails du jeu de démo (@demo.app) affichés en @wladi.app dans le guide (affichage seulement).
const brand = (p) => p.evaluate(() => {
  const fix = (t) => t.replace(/@demo\.app/gi, "@wladi.app");
  const w = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
  for (let n; (n = w.nextNode());) { const v = fix(n.nodeValue); if (v !== n.nodeValue) n.nodeValue = v; }
  for (const el of document.querySelectorAll("input, textarea")) {
    if (el.value && fix(el.value) !== el.value) el.value = fix(el.value);
    const ph = el.getAttribute("placeholder");
    if (ph && fix(ph) !== ph) el.setAttribute("placeholder", fix(ph));
  }
});
const HIDE = "nextjs-portal{display:none!important} *{caret-color:transparent!important}";

const browser = await chromium.launch({ args: ["--lang=fr-FR"] });
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 2, locale: "fr-FR" });
const guestCtx = await browser.newContext({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 2, locale: "fr-FR" });
const page = await ctx.newPage();
await page.goto(BASE + "/login");
await page.getByLabel("Email").fill("admin@demo.app");
await page.getByLabel("Mot de passe", { exact: true }).fill("motdepasse123");
await page.getByRole("button", { name: "Se connecter" }).click();
await page.waitForURL((u) => !u.pathname.startsWith("/login"), { timeout: 20000 });

// Identifiants du jeu de démo, retrouvés par l'API (via le proxy de l'admin, cookies de session).
async function resolveIds() {
  const get = async (path) => (await (await page.request.get(BASE + "/api/proxy/admin/" + path)).json()).data;
  const orders = await get("orders?limit=100");
  const order = (name, status, method) => orders.find((o) => o.customer_name === name && o.status === status
    && (!method || o.payment_method === method)).id;
  ID.polo = (await get("products?q=robe%20fleurie")).find((x) => x.slug === "robe-fleurie-a-volants").id;
  ID.received = order("Sara Meziane", "received");            // 1 appel « injoignable » : tentative 2 sur 3
  ID.confirmed = order("Yacine Beloufa", "confirmed");        // LEGO Classic, paiement à la livraison
  ID.shipped = order("Yacine Beloufa", "shipped");            // YAL-2024-88412
  ID.preparing = order("Karim Touati", "preparing");          // sweat à capuche
  ID.bank = order("Yacine Beloufa", "received", "bank_transfer"); // reçu attendu + code BACK2SCHOOL
  ID.amira = (await get("users?q=amira")).find((u) => u.email.startsWith("amira.")).id;
  console.log("ids", JSON.stringify(ID));
}
await resolveIds();
const SHOTS = shots();

for (const s of SHOTS) {
  if (only.length && !only.some((o) => s.n.startsWith(o))) continue;
  const p = s.guest ? await guestCtx.newPage() : page;
  try {
    await p.goto(BASE + s.url, { waitUntil: "networkidle", timeout: 30000 });
    await p.addStyleTag({ content: HIDE });
    await p.waitForTimeout(1200);
    if (s.act) await s.act(p);
    await p.waitForTimeout(600);
    await p.mouse.move(1439, 899);
    await brand(p);
    await p.screenshot({ path: OUT + s.n + ".png", animations: "disabled", timeout: 20000 });
    const boxes = await p.evaluate(() => {
      const out = [];
      const vis = (r) => r.width > 0 && r.height > 0 && r.bottom > 0 && r.right > 0 && r.top < innerHeight && r.left < innerWidth;
      for (const el of document.querySelectorAll("body *")) {
        const st = getComputedStyle(el);
        if (st.visibility === "hidden" || st.display === "none" || +st.opacity === 0) continue;
        const r = el.getBoundingClientRect();
        if (!vis(r)) continue;
        const role = el.getAttribute("role");
        if (el.tagName === "IMG" && el.closest("[role=dialog]")) out.push({ t: "__img", a: "", tag: "img", x: Math.round(r.left), y: Math.round(r.top), w: Math.round(r.width), h: Math.round(r.height) });
        if (["dialog", "menu", "alertdialog"].includes(role) || el.hasAttribute("data-radix-popper-content-wrapper")) out.push({ t: "__" + (role || "popper"), a: "", tag: el.tagName.toLowerCase(), x: Math.round(r.left), y: Math.round(r.top), w: Math.round(r.width), h: Math.round(r.height) });
        let own = [...el.childNodes].filter((c) => c.nodeType === 3).map((c) => c.textContent).join(" ").replace(/\s+/g, " ").trim();
        const extra = el.getAttribute("placeholder") || el.getAttribute("aria-label") || (el.tagName === "INPUT" ? el.value : "");
        if (own || extra) out.push({ t: own, a: extra || "", tag: el.tagName.toLowerCase(), x: Math.round(r.left), y: Math.round(r.top), w: Math.round(r.width), h: Math.round(r.height) });
      }
      return out;
    });
    writeFileSync(OUT + s.n + ".json", JSON.stringify(boxes));
    console.log("ok ", s.n);
  } catch (e) {
    console.log("ERR", s.n, String(e).split("\n")[0]);
  }
  if (s.guest) await p.close();
}
await browser.close();
