import { describe, expect, it } from "vitest";

import {
  attributesSchema,
  bannerSchema,
  categorySchema,
  colorSchema,
  productInfoSchema,
  toProductInfoValues,
  toProductWrite,
  toVariantRow,
  toVariantWrite,
  variantsSchema,
  type ProductInfoValues,
} from "@/features/catalog/schemas";
import type { AdminProduct, ProductVariant } from "@/features/catalog/types";

const BASE_INFO: ProductInfoValues = {
  name: "T-shirt col rond",
  brand: "",
  category: "",
  description: "",
  price: "",
  compare_at_price: "",
  sku: "",
  fit: "",
  season: "",
  age_ranges: [],
  audience: "unisex",
  allow_backorder: false,
  backorder_lead_time: "",
};

describe("productInfoSchema", () => {
  it("accepte des valeurs minimales (nom seul)", () => {
    expect(productInfoSchema.safeParse(BASE_INFO).success).toBe(true);
  });

  it("rejette un nom vide", () => {
    const result = productInfoSchema.safeParse({ ...BASE_INFO, name: "  " });
    expect(result.success).toBe(false);
  });

  it("rejette un nom trop long (> 200)", () => {
    const result = productInfoSchema.safeParse({ ...BASE_INFO, name: "a".repeat(201) });
    expect(result.success).toBe(false);
  });

  it("accepte un prix avec virgule ou point, 1 ou 2 décimales", () => {
    expect(productInfoSchema.safeParse({ ...BASE_INFO, price: "3500" }).success).toBe(true);
    expect(productInfoSchema.safeParse({ ...BASE_INFO, price: "3500,5" }).success).toBe(true);
    expect(productInfoSchema.safeParse({ ...BASE_INFO, price: "3500.50" }).success).toBe(true);
  });

  it("rejette un prix invalide (3 décimales, lettres)", () => {
    expect(productInfoSchema.safeParse({ ...BASE_INFO, price: "3500.555" }).success).toBe(false);
    expect(productInfoSchema.safeParse({ ...BASE_INFO, price: "abc" }).success).toBe(false);
  });

  it("accepte un champ prix vide (optionnel)", () => {
    expect(productInfoSchema.safeParse({ ...BASE_INFO, price: "" }).success).toBe(true);
  });

  it("rejette un backorder_lead_time non entier", () => {
    expect(productInfoSchema.safeParse({ ...BASE_INFO, backorder_lead_time: "7.5" }).success).toBe(
      false,
    );
    expect(productInfoSchema.safeParse({ ...BASE_INFO, backorder_lead_time: "7" }).success).toBe(
      true,
    );
  });
});

describe("toProductInfoValues / toProductWrite", () => {
  const PRODUCT: AdminProduct = {
    id: "p1",
    slug: "t-shirt",
    name: "T-shirt",
    sku: "SKU-1",
    category: { id: 2, name: "Polos", parent: 1 },
    brand: { id: 3, name: "Nike" },
    thumbnail: null,
    price: "0.00",
    compare_at_price: null,
    stock: 0,
    stock_status: "in_stock",
    status: "draft",
    is_scheduled: false,
    planned_launch_at: null,
    sold_count: 0,
    created_at: "2026-01-01T00:00:00Z",
    updated_at: "2026-01-01T00:00:00Z",
    description: "Un t-shirt.",
    allow_backorder: false,
    backorder_lead_time: null,
    video_url: "",
    fit: "Regular",
    season: "Été",
    age_ranges: ["6-9"],
    audience: "boy",
    rating_avg: "0.00",
    rating_count: 0,
    published_at: null,
    images: [],
    attributes: [],
    variants: [],
    completion: { percent: 40, items: {} as never, missing: [] },
    is_low_stock: false,
    tryon_mode: "auto",
    tryon_image: null,
    tryon_slot: null,
    tryon_suggested_slot: null,
  };

  it("price à 0 devient une chaîne vide (pas encore de prix)", () => {
    const values = toProductInfoValues(PRODUCT);
    expect(values.price).toBe("");
  });

  it("mappe brand/category vers leur id en chaîne", () => {
    const values = toProductInfoValues(PRODUCT);
    expect(values.brand).toBe("3");
    expect(values.category).toBe("2");
  });

  it("round-trip toProductWrite normalise le prix (virgule -> point)", () => {
    const write = toProductWrite({ ...BASE_INFO, price: "3500,50", compare_at_price: "" });
    expect(write.price).toBe("3500.50");
    expect(write.compare_at_price).toBeNull();
  });

  it("toProductWrite envoie brand/category null quand vides", () => {
    const write = toProductWrite(BASE_INFO);
    expect(write.brand).toBeNull();
    expect(write.category).toBeNull();
    expect(write.sku).toBeNull();
  });

  it("Module 14 : toProductInfoValues reprend age_ranges / audience du produit", () => {
    const values = toProductInfoValues(PRODUCT);
    expect(values.age_ranges).toEqual(["6-9"]);
    expect(values.audience).toBe("boy");
  });

  it("Module 14 : valeurs par défaut (tous âges, mixte) si absentes de l'API", () => {
    const legacy = {
      ...PRODUCT,
      age_ranges: undefined,
      audience: undefined,
    } as unknown as AdminProduct;
    const values = toProductInfoValues(legacy);
    expect(values.age_ranges).toEqual([]);
    expect(values.audience).toBe("unisex");
  });

  it("toProductWrite convertit backorder_lead_time en nombre", () => {
    const write = toProductWrite({ ...BASE_INFO, backorder_lead_time: "10" });
    expect(write.backorder_lead_time).toBe(10);
  });
});

