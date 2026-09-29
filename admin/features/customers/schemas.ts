import { z } from "zod";

/** Motif facultatif de désactivation d'un compte client (tracé au journal d'audit). */
export const deactivateSchema = z.object({
  reason: z.string().trim().max(300, "tooLong"),
});
export type DeactivateValues = z.infer<typeof deactivateSchema>;
