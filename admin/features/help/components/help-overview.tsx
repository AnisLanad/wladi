"use client";

import { FileText, LifeBuoy, MessageSquare } from "lucide-react";
import Link from "next/link";
import { useTranslations } from "next-intl";

import { SectionCard } from "@/components/shared/section-card";
import { Button } from "@/components/ui/button";

import { useSupportTickets } from "../hooks";

const GUIDE_TOPICS = ["catalogue", "orders", "confirmations", "validations", "settings"] as const;

/** Accueil de l'aide : raccourcis (pages, messages clients) et guide rapide du back-office. */
export function HelpOverview() {
  const t = useTranslations("help.overview");
  const { data } = useSupportTickets({ status: "open", limit: 1 });
  const open = data?.meta.counts.open;

  return (
    <div className="grid grid-cols-1 gap-6 xl:grid-cols-3">
      <SectionCard title={t("supportTitle")} description={t("supportDescription")}>
        <p className="flex items-center gap-3 text-body-2 text-primary">
          <MessageSquare className="size-5 shrink-0 text-icon-main" aria-hidden />
          {open === undefined ? "…" : t("openCount", { count: open })}
        </p>
        <Button asChild variant="outline" className="self-start">
          <Link href="/help/support">{t("openSupport")}</Link>
        </Button>
      </SectionCard>
      <SectionCard title={t("pagesTitle")} description={t("pagesDescription")}>
        <p className="flex items-center gap-3 text-body-2 text-primary">
          <FileText className="size-5 shrink-0 text-icon-main" aria-hidden />
          {t("pagesHint")}
        </p>
        <Button asChild variant="outline" className="self-start">
          <Link href="/help/pages">{t("openPages")}</Link>
        </Button>
      </SectionCard>
      <SectionCard title={t("contactTitle")} description={t("contactDescription")}>
        <p className="flex items-center gap-3 text-body-2 text-primary">
          <LifeBuoy className="size-5 shrink-0 text-icon-main" aria-hidden />
          {t("contactHint")}
        </p>
      </SectionCard>
      <SectionCard title={t("guideTitle")} className="xl:col-span-3">
        <ul className="grid grid-cols-1 gap-4 xl:grid-cols-2">
          {GUIDE_TOPICS.map((topic) => (
            <li key={topic} className="flex flex-col gap-1">
              <span className="text-body-2 font-medium text-primary">
                {t(`guide.${topic}.title`)}
              </span>
              <span className="text-label text-secondary">{t(`guide.${topic}.text`)}</span>
            </li>
          ))}
        </ul>
      </SectionCard>
    </div>
  );
}
