"use client";

import { usePathname } from "next/navigation";
import { useTranslations } from "next-intl";

import { SECTION_TITLES } from "@/lib/navigation";

import { Breadcrumb } from "./breadcrumb";
import { NotificationBell } from "./notification-bell";
import { usePageMetaValue, type Crumb } from "./page-meta";
import { UserMenu } from "./user-menu";

/** Composant Figma « Dashboard_NavBar » : titre + fil d'Ariane, cloche, avatar. */
export function Header() {
  const t = useTranslations("nav");
  const pathname = usePathname();
  const meta = usePageMetaValue();

  const sectionKey = SECTION_TITLES[pathname.split("/")[1] ?? ""];
  const sectionLabel = sectionKey ? t(sectionKey) : "";
  const title = meta.title ?? sectionLabel;
  const crumbs: Crumb[] =
    meta.crumbs ??
    (sectionKey && sectionKey !== "dashboard"
      ? [{ label: t("dashboard"), href: "/dashboard" }, { label: sectionLabel }]
      : []);

  return (
    <header className="sticky top-0 z-20 flex h-header items-center justify-between border-b border-primary bg-surface px-7">
      <div className="flex min-w-0 flex-col gap-1">
        <h1 className="truncate text-headline-3 text-primary">{title}</h1>
        {meta.subtitle && <p className="text-label text-primary">{meta.subtitle}</p>}
        {!meta.subtitle && crumbs.length > 0 && <Breadcrumb crumbs={crumbs} />}
      </div>
      <div className="flex items-center gap-6">
        <NotificationBell />
        <UserMenu />
      </div>
    </header>
  );
}
