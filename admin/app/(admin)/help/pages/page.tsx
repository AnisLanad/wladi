import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Suspense } from "react";

import { HelpNav } from "@/features/help/components/help-nav";
import { PagesManager } from "@/features/help/components/pages-manager";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("help.nav");
  return { title: t("pages") };
}

export default function Page() {
  return (
    <div className="flex flex-col gap-6">
      <HelpNav />
      <Suspense>
        <PagesManager />
      </Suspense>
    </div>
  );
}
