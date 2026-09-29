import { z } from "zod";

import { COUPON_TYPES, DISCOUNT_TYPES } from "./types";

/** Messages = clés `validation.*` (cf. `useFieldErrorMessage`). */
const PRICE_PATTERN = /^\d{1,10}([.,]\d{1,2})?$/;
const INT_PATTERN = /^\d{1,9}$/;
const CODE_PATTERN = /^[A-Za-z0-9_-]{3,40}$/;

const optionalAmount = z
  .string()
  .trim()
  .refine((value) => value === "" || PRICE_PATTERN.test(value), "price");
const optionalCount = z
  .string()
  .trim()
  .refine((value) => value === "" || (INT_PATTERN.test(value) && Number(value) >= 1), "integer");

export const toAmount = (value: string) => value.trim().replace(",", ".");

export const couponSchema = z
  .object({
    code: z.string().trim().regex(CODE_PATTERN, "couponCode"),
    name: z.string().trim().min(1, "required").max(120, "tooLong"),
    description: z.string().trim().max(300, "tooLong"),
    type: z.enum(COUPON_TYPES),
    value: optionalAmount,
    max_discount: optionalAmount,
    min_order_amount: optionalAmount,
    max_uses: optionalCount,
    max_uses_per_user: optionalCount,
    starts_at: z.string(),
    ends_at: z.string(),
    is_active: z.boolean(),
    is_public: z.boolean(),
  })
  .superRefine((values, ctx) => {
    const value = Number(toAmount(values.value || "0"));
    if (values.type === "percent" && !(value > 0 && value <= 100)) {
      ctx.addIssue({ code: "custom", path: ["value"], message: "percent" });
    }
    if (values.type === "fixed" && !(value > 0)) {
      ctx.addIssue({ code: "custom", path: ["value"], message: "price" });
    }
    if (values.starts_at && values.ends_at && values.ends_at <= values.starts_at) {
      ctx.addIssue({ code: "custom", path: ["ends_at"], message: "endAfterStart" });
    }
  });
export type CouponValues = z.infer<typeof couponSchema>;

export const promotionSchema = z
  .object({
    name: z.string().trim().min(1, "required").max(120, "tooLong"),
    description: z.string().trim().max(300, "tooLong"),
    discount_type: z.enum(DISCOUNT_TYPES),
    value: z.string().trim().regex(PRICE_PATTERN, "price"),
    starts_at: z.string().min(1, "required"),
    ends_at: z.string().min(1, "required"),
    is_active: z.boolean(),
    product_ids: z.array(z.string()).min(1, "productsRequired"),
  })
  .superRefine((values, ctx) => {
    const value = Number(toAmount(values.value || "0"));
    if (values.discount_type === "percent" && !(value > 0 && value < 100)) {
      ctx.addIssue({ code: "custom", path: ["value"], message: "percent" });
    }
    if (values.discount_type === "fixed" && !(value > 0)) {
      ctx.addIssue({ code: "custom", path: ["value"], message: "price" });
    }
    if (values.starts_at && values.ends_at && values.ends_at <= values.starts_at) {
      ctx.addIssue({ code: "custom", path: ["ends_at"], message: "endAfterStart" });
    }
  });
export type PromotionValues = z.infer<typeof promotionSchema>;
