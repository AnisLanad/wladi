"use client";

import {
  Archive,
  ChevronRight,
  CircleCheck,
  FileText,
  PhoneCall,
  Tag,
  TrendingUp,
  TriangleAlert,
  type LucideIcon,
} from "lucide-react";
import Link from "next/link";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";
import { useCallback, useMemo } from "react";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { KpiCard } from "@/components/shared/kpi-card";
import { SectionCard } from "@/components/shared/section-card";
import { ErrorState } from "@/components/shared/states";
import { Skeleton } from "@/components/ui/skeleton";
import { ClientCell } from "@/features/orders/components/order-list";
import { OrderStatusBadge } from "@/features/orders/components/order-status-badge";
import { formatAmount, formatNumber, formatPrice } from "@/lib/format";
import { cn } from "@/lib/utils";

import { useDashboard } from "../hooks";
import { PERIODS, type DashboardData, type DashboardQuery, type PeriodKey } from "../types";
import { PeriodSelector } from "./period-selector";
import { RevenueChart } from "./revenue-chart";

type RecentOrder = DashboardData["recent_orders"][number];

const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;

/** Période lue dans l'URL (`?period=week|month|custom&from=&to=`), partageable. */
export function parseDashboardQuery(params: URLSearchParams): DashboardQuery {
  const period = params.get("period") as PeriodKey | null;
  const from = params.get("from") ?? "";
  const to = params.get("to") ?? "";
  if (period === "custom" && DATE_RE.test(from) && DATE_RE.test(to) && from <= to) {
    return { period, from, to };
  }
  return { period: period && PERIODS.includes(period) && period !== "custom" ? period : "week" };
}

function useDashboardQuery() {
  const router = useRouter();
  const pathname = usePathname();
  const searchParams = useSearchParams();
  const query = useMemo(
    () => parseDashboardQuery(new URLSearchParams(searchParams.toString())),
    [searchParams],
  );
  const setQuery = useCallback(
    (next: DashboardQuery) => {
      const params = new URLSearchParams();
      if (next.period !== "week") params.set("period", next.period);
      if (next.period === "custom" && next.from && next.to) {
        params.set("from", next.from);
        params.set("to", next.to);
      }
      const search = params.toString();
      router.replace(search ? `${pathname}?${search}` : pathname, { scroll: false });
    },
    [router, pathname],
  );
  return [query, setQuery] as const;
}

/** Page Dashboard « Overview » (Figma 19:28700) : KPIs, commandes récentes, alertes. */
export function DashboardOverview() {
  const t = useTranslations("dashboard");
  const tc = useTranslations("common");
  const locale = useLocale();
  const [query, setQuery] = useDashboardQuery();
  const { data, isLoading, isError, refetch } = useDashboard(query);

  const comparison = t(`comparison.${query.period}`);
  const kpis = data?.kpis;
  const currency = data?.currency ?? "DZD";

  return (
    <div className="flex flex-col gap-6">
      <PeriodSelector key={JSON.stringify(query)} value={query} onChange={setQuery} />

      {isError && !data ? (
        <ErrorState title={tc("loadError")} retryLabel={tc("retry")} onRetry={() => refetch()} />
      ) : (
        <>
          <div className="grid grid-cols-4 gap-6">
            {isLoading || !kpis ? (
              Array.from({ length: 4 }, (_, i) => <Skeleton key={i} className="h-40 rounded-lg" />)
            ) : (
              <>
                <KpiCard
                  highlighted
                  icon={Tag}
                  label={t("kpis.revenue")}
                  value={formatAmount(kpis.revenue.value, locale)}
                  unit={currency}
                  delta={kpis.revenue.delta ?? undefined}
                  deltaLabel={comparison}
                />
                <KpiCard
                  label={t("kpis.ordersToday")}
                  value={formatNumber(kpis.orders_today.value, locale)}
                  delta={kpis.orders_today.delta ?? undefined}
                  deltaLabel={t("comparison.yesterday")}
                />
                <KpiCard
                  label={t("kpis.confirmationRate")}
                  value={formatNumber(kpis.confirmation_rate.value, locale, 1)}
                  unit="%"
                  delta={
                    kpis.confirmation_rate.received || kpis.confirmation_rate.previous
                      ? (kpis.confirmation_rate.delta ?? undefined)
                      : undefined
                  }
                  deltaUnit={t("points")}
                  deltaLabel={comparison}
                />
                <KpiCard
                  icon={TrendingUp}
                  label={t("kpis.totalTransactions")}
                  value={formatAmount(kpis.total_transactions.value, locale)}
                  unit={currency}
                  delta={kpis.total_transactions.delta ?? undefined}
                  deltaLabel={comparison}
                />
              </>
            )}
          </div>

          <div className="grid grid-cols-[minmax(0,1fr)_22rem] items-start gap-6">
            <RecentOrders orders={data?.recent_orders} isLoading={isLoading} />
            <PendingAlerts alerts={data?.pending_alerts} isLoading={isLoading} />
          </div>

          <RevenueChart range={data ? { from: data.period.from, to: data.period.to } : undefined} />
        </>
      )}
    </div>
  );
}

