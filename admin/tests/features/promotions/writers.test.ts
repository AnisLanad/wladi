import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { toCouponWrite } from "@/features/promotions/components/coupon-dialog";
import { toPromotionWrite } from "@/features/promotions/components/promotion-dialog";
import type { CouponValues, PromotionValues } from "@/features/promotions/schemas";

const COUPON: CouponValues = {
  code: " ete25 ",
  name: " Été ",
  description: " desc ",
  type: "percent",
  value: "12,5",
  max_discount: "500,00",
  min_order_amount: "3000",
  max_uses: "100",
  max_uses_per_user: "1",
  starts_at: "",
  ends_at: "",
  is_active: true,
  is_public: true,
};

describe("toCouponWrite", () => {
  it("normalise : code en majuscules, virgule -> point, nombres typés", () => {
    expect(toCouponWrite(COUPON)).toEqual({
      code: "ETE25",
      name: "Été",
      description: "desc",
      type: "percent",
      value: "12.5",
      max_discount: "500.00",
      min_order_amount: "3000",
      max_uses: 100,
      max_uses_per_user: 1,
      starts_at: null,
      ends_at: null,
      is_active: true,
      is_public: true,
    });
  });

  it("champs facultatifs vides -> null (illimité)", () => {
    const write = toCouponWrite({
      ...COUPON,
      max_discount: "",
      min_order_amount: " ",
      max_uses: "",
      max_uses_per_user: "",
    });
    expect(write.max_discount).toBeNull();
    expect(write.min_order_amount).toBeNull();
    expect(write.max_uses).toBeNull();
    expect(write.max_uses_per_user).toBeNull();
  });

  it("plafond conservé seulement pour un pourcentage", () => {
    expect(toCouponWrite({ ...COUPON, type: "fixed" }).max_discount).toBeNull();
    expect(toCouponWrite({ ...COUPON, type: "free_shipping" }).max_discount).toBeNull();
  });

  it("livraison offerte : valeur forcée à 0", () => {
    expect(toCouponWrite({ ...COUPON, type: "free_shipping", value: "" }).value).toBe("0");
    expect(toCouponWrite({ ...COUPON, type: "free_shipping", value: "50" }).value).toBe("0");
  });

  it("dates locales converties en ISO 8601 (UTC)", () => {
    const write = toCouponWrite({
      ...COUPON,
      starts_at: "2026-10-01T10:00",
      ends_at: "2026-10-31T23:59",
    });
    expect(write.starts_at).toBe(new Date("2026-10-01T10:00").toISOString());
    expect(write.ends_at).toBe(new Date("2026-10-31T23:59").toISOString());
  });
});

describe("toPromotionWrite", () => {
  const values: PromotionValues = {
    name: "  Soldes ",
    description: " 30% OFF ",
    discount_type: "fixed",
    value: "500,5",
    starts_at: "2026-10-01T10:00",
    ends_at: "2026-10-05T10:00",
    is_active: false,
    product_ids: ["p1", "p2"],
  };

  beforeEach(() => vi.useRealTimers());
  afterEach(() => vi.useRealTimers());

  it("normalise les champs et convertit les dates en ISO", () => {
    expect(toPromotionWrite(values)).toEqual({
      name: "Soldes",
      description: "30% OFF",
      discount_type: "fixed",
      value: "500.5",
      starts_at: new Date("2026-10-01T10:00").toISOString(),
      ends_at: new Date("2026-10-05T10:00").toISOString(),
      is_active: false,
      product_ids: ["p1", "p2"],
    });
  });

  it("date illisible : la valeur d'origine est conservée", () => {
    expect(toPromotionWrite({ ...values, starts_at: "n'importe quoi" }).starts_at).toBe(
      "n'importe quoi",
    );
  });
});
