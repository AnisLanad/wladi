import { z } from "zod";

/** Motif obligatoire (annulation d'une commande, rejet d'un reçu). */
export const reasonSchema = z.object({
  reason: z.string().trim().min(1, "required").max(300, "tooLong"),
});
export type ReasonValues = z.infer<typeof reasonSchema>;

export const shipSchema = z.object({
  tracking_number: z.string().trim().max(64, "tooLong"),
});
export type ShipValues = z.infer<typeof shipSchema>;
