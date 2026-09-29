import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { OrderDetail } from "@/features/orders/components/order-detail";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("orders.detail");
  return { title: t("title") };
}

export default async function OrderDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  return <OrderDetail orderId={id} />;
}
