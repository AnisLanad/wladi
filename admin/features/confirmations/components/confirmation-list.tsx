"use client";

import { ChevronRight, Phone, TrendingUp } from "lucide-react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { toast } from "sonner";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { CountTabs } from "@/components/shared/count-tabs";
import { ExportButton } from "@/components/shared/export-button";
import { KpiCard } from "@/components/shared/kpi-card";
import { SearchInput } from "@/components/shared/search-input";
import { SortMenu } from "@/components/shared/sort-menu";
import { Button } from "@/components/ui/button";
import { ORDER_FILTER_KEYS, OrderFilterSheet } from "@/features/orders/components/order-filters";
import { formatDateTime, formatNumber, formatPrice } from "@/lib/format";
import { errorMessage } from "@/lib/forms";

import { useConfirmations, useNextConfirmation } from "../hooks";
import { CONFIRMATION_TABS, type ConfirmationRow } from "../types";
import { ConfirmationStatusBadge } from "./confirmation-status-badge";

/** Confirmations (Figma 29:9997) : KPI, file d'appels, GET /api/admin/confirmations. */
export function ConfirmationList() {
  const t = useTranslations("confirmations");
  const tc = useTranslations("common");
  const locale = useLocale();
  const router = useRouter();
  const table = useTableUrlState({
    defaultSort: "",
    filterKeys: ["tab", ...ORDER_FILTER_KEYS],
  });
  const { data, isLoading, isError, refetch } = useConfirmations(table.params);
  const next = useNextConfirmation();
  const [selected, setSelected] = useState<Set<string>>(new Set());

  const tab = table.filters.tab ?? "all";
  const counts = data?.meta.counts;

  const launchQueue = async () => {
    try {
      const result = await next.mutateAsync([]);
      if (!result.order) {
        toast.info(t("queueEmpty"));
        return;
      }
      router.push(`/confirmations/${result.order.id}?queue=1`);
    } catch (error) {
      toast.error(errorMessage(error, t("queueError")));
    }
  };

  const kpis = [
    { key: "waiting", tone: "warning" },
    { key: "confirmed", tone: "success" },
    { key: "cancelled", tone: "error" },
    { key: "reminders", tone: "main" },
  ] as const;

  const columns: Column<ConfirmationRow>[] = [
    {
      id: "number",
      header: t("columns.number"),
      sortField: "number",
      cell: (row) => (
        <Link
          href={`/confirmations/${row.id}`}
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
      sortField: "customer",
      cell: (row) => <span className="text-primary">{row.customer_name}</span>,
    },
    {
      id: "phone",
      header: t("columns.phone"),
      cell: (row) => (
        <a
          href={`tel:${row.customer_phone}`}
          className="font-medium whitespace-nowrap text-main hover:underline"
          onClick={(event) => event.stopPropagation()}
        >
          <bdi dir="ltr">{row.customer_phone}</bdi>
        </a>
      ),
    },
    {
      id: "wilaya",
      header: t("columns.wilaya"),
      sortField: "wilaya",
      cell: (row) => <span className="text-secondary">{row.wilaya || "—"}</span>,
    },
    {
      id: "total",
      header: t("columns.total"),
      sortField: "total",
      cell: (row) => formatPrice(row.total, { locale, currency: row.currency }),
      className: "whitespace-nowrap font-medium",
    },
    {
      id: "status",
      header: t("columns.status"),
      cell: (row) => (
        <span className="flex flex-col gap-1">
          <ConfirmationStatusBadge status={row.confirmation_status} />
          {row.confirmation_status === "reminder" && row.next_callback_at && (
            <span className="text-label whitespace-nowrap text-secondary">
              {formatDateTime(row.next_callback_at, locale)}
            </span>
          )}
          {row.confirmation_attempts > 0 && row.confirmation_status !== "confirmed" && (
            <span className="text-label text-secondary">
              {t("attempts", { count: row.confirmation_attempts })}
            </span>
          )}
        </span>
      ),
    },
    {
      id: "action",
      header: t("columns.action"),
      cell: (row) =>
        row.status === "received" ? (
          <Button
            size="sm"
            className="w-24 bg-button-success-bg text-button-success-text hover:bg-button-success-bg-hover"
            onClick={(event) => {
              event.stopPropagation();
              router.push(`/confirmations/${row.id}`);
            }}
            title={row.locked_by ? t("lockedBy", { user: row.locked_by }) : undefined}
          >
            <Phone data-icon="inline-start" />
            {t("callAction")}
          </Button>
        ) : (
          <ChevronRight className="size-5 text-icon-secondary" aria-hidden />
        ),
    },
  ];

  return (
    <div className="flex flex-col gap-6">
      <div className="grid grid-cols-4 gap-6">
        {kpis.map((kpi) => (
          <KpiCard
            key={kpi.key}
            label={t(`kpi.${kpi.key}`)}
            value={counts ? formatNumber(counts[kpi.key] ?? 0, locale) : "—"}
            tone={kpi.tone}
            icon={TrendingUp}
          />
        ))}
      </div>

      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-wrap items-center gap-3">
          <SearchInput
            value={table.q}
            onChange={table.setQuery}
            placeholder={t("searchPlaceholder")}
            clearLabel={tc("clear")}
          />
          <SortMenu
            label={tc("sort")}
            value={table.sort}
            onChange={table.setSort}
            options={[
              { value: "", label: t("sort.queue") },
              { value: "-created_at", label: t("sort.newest") },
              { value: "-total", label: t("sort.totalDesc") },
              { value: "next_callback_at", label: t("sort.callback") },
              { value: "wilaya", label: t("sort.wilaya") },
            ]}
          />
          <OrderFilterSheet
            filters={table.filters}
            onApply={(filters) => table.setFilters({ ...filters, tab: table.filters.tab ?? "" })}
          />
          <ExportButton path="admin/confirmations" params={table.params} label={tc("export")} />
        </div>
        <Button size="lg" className="w-72" onClick={launchQueue} disabled={next.isPending}>
          {t("launchQueue")}
          <ChevronRight data-icon="inline-end" />
        </Button>
      </div>

      <div className="flex flex-wrap items-center justify-between gap-3 rounded-full border border-primary bg-surface p-1 pe-4">
        <CountTabs
          ariaLabel={t("tabsLabel")}
          value={tab}
          onChange={(value) => {
            setSelected(new Set());
            table.setFilters({ ...table.filters, tab: value === "all" ? "" : value });
          }}
          tabs={CONFIRMATION_TABS.map((value) => ({
            value,
            label: t(`tabs.${value}`),
            count: value === "all" ? undefined : counts?.[value],
          }))}
          className="border-0 p-0"
        />
        <span className="text-body-3 text-success" role="status">
          {t("treatedSession", { count: data?.meta.treated_session ?? 0 })}
        </span>
      </div>

      {Boolean(data?.meta.reminders_due) && (
        <p className="rounded-lg border border-main bg-alert-info-bg px-5 py-3 text-body-3 text-alert-info-text">
          {t("remindersDue", { count: data?.meta.reminders_due ?? 0 })}
        </p>
      )}

      <DataTable
        columns={columns}
        rows={data?.data}
        getRowId={(row) => row.id}
        isLoading={isLoading}
        isError={isError}
        onRetry={() => refetch()}
        sort={table.sort}
        onSortChange={table.setSort}
        selectedIds={selected}
        onSelectionChange={setSelected}
        onRowClick={(row) =>
          router.push(row.status === "received" ? `/confirmations/${row.id}` : `/orders/${row.id}`)
        }
        emptyTitle={t("empty")}
        pagination={
          data
            ? {
                page: table.page,
                limit: table.limit,
                total: data.meta.total,
                onPageChange: table.setPage,
              }
            : undefined
        }
      />
    </div>
  );
}
