import { describe, expect, it } from "vitest";

import { tryOnSettingsSchema } from "@/features/tryon/schemas";

const base = { enabled: true, daily_user_limit: "5", daily_budget_usd: "1.00" };

function parse(overrides: Record<string, unknown> = {}) {
  return tryOnSettingsSchema.safeParse({ ...base, ...overrides });
}

function messageFor(overrides: Record<string, unknown>, field: string) {
  const result = parse(overrides);
  if (result.success) return null;
  return result.error.issues.find((issue) => issue.path[0] === field)?.message ?? null;
}

describe("tryOnSettingsSchema", () => {
  it("accepte des valeurs valides et convertit la limite en nombre", () => {
    const result = parse();
    expect(result.success).toBe(true);
    if (result.success) {
      expect(result.data.daily_user_limit).toBe(5);
      expect(result.data.daily_budget_usd).toBe("1.00");
      expect(result.data.enabled).toBe(true);
    }
  });

  it.each(["1", "100", " 42 "])("limite %j acceptée", (value) => {
    expect(parse({ daily_user_limit: value }).success).toBe(true);
  });

  it.each(["0", "101", "-1", "1.5", "abc", "", "1000", "0005x"])(
    "limite %j refusée (tryonLimit)",
    (value) => {
      expect(messageFor({ daily_user_limit: value }, "daily_user_limit")).toBe("tryonLimit");
    },
  );

  it.each(["0.01", "1000", "1000.00", "12.5", "0,5", "2,25", "0.01 ", " 7"])(
    "budget %j accepté",
    (value) => {
      expect(parse({ daily_budget_usd: value }).success).toBe(true);
    },
  );

  it("la virgule décimale est convertie en point", () => {
    const result = parse({ daily_budget_usd: "2,5" });
    expect(result.success && result.data.daily_budget_usd).toBe("2.5");
  });

  it.each(["0", "0.00", "0.001", "1000.01", "1001", "-1", "abc", "", "1.234", "1,234"])(
    "budget %j refusé (tryonBudget)",
    (value) => {
      expect(messageFor({ daily_budget_usd: value }, "daily_budget_usd")).toBe("tryonBudget");
    },
  );

  it("exige un booléen pour enabled", () => {
    expect(parse({ enabled: "yes" }).success).toBe(false);
    expect(parse({ enabled: false }).success).toBe(true);
  });
});
