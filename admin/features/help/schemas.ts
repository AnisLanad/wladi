import { z } from "zod";

export const SLUG_PATTERN = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;

export const pageSchema = z.object({
  slug: z.string().trim().min(1, "required").max(80, "tooLong").regex(SLUG_PATTERN, "slug"),
  title_fr: z.string().trim().min(1, "required").max(160, "tooLong"),
  title_en: z.string().trim().max(160, "tooLong"),
  body_fr: z.string().max(50_000, "tooLong"),
  body_en: z.string().max(50_000, "tooLong"),
  is_published: z.boolean(),
  position: z.coerce.number().int("integer").min(0, "integer").max(32767, "integer"),
});
export type PageValues = z.infer<typeof pageSchema>;
export type PageFormInput = z.input<typeof pageSchema>;

export const ticketNoteSchema = z.object({
  admin_note: z.string().max(500, "tooLong"),
});
export type TicketNoteValues = z.infer<typeof ticketNoteSchema>;
