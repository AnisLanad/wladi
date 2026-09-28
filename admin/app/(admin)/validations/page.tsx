import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { ComingSoon } from "@/components/shared/states";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("nav");
  return { title: t("validations") };
}

export default async function Page() {
  const t = await getTranslations("comingSoon");
  return <ComingSoon title={t("title")} description={t("validations")} />;
}
