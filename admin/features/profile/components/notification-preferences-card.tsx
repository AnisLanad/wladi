"use client";

import { useTranslations } from "next-intl";
import { toast } from "sonner";

import { SectionCard } from "@/components/shared/section-card";
import { Skeleton } from "@/components/ui/skeleton";
import { Switch } from "@/components/ui/switch";
import { errorMessage } from "@/lib/forms";

import { usePreferences, useUpdatePreferences } from "../hooks";
import { PREFERENCE_KEYS } from "../types";

export function NotificationPreferencesCard() {
  const t = useTranslations("profile.preferences");
  const tc = useTranslations("common");
  const { data, isLoading } = usePreferences();
  const update = useUpdatePreferences();

  return (
    <SectionCard
      title={t("title")}
      description={t("description")}
      bodyClassName="gap-0 divide-y divide-border py-2"
    >
      {PREFERENCE_KEYS.map((key) => (
        <div key={key} className="flex items-center justify-between gap-6 py-4">
          <div className="flex flex-col gap-0.5">
            <label htmlFor={key} className="text-body-3 text-primary">
              {t(`${key}.label`)}
            </label>
            <p className="text-label text-secondary">{t(`${key}.description`)}</p>
          </div>
          {isLoading || !data ? (
            <Skeleton className="h-5 w-9 rounded-full" />
          ) : (
            <Switch
              id={key}
              checked={data[key]}
              onCheckedChange={(checked) =>
                update.mutate(
                  { [key]: checked },
                  { onError: (error) => toast.error(errorMessage(error, tc("saveError"))) },
                )
              }
            />
          )}
        </div>
      ))}
    </SectionCard>
  );
}
