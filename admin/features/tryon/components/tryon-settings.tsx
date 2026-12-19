"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { Coins, Gauge, ImageIcon, Sparkles } from "lucide-react";
import Image from "next/image";
import { useLocale, useTranslations } from "next-intl";
import { useId } from "react";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";

import { FormField } from "@/components/shared/form-field";
import { KpiCard } from "@/components/shared/kpi-card";
import { SectionCard } from "@/components/shared/section-card";
import { StatusBadge } from "@/components/shared/status-badge";
import { ErrorState } from "@/components/shared/states";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Separator } from "@/components/ui/separator";
import { Skeleton } from "@/components/ui/skeleton";
import { Switch } from "@/components/ui/switch";
import { formatDateTime, formatNumber } from "@/lib/format";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useTryOnSettings, useTryOnStats, useUpdateTryOnSettings } from "../hooks";
import { tryOnSettingsSchema, type TryOnSettingsInput, type TryOnSettingsValues } from "../schemas";
import type { TryOnPeriodStats, TryOnSettings, TryOnStats } from "../types";
import { TryOnReports } from "./tryon-reports";

function toFormValues(settings: TryOnSettings): TryOnSettingsInput {
  return {
    enabled: settings.enabled,
    daily_user_limit: String(settings.daily_user_limit),
    daily_budget_usd: settings.daily_budget_usd,
  };
}

/** Paramètres › Essayage IA (Module 15) : activation, limites, état du service et coûts. */
export function TryOnSettingsPanel() {
  const t = useTranslations("settings.tryon");
  const tc = useTranslations("common");
  const settings = useTryOnSettings();

  if (settings.isLoading) {
    return (
      <div className="grid grid-cols-3 gap-6">
        <Skeleton className="col-span-2 h-72" />
        <Skeleton className="h-72" />
      </div>
    );
  }
  if (settings.isError || !settings.data) {
    return (
      <ErrorState
        title={t("loadError")}
        retryLabel={tc("retry")}
        onRetry={() => settings.refetch()}
      />
    );
  }
  return (
    <div className="flex flex-col gap-6">
      <TryOnSettingsEditor settings={settings.data} />
      <TryOnReports />
      <TryOnActivity />
    </div>
  );
}

function useUsd() {
  const t = useTranslations("settings.tryon");
  const locale = useLocale();
  return (value: number | string, digits = 2) =>
    t("usd", { amount: formatNumber(Number(value), locale, digits) });
}

