import { z } from "zod";

import { CURRENCIES } from "./types";

export const PHONE_PATTERN = /^\+?\d{8,15}$/;

export const generalSettingsSchema = z.object({
  store_name: z.string().trim().min(1, "required").max(120, "tooLong"),
  contact_email: z.union([z.literal(""), z.email("email")]),
  contact_phone: z
    .string()
    .trim()
    .transform((value) => value.replace(/[\s.-]/g, ""))
    .refine((value) => value === "" || PHONE_PATTERN.test(value), "phone"),
  timezone: z.string().min(1, "required"),
  currency: z.enum(CURRENCIES, "required"),
  default_language: z.enum(["fr", "en"]),
});

export type GeneralSettingsInput = z.input<typeof generalSettingsSchema>;
export type GeneralSettingsValues = z.output<typeof generalSettingsSchema>;

const AMOUNT_PATTERN = /^\d{1,10}([.,]\d{1,2})?$/;
// Délai en jours ouvrés : « 2-4 » ou « 3 ».
export const DAYS_PATTERN = /^\d{1,2}(-\d{1,2})?$/;

const amount = z
  .string()
  .trim()
  .min(1, "required")
  .refine((value) => AMOUNT_PATTERN.test(value), "price")
  .transform((value) => value.replace(",", "."));

const days = z
  .string()
  .trim()
  .min(1, "required")
  .refine((value) => {
    if (!DAYS_PATTERN.test(value)) return false;
    const [min, max = min] = value.split("-").map(Number);
    return min! >= 1 && max! >= min!;
  }, "days");

export const deliverySettingsSchema = z.object({
  home_delivery_fee: amount,
  stopdesk_fee: amount,
  // Vide = livraison jamais offerte.
  free_delivery_from: z
    .string()
    .trim()
    .transform((value) => value.replace(/\s/g, ""))
    .refine(
      (value) =>
        value === "" || (AMOUNT_PATTERN.test(value) && Number(value.replace(",", ".")) > 0),
      "price",
    )
    .transform((value) => (value === "" ? null : value.replace(",", "."))),
  home_delivery_days: days,
  stopdesk_delivery_days: days,
  excluded_wilayas: z.array(z.number().int()),
});

export type DeliverySettingsInput = z.input<typeof deliverySettingsSchema>;
export type DeliverySettingsValues = z.output<typeof deliverySettingsSchema>;

export const yalidineCredentialsSchema = z.object({
  api_id: z.string().trim().min(1, "required").max(200, "tooLong"),
  api_token: z.string().trim().min(1, "required").max(500, "tooLong"),
});

export type YalidineCredentialsValues = z.infer<typeof yalidineCredentialsSchema>;

/** Contenu du JSON du compte de service Firebase (Paramètres du projet › Comptes de service). */
export const fcmCredentialsSchema = z.object({
  service_account: z
    .string()
    .trim()
    .min(1, "required")
    .max(10_000, "tooLong")
    .refine((value) => {
      try {
        const parsed: unknown = JSON.parse(value);
        return typeof parsed === "object" && parsed !== null && "private_key" in parsed;
      } catch {
        return false;
      }
    }, "serviceAccount"),
});
export type FcmCredentialsValues = z.infer<typeof fcmCredentialsSchema>;

export const smsCredentialsSchema = z.object({
  provider: z.string().min(1, "required"),
  account_sid: z.string().trim().min(1, "required").max(100, "tooLong"),
  auth_token: z.string().trim().min(1, "required").max(200, "tooLong"),
  sender: z.string().trim().min(1, "required").max(30, "tooLong"),
});
export type SmsCredentialsValues = z.infer<typeof smsCredentialsSchema>;

export const paymentSettingsSchema = z
  .object({
    cod_enabled: z.boolean(),
    bank_transfer_enabled: z.boolean(),
    bank_name: z.string().trim().max(120, "tooLong"),
    ccp_account: z.string().trim().max(60, "tooLong"),
    rib: z.string().trim().max(60, "tooLong"),
    account_holder: z.string().trim().max(120, "tooLong"),
    // Saisi comme texte (champ de formulaire), envoyé comme entier (1 à 720 h).
    receipt_validation_hours: z
      .string()
      .trim()
      .refine(
        (value) => /^\d{1,3}$/.test(value) && Number(value) >= 1 && Number(value) <= 720,
        "hours",
      )
      .transform(Number),
  })
  .refine((values) => values.cod_enabled || values.bank_transfer_enabled, {
    message: "paymentMethodRequired",
    path: ["cod_enabled"],
  });

export type PaymentSettingsInput = z.input<typeof paymentSettingsSchema>;
export type PaymentSettingsValues = z.output<typeof paymentSettingsSchema>;

/** Entier saisi comme texte (champ de formulaire), envoyé comme nombre. */
const integer = (min: number, max: number, message: string) =>
  z
    .string()
    .trim()
    .refine(
      (value) => /^\d{1,6}$/.test(value) && Number(value) >= min && Number(value) <= max,
      message,
    )
    .transform(Number);

export const workflowSettingsSchema = z.object({
  auto_confirmation: z.boolean(),
  callback_delay_minutes: integer(1, 1440, "minutes"),
  max_attempts_before_cancellation: integer(1, 20, "attempts"),
  confirmation_deadline_hours: integer(1, 720, "hours"),
  critical_stock_threshold: integer(0, 100000, "integer"),
  auto_cancel_hours_without_restock: integer(0, 720, "hoursOrZero"),
  auto_unpublish_out_of_stock: z.boolean(),
});

export type WorkflowSettingsInput = z.input<typeof workflowSettingsSchema>;
export type WorkflowSettingsValues = z.output<typeof workflowSettingsSchema>;
