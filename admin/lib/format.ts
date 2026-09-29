/** Formatage partagé : prix (DZD), dates, nombres. Locale FR par défaut. */

export const DEFAULT_CURRENCY = "DZD";

export function formatNumber(value: number, locale = "fr", maximumFractionDigits = 0): string {
  return new Intl.NumberFormat(locale === "fr" ? "fr-FR" : "en-US", {
    maximumFractionDigits,
  }).format(value);
}

/** `4500` -> `4 500,00 DZD` (fr) / `4,500.00 DZD` (en) : la devise suit le montant comme sur les maquettes. */
export function formatPrice(
  value: number | string,
  { currency = DEFAULT_CURRENCY, locale = "fr" }: { currency?: string; locale?: string } = {},
): string {
  const amount = typeof value === "string" ? Number(value) : value;
  const formatted = new Intl.NumberFormat(locale === "fr" ? "fr-FR" : "en-US", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  }).format(Number.isFinite(amount) ? amount : 0);
  return `${formatted} ${currency}`;
}

/** `12345.5` -> `12 345,50` (montant sans devise, pour les KPI « valeur + unité »). */
export function formatAmount(value: number | string, locale = "fr"): string {
  const amount = typeof value === "string" ? Number(value) : value;
  return new Intl.NumberFormat(locale === "fr" ? "fr-FR" : "en-US", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  }).format(Number.isFinite(amount) ? amount : 0);
}

export function formatDate(value: string | Date, locale = "fr"): string {
  return new Intl.DateTimeFormat(locale === "fr" ? "fr-FR" : "en-GB", {
    day: "2-digit",
    month: "2-digit",
    year: "2-digit",
    timeZone: "Africa/Algiers",
  }).format(new Date(value));
}

export function formatDateTime(value: string | Date, locale = "fr"): string {
  return new Intl.DateTimeFormat(locale === "fr" ? "fr-FR" : "en-GB", {
    dateStyle: "medium",
    timeStyle: "short",
    timeZone: "Africa/Algiers",
  }).format(new Date(value));
}

const RELATIVE_UNITS: [Intl.RelativeTimeFormatUnit, number][] = [
  ["year", 365 * 24 * 3600],
  ["month", 30 * 24 * 3600],
  ["week", 7 * 24 * 3600],
  ["day", 24 * 3600],
  ["hour", 3600],
  ["minute", 60],
];

/** « il y a 2 min », « hier »… */
export function formatRelative(value: string | Date, locale = "fr", now = new Date()): string {
  const seconds = (new Date(value).getTime() - now.getTime()) / 1000;
  const rtf = new Intl.RelativeTimeFormat(locale, { numeric: "auto" });
  for (const [unit, size] of RELATIVE_UNITS) {
    if (Math.abs(seconds) >= size) return rtf.format(Math.round(seconds / size), unit);
  }
  return rtf.format(0, "minute");
}

/** « Chrome — macOS » à partir d'un user-agent. */
export function describeUserAgent(userAgent: string): string {
  if (!userAgent) return "—";
  const browser =
    [
      ["Edg/", "Edge"],
      ["OPR/", "Opera"],
      ["Firefox/", "Firefox"],
      ["Chrome/", "Chrome"],
      ["Safari/", "Safari"],
      ["Dart/", "App mobile"],
      ["okhttp", "App mobile"],
    ].find(([token]) => userAgent.includes(token!))?.[1] ?? "Navigateur";
  const os =
    [
      ["iPhone", "iPhone"],
      ["iPad", "iPad"],
      ["Android", "Android"],
      ["Windows NT 10", "Windows"],
      ["Windows", "Windows"],
      ["Mac OS X", "macOS"],
      ["Linux", "Linux"],
    ].find(([token]) => userAgent.includes(token!))?.[1] ?? "";
  return os ? `${browser} — ${os}` : browser;
}
