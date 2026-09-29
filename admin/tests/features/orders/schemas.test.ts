import { describe, expect, it } from "vitest";

import { reasonSchema, shipSchema } from "@/features/orders/schemas";
import { paymentSettingsSchema } from "@/features/settings/schemas";

function messages(result: { success: boolean; error?: { issues: { message: string }[] } }) {
  return result.success ? [] : (result.error?.issues.map((i) => i.message) ?? []);
}

describe("reasonSchema", () => {
  it("accepte un motif", () => {
    expect(reasonSchema.safeParse({ reason: "Client injoignable" }).success).toBe(true);
  });

  it.each(["", "   ", "\n\t"])("refuse le motif vide ou blanc : %j", (reason) => {
    expect(messages(reasonSchema.safeParse({ reason }))).toContain("required");
  });

  it("rogne les espaces", () => {
    expect(reasonSchema.parse({ reason: "  doublon  " }).reason).toBe("doublon");
  });

  it("300 caractères acceptés, 301 refusés", () => {
    expect(reasonSchema.safeParse({ reason: "a".repeat(300) }).success).toBe(true);
    expect(messages(reasonSchema.safeParse({ reason: "a".repeat(301) }))).toContain("tooLong");
  });

  it("refuse l'absence du champ", () => {
    expect(reasonSchema.safeParse({}).success).toBe(false);
  });
});

describe("shipSchema", () => {
  it("numéro de suivi facultatif (vide accepté)", () => {
    expect(shipSchema.safeParse({ tracking_number: "" }).success).toBe(true);
    expect(shipSchema.parse({ tracking_number: "  YAL-1 " }).tracking_number).toBe("YAL-1");
  });

  it("64 caractères acceptés, 65 refusés", () => {
    expect(shipSchema.safeParse({ tracking_number: "x".repeat(64) }).success).toBe(true);
    expect(messages(shipSchema.safeParse({ tracking_number: "x".repeat(65) }))).toContain(
      "tooLong",
    );
  });
});

describe("paymentSettingsSchema", () => {
  const base = {
    cod_enabled: true,
    bank_transfer_enabled: false,
    bank_name: "",
    ccp_account: "",
    rib: "",
    account_holder: "",
    receipt_validation_hours: "24",
  };

  it("valeurs valides ; les heures deviennent un nombre", () => {
    const result = paymentSettingsSchema.parse(base);
    expect(result.receipt_validation_hours).toBe(24);
    expect(typeof result.receipt_validation_hours).toBe("number");
  });

  it("au moins un moyen actif", () => {
    const result = paymentSettingsSchema.safeParse({
      ...base,
      cod_enabled: false,
      bank_transfer_enabled: false,
    });
    expect(result.success).toBe(false);
    expect(messages(result)).toContain("paymentMethodRequired");
    if (!result.success) expect(result.error.issues[0].path).toEqual(["cod_enabled"]);
  });

  it("un seul moyen actif suffit (l'un ou l'autre)", () => {
    expect(paymentSettingsSchema.safeParse({ ...base, cod_enabled: false, bank_transfer_enabled: true }).success).toBe(true);
    expect(paymentSettingsSchema.safeParse({ ...base, bank_transfer_enabled: true }).success).toBe(true);
  });

  it.each(["1", "720", "  48 ", "001"])("heures valides : %j", (hours) => {
    expect(
      paymentSettingsSchema.safeParse({ ...base, receipt_validation_hours: hours }).success,
    ).toBe(true);
  });

  it.each(["0", "721", "-1", "", "abc", "1.5", "1000", "12h"])("heures invalides : %j", (hours) => {
    const result = paymentSettingsSchema.safeParse({ ...base, receipt_validation_hours: hours });
    expect(result.success).toBe(false);
    expect(messages(result)).toContain("hours");
  });

  it("champs texte : limites de longueur", () => {
    expect(paymentSettingsSchema.safeParse({ ...base, bank_name: "a".repeat(120) }).success).toBe(true);
    expect(paymentSettingsSchema.safeParse({ ...base, bank_name: "a".repeat(121) }).success).toBe(false);
    expect(paymentSettingsSchema.safeParse({ ...base, ccp_account: "1".repeat(61) }).success).toBe(false);
    expect(paymentSettingsSchema.safeParse({ ...base, rib: "1".repeat(61) }).success).toBe(false);
    expect(paymentSettingsSchema.safeParse({ ...base, account_holder: "a".repeat(121) }).success).toBe(false);
  });
});
