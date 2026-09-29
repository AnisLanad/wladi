"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useTranslations } from "next-intl";

import { cn } from "@/lib/utils";

export const PROMOTION_SECTIONS = [
  { key: "coupons", href: "/promotions" },
  { key: "products", href: "/promotions/products" },
] as const;

/** Onglets « Codes promo » / « Promotions produit » (pas de maquette, style Notifications). */
export function PromotionsNav() {
  const t = useTranslations("promotions.nav");
  const pathname = usePathname();
  return (
    <nav aria-label={t("label")} className="flex gap-2 border-b border-primary">
      {PROMOTION_SECTIONS.map(({ key, href }) => {
        const active = pathname === href;
        return (
          <Link
            key={key}
            href={href}
            aria-current={active ? "page" : undefined}
            className={cn(
              "-mb-px border-b-2 px-5 py-3 text-body-2 transition-colors",
              active
                ? "border-main font-medium text-main"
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
