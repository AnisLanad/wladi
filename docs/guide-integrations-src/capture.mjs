// Captures du guide des intégrations : node docs/guide-integrations-src/capture.mjs
// Prérequis : API sur :3000, admin (npm run dev) sur :3001. Les réponses des intégrations sont
// simulées dans le navigateur (aucune donnée réelle lue ni modifiée).
import { chromium } from "../../admin/node_modules/playwright/index.mjs";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";

const BASE = "http://localhost:3001";
const OUT = new URL("./raw/", import.meta.url).pathname;
mkdirSync(OUT, { recursive: true });

const LOGO = "data:image/png;base64," + readFileSync(new URL("../brand/wladi-logo.png", import.meta.url)).toString("base64");
const base = { connected_at: null, connected_by: null, last_checked_at: null, last_error: "" };
const on = { connected_at: "2026-09-30T15:45:00+01:00", connected_by: "admin@wladi.app", last_checked_at: "2026-09-30T15:45:00+01:00", last_error: "" };
const providers = [{ code: "twilio", name: "Twilio", fields: ["account_sid", "auth_token", "sender"] }];
const OFF = {
  yalidine: { provider: "yalidine", name: "Yalidine Express", is_connected: false, api_id: "", api_token_masked: "", stats: null, ...base },
  fcm: { provider: "fcm", name: "Firebase Cloud Messaging", is_connected: false, project_id: "", client_email: "", devices_count: 0, ...base },
  smtp: { provider: "smtp", name: "Email (SMTP)", is_connected: false, credentials: { host: "", port: "", encryption: "", username: "", password: "", from_email: "", from_name: "" }, ...base },
  sms: { provider: "sms", name: "SMS", is_connected: false, sms_provider: "", credentials: {}, providers, ...base },
};
const ON = {
  yalidine: { ...OFF.yalidine, is_connected: true, api_id: "48213370915526604178", api_token_masked: "••••••••••••x9Kd", stats: { shipments: 128, delivered: 97, returned: 6 }, ...on },
  fcm: { ...OFF.fcm, is_connected: true, project_id: "wladi-boutique", client_email: "firebase-adminsdk-fbsvc@wladi-boutique.iam.gserviceaccount.com", devices_count: 342, ...on },
  smtp: { ...OFF.smtp, is_connected: true, credentials: { host: "smtp-relay.brevo.com", port: 587, encryption: "tls", username: "8f2a41001@smtp-brevo.com", password: "••••••••", from_email: "contact@wladi.app", from_name: "Wladi" }, ...on },
  sms: { ...OFF.sms, name: "Twilio", is_connected: true, sms_provider: "twilio", credentials: { account_sid: "AC3f1b…c2e9", auth_token: "••••••••", sender: "Wladi" }, ...on },
};

const HIDE = "nextjs-portal{display:none!important} *{caret-color:transparent!important}";
// Emails du jeu de démo (@demo.app) affichés en @wladi.app (affichage seulement).
const rebrand = (p) => p.evaluate(() => {
  const fix = (t) => t.replace(/@demo\.app/gi, "@wladi.app");
  const w = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
  for (let n; (n = w.nextNode());) { const v = fix(n.nodeValue); if (v !== n.nodeValue) n.nodeValue = v; }
});

const browser = await chromium.launch({ args: ["--lang=fr-FR"] });
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 2, locale: "fr-FR" });
let state = OFF;
await ctx.route(/\/api\/proxy\/admin\/settings\/integrations\/(yalidine|fcm|smtp|sms)\/?(\?.*)?$/, (route) => {
  const k = route.request().url().match(/integrations\/(\w+)/)[1];
  if (route.request().method() !== "GET") return route.abort();
  return route.fulfill({ json: state[k] });
});
const page = await ctx.newPage();
await page.goto(BASE + "/login");
await page.getByLabel("Email").fill("admin@demo.app");
await page.getByLabel("Mot de passe", { exact: true }).fill("motdepasse123");
await page.getByRole("button", { name: "Se connecter" }).click();
await page.waitForURL((u) => !u.pathname.startsWith("/login"), { timeout: 30000 });

