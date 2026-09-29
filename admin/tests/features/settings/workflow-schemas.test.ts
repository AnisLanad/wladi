import { describe, expect, it } from "vitest";

import { workflowSettingsSchema } from "@/features/settings/schemas";

const base = {
  auto_confirmation: false,
  callback_delay_minutes: "30",
  max_attempts_before_cancellation: "3",
  confirmation_deadline_hours: "24",
  critical_stock_threshold: "5",
  auto_cancel_hours_without_restock: "48",
  auto_unpublish_out_of_stock: false,
};

function firstMessage(overrides: Record<string, unknown>) {
  const result = workflowSettingsSchema.safeParse({ ...base, ...overrides });
  return result.success ? null : result.error.issues[0].message;
}

describe("workflowSettingsSchema", () => {
  it("accepte les valeurs par défaut et convertit les entiers en nombres", () => {
    const result = workflowSettingsSchema.safeParse(base);
    expect(result.success).toBe(true);
    if (result.success) {
      expect(result.data.callback_delay_minutes).toBe(30);
      expect(result.data.critical_stock_threshold).toBe(5);
      expect(result.data.auto_confirmation).toBe(false);
    }
  });

  it.each([
    ["callback_delay_minutes", "1", "1440", "0", "1441", "minutes"],
    ["max_attempts_before_cancellation", "1", "20", "0", "21", "attempts"],
    ["confirmation_deadline_hours", "1", "720", "0", "721", "hours"],
    ["critical_stock_threshold", "0", "100000", "-1", "100001", "integer"],
    ["auto_cancel_hours_without_restock", "0", "720", "-1", "721", "hoursOrZero"],
  ])("%s : bornes %s..%s", (field, min, max, below, above, message) => {
    expect(workflowSettingsSchema.safeParse({ ...base, [field]: min }).success).toBe(true);
    expect(workflowSettingsSchema.safeParse({ ...base, [field]: max }).success).toBe(true);
    expect(firstMessage({ [field]: below })).toBe(message);
    expect(firstMessage({ [field]: above })).toBe(message);
  });

  it("refuse les valeurs non entières ou vides", () => {
    expect(firstMessage({ callback_delay_minutes: "" })).toBe("minutes");
    expect(firstMessage({ callback_delay_minutes: "12.5" })).toBe("minutes");
    expect(firstMessage({ max_attempts_before_cancellation: "abc" })).toBe("attempts");
    expect(firstMessage({ critical_stock_threshold: "1e3" })).toBe("integer");
  });

  it("supprime les espaces autour des nombres", () => {
    const result = workflowSettingsSchema.safeParse({ ...base, callback_delay_minutes: " 45 " });
    expect(result.success && result.data.callback_delay_minutes).toBe(45);
  });
});
