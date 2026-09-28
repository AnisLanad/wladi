import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Suspense } from "react";

import { CatalogNav } from "@/features/catalog/components/catalog-nav";
import { ProductList } from "@/features/catalog/components/product-list";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("nav");
  return { title: t("catalogue") };
}

export default function CataloguePage() {
  return (
    <div className="flex flex-col gap-6">
      <CatalogNav />
      <Suspense>
        <ProductList />
      </Suspense>
    </div>
  );
}
