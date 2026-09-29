"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useTranslations } from "next-intl";

import { cn } from "@/lib/utils";

export const HELP_SECTIONS = [
  { key: "overview", href: "/help" },
  { key: "pages", href: "/help/pages" },
  { key: "support", href: "/help/support" },
] as const;

/** Sous-navigation de l'aide : accueil, pages de contenu, messages clients. */
export function HelpNav() {
  const t = useTranslations("help.nav");
  const pathname = usePathname();
  return (
    <nav aria-label={t("label")} className="flex gap-2 border-b border-primary">
      {HELP_SECTIONS.map(({ key, href }) => {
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
