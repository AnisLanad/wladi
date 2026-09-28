"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useTranslations } from "next-intl";

import { cn } from "@/lib/utils";

export const CATALOG_SECTIONS = [
  { key: "products", href: "/catalogue" },
  { key: "categories", href: "/catalogue/categories" },
  { key: "brands", href: "/catalogue/brands" },
  { key: "colors", href: "/catalogue/colors" },
  { key: "banners", href: "/catalogue/banners" },
  { key: "promoStrips", href: "/catalogue/promo-strips" },
] as const;

/** Sous-navigation du catalogue : produits et référentiels. */
export function CatalogNav() {
  const t = useTranslations("catalog.nav");
  const pathname = usePathname();
  return (
    <nav aria-label={t("label")} className="flex gap-2 border-b border-primary">
      {CATALOG_SECTIONS.map(({ key, href }) => {
        const active = pathname === href;
        return (
          <Link
            key={key}
            href={href}
            aria-current={active ? "page" : undefined}
            className={cn(
              "-mb-px border-b-2 px-4 py-3 text-body-3 transition-colors",
              active
                ? "border-main text-main"
                : "border-transparent text-secondary hover:text-primary",
            )}
          >
            {t(key)}
          </Link>
        );
      })}
    </nav>
  );
}
