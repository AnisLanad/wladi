import { z } from "zod";

import { PHONE_PATTERN } from "@/features/settings/schemas";

import { CALL_RESULTS } from "./types";

/** Panneau « Call result » : champs conditionnels selon le résultat choisi. */
export const callResultSchema = z
  .object({
    result: z.enum(CALL_RESULTS, "required"),
    notes: z.string().trim().max(500, "tooLong"),
    // `<input type="datetime-local">` (heure locale).
    callback_at: z.string(),
    first_name: z.string().trim().max(80, "tooLong"),
    last_name: z.string().trim().max(80, "tooLong"),
    phone: z
      .string()
      .trim()
      .transform((value) => value.replace(/[\s.-]/g, "")),
    wilaya_code: z.string(),
    commune_id: z.string(),
    street: z.string().trim().max(255, "tooLong"),
    postcode: z.string().trim().max(10, "tooLong"),
    confirm_after_update: z.boolean(),
  })
  .superRefine((values, ctx) => {
    if (values.result === "callback_requested") {
      const date = new Date(values.callback_at);
      if (!values.callback_at || Number.isNaN(date.getTime())) {
        ctx.addIssue({ code: "custom", path: ["callback_at"], message: "required" });
      } else if (date.getTime() <= Date.now()) {
        ctx.addIssue({ code: "custom", path: ["callback_at"], message: "futureDate" });
      }
    }
    if (values.result === "address_change_requested") {
      for (const key of [
        "first_name",
        "last_name",
        "street",
        "wilaya_code",
        "commune_id",
      ] as const) {
        if (!values[key]) ctx.addIssue({ code: "custom", path: [key], message: "required" });
      }
      if (!PHONE_PATTERN.test(values.phone)) {
        ctx.addIssue({ code: "custom", path: ["phone"], message: "phone" });
      }
    }
  });

export type CallResultInput = z.input<typeof callResultSchema>;
export type CallResultValues = z.output<typeof callResultSchema>;
