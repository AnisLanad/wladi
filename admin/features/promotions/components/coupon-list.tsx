"use client";

import { BarChart3, Plus } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { toast } from "sonner";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { ConfirmDialog } from "@/components/shared/confirm-dialog";
import { CountTabs } from "@/components/shared/count-tabs";
import { ExportButton } from "@/components/shared/export-button";
import { SearchInput } from "@/components/shared/search-input";
import { SortMenu } from "@/components/shared/sort-menu";
import { Button } from "@/components/ui/button";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { RowActions } from "@/features/catalog/components/reference-kit";
import { errorMessage } from "@/lib/forms";
import { formatPrice } from "@/lib/format";

import { useCoupons, useDeleteCoupon } from "../hooks";
import { COUPON_TYPES, PERIOD_TABS, type AdminCoupon } from "../types";
import { CouponDetailDialog } from "./coupon-detail-dialog";
import { CouponDialog } from "./coupon-dialog";
import { PeriodLabel, PeriodStatusBadge, useCouponBenefit } from "./promotion-bits";

const ALL_TYPES = "__all__";

/**
 * Codes promo (Module 12, pas de maquette : style des listes Catalogue / Avis) :
 * GET /api/admin/coupons ; création / édition en dialog, statistiques par code.
 */
export function CouponList() {
  const t = useTranslations("promotions.coupons");
  const tp = useTranslations("promotions");
  const tc = useTranslations("common");
  const locale = useLocale();
  const table = useTableUrlState({ defaultSort: "-created_at", filterKeys: ["tab", "type"] });
  const { data, isLoading, isError, refetch } = useCoupons(table.params);
  const [editing, setEditing] = useState<{ coupon?: AdminCoupon } | null>(null);
  const [statsId, setStatsId] = useState<number | null>(null);
  const [toDelete, setToDelete] = useState<AdminCoupon | null>(null);
  const remove = useDeleteCoupon();
  const benefit = useCouponBenefit();

  const tab = table.filters.tab ?? "all";
  const counts = data?.meta.counts;

  const columns: Column<AdminCoupon>[] = [
    {
      id: "code",
      header: t("columns.code"),
      sortField: "code",
      cell: (row) => (
        <span className="flex flex-col">
          <span className="font-medium tracking-wide text-primary">{row.code}</span>
          <span className="text-label text-secondary">{row.name}</span>
        </span>
      ),
      className: "min-w-44",
    },
    {
      id: "type",
      header: t("columns.type"),
      cell: (row) => t(`types.${row.type}`),
      className: "whitespace-nowrap",
    },
    {
      id: "value",
      header: t("columns.value"),
      sortField: "value",
      cell: (row) => (
        <span className="flex flex-col">
          <span className="font-medium text-primary">{benefit(row)}</span>
          {row.min_order_amount && (
            <span className="text-label text-secondary">
              {t("minOrder", { amount: formatPrice(row.min_order_amount, { locale }) })}
            </span>
          )}
        </span>
      ),
    },
    {
      id: "period",
      header: t("columns.period"),
      sortField: "ends_at",
      cell: (row) => <PeriodLabel start={row.starts_at} end={row.ends_at} />,
    },
    {
      id: "uses",
      header: t("columns.uses"),
      sortField: "uses",
      cell: (row) => (
        <Button
          variant="ghost"
          className="h-auto gap-2 px-1 py-1"
          aria-label={t("openStats", { code: row.code })}
          onClick={() => setStatsId(row.id)}
        >
          <BarChart3 className="size-4 text-main" aria-hidden />
          <span className="flex flex-col items-start">
            <span className="text-primary">
              {row.max_uses ? `${row.uses} / ${row.max_uses}` : row.uses}
            </span>
            <span className="text-label text-secondary">
              {formatPrice(row.discount_total, { locale })}
            </span>
          </span>
        </Button>
      ),
    },
    {
      id: "status",
      header: t("columns.status"),
      cell: (row) => (
        <span className="flex flex-col items-start gap-1">
          <PeriodStatusBadge status={row.status} />
          {row.is_public && <span className="text-label text-main">{t("public")}</span>}
        </span>
      ),
    },
    {
      id: "actions",
      header: <span className="sr-only">{tc("actions")}</span>,
      cell: (row) => (
        <RowActions
          name={row.code}
          onEdit={() => setEditing({ coupon: row })}
          onDelete={() => setToDelete(row)}
        />
      ),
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
            { value: "ends_at", label: t("sort.endingSoon") },
            { value: "-uses", label: t("sort.mostUsed") },
            { value: "code", label: t("sort.code") },
          ]}
        />
        <Select
          value={table.filters.type || ALL_TYPES}
          onValueChange={(value) =>
            table.setFilters({ ...table.filters, type: value === ALL_TYPES ? "" : value })
          }
        >
          <SelectTrigger className="w-48" aria-label={t("typeFilter")}>
            <SelectValue />
          </SelectTrigger>
          <SelectContent>
            <SelectItem value={ALL_TYPES}>{t("allTypes")}</SelectItem>
            {COUPON_TYPES.map((value) => (
              <SelectItem key={value} value={value}>
                {t(`types.${value}`)}
              </SelectItem>
            ))}
          </SelectContent>
        </Select>
        <ExportButton path="admin/coupons" params={table.params} label={tc("export")} />
        <Button className="ms-auto" onClick={() => setEditing({})}>
          {t("add")}
          <Plus data-icon="inline-end" />
        </Button>
      </div>

      <CountTabs
        ariaLabel={tp("tabsLabel")}
        value={tab}
        onChange={(value) =>
          table.setFilters({ ...table.filters, tab: value === "all" ? "" : value })
        }
        tabs={PERIOD_TABS.map((value) => ({
          value,
          label: tp(`tabs.${value}`),
          count: value === "all" ? undefined : counts?.[value],
        }))}
        className="self-start"
      />

      <DataTable
        columns={columns}
        rows={data?.data}
        getRowId={(row) => String(row.id)}
        isLoading={isLoading}
        isError={isError}
        onRetry={() => refetch()}
        sort={table.sort}
        onSortChange={table.setSort}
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
      {editing && (
        <CouponDialog
          key={editing.coupon?.id ?? "new"}
          coupon={editing.coupon}
          onClose={() => setEditing(null)}
        />
      )}
      <CouponDetailDialog id={statsId} onClose={() => setStatsId(null)} />
      <ConfirmDialog
        open={toDelete !== null}
        onOpenChange={(open) => !open && setToDelete(null)}
        title={t("deleteTitle", { code: toDelete?.code ?? "" })}
        description={t("deleteDescription")}
        confirmLabel={remove.isPending ? tc("deleting") : tc("delete")}
        cancelLabel={tc("cancel")}
        destructive
        pending={remove.isPending}
        onConfirm={async () => {
          if (!toDelete) return;
          try {
            await remove.mutateAsync(toDelete.id);
            toast.success(t("deleted"));
          } catch (error) {
            toast.error(errorMessage(error, t("deleteError")));
          }
          setToDelete(null);
        }}
      />
    </div>
  );
}
