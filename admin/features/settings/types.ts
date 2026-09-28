import type { Locale } from "@/i18n/config";

export type StoreSettings = {
  store_name: string;
  contact_email: string;
  contact_phone: string;
  timezone: string;
  currency: string;
  default_language: Locale;
  logo: string | null;
  updated_at: string;
};

export const CURRENCIES = ["DZD", "EUR", "USD"] as const;

export const TIMEZONES = [
  "Africa/Algiers",
  "Africa/Casablanca",
  "Africa/Tunis",
  "Europe/Paris",
  "Europe/London",
  "UTC",
] as const;
