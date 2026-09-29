"use client";

import { ChevronRight } from "lucide-react";
import { useRouter } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { CountTabs } from "@/components/shared/count-tabs";
import { ExportButton } from "@/components/shared/export-button";
import { SearchInput } from "@/components/shared/search-input";
import { SortMenu } from "@/components/shared/sort-menu";
import { StatusBadge, type StatusTone } from "@/components/shared/status-badge";
import { formatDate, formatPrice } from "@/lib/format";

import { useCustomers } from "../hooks";
import { CUSTOMER_TABS, type CustomerRow, type CustomerStatus } from "../types";

const STATUS_TONES: Record<CustomerStatus, StatusTone> = {
  active: "success",
  inactive: "error",
  deleted: "neutral",
};

export function CustomerStatusBadge({ status }: { status: CustomerStatus }) {
  const t = useTranslations("customers.status");
  return <StatusBadge tone={STATUS_TONES[status]}>{t(status)}</StatusBadge>;
}

/** Liste des clients (pas de maquette) : GET /api/admin/users. */
export function CustomerList() {
  const t = useTranslations("customers.list");
  const tc = useTranslations("common");
  const locale = useLocale();
  const router = useRouter();
  const table = useTableUrlState({ defaultSort: "-created_at", filterKeys: ["tab"] });
  const { data, isLoading, isError, refetch } = useCustomers(table.params);
  const tab = table.filters.tab ?? "all";
  const counts = data?.meta.counts;

  const columns: Column<CustomerRow>[] = [
    {
      id: "name",
      header: t("columns.customer"),
      sortField: "name",
      cell: (row) => (
        <span className="flex flex-col">
          <span className="font-medium text-primary">{row.full_name || "—"}</span>
          <span className="text-label text-secondary">{row.email}</span>
        </span>
      ),
    },
    { id: "phone", header: t("columns.phone"), cell: (row) => row.phone || "—" },
    {
      id: "orders_count",
      header: t("columns.orders"),
      sortField: "orders_count",
      cell: (row) => row.orders_count,
    },
    {
      id: "total_spent",
      header: t("columns.totalSpent"),
      sortField: "total_spent",
      cell: (row) => formatPrice(row.total_spent, { locale }),
      className: "whitespace-nowrap font-medium",
    },
    {
      id: "last_order_at",
      header: t("columns.lastOrder"),
      sortField: "last_order_at",
      cell: (row) => (row.last_order_at ? formatDate(row.last_order_at, locale) : "—"),
      className: "whitespace-nowrap",
    },
    {
      id: "created_at",
      header: t("columns.createdAt"),
      sortField: "created_at",
      cell: (row) => formatDate(row.created_at, locale),
      className: "whitespace-nowrap",
    },
    {
      id: "status",
      header: t("columns.status"),
      cell: (row) => <CustomerStatusBadge status={row.status} />,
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
            { value: "-total_spent", label: t("sort.totalSpent") },
            { value: "-orders_count", label: t("sort.orders") },
            { value: "-last_order_at", label: t("sort.lastOrder") },
            { value: "name", label: t("sort.name") },
          ]}
        />
        <ExportButton path="admin/users" params={table.params} label={tc("export")} />
      </div>
      <CountTabs
        ariaLabel={t("tabsLabel")}
        value={tab}
        onChange={(value) => table.setFilters({ tab: value === "all" ? "" : value })}
        tabs={CUSTOMER_TABS.map((value) => ({
          value,
          label: t(`tabs.${value}`),
          count: value === "all" ? undefined : counts?.[value],
        }))}
        className="self-start"
      />
      <DataTable
        columns={columns}
        rows={data?.data}
        getRowId={(row) => row.id}
        isLoading={isLoading}
        isError={isError}
        onRetry={() => refetch()}
        sort={table.sort}
        onSortChange={table.setSort}
        onRowClick={(row) => router.push(`/customers/${row.id}`)}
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
