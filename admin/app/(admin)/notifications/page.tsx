import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { CampaignHistory } from "@/features/notifications/components/campaign-history";
import { NotificationsNav } from "@/features/notifications/components/notifications-nav";
import { PushCampaignForm } from "@/features/notifications/components/push-campaign-form";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("notifications.nav");
  return { title: t("push") };
}

export default function PushNotificationsPage() {
  return (
    <div className="flex flex-col gap-6">
      <NotificationsNav />
      <PushCampaignForm />
      <CampaignHistory />
    </div>
  );
}
