import { describe, expect, it } from "vitest";

import { imageSearchSettingsSchema } from "@/features/image-search/schemas";

const base = { enabled: true, daily_user_limit: "20", daily_search_limit: "1000" };

function parse(overrides: Record<string, unknown> = {}) {
  return imageSearchSettingsSchema.safeParse({ ...base, ...overrides });
}

function messageFor(overrides: Record<string, unknown>, field: string) {
  const result = parse(overrides);
  if (result.success) return null;
  return result.error.issues.find((issue) => issue.path[0] === field)?.message ?? null;
}

describe("imageSearchSettingsSchema", () => {
  it("accepte des valeurs valides et les convertit en nombres", () => {
    const result = parse();
    expect(result.success).toBe(true);
    if (result.success) {
      expect(result.data).toEqual({
        enabled: true,
        daily_user_limit: 20,
        daily_search_limit: 1000,
      });
    }
  });

  it.each(["1", "500", " 42 "])("limite par client %j acceptée", (value) => {
    expect(parse({ daily_user_limit: value }).success).toBe(true);
  });

  it.each(["0", "501", "-1", "1.5", "1,5", "abc", "", "  ", "1234567", "0005x"])(
    "limite par client %j refusée (imageSearchUserLimit)",
    (value) => {
      expect(messageFor({ daily_user_limit: value }, "daily_user_limit")).toBe(
        "imageSearchUserLimit",
      );
    },
  );

  it.each(["1", "100000", "99999"])("plafond global %j accepté", (value) => {
    expect(parse({ daily_search_limit: value }).success).toBe(true);
  });

  it.each(["0", "100001", "-5", "2.5", "abc", "", "1000000", "1 000"])(
    "plafond global %j refusé (imageSearchDailyLimit)",
    (value) => {
      expect(messageFor({ daily_search_limit: value }, "daily_search_limit")).toBe(
        "imageSearchDailyLimit",
      );
    },
  );

  it("exige un booléen pour enabled", () => {
    expect(parse({ enabled: "yes" }).success).toBe(false);
    expect(parse({ enabled: false }).success).toBe(true);
  });
});
