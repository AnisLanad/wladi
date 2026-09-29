import { describe, expect, it } from "vitest";

import { pageSchema, ticketNoteSchema } from "@/features/help/schemas";

const valid = {
  slug: "livraison-express",
  title_fr: "Livraison",
  title_en: "",
  body_fr: "",
  body_en: "",
  is_published: true,
  position: 0,
};

function issue(input: Record<string, unknown>) {
  const result = pageSchema.safeParse({ ...valid, ...input });
  return result.success ? null : result.error.issues.map((i) => `${i.path.join(".")}:${i.message}`);
}

describe("pageSchema", () => {
  it("accepte une page valide", () => {
    expect(pageSchema.safeParse(valid).success).toBe(true);
  });

  it.each(["faq", "privacy-policy", "a1-b2-c3", "2026"])("slug valide : %s", (slug) => {
    expect(issue({ slug })).toBeNull();
  });

  it.each(["Bad Slug", "MAJ", "-debut", "fin-", "double--tiret", "accént", "a_b", "a/b"])(
    "slug invalide : %s",
    (slug) => {
      expect(issue({ slug })).toEqual(["slug:slug"]);
    },
  );

  it("slug vide -> required, trop long -> tooLong", () => {
    expect(issue({ slug: "" })).toContain("slug:required");
    expect(issue({ slug: "   " })).toContain("slug:required");
    expect(issue({ slug: "a".repeat(80) })).toBeNull();
    expect(issue({ slug: "a".repeat(81) })).toContain("slug:tooLong");
  });

  it("titre FR requis (espaces ignorés), max 160", () => {
    expect(issue({ title_fr: "" })).toEqual(["title_fr:required"]);
    expect(issue({ title_fr: "   " })).toEqual(["title_fr:required"]);
    expect(issue({ title_fr: "a".repeat(160) })).toBeNull();
    expect(issue({ title_fr: "a".repeat(161) })).toEqual(["title_fr:tooLong"]);
  });

  it("titre EN facultatif, max 160", () => {
    expect(issue({ title_en: "" })).toBeNull();
    expect(issue({ title_en: "a".repeat(161) })).toEqual(["title_en:tooLong"]);
  });

  it("corps limités à 50 000 caractères", () => {
    expect(issue({ body_fr: "a".repeat(50_000) })).toBeNull();
    expect(issue({ body_fr: "a".repeat(50_001) })).toEqual(["body_fr:tooLong"]);
    expect(issue({ body_en: "a".repeat(50_001) })).toEqual(["body_en:tooLong"]);
  });

  it("position : entier entre 0 et 32767 (coercition depuis une chaîne)", () => {
    expect(pageSchema.parse({ ...valid, position: "12" }).position).toBe(12);
    expect(issue({ position: 0 })).toBeNull();
    expect(issue({ position: 32767 })).toBeNull();
    expect(issue({ position: -1 })).toEqual(["position:integer"]);
    expect(issue({ position: 1.5 })).toEqual(["position:integer"]);
    expect(issue({ position: 32768 })).toEqual(["position:integer"]);
  });
});

describe("ticketNoteSchema", () => {
  it("note vide acceptée, 500 caractères max", () => {
    expect(ticketNoteSchema.safeParse({ admin_note: "" }).success).toBe(true);
    expect(ticketNoteSchema.safeParse({ admin_note: "a".repeat(500) }).success).toBe(true);
    const bad = ticketNoteSchema.safeParse({ admin_note: "a".repeat(501) });
    expect(bad.success).toBe(false);
  });
});
