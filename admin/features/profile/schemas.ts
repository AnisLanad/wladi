import { z } from "zod";

import { PHONE_PATTERN } from "@/features/settings/schemas";

export const profileSchema = z.object({
  first_name: z.string().trim().max(100, "tooLong"),
  last_name: z.string().trim().max(100, "tooLong"),
  phone: z
    .string()
    .trim()
    .transform((value) => value.replace(/[\s.-]/g, ""))
    .refine((value) => value === "" || PHONE_PATTERN.test(value), "phone"),
});

export type ProfileInput = z.input<typeof profileSchema>;
export type ProfileValues = z.output<typeof profileSchema>;

export const passwordSchema = z
  .object({
    current_password: z.string().min(1, "required"),
    new_password: z.string().min(8, "passwordMin"),
    confirm_password: z.string().min(1, "required"),
  })
  .refine((values) => values.new_password === values.confirm_password, {
    path: ["confirm_password"],
    message: "passwordMismatch",
  });

export type PasswordValues = z.infer<typeof passwordSchema>;
