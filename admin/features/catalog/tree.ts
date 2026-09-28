import type { AdminCategory } from "./types";

export type CategoryNode = AdminCategory & { children: AdminCategory[] };

const byPosition = (a: AdminCategory, b: AdminCategory) =>
  a.position - b.position || a.name.localeCompare(b.name);

/** Regroupe la liste plate des catégories en arbre à 2 niveaux (racines → sous-catégories). */
export function buildCategoryTree(categories: AdminCategory[]): CategoryNode[] {
  const ids = new Set(categories.map((category) => category.id));
  const roots = categories
    .filter((category) => category.parent === null || !ids.has(category.parent))
    .sort(byPosition);
  return roots.map((root) => ({
    ...root,
    children: categories.filter((category) => category.parent === root.id).sort(byPosition),
  }));
}
