import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Suspense } from "react";

import { PromotionList } from "@/features/promotions/components/promotion-list";
import { PromotionsNav } from "@/features/promotions/components/promotions-nav";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("promotions.nav");
  return { title: t("products") };
}

export default function ProductPromotionsPage() {
  return (
    <div className="flex flex-col gap-6">
      <PromotionsNav />
      <Suspense>
        <PromotionList />
      </Suspense>
    </div>
  );
}
