import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { PaymentSettingsForm } from "@/features/settings/components/payment-settings-form";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("settings");
  return { title: t("tabs.payment") };
}

export default function PaymentSettingsPage() {
  return <PaymentSettingsForm />;
}
