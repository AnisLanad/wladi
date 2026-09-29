import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { WorkflowSettingsForm } from "@/features/settings/components/workflow-settings-form";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("settings");
  return { title: t("tabs.workflow") };
}

export default function WorkflowSettingsPage() {
  return <WorkflowSettingsForm />;
}
