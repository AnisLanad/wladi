import { describe, expect, it } from "vitest";

import { FOOTER_NAV, isActive, MAIN_NAV, SECTION_TITLES } from "@/lib/navigation";
import en from "@/messages/en.json";
import fr from "@/messages/fr.json";

function leaves(value: unknown, prefix = ""): [string, unknown][] {
  if (value === null || typeof value !== "object") return [[prefix, value]];
  return Object.entries(value).flatMap(([key, child]) =>
    leaves(child, prefix ? `${prefix}.${key}` : key),
  );
}

describe("navigation : entrée Clients", () => {
  it("sidebar : /customers après /promotions", () => {
    const hrefs = MAIN_NAV.map((item) => item.href);
    expect(hrefs.indexOf("/customers")).toBeGreaterThan(hrefs.indexOf("/promotions"));
    expect(MAIN_NAV.find((i) => i.href === "/customers")?.labelKey).toBe("customers");
    expect(FOOTER_NAV.map((i) => i.href)).not.toContain("/customers");
  });

  it("état actif sur la fiche client", () => {
    expect(SECTION_TITLES.customers).toBe("customers");
    expect(isActive("/customers/abc", "/customers")).toBe(true);
    expect(isActive("/orders", "/customers")).toBe(false);
  });
});

describe.each(["dashboard", "customers", "activity"] as const)("messages : %s", (ns) => {
  it("FR et EN ont les mêmes clés", () => {
    expect(leaves(en[ns]).map(([k]) => k).sort()).toEqual(leaves(fr[ns]).map(([k]) => k).sort());
  });

  it("aucune traduction vide", () => {
    for (const messages of [fr[ns], en[ns]]) {
      for (const [key, value] of leaves(messages)) {
        expect(typeof value === "string" && value.trim() !== "", key).toBe(true);
      }
    }
  });
});
