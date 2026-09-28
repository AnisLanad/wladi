import { z } from "zod";

// Les messages sont des clés i18n (namespace `validation`).
export const loginSchema = z.object({
  email: z.email("email"),
  password: z.string().min(1, "required"),
});

export type LoginValues = z.infer<typeof loginSchema>;
