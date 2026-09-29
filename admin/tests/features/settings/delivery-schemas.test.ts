import { describe, expect, it } from "vitest";

import {
  DAYS_PATTERN,
  deliverySettingsSchema,
  yalidineCredentialsSchema,
} from "@/features/settings/schemas";

const base = {
  home_delivery_fee: "600",
  stopdesk_fee: "400",
  free_delivery_from: "",
  home_delivery_days: "2-4",
  stopdesk_delivery_days: "3",
  excluded_wilayas: [] as number[],
};

function issueMessages(input: unknown): string[] {
  const result = deliverySettingsSchema.safeParse(input);
  return result.success ? [] : result.error.issues.map((i) => i.message);
}

describe("deliverySettingsSchema", () => {
  it("accepte les valeurs par défaut", () => {
    expect(deliverySettingsSchema.safeParse(base).success).toBe(true);
  });

  it("free_delivery_from vide -> null", () => {
    const result = deliverySettingsSchema.parse(base);
    expect(result.free_delivery_from).toBeNull();
  });

  it("free_delivery_from avec espaces (« 10 000 ») est normalisé", () => {
    const result = deliverySettingsSchema.parse({ ...base, free_delivery_from: "10 000" });
    expect(result.free_delivery_from).toBe("10000");
  });

  it("free_delivery_from : virgule décimale convertie en point", () => {
    const result = deliverySettingsSchema.parse({ ...base, free_delivery_from: "5000,5" });
    expect(result.free_delivery_from).toBe("5000.5");
  });

  it.each(["0", "0.00", "abc", "-5", "12.345"])("free_delivery_from invalide : %s", (value) => {
    expect(issueMessages({ ...base, free_delivery_from: value })).toContain("price");
  });

  it("montants : virgule -> point et arrondi à 2 décimales max", () => {
    const result = deliverySettingsSchema.parse({ ...base, home_delivery_fee: "700,50" });
    expect(result.home_delivery_fee).toBe("700.50");
  });

  it("montants : 0 est accepté (livraison gratuite tarifée à 0)", () => {
    expect(deliverySettingsSchema.safeParse({ ...base, stopdesk_fee: "0" }).success).toBe(true);
  });

  it.each(["", "  ", "abc", "-1", "1.234", "12345678901"])("montant invalide : %j", (value) => {
    expect(deliverySettingsSchema.safeParse({ ...base, home_delivery_fee: value }).success).toBe(
      false,
    );
  });

  it("montant vide : clé « required »", () => {
    expect(issueMessages({ ...base, stopdesk_fee: "" })).toContain("required");
  });

  it.each(["3", "2-4", "1-1", "10-12", "99"])("délai valide : %s", (days) => {
    expect(deliverySettingsSchema.safeParse({ ...base, home_delivery_days: days }).success).toBe(
      true,
    );
  });

  it.each(["0", "0-3", "4-2", "abc", "2-", "-3", "1-2-3", "100", "2 - 4"])(
    "délai invalide : %s (clé `days`)",
    (days) => {
      expect(issueMessages({ ...base, stopdesk_delivery_days: days })).toContain("days");
    },
  );

  it("délai vide : clé « required »", () => {
    expect(issueMessages({ ...base, home_delivery_days: "" })).toContain("required");
  });

  it("délai : espaces autour tolérés", () => {
    const result = deliverySettingsSchema.parse({ ...base, home_delivery_days: " 2-4 " });
    expect(result.home_delivery_days).toBe("2-4");
  });

  it("excluded_wilayas : liste d'entiers uniquement", () => {
    expect(deliverySettingsSchema.safeParse({ ...base, excluded_wilayas: [1, 33] }).success).toBe(
      true,
    );
    expect(
      deliverySettingsSchema.safeParse({ ...base, excluded_wilayas: [1.5] }).success,
    ).toBe(false);
    expect(
      deliverySettingsSchema.safeParse({ ...base, excluded_wilayas: ["1"] }).success,
    ).toBe(false);
  });

  it("DAYS_PATTERN", () => {
    expect(DAYS_PATTERN.test("2-4")).toBe(true);
    expect(DAYS_PATTERN.test("2-")).toBe(false);
  });
});

describe("yalidineCredentialsSchema", () => {
  it("accepte des identifiants renseignés (rognés)", () => {
    const result = yalidineCredentialsSchema.parse({ api_id: " id ", api_token: " token " });
    expect(result).toEqual({ api_id: "id", api_token: "token" });
  });

  it("refuse des champs vides ou blancs", () => {
    expect(yalidineCredentialsSchema.safeParse({ api_id: "", api_token: "x" }).success).toBe(false);
    expect(yalidineCredentialsSchema.safeParse({ api_id: "x", api_token: "   " }).success).toBe(
      false,
    );
  });

  it("limites de longueur : 200 / 500", () => {
    expect(
      yalidineCredentialsSchema.safeParse({ api_id: "a".repeat(200), api_token: "b".repeat(500) })
        .success,
    ).toBe(true);
    const tooLongId = yalidineCredentialsSchema.safeParse({
      api_id: "a".repeat(201),
      api_token: "b",
    });
    expect(tooLongId.success).toBe(false);
    if (!tooLongId.success) expect(tooLongId.error.issues[0]?.message).toBe("tooLong");
    expect(
      yalidineCredentialsSchema.safeParse({ api_id: "a", api_token: "b".repeat(501) }).success,
    ).toBe(false);
  });
});
