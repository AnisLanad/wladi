import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Suspense } from "react";

import { DashboardGreeting } from "@/features/dashboard/dashboard-greeting";
import { DashboardOverview } from "@/features/dashboard/components/dashboard-overview";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("dashboard");
  return { title: t("title") };
}

/** Dashboard « Overview » (Figma 19:28700 / `admin-app-images`). */
export default function DashboardPage() {
  return (
    <>
      <DashboardGreeting />
      <Suspense>
        <DashboardOverview />
      </Suspense>
    </>
  );
}
