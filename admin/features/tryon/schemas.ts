import { z } from "zod";

/** Messages = clés `validation.*` (cf. `useFieldErrorMessage`). */
export const tryOnSettingsSchema = z.object({
  enabled: z.boolean(),
  daily_user_limit: z
    .string()
    .trim()
    .refine(
      (value) => /^\d{1,3}$/.test(value) && Number(value) >= 1 && Number(value) <= 100,
      "tryonLimit",
    )
    .transform(Number),
  daily_budget_usd: z
    .string()
    .trim()
    .transform((value) => value.replace(",", "."))
    .refine(
      (value) =>
        /^\d{1,4}(\.\d{1,2})?$/.test(value) && Number(value) >= 0.01 && Number(value) <= 1000,
      "tryonBudget",
    ),
});

export type TryOnSettingsInput = z.input<typeof tryOnSettingsSchema>;
export type TryOnSettingsValues = z.output<typeof tryOnSettingsSchema>;