function TryOnSettingsEditor({ settings }: { settings: TryOnSettings }) {
  const t = useTranslations("settings.tryon");
  const tc = useTranslations("common");
  const locale = useLocale();
  const usd = useUsd();
  const formId = useId();
  const update = useUpdateTryOnSettings();
  const translateError = useFieldErrorMessage();

  const form = useForm<TryOnSettingsInput, unknown, TryOnSettingsValues>({
    resolver: zodResolver(tryOnSettingsSchema),
    defaultValues: toFormValues(settings),
  });
  const { errors, isDirty } = form.formState;
  const budget = Number(form.watch("daily_budget_usd").replace(",", "."));
  const unitCost = Number(settings.estimated_cost_usd);
  const capacity = unitCost > 0 && budget > 0 ? Math.floor(budget / unitCost) : null;

  const onSubmit = form.handleSubmit(async (values) => {
    try {
      const saved = await update.mutateAsync(values);
      form.reset(toFormValues(saved));
      toast.success(t("saved"));
    } catch (error) {
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  return (
    <div className="grid grid-cols-3 items-start gap-6">
      <form id={formId} onSubmit={onSubmit} noValidate className="col-span-2 flex flex-col gap-6">
        <SectionCard title={t("title")} description={t("description")}>
          {!settings.configured && (
            <p
              role="alert"
              className="rounded-md border border-alert-error-border bg-alert-error-bg px-4 py-3 text-body-3 text-alert-error-text"
            >
              {t("notConfigured")}
            </p>
          )}
          {settings.configured && settings.enabled && !settings.worker_alive && (
            <p
              role="alert"
              className="rounded-md border border-alert-warning-border bg-alert-warning-bg px-4 py-3 text-body-3 text-alert-warning-text"
            >
              {t("workerDown")}
            </p>
          )}
          <Controller
            control={form.control}
            name="enabled"
            render={({ field }) => (
              <label className="flex cursor-pointer items-center justify-between gap-6">
                <span className="flex flex-col gap-1">
                  <span className="text-body-2 text-primary">{t("enabled")}</span>
                  <span className="text-body-3 text-secondary">{t("enabledDescription")}</span>
                </span>
                <Switch
                  checked={field.value}
                  onCheckedChange={field.onChange}
                  aria-label={t("enabled")}
                />
              </label>
            )}
          />
          <Separator />
          <div className="flex gap-3">
            <FormField
              id="daily_user_limit"
              label={t("fields.daily_user_limit")}
              hint={t("hints.daily_user_limit")}
              error={translateError(errors.daily_user_limit?.message)}
              className="flex-1"
            >
              <Input
                id="daily_user_limit"
                inputMode="numeric"
                aria-invalid={Boolean(errors.daily_user_limit)}
                {...form.register("daily_user_limit")}
              />
            </FormField>
            <FormField
              id="daily_budget_usd"
              label={t("fields.daily_budget_usd")}
              hint={
                capacity !== null
                  ? t("hints.capacity", { count: capacity })
                  : t("hints.daily_budget_usd")
              }
              error={translateError(errors.daily_budget_usd?.message)}
              className="flex-1"
            >
              <Input
                id="daily_budget_usd"
                inputMode="decimal"
                aria-invalid={Boolean(errors.daily_budget_usd)}
                {...form.register("daily_budget_usd")}
              />
            </FormField>
          </div>
        </SectionCard>
      </form>

      <div className="flex flex-col gap-6">
        <SectionCard title={t("service")}>
          <dl className="flex flex-col gap-3 text-body-3">
            <ServiceRow label={t("status")}>
              <StatusBadge tone={settings.available ? "success" : "neutral"}>
                {settings.available ? t("statusOn") : t("statusOff")}
              </StatusBadge>
            </ServiceRow>
            <ServiceRow label={t("apiKey")}>
              <StatusBadge tone={settings.configured ? "success" : "error"}>
                {settings.configured ? t("apiKeyOk") : t("apiKeyMissing")}
              </StatusBadge>
            </ServiceRow>
            <ServiceRow label={t("worker")}>
              <StatusBadge tone={settings.worker_alive ? "success" : "warning"}>
                {settings.worker_alive ? t("workerOk") : t("workerKo")}
              </StatusBadge>
            </ServiceRow>
            {settings.worker_seen_at && (
              <p className="text-label text-secondary">
                {t("workerSeen", { date: formatDateTime(settings.worker_seen_at, locale) })}
              </p>
            )}
            <Separator />
            <ServiceRow label={t("model")}>
              <span className="truncate text-primary" title={settings.model}>
                {settings.model}
              </span>
            </ServiceRow>
            <ServiceRow label={t("fallbackModel")}>
              <span className="truncate text-primary" title={settings.fallback_model}>
                {settings.fallback_model || "—"}
              </span>
            </ServiceRow>
            <ServiceRow label={t("unitCost")}>
              <span className="text-primary">{usd(settings.estimated_cost_usd, 4)}</span>
            </ServiceRow>
          </dl>
        </SectionCard>
        <Button
          type="submit"
          form={formId}
          size="lg"
          className="w-full"
          disabled={update.isPending || !isDirty}
        >
          {update.isPending ? tc("saving") : tc("save")}
        </Button>
      </div>
    </div>
  );
}

function ServiceRow({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="flex items-center justify-between gap-4">
      <dt className="shrink-0 text-secondary">{label}</dt>
      <dd className="min-w-0">{children}</dd>
    </div>
  );
}

function TryOnActivity() {
  const t = useTranslations("settings.tryon");
  const tc = useTranslations("common");
  const stats = useTryOnStats();

  if (stats.isLoading) {
    return (
      <div className="grid grid-cols-4 gap-6">
        {Array.from({ length: 4 }, (_, index) => (
          <Skeleton key={index} className="h-36" />
        ))}
      </div>
    );
  }
  if (stats.isError || !stats.data) {
    return (
      <ErrorState
        title={t("statsError")}
        retryLabel={tc("retry")}
        onRetry={() => stats.refetch()}
      />
    );
  }
  return <TryOnStatsView stats={stats.data} />;
}

function TryOnStatsView({ stats }: { stats: TryOnStats }) {
  const t = useTranslations("settings.tryon");
  const tt = useTranslations("catalog.tryon");
  const locale = useLocale();
  const usd = useUsd();
  const percent = (rate: number) => `${formatNumber(rate * 100, locale, 0)} %`;

  return (
    <div className="flex flex-col gap-6">
      <div className="grid grid-cols-4 gap-6">
        <KpiCard
          label={t("kpi.generations")}
          value={formatNumber(stats.today.generations, locale)}
          icon={Sparkles}
          tone="main"
        />
        <KpiCard
          label={t("kpi.cacheRate")}
          value={percent(stats.today.cache_hit_rate)}
          icon={Gauge}
          tone="success"
        />
        <KpiCard
          label={t("kpi.spentToday")}
          value={usd(stats.spent_today_usd)}
          unit={t("kpi.ofBudget", { budget: usd(stats.daily_budget_usd) })}
          icon={Coins}
        />
        <KpiCard
          label={t("kpi.credits")}
          value={stats.credits ? usd(stats.credits.remaining) : "—"}
          icon={Coins}
          tone={stats.credits && stats.credits.remaining < 2 ? "error" : "highlight"}
        />
      </div>

      <div className="grid grid-cols-3 items-start gap-6">
        <SectionCard title={t("periods")} className="col-span-1">
          <PeriodTable today={stats.today} month={stats.last_30_days} />
          {stats.in_progress > 0 && (
            <p className="text-label text-secondary">
              {t("inProgress", { count: stats.in_progress })}
            </p>
          )}
        </SectionCard>

        <SectionCard title={t("recent")} className="col-span-2">
          {stats.recent.length === 0 ? (
            <p className="flex items-center gap-2 text-body-3 text-secondary">
              <ImageIcon className="size-4" aria-hidden />
              {t("recentEmpty")}
            </p>
          ) : (
            <ul className="grid grid-cols-4 gap-4">
              {stats.recent.map((render) => (
                <li
                  key={render.id}
                  className="flex flex-col overflow-hidden rounded-lg border border-primary bg-surface"
                >
                  <div className="relative aspect-3/4 bg-secondary">
                    {render.image_url && (
                      <Image
                        src={render.image_url}
                        alt={render.items.map((item) => item.name).join(", ")}
                        fill
                        unoptimized
                        sizes="200px"
                        className="object-contain"
                      />
                    )}
                  </div>
                  <div className="flex flex-col gap-1 px-3 py-2">
                    <p className="line-clamp-2 text-label text-primary">
                      {render.items
                        .map((item) => `${item.name} (${tt(`slots.${item.slot}`)})`)
                        .join(" · ")}
                    </p>
                    <p className="text-label text-secondary">
                      {t("renderMeta", {
                        mannequin: render.mannequin,
                        cost: usd(render.cost_usd, 4),
                        hits: render.hit_count,
                      })}
                    </p>
                    {render.completed_at && (
                      <p className="text-label text-tertiary">
                        {formatDateTime(render.completed_at, locale)}
                      </p>
                    )}
                  </div>
                </li>
              ))}
            </ul>
          )}
        </SectionCard>
      </div>
    </div>
  );
}

type PeriodRow =
  "requests" | "generations" | "cacheHits" | "failures" | "users" | "cost" | "latency";

function PeriodTable({ today, month }: { today: TryOnPeriodStats; month: TryOnPeriodStats }) {
  const t = useTranslations("settings.tryon");
  const locale = useLocale();
  const usd = useUsd();
  const rows: { key: PeriodRow; format: (stats: TryOnPeriodStats) => string }[] = [
    { key: "requests", format: (s) => formatNumber(s.requests, locale) },
    { key: "generations", format: (s) => formatNumber(s.generations, locale) },
    { key: "cacheHits", format: (s) => formatNumber(s.cache_hits, locale) },
    { key: "failures", format: (s) => formatNumber(s.failures, locale) },
    { key: "users", format: (s) => formatNumber(s.users, locale) },
    { key: "cost", format: (s) => usd(s.cost_usd) },
    {
      key: "latency",
      format: (s) =>
        s.avg_latency_ms === null
          ? "—"
          : t("seconds", { value: formatNumber(s.avg_latency_ms / 1000, locale, 1) }),
    },
  ];
  return (
    <table className="w-full text-body-3">
      <thead>
        <tr className="text-label text-secondary">
          <th className="pb-2 text-start font-normal">
            <span className="sr-only">{t("metric")}</span>
          </th>
          <th className="pb-2 text-end font-normal">{t("today")}</th>
          <th className="pb-2 text-end font-normal">{t("last30Days")}</th>
        </tr>
      </thead>
      <tbody>
        {rows.map((row) => (
          <tr key={row.key} className="border-t border-primary">
            <th scope="row" className="py-2 text-start font-normal text-secondary">
              {t(`rows.${row.key}`)}
            </th>
            <td className="py-2 text-end text-primary">{row.format(today)}</td>
            <td className="py-2 text-end text-primary">{row.format(month)}</td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}
