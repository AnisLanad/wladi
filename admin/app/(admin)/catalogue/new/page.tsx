import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Suspense } from "react";

import { ProductEditor } from "@/features/catalog/components/product-editor";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("catalog.editor");
  return { title: t("createTitle") };
}

export default function NewProductPage() {
  return (
    <Suspense>
      <ProductEditor />
    </Suspense>
  );
}
