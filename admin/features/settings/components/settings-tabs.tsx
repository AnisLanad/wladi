"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useTranslations } from "next-intl";

import { cn } from "@/lib/utils";

export const SETTINGS_TABS = [
  "general",
  "delivery",
  "payment",
  "workflow",
  "integrations",
  "tryon",
  "image-search",
] as const;

/** Onglets des paramètres (maquettes Settings 16–20). */
export function SettingsTabs() {
  const t = useTranslations("settings.tabs");
  const pathname = usePathname();
  return (
    <nav aria-label={t("label")} className="flex gap-2 border-b border-primary">
      {SETTINGS_TABS.map((tab) => {
        const href = `/settings/${tab}`;
        const active = pathname === href;
        return (
          <Link
            key={tab}
            href={href}
            aria-current={active ? "page" : undefined}
            className={cn(
              "-mb-px border-b-2 px-4 py-3 text-body-3 transition-colors",
              active
                ? "border-main text-main"
                : "border-transparent text-secondary hover:text-primary",
            )}
          >
            {t(tab)}
          </Link>
        );
      })}
    </nav>
  );
}
