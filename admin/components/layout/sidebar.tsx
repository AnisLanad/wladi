"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useTranslations } from "next-intl";

import { FOOTER_NAV, MAIN_NAV, isActive, type NavItem } from "@/lib/navigation";
import { cn } from "@/lib/utils";

import { StoreLogo } from "./store-logo";

function NavLink({ item, active }: { item: NavItem; active: boolean }) {
  const t = useTranslations("nav");
  const Icon = item.icon;
  return (
    <Link
      href={item.href}
      aria-current={active ? "page" : undefined}
      className={cn(
        "relative flex h-11 items-center gap-3 px-5 text-body-2 transition-colors",
        active
          ? "bg-nav-item-active-bg text-nav-item-active before:absolute before:inset-y-0 before:left-0 before:w-0.5 before:bg-nav-item-active"
          : "text-nav-item-inactive hover:bg-secondary hover:text-primary",
      )}
    >
      <Icon className="size-5" aria-hidden />
      {t(item.labelKey)}
    </Link>
  );
}

/** Composant Figma « Dashboard_SideBar » : logo, sections, Help / Settings en bas. */
export function Sidebar() {
  const pathname = usePathname();
  const t = useTranslations("nav");
  return (
    <aside className="fixed inset-y-0 left-0 z-30 flex w-sidebar flex-col border-r border-primary bg-surface">
      <div className="flex h-header shrink-0 items-center justify-center border-b border-primary px-5">
        <Link href="/dashboard" aria-label={t("dashboard")}>
          <StoreLogo />
        </Link>
      </div>
      <nav aria-label={t("main")} className="flex flex-1 flex-col gap-1 pt-8">
        {MAIN_NAV.map((item) => (
          <NavLink key={item.href} item={item} active={isActive(pathname, item.href)} />
        ))}
      </nav>
      <nav aria-label={t("secondary")} className="flex flex-col gap-1 pb-8">
        {FOOTER_NAV.map((item) => (
          <NavLink key={item.href} item={item} active={isActive(pathname, item.href)} />
        ))}
      </nav>
    </aside>
  );
}
