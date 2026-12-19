import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { ImageSearchSettingsPanel } from "@/features/image-search/components/image-search-settings";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("settings");
  return { title: t("tabs.image-search") };
}

export default function ImageSearchSettingsPage() {
  return <ImageSearchSettingsPanel />;
}