function RecentOrders({
  orders,
  isLoading,
}: {
  orders: RecentOrder[] | undefined;
  isLoading: boolean;
}) {
  const t = useTranslations("dashboard.recentOrders");
  const locale = useLocale();
  const router = useRouter();

  // Carte étroite (6 colonnes de la maquette) : marges de cellule resserrées.
  const columns: Column<RecentOrder>[] = (
    [
      {
        id: "number",
        header: t("columns.number"),
        cell: (row) => (
          <Link
            href={`/orders/${row.id}`}
            className="text-main hover:underline"
            onClick={(event) => event.stopPropagation()}
          >
            <bdi dir="ltr">#{row.number}</bdi>
          </Link>
        ),
        className: "whitespace-nowrap",
      },
      {
        id: "client",
        header: t("columns.client"),
        cell: (row) => <ClientCell row={row} />,
        className: "whitespace-normal",
      },
      { id: "wilaya", header: t("columns.wilaya"), cell: (row) => row.wilaya || "—" },
      {
        id: "status",
        header: t("columns.status"),
        cell: (row) => <OrderStatusBadge status={row.status} />,
      },
      {
        id: "total",
        header: t("columns.total"),
        cell: (row) => formatPrice(row.total, { locale, currency: row.currency }),
        className: "whitespace-nowrap font-medium text-highlight",
      },
      {
        id: "delivery",
        header: t("columns.delivery"),
        cell: (row) =>
          row.delivery_mode ? t(`mode.${row.delivery_mode}`) : row.delivery_mode_label || "—",
        className: "whitespace-normal",
      },
    ] satisfies Column<RecentOrder>[]
  ).map((column) => ({
    ...column,
    className: cn("px-3", column.className),
    headerClassName: "px-3",
  }));

  return (
    <SectionCard
      title={t("title")}
      action={
        <Link href="/orders" className="text-body-3 text-main underline underline-offset-4">
          {t("viewAll")}
        </Link>
      }
      bodyClassName="p-0 pt-5"
    >
      <DataTable
        columns={columns}
        rows={orders}
        getRowId={(row) => row.id}
        isLoading={isLoading}
        skeletonRows={6}
        onRowClick={(row) => router.push(`/orders/${row.id}`)}
        emptyTitle={t("empty")}
        className="rounded-none rounded-b-lg border-x-0 border-b-0"
        tableClassName="min-w-0"
      />
    </SectionCard>
  );
}

type AlertRow = {
  key: string;
  href: string;
  icon: LucideIcon;
  iconClassName: string;
  title: string;
  description: string;
};

function PendingAlerts({
  alerts,
  isLoading,
}: {
  alerts: DashboardData["pending_alerts"] | undefined;
  isLoading: boolean;
}) {
  const t = useTranslations("dashboard.alerts");

  const rows: AlertRow[] = [];
  if (alerts) {
    const { orders_to_confirm: toConfirm, receipts_pending: receipts } = alerts;
    if (toConfirm.count > 0) {
      const overdue = toConfirm.overdue > 0;
      rows.push({
        key: "confirm",
        href: "/confirmations?tab=waiting",
        icon: PhoneCall,
        iconClassName: "text-icon-success",
        title: t("toConfirm.title", { count: overdue ? toConfirm.overdue : toConfirm.count }),
        description: overdue
          ? t("toConfirm.overdue")
          : t("toConfirm.onTime", { hours: toConfirm.deadline_hours }),
      });
    }
    if (receipts.count > 0) {
      rows.push({
        key: "receipts",
        href: "/validations?tab=to_confirm",
        icon: FileText,
        iconClassName: "text-icon-warning",
        title: t("receipts.title", { count: receipts.count }),
        description:
          receipts.overdue > 0
            ? t("receipts.overdue", { count: receipts.overdue })
            : t("receipts.description"),
      });
    }
    const outOfStock = alerts.products_out_of_stock;
    if (outOfStock.count > 0) {
      const names = outOfStock.products.map((p) => p.name);
      const more = outOfStock.count - names.length;
      rows.push({
        key: "stock",
        href: "/catalogue?stock_status=out_of_stock",
        icon: Archive,
        iconClassName: "text-icon-primary",
        title: t("outOfStock.title", { count: outOfStock.count }),
        description:
          names.join(", ") + (more > 0 ? ` ${t("outOfStock.more", { count: more })}` : ""),
      });
    }
    const lowStock = alerts.products_low_stock;
    if (lowStock.count > 0) {
      rows.push({
        key: "low-stock",
        href: "/catalogue?sort=stock",
        icon: TriangleAlert,
        iconClassName: "text-icon-warning",
        title: t("lowStock.title", { count: lowStock.count }),
        description: t("lowStock.description", { threshold: lowStock.threshold }),
      });
    }
  }

  return (
    <SectionCard title={t("title")} bodyClassName="p-0 pt-5 gap-0">
      {isLoading ? (
        <div className="flex flex-col gap-3 p-6 pt-0">
          {Array.from({ length: 3 }, (_, i) => (
            <Skeleton key={i} className="h-16" />
          ))}
        </div>
      ) : rows.length === 0 ? (
        <p className="flex items-center gap-3 border-t border-primary px-6 py-6 text-body-3 text-secondary">
          <CircleCheck className="size-5 text-icon-success" aria-hidden />
          {t("none")}
        </p>
      ) : (
        <ul>
          {rows.map((row) => {
            const Icon = row.icon;
            return (
              <li key={row.key} className="border-t border-primary">
                <Link
                  href={row.href}
                  className="flex items-center gap-4 px-6 py-5 transition-colors hover:bg-secondary"
                >
                  <Icon className={cn("size-6 shrink-0", row.iconClassName)} aria-hidden />
                  <span className="flex min-w-0 flex-1 flex-col gap-1">
                    <span className="text-body-2 font-medium text-primary">{row.title}</span>
                    <span className="truncate text-body-3 text-secondary">{row.description}</span>
                  </span>
                  <ChevronRight className="size-5 shrink-0 text-icon-primary" aria-hidden />
                </Link>
              </li>
            );
          })}
        </ul>
      )}
    </SectionCard>
  );
}
