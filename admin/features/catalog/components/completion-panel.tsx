"use client";

import { Circle, CircleCheck } from "lucide-react";
import { useTranslations } from "next-intl";

import { SectionCard } from "@/components/shared/section-card";
import { cn } from "@/lib/utils";

import { COMPLETION_ITEMS, type Completion } from "../types";

/** Panneau « Completion » : checklist et pourcentage calculés par l'API. */
export function CompletionPanel({ completion }: { completion?: Completion }) {
  const t = useTranslations("catalog.completion");
  const percent = completion?.percent ?? 0;
  return (
    <SectionCard title={t("title")} bodyClassName="gap-4">
      <ul className="flex flex-col gap-2.5">
        {COMPLETION_ITEMS.map((item) => {
          const done = completion?.items[item] ?? false;
          const Icon = done ? CircleCheck : Circle;
          return (
            <li
              key={item}
              className={cn(
                "flex items-center gap-2 text-body-3",
                done ? "text-primary" : "text-tertiary",
              )}
            >
              <Icon
                className={cn("size-4", done ? "text-icon-success" : "text-icon-tertiary")}
                aria-hidden
              />
              <span>{t(`items.${item}`)}</span>
              <span className="sr-only">{done ? "✓" : "—"}</span>
            </li>
          );
        })}
      </ul>
      <div className="flex flex-col gap-2 border-t border-primary pt-4">
        <div className="flex items-center justify-between text-label text-primary">
          <span>{t("label")}</span>
          <span className="font-medium">{percent}%</span>
        </div>
        <div
          role="progressbar"
          aria-label={t("label")}
          aria-valuemin={0}
          aria-valuemax={100}
          aria-valuenow={percent}
          className="h-1.5 overflow-hidden rounded-full bg-tertiary"
        >
          <div
            className={cn(
              "h-full rounded-full transition-all",
              percent === 100 ? "bg-alert-success-border" : "bg-main",
            )}
            style={{ width: `${percent}%` }}
          />
        </div>
      </div>
    </SectionCard>
  );
}
