import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Suspense } from "react";

import { CouponList } from "@/features/promotions/components/coupon-list";
import { PromotionsNav } from "@/features/promotions/components/promotions-nav";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("promotions.nav");
  return { title: t("coupons") };
}

export default function CouponsPage() {
  return (
    <div className="flex flex-col gap-6">
      <PromotionsNav />
      <Suspense>
        <CouponList />
      </Suspense>
    </div>
  );
}
