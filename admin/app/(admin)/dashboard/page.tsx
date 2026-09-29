import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { ComingSoon } from "@/components/shared/states";
import { StockAlertsBanner } from "@/features/catalog/components/stock-alerts";
import { DashboardGreeting } from "@/features/dashboard/dashboard-greeting";
import { PendingReceiptsAlert } from "@/features/orders/components/pending-receipts-alert";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("dashboard");
  return { title: t("title") };
}

// KPI, commandes récentes et alertes : Module 13 (Dashboard admin & Reporting).
export default async function DashboardPage() {
  const t = await getTranslations("comingSoon");
  return (
    <div className="flex flex-col gap-4">
      <DashboardGreeting />
      <PendingReceiptsAlert />
      <StockAlertsBanner />
      <ComingSoon title={t("title")} description={t("dashboard")} />
    </div>
  );
}
