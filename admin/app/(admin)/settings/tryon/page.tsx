import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { TryOnSettingsPanel } from "@/features/tryon/components/tryon-settings";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("settings");
  return { title: t("tabs.tryon") };
}

export default function TryOnSettingsPage() {
  return <TryOnSettingsPanel />;
}
