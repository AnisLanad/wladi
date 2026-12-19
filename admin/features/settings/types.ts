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

/** `GET /api/admin/settings/delivery` (montants en chaînes « 600.00 »). */
export type DeliverySettings = {
  home_delivery_fee: string;
  stopdesk_fee: string;
  free_delivery_from: string | null;
  home_delivery_days: string;
  stopdesk_delivery_days: string;
  excluded_wilayas: number[];
  updated_at: string;
  updated_by: string | null;
};

export type Wilaya = {
  code: number;
  name: string;
  name_ar: string;
  is_delivered: boolean;
};

/** `GET /api/admin/settings/integrations/yalidine` : le jeton n'est jamais renvoyé en clair. */
export type YalidineIntegration = {
  provider: "yalidine";
  name: string;
  is_connected: boolean;
  api_id: string;
  api_token_masked: string;
  connected_at: string | null;
  connected_by: string | null;
  last_checked_at: string | null;
  last_error: string;
  stats: { shipments: number; delivered: number; returned: number } | null;
};

type IntegrationBase = {
  is_connected: boolean;
  connected_at: string | null;
  connected_by: string | null;
  last_checked_at: string | null;
  last_error: string;
};

/** `GET /api/admin/settings/integrations/fcm` (compte de service jamais renvoyé). */
export type FcmIntegration = IntegrationBase & {
  provider: "fcm";
  name: string;
  project_id: string;
  client_email: string;
  devices_count: number;
};

export type SmsProviderInfo = { code: string; name: string; fields: string[] };

/** `GET /api/admin/settings/integrations/sms` (secrets masqués). */
export type SmsIntegration = IntegrationBase & {
  provider: "sms";
  name: string;
  sms_provider: string;
  credentials: Record<string, string>;
  providers: SmsProviderInfo[];
};

export type SmtpEncryption = "tls" | "ssl" | "none";

/** `GET /api/admin/settings/integrations/smtp` (mot de passe masqué). */
export type SmtpIntegration = IntegrationBase & {
  provider: "smtp";
  name: string;
  credentials: {
    host: string;
    port: number | "";
    encryption: SmtpEncryption | "";
    username: string;
    password: string;
    from_email: string;
    from_name: string;
  };
};

/** `GET /api/admin/settings/workflow` (confirmation téléphonique + stock). */
export type WorkflowSettings = {
  auto_confirmation: boolean;
  callback_delay_minutes: number;
  max_attempts_before_cancellation: number;
  confirmation_deadline_hours: number;
  auto_cancel_hours_without_restock: number;
  critical_stock_threshold: number;
  auto_unpublish_out_of_stock: boolean;
  updated_at: string;
  updated_by: string | null;
};
