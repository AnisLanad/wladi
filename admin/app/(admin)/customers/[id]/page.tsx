import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { CustomerDetail } from "@/features/customers/components/customer-detail";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("customers.detail");
  return { title: t("title") };
}

export default async function CustomerDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  return <CustomerDetail customerId={id} />;
}
