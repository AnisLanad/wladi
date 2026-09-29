import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { DeliverySettingsForm } from "@/features/settings/components/delivery-settings-form";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("settings");
  return { title: t("tabs.delivery") };
}

export default function DeliverySettingsPage() {
  return <DeliverySettingsForm />;
}
