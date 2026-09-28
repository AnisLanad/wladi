import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Suspense } from "react";

import { CatalogNav } from "@/features/catalog/components/catalog-nav";
import { BrandsManager } from "@/features/catalog/components/brands-manager";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("catalog.nav");
  return { title: t("brands") };
}

export default function Page() {
  return (
    <div className="flex flex-col gap-6">
      <CatalogNav />
      <Suspense>
        <BrandsManager />
      </Suspense>
    </div>
  );
}
