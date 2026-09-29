import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { PromotionsNav } from "@/features/promotions/components/promotions-nav";
import { FOOTER_NAV, isActive, MAIN_NAV, SECTION_TITLES } from "@/lib/navigation";
import en from "@/messages/en.json";
import fr from "@/messages/fr.json";

import { navigationState } from "../../setup";
import { Providers } from "../../utils";

function leafKeys(value: unknown, prefix = ""): string[] {
  if (value === null || typeof value !== "object") return [prefix];
  return Object.entries(value).flatMap(([key, child]) =>
    leafKeys(child, prefix ? `${prefix}.${key}` : key),
  );
}

describe("navigation : entrée Promotions", () => {
  it("la sidebar contient /promotions entre Avis et Notifications", () => {
    const hrefs = MAIN_NAV.map((item) => item.href);
    expect(hrefs.indexOf("/promotions")).toBeGreaterThan(hrefs.indexOf("/reviews"));
    expect(hrefs.indexOf("/promotions")).toBeLessThan(hrefs.indexOf("/notifications"));
    expect(MAIN_NAV.find((item) => item.href === "/promotions")?.labelKey).toBe("promotions");
    expect(FOOTER_NAV.map((item) => item.href)).not.toContain("/promotions");
  });

  it("titre de page et état actif (sous-page « produits » incluse)", () => {
    expect(SECTION_TITLES.promotions).toBe("promotions");
    expect(isActive("/promotions", "/promotions")).toBe(true);
    expect(isActive("/promotions/products", "/promotions")).toBe(true);
    expect(isActive("/orders", "/promotions")).toBe(false);
  });

  it("libellé du menu dans les deux langues", () => {
    expect(fr.nav.promotions).toBeTruthy();
    expect(en.nav.promotions).toBeTruthy();
  });
});

describe("messages : namespace promotions", () => {
  it("FR et EN ont exactement les mêmes clés", () => {
    expect(leafKeys(en.promotions).sort()).toEqual(leafKeys(fr.promotions).sort());
  });

  it("aucune traduction vide", () => {
    for (const messages of [fr.promotions, en.promotions]) {
      for (const key of leafKeys(messages)) {
        const value = key
          .split(".")
          .reduce<unknown>((acc, part) => (acc as Record<string, unknown>)[part], messages);
        expect(value, key).toBeTruthy();
      }
    }
  });

  it("clés de validation ajoutées existent en FR et EN", () => {
    for (const key of ["couponCode", "percent", "endAfterStart", "productsRequired"] as const) {
      expect(fr.validation[key], key).toBeTruthy();
      expect(en.validation[key], key).toBeTruthy();
    }
  });
});

describe("PromotionsNav", () => {
  function renderNav(pathname: string) {
    navigationState.pathname = pathname;
    return render(
      <Providers>
        <PromotionsNav />
      </Providers>,
    );
  }

  it("deux onglets avec liens ; l'onglet courant est aria-current", () => {
    renderNav("/promotions");
    const coupons = screen.getByRole("link", { name: "Codes promo" });
    const products = screen.getByRole("link", { name: "Promotions produit" });
    expect(coupons).toHaveAttribute("href", "/promotions");
    expect(products).toHaveAttribute("href", "/promotions/products");
    expect(coupons).toHaveAttribute("aria-current", "page");
    expect(products).not.toHaveAttribute("aria-current");
  });

  it("sur /promotions/products : l'onglet Promotions produit est actif", () => {
    renderNav("/promotions/products");
    expect(screen.getByRole("link", { name: "Promotions produit" })).toHaveAttribute(
      "aria-current",
      "page",
    );
    expect(screen.getByRole("link", { name: "Codes promo" })).not.toHaveAttribute("aria-current");
  });
});
