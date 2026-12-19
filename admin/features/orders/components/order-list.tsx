"use client";

import { ChevronRight } from "lucide-react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { CountTabs } from "@/components/shared/count-tabs";
import { ExportButton } from "@/components/shared/export-button";
import { SearchInput } from "@/components/shared/search-input";
import { SortMenu } from "@/components/shared/sort-menu";
import { formatDate, formatPrice } from "@/lib/format";

import { useOrders } from "../hooks";
import { ORDER_TABS, type AdminOrderRow } from "../types";
import { ORDER_FILTER_KEYS, OrderFilterSheet } from "./order-filters";
import { OrderStatusBadge } from "./order-status-badge";

/** Cellule « Client » : nom + téléphone (maquettes Orders / Validations). */
export function ClientCell({
  row,
}: {
  row: Pick<AdminOrderRow, "customer_name" | "customer_phone">;
}) {
  return (
    <span className="flex flex-col">
      <span className="font-medium text-primary">{row.customer_name}</span>
      <span className="text-label text-secondary">
        <bdi dir="ltr">{row.customer_phone}</bdi>
      </span>
    </span>
  );
}

/** Liste des commandes (Figma « Orders » 19:29164) : GET /api/admin/orders. */
export function OrderList() {
  const t = useTranslations("orders.list");
  const tp = useTranslations("orders.paymentMethod");
  const tc = useTranslations("common");
  const locale = useLocale();
  const router = useRouter();
  const table = useTableUrlState({
    defaultSort: "-created_at",
    filterKeys: ["tab", ...ORDER_FILTER_KEYS],
  });
  const { data, isLoading, isError, refetch } = useOrders(table.params);
  const [selected, setSelected] = useState<Set<string>>(new Set());

  const tab = table.filters.tab ?? "all";
  const counts = data?.meta.counts;

  const columns: Column<AdminOrderRow>[] = [
    {
      id: "number",
      header: t("columns.number"),
      sortField: "number",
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
      sortField: "customer",
      cell: (row) => <ClientCell row={row} />,
    },
    {
      id: "wilaya",
      header: t("columns.wilaya"),
      sortField: "wilaya",
      cell: (row) => row.wilaya || "—",
    },
    {
      id: "date",
      header: t("columns.date"),
      sortField: "created_at",
      cell: (row) => formatDate(row.created_at, locale),
      className: "whitespace-nowrap",
    },
    { id: "payment", header: t("columns.payment"), cell: (row) => tp(row.payment_method) },
    {
      id: "status",
      header: t("columns.status"),
      sortField: "status",
      cell: (row) => <OrderStatusBadge status={row.status} />,
    },
    {
      id: "total",
      header: t("columns.total"),
      sortField: "total",
      cell: (row) => formatPrice(row.total, { locale, currency: row.currency }),
      className: "whitespace-nowrap font-medium text-highlight",
    },
    {
      id: "open",
      header: <span className="sr-only">{t("columns.open")}</span>,
      cell: () => <ChevronRight className="size-5 text-icon-secondary" aria-hidden />,
    },
  ];

  return (
    <div className="flex flex-col gap-4">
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
            { value: "-created_at", label: t("sort.newest") },
            { value: "created_at", label: t("sort.oldest") },
            { value: "-total", label: t("sort.totalDesc") },
            { value: "total", label: t("sort.totalAsc") },
            { value: "customer", label: t("sort.client") },
            { value: "wilaya", label: t("sort.wilaya") },
          ]}
        />
        <OrderFilterSheet
          filters={table.filters}
          onApply={(filters) => table.setFilters({ ...filters, tab: table.filters.tab ?? "" })}
        />
        <ExportButton path="admin/orders" params={table.params} label={tc("export")} />
      </div>

      <div className="flex flex-wrap items-center justify-between gap-3">
        <CountTabs
          ariaLabel={t("tabsLabel")}
          value={tab}
          onChange={(value) => {
            setSelected(new Set());
            table.setFilters({ ...table.filters, tab: value === "all" ? "" : value });
          }}
          tabs={ORDER_TABS.map((value) => ({
            value,
            label: t(`tabs.${value}`),
            count: value === "all" ? undefined : counts?.[value],
          }))}
        />
        {selected.size > 0 && (
          <span className="text-body-3 text-secondary" role="status">
            {t("selected", { count: selected.size })}
          </span>
        )}
      </div>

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
        onRowClick={(row) => router.push(`/orders/${row.id}`)}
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
