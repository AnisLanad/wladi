import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Suspense } from "react";

import { NotificationsNav } from "@/features/notifications/components/notifications-nav";
import { TemplatesManager } from "@/features/notifications/components/templates-manager";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("notifications.nav");
  return { title: t("templates") };
}

export default function TemplatesPage() {
  return (
    <div className="flex flex-col gap-6">
      <NotificationsNav />
      <Suspense>
        <TemplatesManager />
      </Suspense>
    </div>
  );
}
