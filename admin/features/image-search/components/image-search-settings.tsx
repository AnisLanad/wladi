"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { Camera, Coins, RefreshCw, ScanSearch, Target } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
import { useId, useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";

import { ConfirmDialog } from "@/components/shared/confirm-dialog";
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
import { cn } from "@/lib/utils";

import {
  useImageSearchSettings,
  useImageSearchStats,
  useReindexImageSearch,
  useUpdateImageSearchSettings,
} from "../hooks";
import {
  imageSearchSettingsSchema,
  type ImageSearchSettingsInput,
  type ImageSearchSettingsValues,
} from "../schemas";
import type {
  ImageSearchIndexStatus,
  ImageSearchPeriodStats,
  ImageSearchSettings,
  ImageSearchStats,
} from "../types";

function toFormValues(settings: ImageSearchSettings): ImageSearchSettingsInput {
  return {
    enabled: settings.enabled,
    daily_user_limit: String(settings.daily_user_limit),
    daily_search_limit: String(settings.daily_search_limit),
  };
}

/** Paramètres › Recherche par image (Module 16) : activation, limites, index et activité. */
export function ImageSearchSettingsPanel() {
  const t = useTranslations("settings.imageSearch");
  const tc = useTranslations("common");
  const settings = useImageSearchSettings();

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
      <ImageSearchSettingsEditor settings={settings.data} />
      <ImageSearchActivity />
    </div>
  );
}

function useUsd() {
  const t = useTranslations("settings.imageSearch");
  const locale = useLocale();
  return (value: number | string, digits = 2) =>
    t("usd", { amount: formatNumber(Number(value), locale, digits) });
}

