import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Suspense } from "react";

import { HelpNav } from "@/features/help/components/help-nav";
import { SupportList } from "@/features/help/components/support-list";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("help.nav");
  return { title: t("support") };
}

export default function Page() {
  return (
    <div className="flex flex-col gap-6">
      <HelpNav />
      <Suspense>
        <SupportList />
      </Suspense>
    </div>
  );
}
