import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";

import { HelpNav } from "@/features/help/components/help-nav";
import { HelpOverview } from "@/features/help/components/help-overview";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("nav");
  return { title: t("help") };
}

export default function Page() {
  return (
    <div className="flex flex-col gap-6">
      <HelpNav />
      <HelpOverview />
    </div>
  );
}
