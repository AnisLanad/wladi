import {
  Bell,
  CircleHelp,
  ClipboardCheck,
  House,
  type LucideIcon,
  PhoneCall,
  Settings,
  ShoppingCart,
  SquareLibrary,
  Star,
  TicketPercent,
  Users,
} from "lucide-react";

import type { NavKey } from "./i18n";

export type NavItem = { href: string; labelKey: NavKey; icon: LucideIcon };

/** Sidebar (maquettes) : sections principales puis Help / Settings en bas. */
export const MAIN_NAV: NavItem[] = [
  { href: "/dashboard", labelKey: "dashboard", icon: House },
  { href: "/catalogue", labelKey: "catalogue", icon: SquareLibrary },
  { href: "/orders", labelKey: "orders", icon: ShoppingCart },
  { href: "/confirmations", labelKey: "confirmations", icon: PhoneCall },
  { href: "/validations", labelKey: "validations", icon: ClipboardCheck },
  // Pas de maquette (Module 11) : modération des avis produits.
  { href: "/reviews", labelKey: "reviews", icon: Star },
  // Pas de maquette (Module 12) : codes promo et promotions produit.
  { href: "/promotions", labelKey: "promotions", icon: TicketPercent },
  // Pas de maquette (Module 13) : comptes clients, historique, désactivation.
  { href: "/customers", labelKey: "customers", icon: Users },
  // Absent de la sidebar des maquettes : seul accès aux pages Notifications (Figma 21 / 23).
  { href: "/notifications", labelKey: "notifications", icon: Bell },
];

export const FOOTER_NAV: NavItem[] = [
  { href: "/help", labelKey: "help", icon: CircleHelp },
  { href: "/settings/general", labelKey: "settings", icon: Settings },
];

/** Titre de page (clé `nav.*`) par premier segment d'URL. */
export const SECTION_TITLES: Record<string, NavKey> = {
  dashboard: "dashboard",
  catalogue: "catalogue",
  orders: "orders",
  confirmations: "confirmations",
  validations: "validations",
  reviews: "reviews",
  promotions: "promotions",
  customers: "customers",
  notifications: "notifications",
  help: "help",
  settings: "settings",
  profile: "profile",
  activity: "activity",
};

export function isActive(pathname: string, href: string): boolean {
  const section = href.split("/")[1];
  return pathname === href || pathname.split("/")[1] === section;
}
