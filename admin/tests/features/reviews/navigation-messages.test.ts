import { describe, expect, it } from "vitest";

import { FOOTER_NAV, isActive, MAIN_NAV, SECTION_TITLES } from "@/lib/navigation";
import en from "@/messages/en.json";
import fr from "@/messages/fr.json";

function leafKeys(value: unknown, prefix = ""): string[] {
  if (value === null || typeof value !== "object") return [prefix];
  return Object.entries(value).flatMap(([key, child]) =>
    leafKeys(child, prefix ? `${prefix}.${key}` : key),
  );
}

describe("navigation : entrée Avis", () => {
  it("la sidebar contient /reviews entre Validations et Notifications", () => {
    const hrefs = MAIN_NAV.map((item) => item.href);
    expect(hrefs).toContain("/reviews");
    expect(hrefs.indexOf("/reviews")).toBeGreaterThan(hrefs.indexOf("/validations"));
    expect(hrefs.indexOf("/reviews")).toBeLessThan(hrefs.indexOf("/notifications"));
    expect(MAIN_NAV.find((item) => item.href === "/reviews")?.labelKey).toBe("reviews");
    expect(FOOTER_NAV.map((item) => item.href)).not.toContain("/reviews");
  });

  it("titre de page et état actif", () => {
    expect(SECTION_TITLES.reviews).toBe("reviews");
    expect(isActive("/reviews", "/reviews")).toBe(true);
    expect(isActive("/reviews/anything", "/reviews")).toBe(true);
    expect(isActive("/orders", "/reviews")).toBe(false);
  });

  it("libellé du menu dans les deux langues", () => {
    expect(fr.nav.reviews).toBe("Avis");
    expect(en.nav.reviews).toBeTruthy();
  });
});

describe("messages : namespace reviews", () => {
  it("FR et EN ont exactement les mêmes clés", () => {
    expect(leafKeys(en.reviews).sort()).toEqual(leafKeys(fr.reviews).sort());
  });

  it("aucune traduction vide", () => {
    for (const messages of [fr.reviews, en.reviews]) {
      for (const key of leafKeys(messages)) {
        const value = key
          .split(".")
          .reduce<unknown>((acc, part) => (acc as Record<string, unknown>)[part], messages);
        expect(value, key).toBeTruthy();
      }
    }
  });

  it("les libellés utilisés par l'interface existent (statuts, onglets, colonnes)", () => {
    const keys = leafKeys(fr.reviews);
    for (const key of [
      "status.pending", "status.approved", "status.rejected",
      "tabs.all", "tabs.pending", "tabs.approved", "tabs.rejected",
      "columns.product", "columns.client", "columns.rating", "columns.excerpt",
      "columns.date", "columns.status", "columns.action",
      "sort.newest", "sort.oldest", "sort.ratingDesc", "sort.ratingAsc",
    ]) {
      expect(keys).toContain(key);
    }
  });
});
