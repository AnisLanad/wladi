import { z } from "zod";

import type { AdminProduct, ProductVariant, ProductWrite, VariantWrite } from "./types";

/** Messages = clés `validation.*` (cf. `useFieldErrorMessage`). */
const PRICE_PATTERN = /^\d{1,10}([.,]\d{1,2})?$/;
const INT_PATTERN = /^\d{1,9}$/;

const optionalPrice = z
  .string()
  .trim()
  .refine((value) => value === "" || PRICE_PATTERN.test(value), "price");
const optionalInt = z
  .string()
  .trim()
  .refine((value) => value === "" || INT_PATTERN.test(value), "integer");
const optionalUrl = z
  .string()
  .trim()
  .refine((value) => value === "" || z.url().safeParse(value).success, "url");

export const productInfoSchema = z.object({
  name: z.string().trim().min(1, "required").max(200, "tooLong"),
  brand: z.string(),
  category: z.string(),
  description: z.string(),
  price: optionalPrice,
  compare_at_price: optionalPrice,
  sku: z.string().trim().max(64, "tooLong"),
  fit: z.string().trim().max(40, "tooLong"),
  season: z.string().trim().max(40, "tooLong"),
  allow_backorder: z.boolean(),
  backorder_lead_time: optionalInt,
});
export type ProductInfoValues = z.infer<typeof productInfoSchema>;

export const EMPTY_PRODUCT_INFO: ProductInfoValues = {
  name: "",
  brand: "",
  category: "",
  description: "",
  price: "",
  compare_at_price: "",
  sku: "",
  fit: "",
  season: "",
  allow_backorder: false,
  backorder_lead_time: "",
};

const normalizePrice = (value: string) => value.trim().replace(",", ".");

export function toProductInfoValues(product: AdminProduct): ProductInfoValues {
  return {
    name: product.name,
    brand: product.brand ? String(product.brand.id) : "",
    category: product.category ? String(product.category.id) : "",
    description: product.description,
    price: Number(product.price) > 0 ? product.price : "",
    compare_at_price: product.compare_at_price ?? "",
    sku: product.sku ?? "",
    fit: product.fit,
    season: product.season,
    allow_backorder: product.allow_backorder,
    backorder_lead_time:
      product.backorder_lead_time === null ? "" : String(product.backorder_lead_time),
  };
}

export function toProductWrite(values: ProductInfoValues): ProductWrite {
  return {
    name: values.name.trim(),
    brand: values.brand ? Number(values.brand) : null,
    category: values.category ? Number(values.category) : null,
    description: values.description,
    ...(values.price ? { price: normalizePrice(values.price) } : {}),
    compare_at_price: values.compare_at_price ? normalizePrice(values.compare_at_price) : null,
    sku: values.sku.trim() || null,
    fit: values.fit.trim(),
    season: values.season.trim(),
    allow_backorder: values.allow_backorder,
    backorder_lead_time: values.backorder_lead_time ? Number(values.backorder_lead_time) : null,
  };
}

export const mediaSchema = z.object({ video_url: optionalUrl });
export type MediaValues = z.infer<typeof mediaSchema>;

export const attributesSchema = z.object({
  attributes: z.array(
    z
      .object({
        name: z.string().trim().max(80, "tooLong"),
        value: z.string().trim().max(255, "tooLong"),
      })
      // Ligne vide ignorée ; une ligne à moitié remplie est une erreur.
      .superRefine((row, ctx) => {
        if (row.name && !row.value)
          ctx.addIssue({ code: "custom", path: ["value"], message: "required" });
        if (!row.name && row.value)
          ctx.addIssue({ code: "custom", path: ["name"], message: "required" });
      }),
  ),
});
export type AttributesValues = z.infer<typeof attributesSchema>;

export const variantsSchema = z.object({
  variants: z.array(
    z.object({
      id: z.number().optional(),
      size: z.string().trim().max(60, "tooLong"),
      color: z.string(),
      sku: z.string().trim().max(64, "tooLong"),
      price: optionalPrice,
      stock: z
        .string()
        .trim()
        .refine((value) => INT_PATTERN.test(value), "integer"),
      sold_count: z.number(),
    }),
  ),
});
export type VariantsValues = z.infer<typeof variantsSchema>;
export type VariantRow = VariantsValues["variants"][number];

export const EMPTY_VARIANT: VariantRow = {
  size: "",
  color: "",
  sku: "",
  price: "",
  stock: "0",
  sold_count: 0,
};

export function toVariantRow(variant: ProductVariant): VariantRow {
  return {
    id: variant.id,
    size: variant.options.size ?? "",
    color: variant.options.color ?? "",
    sku: variant.sku ?? "",
    price: variant.price ?? "",
    stock: String(variant.stock),
    sold_count: variant.sold_count,
  };
}

export function toVariantWrite(row: VariantRow): VariantWrite {
  const options: VariantWrite["options"] = {};
  if (row.size.trim()) options.size = row.size.trim();
  if (row.color) options.color = row.color;
  return {
    ...(row.id !== undefined ? { id: row.id } : {}),
    options,
    sku: row.sku.trim() || null,
    price: row.price ? normalizePrice(row.price) : null,
    stock: Number(row.stock),
  };
}

// --- Référentiels -----------------------------------------------------------------

const position = z
  .string()
  .trim()
  .refine((value) => INT_PATTERN.test(value), "integer");

export const categorySchema = z.object({
  name: z.string().trim().min(1, "required").max(120, "tooLong"),
  parent: z.string(),
  position,
  is_active: z.boolean(),
  is_featured: z.boolean(),
});
export type CategoryValues = z.infer<typeof categorySchema>;

export const brandSchema = z.object({
  name: z.string().trim().min(1, "required").max(120, "tooLong"),
  is_active: z.boolean(),
});
export type BrandValues = z.infer<typeof brandSchema>;

export const HEX_PATTERN = /^#[0-9A-Fa-f]{6}$/;

export const colorSchema = z.object({
  name: z.string().trim().min(1, "required").max(60, "tooLong"),
  hex: z.string().trim().regex(HEX_PATTERN, "hex"),
  position,
});
export type ColorValues = z.infer<typeof colorSchema>;

export const bannerSchema = z.object({
  title: z.string().trim().min(1, "required").max(120, "tooLong"),
  subtitle: z.string().trim().max(200, "tooLong"),
  link: z.string().trim().max(300, "tooLong"),
  tab: z.string(),
  position,
  is_active: z.boolean(),
});
export type BannerValues = z.infer<typeof bannerSchema>;

export const promoStripSchema = z.object({
  text: z.string().trim().min(1, "required").max(200, "tooLong"),
  link: z.string().trim().max(300, "tooLong"),
  position,
  is_active: z.boolean(),
});
export type PromoStripValues = z.infer<typeof promoStripSchema>;
