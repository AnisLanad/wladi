import { z } from "zod";

import type { CampaignAudience } from "./types";

/** Limites des compteurs de la maquette (« Title (0/65) », « Body (0/178) »). */
export const CAMPAIGN_TITLE_MAX = 65;
export const CAMPAIGN_BODY_MAX = 178;

export const AUDIENCES: CampaignAudience[] = [
  "all",
  "by_wilaya",
  "by_category_interest",
  "active_30d",
  "inactive_30d",
  "new_30d",
];

export const campaignSchema = z
  .object({
    audience: z.enum([
      "all",
      "by_wilaya",
      "by_category_interest",
      "active_30d",
      "inactive_30d",
      "new_30d",
    ]),
    wilayas: z.array(z.number().int()),
    categories: z.array(z.number().int()),
    language: z.enum(["all", "fr", "en"]),
    title: z.string().trim().min(1, "required").max(CAMPAIGN_TITLE_MAX, "tooLong"),
    body: z.string().trim().min(1, "required").max(CAMPAIGN_BODY_MAX, "tooLong"),
    send_mode: z.enum(["now", "schedule"]),
    /** `<input type="datetime-local">` (heure locale). */
    scheduled_at: z.string(),
  })
  .superRefine((values, ctx) => {
    if (values.audience === "by_wilaya" && values.wilayas.length === 0) {
      ctx.addIssue({ code: "custom", path: ["wilayas"], message: "wilayaRequired" });
    }
    if (values.audience === "by_category_interest" && values.categories.length === 0) {
      ctx.addIssue({ code: "custom", path: ["categories"], message: "categoryRequired" });
    }
    if (values.send_mode === "schedule") {
      const date = values.scheduled_at ? new Date(values.scheduled_at) : null;
      if (!date || Number.isNaN(date.getTime())) {
        ctx.addIssue({ code: "custom", path: ["scheduled_at"], message: "required" });
      } else if (date.getTime() <= Date.now()) {
        ctx.addIssue({ code: "custom", path: ["scheduled_at"], message: "futureDate" });
      }
    }
  });
export type CampaignValues = z.infer<typeof campaignSchema>;

/** Variables acceptées par l'API dans les modèles (`{order_id}`…). */
export const TEMPLATE_VARIABLES = [
  "order_id",
  "client_name",
  "tracking_number",
  "total",
  "reason",
] as const;

const VARIABLE_RE = /\{(\w+)\}/g;

export function unknownVariables(text: string): string[] {
  const known = new Set<string>(TEMPLATE_VARIABLES);
  return [...new Set([...text.matchAll(VARIABLE_RE)].map((match) => match[1]))].filter(
    (name) => !known.has(name),
  );
}

const templateText = (max: number) =>
  z
    .string()
    .trim()
    .max(max, "tooLong")
    .refine((value) => unknownVariables(value).length === 0, "templateVariable");

export const templateSchema = z.object({
  trigger: z.enum([
    "received",
    "confirmed",
    "preparing",
    "shipped",
    "out_for_delivery",
    "delivered",
    "cancelled",
    "receipt_approved",
    "receipt_rejected",
  ]),
  channel: z.enum(["push", "sms"]),
  title_fr: templateText(65),
  title_en: templateText(65),
  message_fr: templateText(500).pipe(z.string().min(1, "required")),
  message_en: templateText(500),
  is_active: z.boolean(),
});
export type TemplateValues = z.infer<typeof templateSchema>;

/** Remplace les variables par des exemples (aperçu du dialog d'édition). */
export function renderTemplatePreview(text: string, samples: Record<string, string>): string {
  return text.replace(VARIABLE_RE, (match, name: string) => samples[name] ?? match);
}
