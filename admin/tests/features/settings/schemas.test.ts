import { describe, expect, it } from "vitest";

import { generalSettingsSchema } from "@/features/settings/schemas";

const base = {
  store_name: "Lajouzi",
  contact_email: "",
  contact_phone: "",
  timezone: "Africa/Algiers",
  currency: "DZD",
  default_language: "fr" as const,
};

describe("generalSettingsSchema", () => {
  it("accepte les valeurs minimales valides", () => {
    expect(generalSettingsSchema.safeParse(base).success).toBe(true);
  });

  it("refuse un store_name vide", () => {
    const result = generalSettingsSchema.safeParse({ ...base, store_name: "  " });
    expect(result.success).toBe(false);
  });

  it("refuse un store_name trop long (> 120)", () => {
    const result = generalSettingsSchema.safeParse({ ...base, store_name: "a".repeat(121) });
    expect(result.success).toBe(false);
  });

  it("accepte un email de contact vide", () => {
    expect(generalSettingsSchema.safeParse({ ...base, contact_email: "" }).success).toBe(true);
  });

  it("refuse un email de contact invalide", () => {
    expect(
      generalSettingsSchema.safeParse({ ...base, contact_email: "pas-un-email" }).success,
    ).toBe(false);
  });

  it("normalise un téléphone avec espaces et tirets", () => {
    const result = generalSettingsSchema.safeParse({ ...base, contact_phone: "0555 12-34 56" });
    expect(result.success).toBe(true);
    if (result.success) expect(result.data.contact_phone).toBe("0555123456");
  });

  it("refuse un téléphone invalide", () => {
    expect(generalSettingsSchema.safeParse({ ...base, contact_phone: "abc" }).success).toBe(false);
  });

  it("refuse une devise hors de la liste autorisée", () => {
    expect(generalSettingsSchema.safeParse({ ...base, currency: "GBP" }).success).toBe(false);
  });

  it("refuse un fuseau horaire vide", () => {
    expect(generalSettingsSchema.safeParse({ ...base, timezone: "" }).success).toBe(false);
  });
});
