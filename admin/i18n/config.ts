export const locales = ["fr", "en", "ar"] as const;
export type Locale = (typeof locales)[number];
export const defaultLocale: Locale = "fr";
export const LOCALE_COOKIE = "NEXT_LOCALE";

/** Langues écrites de droite à gauche. */
const RTL_LOCALES: readonly Locale[] = ["ar"];

export function isLocale(value: unknown): value is Locale {
  return typeof value === "string" && (locales as readonly string[]).includes(value);
}

export function localeDirection(locale: string): "rtl" | "ltr" {
  return isLocale(locale) && RTL_LOCALES.includes(locale) ? "rtl" : "ltr";
}
