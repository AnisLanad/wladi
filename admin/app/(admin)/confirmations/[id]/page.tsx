import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Suspense } from "react";

import { ConfirmationCall } from "@/features/confirmations/components/confirmation-call";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("confirmations.call");
  return { title: t("title") };
}

export default async function ConfirmationCallPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;
  return (
    <Suspense>
      <ConfirmationCall orderId={id} />
    </Suspense>
  );
}