async function shoot(name, fill) {
  await page.goto(BASE + "/settings/integrations", { waitUntil: "networkidle", timeout: 60000 });
  await page.addStyleTag({ content: HIDE });
  await page.waitForTimeout(1500);
  // Firebase est géré par l'équipe technique : sa carte n'apparaît pas dans ce guide.
  await page.evaluate(() => {
    const h = [...document.querySelectorAll("body *")].find((e) => e.children.length === 0 && e.textContent.trim() === "Firebase Cloud Messaging");
    let el = h;
    while (el && !(getComputedStyle(el).borderTopWidth !== "0px" && el.getBoundingClientRect().width > 500)) el = el.parentElement;
    el?.remove();
    const w = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
    for (let n; (n = w.nextNode());) if (n.nodeValue.includes("Notifications push de l'application, emails")) n.nodeValue = "Emails et SMS transactionnels.";
  });
  if (fill) await fill(page);
  await page.evaluate((src) => {
    document.activeElement?.blur();
    window.scrollTo(0, 0);
    for (const img of document.querySelectorAll("aside img, nav img")) if (!img.naturalWidth) { img.src = src; img.style.height = "28px"; img.style.width = "auto"; }
  }, LOGO);
  await page.mouse.move(1439, 5);
  await rebrand(page);
  await page.waitForTimeout(400);
  await page.screenshot({ path: OUT + name + ".png", fullPage: true, animations: "disabled" });
  const boxes = await page.evaluate(() => {
    const out = [];
    for (const el of document.querySelectorAll("body *")) {
      const r = el.getBoundingClientRect();
      if (!r.width || !r.height) continue;
      const own = [...el.childNodes].filter((c) => c.nodeType === 3).map((c) => c.textContent).join(" ").replace(/\s+/g, " ").trim();
      const extra = el.getAttribute("placeholder") || el.getAttribute("aria-label") || "";
      if (own || extra) out.push({ t: own, a: extra, tag: el.tagName.toLowerCase(), x: Math.round(r.left + scrollX), y: Math.round(r.top + scrollY), w: Math.round(r.width), h: Math.round(r.height) });
    }
    // cartes : plus petit ancêtre « bordé » de chaque titre d'intégration
    for (const title of ["Yalidine Express", "Email (SMTP)", "Fournisseur SMS (optionnel)"]) {
      const h = [...document.querySelectorAll("body *")].find((e) => e.children.length === 0 && e.textContent.trim() === title);
      let el = h;
      while (el && !(getComputedStyle(el).borderTopWidth !== "0px" && el.getBoundingClientRect().width > 500)) el = el.parentElement;
      if (el) { const r = el.getBoundingClientRect(); out.push({ t: "__card:" + title, a: "", tag: "card", x: Math.round(r.left + scrollX), y: Math.round(r.top + scrollY), w: Math.round(r.width), h: Math.round(r.height) }); }
    }
    out.push({ t: "__page", a: "", tag: "page", x: 0, y: 0, w: document.documentElement.scrollWidth, h: document.documentElement.scrollHeight });
    return out;
  });
  writeFileSync(OUT + name + ".json", JSON.stringify(boxes));
  console.log("ok", name);
}

await shoot("off");
await shoot("filled", async (p) => {
  await p.getByLabel("Identifiant API (X-API-ID)").fill("48213370915526604178");
  await p.getByLabel("Jeton API (X-API-TOKEN)").fill("Zq8mT2vXw4LrB7nYc1HdPe5KsUa9Gf3JxNo6ViRt0CbMlEyQ");
  await p.getByLabel("Serveur SMTP").fill("smtp-relay.brevo.com");
  await p.getByLabel("Identifiant", { exact: true }).fill("8f2a41001@smtp-brevo.com");
  await p.getByLabel("Mot de passe / clé SMTP").fill("xsmtpsib-3f9c2a7b1e5d");
  await p.getByLabel("Adresse d'expédition").fill("contact@wladi.app");
  await p.getByLabel("Nom d'expéditeur").fill("Wladi");
  await p.getByLabel("Identifiant du compte (Account SID)").fill("AC3f1b9d27a6e04c58b1d7f0a94c2e9");
  await p.getByLabel("Jeton d'authentification").fill("7c1e9a40b2d85f36");
  await p.locator("#sms_sender").fill("Wladi");
});
state = ON;
await shoot("on");
await browser.close();
