"use client";

import { Plus } from "lucide-react";
import { useTranslations } from "next-intl";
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
import { RowActions } from "@/features/catalog/components/reference-kit";
import { errorMessage } from "@/lib/forms";

import { useDeletePromotion, usePromotions } from "../hooks";
import { PERIOD_TABS, type AdminPromotion } from "../types";
import { PeriodLabel, PeriodStatusBadge } from "./promotion-bits";
import { PromotionDialog } from "./promotion-dialog";

/**
 * Promotions produit (Module 12, pas de maquette) : GET /api/admin/promotions.
 * Pendant la période, le prix des produits est remisé et l'ancien prix devient
 * le prix barré (appliqué / restauré par le serveur).
 */
export function PromotionList() {
  const t = useTranslations("promotions.products");
  const tp = useTranslations("promotions");
  const tc = useTranslations("common");
  const table = useTableUrlState({ defaultSort: "-starts_at", filterKeys: ["tab"] });
  const { data, isLoading, isError, refetch } = usePromotions(table.params);
  const [editing, setEditing] = useState<{ id?: number } | null>(null);
  const [toDelete, setToDelete] = useState<AdminPromotion | null>(null);
  const remove = useDeletePromotion();

  const tab = table.filters.tab ?? "all";
  const counts = data?.meta.counts;

  const columns: Column<AdminPromotion>[] = [
    {
      id: "name",
      header: t("columns.name"),
      sortField: "name",
      cell: (row) => (
        <span className="flex flex-col">
          <span className="font-medium text-primary">{row.name}</span>
          {row.description && (
            <span className="line-clamp-1 text-label text-secondary">{row.description}</span>
          )}
        </span>
      ),
      className: "min-w-56",
    },
    {
      id: "discount",
      header: t("columns.discount"),
      sortField: "value",
      cell: (row) => <span className="font-medium text-main">{row.label}</span>,
      className: "whitespace-nowrap",
    },
    {
      id: "products",
      header: t("columns.products"),
      sortField: "products",
      cell: (row) => t("productCount", { count: row.product_count }),
      className: "whitespace-nowrap",
    },
    {
      id: "period",
      header: t("columns.period"),
      sortField: "starts_at",
      cell: (row) => <PeriodLabel start={row.starts_at} end={row.ends_at} />,
    },
    {
      id: "status",
      header: t("columns.status"),
      cell: (row) => (
        <span className="flex flex-col items-start gap-1">
          <PeriodStatusBadge status={row.status} />
          {row.is_applied && <span className="text-label text-success">{t("applied")}</span>}
        </span>
      ),
    },
    {
      id: "actions",
      header: <span className="sr-only">{tc("actions")}</span>,
      cell: (row) => (
        <RowActions
          name={row.name}
          onEdit={() => setEditing({ id: row.id })}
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
            { value: "-starts_at", label: t("sort.newest") },
            { value: "ends_at", label: t("sort.endingSoon") },
            { value: "-value", label: t("sort.biggest") },
            { value: "name", label: t("sort.name") },
          ]}
        />
        <ExportButton path="admin/promotions" params={table.params} label={tc("export")} />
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
        <PromotionDialog
          key={editing.id ?? "new"}
          id={editing.id}
          onClose={() => setEditing(null)}
        />
      )}
      <ConfirmDialog
        open={toDelete !== null}
        onOpenChange={(open) => !open && setToDelete(null)}
        title={t("deleteTitle", { name: toDelete?.name ?? "" })}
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
