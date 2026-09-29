import { describe, expect, it } from "vitest";

import { parseDashboardQuery } from "@/features/dashboard/components/dashboard-overview";
import { niceMax } from "@/features/dashboard/components/revenue-chart";
import { formatAmount } from "@/lib/format";

const parse = (qs: string) => parseDashboardQuery(new URLSearchParams(qs));

describe("parseDashboardQuery", () => {
  it("défaut : week", () => {
    expect(parse("")).toEqual({ period: "week" });
  });

  it("accepte week et month", () => {
    expect(parse("period=week")).toEqual({ period: "week" });
    expect(parse("period=month")).toEqual({ period: "month" });
  });

  it("période invalide → week", () => {
    expect(parse("period=year")).toEqual({ period: "week" });
    expect(parse("period=")).toEqual({ period: "week" });
  });

  it("custom complet et valide", () => {
    expect(parse("period=custom&from=2026-09-01&to=2026-09-10")).toEqual({
      period: "custom",
      from: "2026-09-01",
      to: "2026-09-10",
    });
    expect(parse("period=custom&from=2026-09-01&to=2026-09-01").period).toBe("custom");
  });

  it("custom incomplet, mal formé ou inversé → week", () => {
    expect(parse("period=custom")).toEqual({ period: "week" });
    expect(parse("period=custom&from=2026-09-01")).toEqual({ period: "week" });
    expect(parse("period=custom&from=01/09/2026&to=2026-09-10")).toEqual({ period: "week" });
    expect(parse("period=custom&from=2026-09-10&to=2026-09-01")).toEqual({ period: "week" });
  });

  it("ignore from/to hors custom", () => {
    expect(parse("period=month&from=2026-09-01&to=2026-09-10")).toEqual({ period: "month" });
  });
});

describe("niceMax", () => {
  it("valeur nulle ou négative → 4 (graduations)", () => {
    expect(niceMax(0)).toBe(4);
    expect(niceMax(-5)).toBe(4);
  });

  it("arrondit à 1 / 2 / 2.5 / 5 / 10 × 10^n", () => {
    expect(niceMax(1)).toBe(1);
    expect(niceMax(1.5)).toBe(2);
    expect(niceMax(2.2)).toBe(2.5);
    expect(niceMax(3)).toBe(5);
    expect(niceMax(7)).toBe(10);
    expect(niceMax(1234)).toBe(2000);
    expect(niceMax(4500)).toBe(5000);
    expect(niceMax(12345)).toBe(20000);
    expect(niceMax(100000)).toBe(100000);
  });

  it("gère les petites valeurs", () => {
    expect(niceMax(0.3)).toBe(0.5);
  });

  it("toujours >= valeur", () => {
    for (const v of [0.01, 1, 9.9, 99, 101, 999, 25001, 987654]) {
      expect(niceMax(v)).toBeGreaterThanOrEqual(v);
    }
  });
});

describe("formatAmount", () => {
  it("fr : séparateur de milliers et 2 décimales", () => {
    expect(formatAmount(12345.5, "fr")).toMatch(/^12\s345,50$/);
    expect(formatAmount("12345", "fr")).toMatch(/^12\s345,00$/);
  });

  it("en : format anglo-saxon", () => {
    expect(formatAmount(12345.5, "en")).toBe("12,345.50");
  });

  it("valeur non numérique → 0,00", () => {
    expect(formatAmount("abc", "fr")).toBe("0,00");
    expect(formatAmount(Number.NaN, "en")).toBe("0.00");
  });

  it("locale par défaut : fr", () => {
    expect(formatAmount(1)).toBe("1,00");
  });
});