describe("toVariantRow / toVariantWrite", () => {
  const VARIANT: ProductVariant = {
    id: 9,
    options: { size: "M", color: "Noir" },
    sku: "SKU-M-NOIR",
    price: "2000.00",
    stock: 5,
    sold_count: 2,
  };

  it("toVariantRow convertit stock en chaîne et conserve les options", () => {
    const row = toVariantRow(VARIANT);
    expect(row.stock).toBe("5");
    expect(row.size).toBe("M");
    expect(row.color).toBe("Noir");
    expect(row.id).toBe(9);
  });

  it("toVariantWrite omet size/color vides des options", () => {
    const write = toVariantWrite({
      size: "",
      color: "",
      sku: "",
      price: "",
      stock: "0",
      sold_count: 0,
    });
    expect(write.options).toEqual({});
    expect(write.sku).toBeNull();
    expect(write.price).toBeNull();
  });

  it("toVariantWrite round-trip conserve l'id pour une mise à jour", () => {
    const row = toVariantRow(VARIANT);
    const write = toVariantWrite(row);
    expect(write.id).toBe(9);
    expect(write.options).toEqual({ size: "M", color: "Noir" });
    expect(write.stock).toBe(5);
  });

  it("variantsSchema rejette un stock non entier", () => {
    const result = variantsSchema.safeParse({
      variants: [{ size: "M", color: "", sku: "", price: "", stock: "abc", sold_count: 0 }],
    });
    expect(result.success).toBe(false);
  });
});

describe("attributesSchema", () => {
  it("accepte une ligne complète", () => {
    const result = attributesSchema.safeParse({ attributes: [{ name: "Power", value: "25W" }] });
    expect(result.success).toBe(true);
  });

  it("accepte une ligne vide (ignorée à la sauvegarde)", () => {
    const result = attributesSchema.safeParse({ attributes: [{ name: "", value: "" }] });
    expect(result.success).toBe(true);
  });

  it("rejette une ligne à moitié remplie (nom sans valeur)", () => {
    const result = attributesSchema.safeParse({ attributes: [{ name: "Power", value: "" }] });
    expect(result.success).toBe(false);
    if (!result.success) {
      expect(result.error.issues[0]?.path).toEqual(["attributes", 0, "value"]);
    }
  });

  it("rejette une ligne à moitié remplie (valeur sans nom)", () => {
    const result = attributesSchema.safeParse({ attributes: [{ name: "", value: "25W" }] });
    expect(result.success).toBe(false);
  });
});

describe("colorSchema (HEX_PATTERN)", () => {
  it("accepte un hex valide à 6 chiffres", () => {
    expect(colorSchema.safeParse({ name: "Rouge", hex: "#FF0000", position: "0" }).success).toBe(
      true,
    );
  });

  it("rejette un hex à 3 chiffres", () => {
    expect(colorSchema.safeParse({ name: "Rouge", hex: "#F00", position: "0" }).success).toBe(
      false,
    );
  });

  it("rejette un hex sans #", () => {
    expect(colorSchema.safeParse({ name: "Rouge", hex: "FF0000", position: "0" }).success).toBe(
      false,
    );
  });

  it("rejette un position non entière", () => {
    expect(colorSchema.safeParse({ name: "Rouge", hex: "#FF0000", position: "1.5" }).success).toBe(
      false,
    );
  });
});

describe("categorySchema / bannerSchema", () => {
  it("categorySchema rejette un nom vide", () => {
    expect(
      categorySchema.safeParse({
        name: "",
        parent: "",
        position: "0",
        is_active: true,
        is_featured: false,
        tryon_mode: "auto",
        tryon_slot: null,
      }).success,
    ).toBe(false);
  });

  it("bannerSchema rejette un titre vide", () => {
    expect(
      bannerSchema.safeParse({
        title: "",
        subtitle: "",
        link: "",
        tab: "",
        position: "0",
        is_active: true,
      }).success,
    ).toBe(false);
  });

  it("bannerSchema accepte un titre seul (link/subtitle/tab optionnels)", () => {
    expect(
      bannerSchema.safeParse({
        title: "Bienvenue",
        subtitle: "",
        link: "",
        tab: "",
        position: "0",
        is_active: true,
      }).success,
    ).toBe(true);
  });

  it("Module 14 : toProductWrite remet les tranches dans l'ordre canonique, sans doublon", () => {
    const write = toProductWrite({
      ...BASE_INFO,
      age_ranges: ["14-18", "0-2", "6-9", "0-2"],
      audience: "girl",
    });
    expect(write.age_ranges).toEqual(["0-2", "6-9", "14-18"]);
    expect(write.audience).toBe("girl");
  });

  it("Module 14 : toProductWrite envoie [] pour « tous âges »", () => {
    expect(toProductWrite(BASE_INFO).age_ranges).toEqual([]);
  });
});

describe("productInfoSchema — âges et public (Module 14)", () => {
  it("accepte les 5 tranches et les 3 publics", () => {
    for (const audience of ["unisex", "boy", "girl"] as const) {
      expect(
        productInfoSchema.safeParse({
          ...BASE_INFO,
          age_ranges: ["0-2", "3-5", "6-9", "10-13", "14-18"],
          audience,
        }).success,
      ).toBe(true);
    }
  });

  it("rejette une tranche ou un public inconnus", () => {
    expect(productInfoSchema.safeParse({ ...BASE_INFO, age_ranges: ["19-25"] }).success).toBe(
      false,
    );
    expect(productInfoSchema.safeParse({ ...BASE_INFO, audience: "alien" }).success).toBe(false);
  });
});
