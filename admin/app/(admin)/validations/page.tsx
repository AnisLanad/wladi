import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Suspense } from "react";

import { ReceiptList } from "@/features/orders/components/receipt-list";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("nav");
  return { title: t("validations") };
}

export default function ValidationsPage() {
  return (
    <Suspense>
      <ReceiptList />
    </Suspense>
  );
}
