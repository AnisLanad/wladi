import { z } from "zod";

/** Entier compris entre `min` et `max` saisi en texte. */
function boundedInteger(min: number, max: number, message: string) {
  return z
    .string()
    .trim()
    .refine(
      (value) => /^\d{1,6}$/.test(value) && Number(value) >= min && Number(value) <= max,
      message,
    )
    .transform(Number);
}

/** Bornes identiques au serializer Django ; messages = clés `validation.*`. */
export const imageSearchSettingsSchema = z.object({
  enabled: z.boolean(),
  daily_user_limit: boundedInteger(1, 500, "imageSearchUserLimit"),
  daily_search_limit: boundedInteger(1, 100_000, "imageSearchDailyLimit"),
});

export type ImageSearchSettingsInput = z.input<typeof imageSearchSettingsSchema>;
export type ImageSearchSettingsValues = z.output<typeof imageSearchSettingsSchema>;
