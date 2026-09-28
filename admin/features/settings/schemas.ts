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
