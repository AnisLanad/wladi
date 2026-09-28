import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { GeneralSettingsForm } from "@/features/settings/components/general-settings-form";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("settings");
  return { title: t("tabs.general") };
}

export default function GeneralSettingsPage() {
  return <GeneralSettingsForm />;
}