function ImageSearchSettingsEditor({ settings }: { settings: ImageSearchSettings }) {
  const t = useTranslations("settings.imageSearch");
  const tc = useTranslations("common");
  const locale = useLocale();
  const usd = useUsd();
  const formId = useId();
  const update = useUpdateImageSearchSettings();
  const translateError = useFieldErrorMessage();

  const form = useForm<ImageSearchSettingsInput, unknown, ImageSearchSettingsValues>({
    resolver: zodResolver(imageSearchSettingsSchema),
    defaultValues: toFormValues(settings),
  });
  const { errors, isDirty } = form.formState;
  const dailyLimit = Number(form.watch("daily_search_limit"));
  const unitCost = Number(settings.estimated_cost_usd);
  const maxCost =
    Number.isFinite(dailyLimit) && dailyLimit > 0 && unitCost > 0 ? dailyLimit * unitCost : null;
  const [model, fallback] = settings.models;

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
          {settings.configured && settings.enabled && !settings.available && (
            <p
              role="status"
              className="rounded-md border border-alert-warning-border bg-alert-warning-bg px-4 py-3 text-body-3 text-alert-warning-text"
            >
              {t("indexing")}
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
              id="daily_search_limit"
              label={t("fields.daily_search_limit")}
              hint={
                maxCost !== null
                  ? t("hints.maxCost", { cost: usd(maxCost) })
                  : t("hints.daily_search_limit")
              }
              error={translateError(errors.daily_search_limit?.message)}
              className="flex-1"
            >
              <Input
                id="daily_search_limit"
                inputMode="numeric"
                aria-invalid={Boolean(errors.daily_search_limit)}
                {...form.register("daily_search_limit")}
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
            <ServiceRow label={t("searchesToday")}>
              <span className="text-primary">
                {t("ofLimit", {
                  count: formatNumber(settings.searches_today, locale),
                  limit: formatNumber(settings.daily_search_limit, locale),
                })}
              </span>
            </ServiceRow>
            <Separator />
            <ServiceRow label={t("model")}>
              <span className="block truncate text-primary" title={model}>
                {model ?? "—"}
              </span>
            </ServiceRow>
            <ServiceRow label={t("fallbackModel")}>
              <span className="block truncate text-primary" title={fallback}>
                {fallback ?? "—"}
              </span>
            </ServiceRow>
            <ServiceRow label={t("indexedAt")}>
              <span className="text-primary">
                {settings.indexed_at ? formatDateTime(settings.indexed_at, locale) : "—"}
              </span>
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

function ImageSearchActivity() {
  const t = useTranslations("settings.imageSearch");
  const tc = useTranslations("common");
  const stats = useImageSearchStats();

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
  return <ImageSearchStatsView stats={stats.data} />;
}

function ImageSearchStatsView({ stats }: { stats: ImageSearchStats }) {
  const t = useTranslations("settings.imageSearch");
  const locale = useLocale();
  const usd = useUsd();
  const today = stats.today;
  const answered = today.searches - today.failed;
  const matchRate =
    answered > 0 ? (answered - today.no_match - today.approximate) / answered : null;

  return (
    <div className="flex flex-col gap-6">
      <div className="grid grid-cols-4 gap-6">
        <KpiCard
          label={t("kpi.searches")}
          value={formatNumber(today.searches, locale)}
          icon={Camera}
          tone="main"
        />
        <KpiCard
          label={t("kpi.matchRate")}
          value={matchRate === null ? "—" : `${formatNumber(matchRate * 100, locale, 0)} %`}
          icon={Target}
          tone="success"
        />
        <KpiCard
          label={t("kpi.costToday")}
          value={usd(today.cost_usd + today.index_cost_usd, 4)}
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
        </SectionCard>
        <IndexCard index={stats.index} />
      </div>
    </div>
  );
}

function IndexCard({ index }: { index: ImageSearchIndexStatus[] }) {
  const t = useTranslations("settings.imageSearch");
  const tc = useTranslations("common");
  const reindex = useReindexImageSearch();
  const [confirmAll, setConfirmAll] = useState(false);
  const failed = index.reduce((sum, row) => sum + row.failed, 0);

  async function run(failedOnly: boolean) {
    try {
      const result = await reindex.mutateAsync(failedOnly);
      toast.success(
        failedOnly
          ? t("index.retried", { count: result.reset })
          : t("index.queued", { count: result.reset }),
      );
      setConfirmAll(false);
    } catch (error) {
      toast.error(errorMessage(error, t("index.error")));
    }
  }

  return (
    <SectionCard
      title={t("index.title")}
      description={t("index.description")}
      className="col-span-2"
    >
      {index.length === 0 ? (
        <p className="flex items-center gap-2 text-body-3 text-secondary">
          <ScanSearch className="size-4" aria-hidden />
          {t("index.empty")}
        </p>
      ) : (
        <ul className="flex flex-col gap-5">
          {index.map((row) => (
            <IndexRow key={row.model} row={row} />
          ))}
        </ul>
      )}
      <div className="flex justify-end gap-3 border-t border-primary pt-4">
        <Button
          type="button"
          variant="outline"
          disabled={reindex.isPending || failed === 0}
          onClick={() => void run(true)}
        >
          <RefreshCw className="size-4" aria-hidden />
          {t("index.retryFailed", { count: failed })}
        </Button>
        <ConfirmDialog
          open={confirmAll}
          onOpenChange={setConfirmAll}
          trigger={
            <Button type="button" variant="outline" disabled={reindex.isPending}>
              <ScanSearch className="size-4" aria-hidden />
              {t("index.reindexAll")}
            </Button>
          }
          title={t("index.confirmTitle")}
          description={t("index.confirmDescription")}
          confirmLabel={t("index.reindexAll")}
          cancelLabel={tc("cancel")}
          pending={reindex.isPending}
          onConfirm={() => void run(false)}
        />
      </div>
    </SectionCard>
  );
}

function IndexRow({ row }: { row: ImageSearchIndexStatus }) {
  const t = useTranslations("settings.imageSearch");
  const locale = useLocale();
  const percent = row.total > 0 ? Math.floor((row.indexed / row.total) * 100) : 0;
  const complete = row.total > 0 && row.indexed === row.total;
  return (
    <li className="flex flex-col gap-2">
      <div className="flex items-center justify-between gap-4 text-body-3">
        <span className="block truncate text-primary" title={row.model}>
          {row.model}
        </span>
        <span className="shrink-0 font-medium text-primary">{percent} %</span>
      </div>
      <div
        role="progressbar"
        aria-label={t("index.progress", { model: row.model })}
        aria-valuemin={0}
        aria-valuemax={100}
        aria-valuenow={percent}
        className="h-1.5 overflow-hidden rounded-full bg-tertiary"
      >
        <div
          className={cn(
            "h-full rounded-full transition-all",
            complete ? "bg-alert-success-border" : "bg-main",
          )}
          style={{ width: `${percent}%` }}
        />
      </div>
      <p className="text-label text-secondary">
        {t("index.counts", {
          indexed: formatNumber(row.indexed, locale),
          total: formatNumber(row.total, locale),
          pending: formatNumber(row.pending, locale),
          failed: formatNumber(row.failed, locale),
        })}
      </p>
    </li>
  );
}

type PeriodRow =
  | "searches"
  | "paid"
  | "cacheHits"
  | "approximate"
  | "noMatch"
  | "failed"
  | "users"
  | "cost"
  | "indexCost"
  | "latency";

function PeriodTable({
  today,
  month,
}: {
  today: ImageSearchPeriodStats;
  month: ImageSearchPeriodStats;
}) {
  const t = useTranslations("settings.imageSearch");
  const locale = useLocale();
  const usd = useUsd();
  const count = (value: number) => formatNumber(value, locale);
  const rows: { key: PeriodRow; format: (stats: ImageSearchPeriodStats) => string }[] = [
    { key: "searches", format: (s) => count(s.searches) },
    { key: "paid", format: (s) => count(s.paid) },
    { key: "cacheHits", format: (s) => count(s.cache_hits) },
    { key: "approximate", format: (s) => count(s.approximate) },
    { key: "noMatch", format: (s) => count(s.no_match) },
    { key: "failed", format: (s) => count(s.failed) },
    { key: "users", format: (s) => count(s.users) },
    { key: "cost", format: (s) => usd(s.cost_usd, 4) },
    { key: "indexCost", format: (s) => usd(s.index_cost_usd, 4) },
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
