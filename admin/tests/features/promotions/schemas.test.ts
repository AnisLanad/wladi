import { describe, expect, it } from "vitest";

import {
  couponSchema,
  promotionSchema,
  toAmount,
  type CouponValues,
  type PromotionValues,
} from "@/features/promotions/schemas";

const COUPON: CouponValues = {
  code: "ETE25",
  name: "Été",
  description: "",
  type: "percent",
  value: "25",
  max_discount: "",
  min_order_amount: "",
  max_uses: "",
  max_uses_per_user: "1",
  starts_at: "",
  ends_at: "",
  is_active: true,
  is_public: false,
};

const PROMOTION: PromotionValues = {
  name: "Soldes",
  description: "",
  discount_type: "percent",
  value: "30",
  starts_at: "2026-10-01T10:00",
  ends_at: "2026-10-05T10:00",
  is_active: true,
  product_ids: ["p1"],
};

function issues(schema: typeof couponSchema | typeof promotionSchema, values: unknown) {
  const result = schema.safeParse(values);
  return result.success
    ? {}
    : Object.fromEntries(result.error.issues.map((i) => [i.path.join("."), i.message]));
}

describe("toAmount", () => {
  it("rogne et remplace la virgule décimale", () => {
    expect(toAmount(" 12,5 ")).toBe("12.5");
    expect(toAmount("300")).toBe("300");
  });
});

describe("couponSchema", () => {
  it("accepte un code valide", () => {
    expect(couponSchema.safeParse(COUPON).success).toBe(true);
  });

  it.each([
    ["ab", "couponCode"],
    ["a".repeat(41), "couponCode"],
    ["bad code", "couponCode"],
    ["é-code", "couponCode"],
    ["", "couponCode"],
  ])("code %j refusé (%s)", (code, message) => {
    expect(issues(couponSchema, { ...COUPON, code }).code).toBe(message);
  });

  it.each(["abc", "A_b-9", "a".repeat(40)])("code %j accepté", (code) => {
    expect(couponSchema.safeParse({ ...COUPON, code }).success).toBe(true);
  });

  it("nom obligatoire et limité à 120 caractères", () => {
    expect(issues(couponSchema, { ...COUPON, name: "  " }).name).toBe("required");
    expect(issues(couponSchema, { ...COUPON, name: "x".repeat(121) }).name).toBe("tooLong");
    expect(couponSchema.safeParse({ ...COUPON, name: "x".repeat(120) }).success).toBe(true);
  });

  it("description limitée à 300 caractères", () => {
    expect(issues(couponSchema, { ...COUPON, description: "x".repeat(301) }).description).toBe(
      "tooLong",
    );
  });

  it.each([
    ["0", false],
    ["-5", false],
    ["0.01", true],
    ["100", true],
    ["100.01", false],
    ["", false],
  ])("pourcentage %j valide = %s", (value, ok) => {
    const result = issues(couponSchema, { ...COUPON, type: "percent", value });
    expect(result.value === undefined).toBe(ok);
  });

  it("pourcentage hors bornes : message « percent »", () => {
    expect(issues(couponSchema, { ...COUPON, value: "150" }).value).toBe("percent");
  });

  it("montant fixe : strictement positif", () => {
    expect(issues(couponSchema, { ...COUPON, type: "fixed", value: "0" }).value).toBe("price");
    expect(couponSchema.safeParse({ ...COUPON, type: "fixed", value: "500,50" }).success).toBe(
      true,
    );
    expect(couponSchema.safeParse({ ...COUPON, type: "fixed", value: "5000" }).success).toBe(true);
  });

  it("montant mal formé : « price »", () => {
    expect(issues(couponSchema, { ...COUPON, type: "fixed", value: "12.345" }).value).toBe(
      "price",
    );
    expect(issues(couponSchema, { ...COUPON, type: "fixed", value: "abc" }).value).toBe("price");
  });

  it("livraison offerte : valeur ignorée", () => {
    expect(couponSchema.safeParse({ ...COUPON, type: "free_shipping", value: "" }).success).toBe(
      true,
    );
  });

  it("champs facultatifs vides acceptés ; plafond, minimum mal formés refusés", () => {
    expect(
      couponSchema.safeParse({ ...COUPON, max_discount: "", min_order_amount: "" }).success,
    ).toBe(true);
    expect(issues(couponSchema, { ...COUPON, max_discount: "x" }).max_discount).toBe("price");
    expect(issues(couponSchema, { ...COUPON, min_order_amount: "-1" }).min_order_amount).toBe(
      "price",
    );
  });

  it("limites d'utilisation : entiers ≥ 1 ou vide", () => {
    expect(couponSchema.safeParse({ ...COUPON, max_uses: "" }).success).toBe(true);
    expect(couponSchema.safeParse({ ...COUPON, max_uses: "1" }).success).toBe(true);
    expect(issues(couponSchema, { ...COUPON, max_uses: "0" }).max_uses).toBe("integer");
    expect(issues(couponSchema, { ...COUPON, max_uses: "1.5" }).max_uses).toBe("integer");
    expect(issues(couponSchema, { ...COUPON, max_uses_per_user: "-2" }).max_uses_per_user).toBe(
      "integer",
    );
  });

  it("dates : fin strictement après le début (si les deux sont saisies)", () => {
    const same = { starts_at: "2026-10-01T10:00", ends_at: "2026-10-01T10:00" };
    expect(issues(couponSchema, { ...COUPON, ...same }).ends_at).toBe("endAfterStart");
    expect(
      issues(couponSchema, {
        ...COUPON,
        starts_at: "2026-10-02T10:00",
        ends_at: "2026-10-01T10:00",
      }).ends_at,
    ).toBe("endAfterStart");
    expect(
      couponSchema.safeParse({
        ...COUPON,
        starts_at: "2026-10-01T10:00",
        ends_at: "2026-10-01T10:01",
      }).success,
    ).toBe(true);
    expect(couponSchema.safeParse({ ...COUPON, ends_at: "2026-10-01T10:00" }).success).toBe(true);
  });
});

