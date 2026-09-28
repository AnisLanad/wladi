import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { fromLocalInput, toLocalInput } from "@/features/catalog/datetime";

describe("toLocalInput", () => {
  it("null/undefined/chaîne vide -> chaîne vide", () => {
    expect(toLocalInput(null)).toBe("");
    expect(toLocalInput(undefined)).toBe("");
    expect(toLocalInput("")).toBe("");
  });

  it("ISO invalide -> chaîne vide", () => {
    expect(toLocalInput("not-a-date")).toBe("");
  });

  it("formate une date ISO en 'YYYY-MM-DDTHH:mm' (heure locale)", () => {
    const iso = "2026-03-05T08:30:00.000Z";
    const result = toLocalInput(iso);
    const expected = new Date(iso);
    const pad = (n: number) => String(n).padStart(2, "0");
    expect(result).toBe(
      `${expected.getFullYear()}-${pad(expected.getMonth() + 1)}-${pad(expected.getDate())}T${pad(
        expected.getHours(),
      )}:${pad(expected.getMinutes())}`,
    );
  });
});

describe("fromLocalInput", () => {
  it("chaîne vide -> null", () => {
    expect(fromLocalInput("")).toBeNull();
  });

  it("valeur invalide -> null", () => {
    expect(fromLocalInput("not-a-date")).toBeNull();
  });

  it("convertit une valeur datetime-local en ISO", () => {
    const iso = fromLocalInput("2026-03-05T10:00");
    expect(iso).not.toBeNull();
    expect(new Date(iso!).getFullYear()).toBe(2026);
  });
});

describe("round-trip toLocalInput -> fromLocalInput", () => {
  beforeEach(() => vi.useRealTimers());
  afterEach(() => vi.useRealTimers());

  it("conserve l'instant (à la minute près)", () => {
    const original = "2026-06-15T12:45:00.000Z";
    const local = toLocalInput(original);
    const back = fromLocalInput(local);
    expect(new Date(back!).getTime()).toBe(new Date(original).getTime());
  });
});
