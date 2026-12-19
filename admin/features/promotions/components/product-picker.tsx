"use client";

import { X } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";

import { SearchInput } from "@/components/shared/search-input";
import { Button } from "@/components/ui/button";
import { Checkbox } from "@/components/ui/checkbox";
import { Skeleton } from "@/components/ui/skeleton";
import { Thumbnail } from "@/features/catalog/components/product-thumbnail";
import { useProducts } from "@/features/catalog/hooks";
import { formatPrice } from "@/lib/format";

import type { PickedProduct } from "../types";

const RESULTS = 8;

/**
 * Sélection des produits d'une promotion : recherche dans le catalogue
 * (`GET /api/admin/products?q=`) et liste des produits retenus.
 */
export function ProductPicker({
  value,
  onChange,
  invalid,
}: {
  value: PickedProduct[];
  onChange: (products: PickedProduct[]) => void;
  invalid?: boolean;
}) {
  const t = useTranslations("promotions.products.picker");
  const tc = useTranslations("common");
  const locale = useLocale();
  const [q, setQ] = useState("");
  const { data, isLoading } = useProducts({ q, limit: RESULTS, sort: "name" });
  const selected = new Set(value.map((product) => product.id));

  const toggle = (product: PickedProduct) =>
    onChange(
      selected.has(product.id)
        ? value.filter((item) => item.id !== product.id)
        : [...value, product],
    );

  return (
    <div className="flex flex-col gap-3">
      <SearchInput
        value={q}
        onChange={setQ}
        placeholder={t("searchPlaceholder")}
        clearLabel={tc("clear")}
        className="w-full"
      />
      <ul
        aria-label={t("results")}
        className="flex max-h-48 flex-col overflow-y-auto rounded-lg border border-primary"
      >
        {isLoading &&
          Array.from({ length: 3 }, (_, index) => (
            <li key={index} className="p-2">
              <Skeleton className="h-10" />
            </li>
          ))}
        {data?.data.length === 0 && (
          <li className="p-3 text-body-3 text-secondary">{t("noResults")}</li>
        )}
        {data?.data.map((product) => {
          const picked: PickedProduct = {
            id: product.id,
            name: product.name,
            thumbnail: product.thumbnail,
            price: product.price,
          };
          const checkboxId = `pick-${product.id}`;
          return (
            <li
              key={product.id}
              className="flex items-center gap-3 border-b border-primary px-3 py-2 last:border-b-0"
            >
              <Checkbox
                id={checkboxId}
                checked={selected.has(product.id)}
                onCheckedChange={() => toggle(picked)}
              />
              <Thumbnail src={product.thumbnail} alt={product.name} />
              <label htmlFor={checkboxId} className="flex flex-1 flex-col text-body-3">
                <span className="line-clamp-1 text-primary">{product.name}</span>
                <span className="text-label text-secondary">
                  {formatPrice(product.price, { locale })}
                  {product.compare_at_price && ` · ${t("alreadyDiscounted")}`}
                </span>
              </label>
            </li>
          );
        })}
      </ul>
      <div className="flex flex-col gap-2">
        <p className={invalid ? "text-label text-error" : "text-label text-secondary"}>
          {t("selected", { count: value.length })}
        </p>
        {value.length > 0 && (
          <ul className="flex flex-wrap gap-2" aria-label={t("selectedLabel")}>
            {value.map((product) => (
              <li
                key={product.id}
                className="flex items-center gap-2 rounded-full bg-secondary py-1 ps-3 pe-1 text-label text-primary"
              >
                <span className="max-w-48 truncate">{product.name}</span>
                <Button
                  type="button"
                  variant="ghost"
                  size="icon-xs"
                  aria-label={t("remove", { name: product.name })}
                  onClick={() => toggle(product)}
                >
                  <X />
                </Button>
              </li>
            ))}
          </ul>
        )}
      </div>
    </div>
  );
}
