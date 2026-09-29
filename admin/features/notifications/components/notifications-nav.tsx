"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useTranslations } from "next-intl";

import { cn } from "@/lib/utils";

export const NOTIFICATION_SECTIONS = [
  { key: "push", href: "/notifications" },
  { key: "templates", href: "/notifications/templates" },
] as const;

/** Onglets « Push notifications » / « Transactional templates » (Figma 21 / 23). */
export function NotificationsNav() {
  const t = useTranslations("notifications.nav");
  const pathname = usePathname();
  return (
    <nav aria-label={t("label")} className="flex gap-2 border-b border-primary">
      {NOTIFICATION_SECTIONS.map(({ key, href }) => {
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
