"use client";

import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";

import { SectionCard } from "@/components/shared/section-card";
import { ErrorState } from "@/components/shared/states";
import { Skeleton } from "@/components/ui/skeleton";
import { formatDate, formatNumber, formatPrice } from "@/lib/format";
import { cn } from "@/lib/utils";

import { useStats } from "../hooks";

type Series = "revenue" | "transactions";

const GRID_LINES = 4;

/** Arrondit le maximum de l'axe à une valeur « ronde » (1, 2, 5 × 10^n). */
export function niceMax(value: number): number {
  if (value <= 0) return GRID_LINES;
  const power = 10 ** Math.floor(Math.log10(value));
  const step = [1, 2, 2.5, 5, 10].find((s) => s * power >= value) ?? 10;
  return step * power;
}

/**
 * Graphique « CA par jour » (hors maquette) : barres d'une seule série, infobulle au
 * survol / focus, tableau équivalent pour les lecteurs d'écran. GET /api/admin/stats.
 */
export function RevenueChart({ range }: { range: { from: string; to: string } | undefined }) {
  const t = useTranslations("dashboard.chart");
  const tc = useTranslations("common");
  const locale = useLocale();
  const { data, isLoading, isError, refetch } = useStats(range);
  const [series, setSeries] = useState<Series>("revenue");
  const [hovered, setHovered] = useState<number | null>(null);

  const days = data?.revenue_by_day ?? [];
  const values = days.map((day) => Number(day[series]));
  const max = niceMax(Math.max(0, ...values));
  const currency = data?.currency ?? "DZD";
  const labelEvery = Math.max(1, Math.ceil(days.length / 10));
  const active = hovered !== null ? days[hovered] : undefined;
  const total = values.reduce((sum, value) => sum + value, 0);

  return (
    <SectionCard
      title={t("title")}
      description={
        data
          ? t("total", { amount: formatPrice(total, { locale, currency }) })
          : undefined
      }
      action={
        <div
          role="radiogroup"
          aria-label={t("seriesLabel")}
          className="flex items-center gap-1 rounded-full border border-primary p-1"
        >
          {(["revenue", "transactions"] as const).map((key) => (
            <button
              key={key}
              type="button"
              role="radio"
              aria-checked={series === key}
              onClick={() => setSeries(key)}
              className={cn(
                "rounded-full px-3 py-1 text-label transition-colors",
                series === key ? "bg-main text-inverse" : "text-secondary hover:text-primary",
              )}
            >
              {t(key)}
            </button>
          ))}
        </div>
      }
    >
      {isLoading ? (
        <Skeleton className="h-56 w-full" />
      ) : isError ? (
        <ErrorState title={tc("loadError")} retryLabel={tc("retry")} onRetry={() => refetch()} />
      ) : (
        <div className="flex flex-col gap-2">
          <div className="relative flex h-56 gap-3">
            {/* Axe Y : graduations discrètes. */}
            <div className="flex w-16 shrink-0 flex-col justify-between text-right text-label text-tertiary">
              {Array.from({ length: GRID_LINES + 1 }, (_, i) => (
                <span key={i} className="-translate-y-1/2 first:translate-y-0 last:translate-y-0">
                  {formatNumber((max * (GRID_LINES - i)) / GRID_LINES, locale, max < 10 ? 1 : 0)}
                </span>
              ))}
            </div>
            <div className="relative flex-1" onMouseLeave={() => setHovered(null)}>
              {Array.from({ length: GRID_LINES + 1 }, (_, i) => (
                <div
                  key={i}
                  aria-hidden
                  className={cn(
                    "absolute inset-x-0 border-t",
                    i === GRID_LINES ? "border-strong" : "border-secondary",
                  )}
                  style={{ top: `${(i / GRID_LINES) * 100}%` }}
                />
              ))}
              <div
                aria-hidden
                className={cn(
                  "absolute inset-0 flex items-end",
                  days.length > 90 ? "gap-px" : "gap-0.5",
                )}
              >
                {days.map((day, index) => (
                  <div
                    key={day.date}
                    data-testid="chart-bar"
                    className="flex h-full flex-1 items-end justify-center"
                    onMouseEnter={() => setHovered(index)}
                  >
                    <div
                      className={cn(
                        "w-full max-w-6 rounded-t-sm bg-main transition-opacity",
                        hovered !== null && hovered !== index && "opacity-40",
                      )}
                      style={{ height: `${(values[index]! / max) * 100}%` }}
                    />
                  </div>
                ))}
              </div>
              {active && hovered !== null && (
                <div
                  role="tooltip"
                  className="pointer-events-none absolute top-2 z-10 flex -translate-x-1/2 flex-col gap-0.5 rounded-md border border-primary bg-surface px-3 py-2 text-label shadow-md"
                  style={{
                    left: `${Math.min(88, Math.max(12, ((hovered + 0.5) / days.length) * 100))}%`,
                  }}
                >
                  <span className="text-secondary">{formatDate(active.date, locale)}</span>
                  <span className="text-body-3 font-medium text-primary">
                    {formatPrice(active[series], { locale, currency })}
                  </span>
                  <span className="text-secondary">{t("orders", { count: active.orders })}</span>
                </div>
              )}
            </div>
          </div>
          <div aria-hidden className="ml-19 flex gap-0.5 text-label text-tertiary">
            {days.map((day, index) => (
              <span key={day.date} className="flex-1 truncate text-center">
                {index % labelEvery === 0 ? day.date.slice(8, 10) + "/" + day.date.slice(5, 7) : ""}
              </span>
            ))}
          </div>
          <table className="sr-only">
            <caption>{t("title")}</caption>
            <thead>
              <tr>
                <th scope="col">{t("date")}</th>
                <th scope="col">{t(series)}</th>
                <th scope="col">{t("ordersColumn")}</th>
              </tr>
            </thead>
            <tbody>
              {days.map((day) => (
                <tr key={day.date}>
                  <td>{formatDate(day.date, locale)}</td>
                  <td>{formatPrice(day[series], { locale, currency })}</td>
                  <td>{day.orders}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </SectionCard>
  );
}
