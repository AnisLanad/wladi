import { describe, expect, it } from "vitest";

import { buildCategoryTree } from "@/features/catalog/tree";
import type { AdminCategory } from "@/features/catalog/types";

function category(overrides: Partial<AdminCategory>): AdminCategory {
  return {
    id: 1,
    parent: null,
    name: "Root",
    slug: "root",
    image: null,
    position: 0,
    is_active: true,
    is_featured: false,
    tryon_mode: "auto",
    tryon_slot: null,
    product_count: 0,
    children_count: 0,
    created_at: "2026-01-01T00:00:00Z",
    updated_at: "2026-01-01T00:00:00Z",
    ...overrides,
  };
}

describe("buildCategoryTree", () => {
  it("regroupe les enfants sous leur parent racine", () => {
    const categories = [
      category({ id: 1, name: "Hommes", position: 0 }),
      category({ id: 2, name: "Polos", parent: 1, position: 0 }),
      category({ id: 3, name: "Chemises", parent: 1, position: 1 }),
    ];
    const tree = buildCategoryTree(categories);
    expect(tree).toHaveLength(1);
    expect(tree[0]?.children.map((c) => c.name)).toEqual(["Polos", "Chemises"]);
  });

  it("trie racines et enfants par position puis par nom", () => {
    const categories = [
      category({ id: 1, name: "Femmes", position: 1 }),
      category({ id: 2, name: "Hommes", position: 0 }),
      category({ id: 3, name: "Z", position: 0 }),
      category({ id: 4, name: "A", position: 0 }),
    ];
    // 3 et 4 n'ont pas de parent -> racines aussi ; tri par position puis nom
    const tree = buildCategoryTree(categories);
    expect(tree.map((c) => c.name)).toEqual(["A", "Hommes", "Z", "Femmes"]);
  });

  it("traite une catégorie dont le parent est introuvable comme une racine", () => {
    const categories = [category({ id: 2, name: "Orpheline", parent: 999 })];
    const tree = buildCategoryTree(categories);
    expect(tree).toHaveLength(1);
    expect(tree[0]?.name).toBe("Orpheline");
    expect(tree[0]?.children).toEqual([]);
  });

  it("liste vide -> arbre vide", () => {
    expect(buildCategoryTree([])).toEqual([]);
  });

  it("limite l'arbre à 2 niveaux (les petits-enfants ne remontent pas comme enfants directs)", () => {
    const categories = [
      category({ id: 1, name: "Root" }),
      category({ id: 2, name: "Child", parent: 1 }),
      category({ id: 3, name: "Grandchild", parent: 2 }),
    ];
    const tree = buildCategoryTree(categories);
    expect(tree).toHaveLength(1);
    expect(tree[0]?.children.map((c) => c.name)).toEqual(["Child"]);
    // Grandchild n'apparaît nulle part dans l'arbre à 2 niveaux
    expect(tree.flatMap((r) => r.children).some((c) => c.name === "Grandchild")).toBe(false);
  });
});
