import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Suspense } from "react";

import { ActivityLog } from "@/features/activity/components/activity-log";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("nav");
  return { title: t("activity") };
}

export default function ActivityPage() {
  return (
    <Suspense>
      <ActivityLog />
    </Suspense>
  );
}
