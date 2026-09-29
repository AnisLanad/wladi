import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Suspense } from "react";

import { ConfirmationList } from "@/features/confirmations/components/confirmation-list";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("nav");
  return { title: t("confirmations") };
}

export default function ConfirmationsPage() {
  return (
    <Suspense>
      <ConfirmationList />
    </Suspense>
  );
}
