"use client";

import { useTranslations } from "next-intl";

import { usePageMeta } from "@/components/layout/page-meta";
import { useProfile } from "@/features/profile/hooks";

/** Titre « Overview » + « Hello <prénom> ! » dans le header (maquette Dashboard home). */
export function DashboardGreeting() {
  const t = useTranslations("dashboard");
  const { data: user } = useProfile();
  usePageMeta({ title: t("title"), subtitle: t("greeting", { name: user?.first_name || "" }) });
  return null;
}
