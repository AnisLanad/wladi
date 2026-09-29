import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { IntegrationsSettings } from "@/features/settings/components/integrations-settings";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("settings");
  return { title: t("tabs.integrations") };
}

export default function IntegrationsSettingsPage() {
  return <IntegrationsSettings />;
}