describe("promotionSchema", () => {
  it("accepte une promotion valide", () => {
    expect(promotionSchema.safeParse(PROMOTION).success).toBe(true);
  });

  it("nom obligatoire", () => {
    expect(issues(promotionSchema, { ...PROMOTION, name: "" }).name).toBe("required");
  });

  it.each([
    ["0", false],
    ["99.99", true],
    ["100", false],
    ["150", false],
    ["0.5", true],
  ])("pourcentage %j valide = %s (strictement < 100)", (value, ok) => {
    expect(issues(promotionSchema, { ...PROMOTION, value }).value === undefined).toBe(ok);
  });

  it("pourcentage refusé : « percent »", () => {
    expect(issues(promotionSchema, { ...PROMOTION, value: "100" }).value).toBe("percent");
  });

  it("montant fixe strictement positif ; valeur obligatoire", () => {
    expect(
      issues(promotionSchema, { ...PROMOTION, discount_type: "fixed", value: "0" }).value,
    ).toBe("price");
    expect(
      promotionSchema.safeParse({ ...PROMOTION, discount_type: "fixed", value: "500" }).success,
    ).toBe(true);
    expect(issues(promotionSchema, { ...PROMOTION, value: "" }).value).toBeDefined();
  });

  it("dates obligatoires", () => {
    const result = issues(promotionSchema, { ...PROMOTION, starts_at: "", ends_at: "" });
    expect(result.starts_at).toBe("required");
    expect(result.ends_at).toBe("required");
  });

  it("fin après le début", () => {
    expect(
      issues(promotionSchema, {
        ...PROMOTION,
        starts_at: "2026-10-05T10:00",
        ends_at: "2026-10-01T10:00",
      }).ends_at,
    ).toBe("endAfterStart");
    expect(
      issues(promotionSchema, { ...PROMOTION, ends_at: PROMOTION.starts_at }).ends_at,
    ).toBe("endAfterStart");
  });

  it("au moins un produit", () => {
    expect(issues(promotionSchema, { ...PROMOTION, product_ids: [] }).product_ids).toBe(
      "productsRequired",
    );
    expect(
      promotionSchema.safeParse({ ...PROMOTION, product_ids: ["a", "b"] }).success,
    ).toBe(true);
  });
});
