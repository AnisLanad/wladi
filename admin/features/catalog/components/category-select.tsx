"use client";

import {
  Select,
  SelectContent,
  SelectGroup,
  SelectItem,
  SelectLabel,
  SelectSeparator,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";

import { useAllCategories } from "../hooks";
import { buildCategoryTree } from "../tree";

const NONE = "__none__";

/** Sélecteur de catégorie groupé par catégorie parente (valeur = id en chaîne, "" = aucune). */
export function CategorySelect({
  id,
  value,
  onChange,
  placeholder,
  noneLabel,
  invalid,
}: {
  id: string;
  value: string;
  onChange: (value: string) => void;
  placeholder: string;
  /** Option « aucune » explicite (filtres) ; absente, le champ reste vide tant qu'on n'a pas choisi. */
  noneLabel?: string;
  invalid?: boolean;
}) {
  const { data: categories = [] } = useAllCategories();
  const tree = buildCategoryTree(categories);
  return (
    <Select
      value={value || (noneLabel ? NONE : "")}
      onValueChange={(next) => onChange(next === NONE ? "" : next)}
    >
      <SelectTrigger id={id} className="w-full" aria-invalid={invalid}>
        <SelectValue placeholder={placeholder} />
      </SelectTrigger>
      <SelectContent>
        {noneLabel && (
          <>
            <SelectItem value={NONE}>{noneLabel}</SelectItem>
            <SelectSeparator />
          </>
        )}
        {tree.map((root) => (
          <SelectGroup key={root.id}>
            <SelectLabel>{root.name}</SelectLabel>
            <SelectItem value={String(root.id)}>{root.name}</SelectItem>
            {root.children.map((child) => (
              <SelectItem key={child.id} value={String(child.id)} className="ps-5">
                {child.name}
              </SelectItem>
            ))}
          </SelectGroup>
        ))}
      </SelectContent>
    </Select>
  );
}
