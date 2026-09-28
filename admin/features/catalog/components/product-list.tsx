"use client";

import { Archive, Plus, SquarePen, Trash2, Upload, X } from "lucide-react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { toast } from "sonner";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { ConfirmDialog } from "@/components/shared/confirm-dialog";
import { CountTabs } from "@/components/shared/count-tabs";
import { ExportButton } from "@/components/shared/export-button";
import { FilterSheet } from "@/components/shared/filter-sheet";
import { SearchInput } from "@/components/shared/search-input";
import { SortMenu } from "@/components/shared/sort-menu";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { formatDate, formatPrice } from "@/lib/format";
import { errorMessage } from "@/lib/forms";

import { useAllReferences, useBulkProducts, useDeleteProduct, useProducts } from "../hooks";
import {
  PRODUCT_STATUSES,
  PRODUCT_TABS,
  STOCK_STATUSES,
  type AdminBrand,
  type AdminProductRow,
  type BulkAction,
} from "../types";
import { CategorySelect } from "./category-select";
import { ProductStatusBadges } from "./product-status-badge";
import { Thumbnail } from "./product-thumbnail";

const ALL = "__all__";
const FILTER_KEYS = ["category", "brand", "status", "stock_status"] as const;
type FilterKey = (typeof FILTER_KEYS)[number];
type Filters = Record<FilterKey, string>;
const EMPTY_FILTERS: Filters = { category: "", brand: "", status: "", stock_status: "" };

/** Liste catalogue (maquette « Admin orders - 8 ») : GET /api/admin/products. */
export function ProductList() {
  const t = useTranslations("catalog.list");
  const ts = useTranslations("catalog.status");
  const tc = useTranslations("common");
  const locale = useLocale();
  const router = useRouter();
  const table = useTableUrlState({
    defaultSort: "-created_at",
    filterKeys: ["tab", ...FILTER_KEYS],
  });
  const { data, isLoading, isError, refetch } = useProducts(table.params);
  const { data: brands = [] } = useAllReferences<AdminBrand>("brands");
  const deleteProduct = useDeleteProduct();
  const bulk = useBulkProducts();

  const [selected, setSelected] = useState<Set<string>>(new Set());
  const [toDelete, setToDelete] = useState<AdminProductRow | null>(null);
  const [bulkDeleteOpen, setBulkDeleteOpen] = useState(false);
  const [draft, setDraft] = useState<Filters>({ ...EMPTY_FILTERS, ...table.filters });

  const tab = table.filters.tab ?? "all";
  const counts = data?.meta.counts;
  const activeFilters = FILTER_KEYS.filter((key) => table.filters[key]).length;

  const setTab = (value: string) => {
    setSelected(new Set());
    table.setFilters({ ...table.filters, tab: value === "all" ? "" : value });
  };

  const onDelete = async () => {
    if (!toDelete) return;
    try {
      await deleteProduct.mutateAsync(toDelete.id);
      toast.success(t("deleted"));
      setSelected((current) => {
        const next = new Set(current);
        next.delete(toDelete.id);
        return next;
      });
      setToDelete(null);
    } catch (error) {
      toast.error(errorMessage(error, t("deleteError")));
    }
  };

  const onBulk = async (action: BulkAction) => {
    const ids = [...selected];
    try {
      const result = await bulk.mutateAsync({ ids, action });
      if (result.done.length) toast.success(t("bulkDone", { count: result.done.length }));
      const names = new Map(data?.data.map((row) => [row.id, row.name]));
      for (const [id, message] of Object.entries(result.failed)) {
        toast.error(t("bulkFailed", { name: names.get(id) ?? id, message }));
      }
      setSelected(new Set(Object.keys(result.failed)));
      setBulkDeleteOpen(false);
    } catch (error) {
      toast.error(errorMessage(error, t("bulkError")));
    }
  };

  const columns: Column<AdminProductRow>[] = [
    {
      id: "product",
      header: t("columns.product"),
      sortField: "name",
      cell: (row) => (
        <span className="flex items-center gap-3">
          <Thumbnail src={row.thumbnail} alt={row.name} />
          <span className="flex min-w-0 flex-col">
            <span className="truncate font-medium">{row.name}</span>
            <span className="text-label text-main">{row.sku ?? t("noSku")}</span>
          </span>
        </span>
      ),
    },
    {
      id: "category",
      header: t("columns.category"),
      cell: (row) => row.category?.name ?? "—",
    },
    { id: "qty", header: t("columns.qty"), sortField: "stock", cell: (row) => row.stock },
    {
      id: "date",
      header: t("columns.date"),
      sortField: "created_at",
      cell: (row) => formatDate(row.created_at, locale),
      className: "whitespace-nowrap",
    },
    {
      id: "price",
      header: t("columns.price"),
      sortField: "price",
      cell: (row) => formatPrice(row.price, { locale }),
      className: "whitespace-nowrap font-medium",
    },
    {
      id: "status",
      header: t("columns.status"),
      cell: (row) => (
        <ProductStatusBadges
          status={row.status}
          stockStatus={row.stock_status}
          isScheduled={row.is_scheduled}
        />
      ),
    },
    {
      id: "action",
      header: t("columns.action"),
      cell: (row) => (
        <span className="flex items-center gap-1" onClick={(event) => event.stopPropagation()}>
          <Button variant="ghost" size="icon-sm" asChild>
            <Link href={`/catalogue/${row.id}`} aria-label={t("editLabel", { name: row.name })}>
              <SquarePen />
            </Link>
          </Button>
          <Button
            variant="ghost"
            size="icon-sm"
            aria-label={t("deleteLabel", { name: row.name })}
            onClick={() => setToDelete(row)}
          >
            <Trash2 className="text-icon-error" />
          </Button>
        </span>
      ),
    },
  ];

  return (
    <div className="flex flex-col gap-4">
      <div className="flex flex-wrap items-center gap-3">
        <SearchInput
          value={table.q}
          onChange={table.setQuery}
          placeholder={tc("searchPlaceholder")}
          clearLabel={tc("clear")}
        />
        <SortMenu
          label={tc("sort")}
          value={table.sort}
          onChange={table.setSort}
          options={[
            { value: "-created_at", label: t("sort.newest") },
            { value: "created_at", label: t("sort.oldest") },
            { value: "name", label: t("sort.nameAsc") },
            { value: "-name", label: t("sort.nameDesc") },
            { value: "price", label: t("sort.priceAsc") },
            { value: "-price", label: t("sort.priceDesc") },
            { value: "stock", label: t("sort.stockAsc") },
            { value: "-stock", label: t("sort.stockDesc") },
            { value: "-sold_count", label: t("sort.bestSellers") },
          ]}
        />
        <FilterSheet
          label={tc("filter")}
          title={t("filters.title")}
          applyLabel={tc("apply")}
          resetLabel={tc("reset")}
          activeCount={activeFilters}
          onApply={() => table.setFilters({ ...draft, tab: table.filters.tab ?? "" })}
          onReset={() => {
            setDraft(EMPTY_FILTERS);
            table.setFilters({ tab: table.filters.tab ?? "" });
          }}
        >
          <div className="flex flex-col gap-2">
            <Label htmlFor="filter-category">{t("filters.category")}</Label>
            <CategorySelect
              id="filter-category"
              value={draft.category}
              onChange={(category) => setDraft((current) => ({ ...current, category }))}
              placeholder={tc("all")}
              noneLabel={tc("all")}
            />
          </div>
          <FilterSelect
            id="filter-brand"
            label={t("filters.brand")}
            value={draft.brand}
            onChange={(brand) => setDraft((current) => ({ ...current, brand }))}
            options={brands.map((brand) => ({ value: String(brand.id), label: brand.name }))}
          />
          <FilterSelect
            id="filter-status"
            label={t("filters.status")}
            value={draft.status}
            onChange={(status) => setDraft((current) => ({ ...current, status }))}
            options={PRODUCT_STATUSES.map((status) => ({ value: status, label: ts(status) }))}
          />
          <FilterSelect
            id="filter-stock"
            label={t("filters.stockStatus")}
            value={draft.stock_status}
            onChange={(stock_status) => setDraft((current) => ({ ...current, stock_status }))}
            options={STOCK_STATUSES.map((status) => ({ value: status, label: ts(status) }))}
          />
        </FilterSheet>
        <ExportButton path="admin/products" params={table.params} label={tc("export")} />
        <Button asChild className="ml-auto">
          <Link href="/catalogue/new">
            {t("create")}
            <Plus data-icon="inline-end" />
          </Link>
        </Button>
      </div>

      <div className="flex flex-wrap items-center justify-between gap-3">
        <CountTabs
          ariaLabel={t("tabsLabel")}
          value={tab}
          onChange={setTab}
          tabs={[...PRODUCT_TABS, "archived" as const].map((value) => ({
            value,
            label: t(`tabs.${value}`),
            count: value === "all" ? undefined : counts?.[value],
          }))}
        />
        {selected.size > 0 && (
          <div className="flex flex-wrap items-center gap-2" role="toolbar">
            <span className="text-body-3 text-secondary">
              {t("selected", { count: selected.size })}
            </span>
            <Button
              variant="outline"
              size="sm"
              disabled={bulk.isPending}
              onClick={() => onBulk("publish")}
            >
              <Upload /> {t("bulk.publish")}
            </Button>
            <Button
              variant="outline"
              size="sm"
              disabled={bulk.isPending}
              onClick={() => onBulk("archive")}
            >
              <Archive /> {t("bulk.archive")}
            </Button>
            <Button
              variant="destructive"
              size="sm"
              disabled={bulk.isPending}
              onClick={() => setBulkDeleteOpen(true)}
            >
              <Trash2 /> {t("bulk.delete")}
            </Button>
            <Button variant="ghost" size="sm" onClick={() => setSelected(new Set())}>
              <X /> {t("clearSelection")}
            </Button>
          </div>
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
        onRowClick={(row) => router.push(`/catalogue/${row.id}`)}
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

      <ConfirmDialog
        open={toDelete !== null}
        onOpenChange={(open) => !open && setToDelete(null)}
        title={t("deleteTitle")}
        description={t("deleteDescription", { name: toDelete?.name ?? "" })}
        confirmLabel={deleteProduct.isPending ? tc("deleting") : tc("delete")}
        cancelLabel={tc("cancel")}
        destructive
        pending={deleteProduct.isPending}
        onConfirm={onDelete}
      />
      <ConfirmDialog
        open={bulkDeleteOpen}
        onOpenChange={setBulkDeleteOpen}
        title={t("bulkDeleteTitle")}
        description={t("bulkDeleteDescription", { count: selected.size })}
        confirmLabel={bulk.isPending ? tc("deleting") : tc("delete")}
        cancelLabel={tc("cancel")}
        destructive
        pending={bulk.isPending}
        onConfirm={() => onBulk("delete")}
      />
    </div>
  );
}

function FilterSelect({
  id,
  label,
  value,
  onChange,
  options,
}: {
  id: string;
  label: string;
  value: string;
  onChange: (value: string) => void;
  options: { value: string; label: string }[];
}) {
  const tc = useTranslations("common");
  return (
    <div className="flex flex-col gap-2">
      <Label htmlFor={id}>{label}</Label>
      <Select value={value || ALL} onValueChange={(next) => onChange(next === ALL ? "" : next)}>
        <SelectTrigger id={id} className="w-full">
          <SelectValue />
        </SelectTrigger>
        <SelectContent>
          <SelectItem value={ALL}>{tc("all")}</SelectItem>
          {options.map((option) => (
            <SelectItem key={option.value} value={option.value}>
              {option.label}
            </SelectItem>
          ))}
        </SelectContent>
      </Select>
    </div>
  );
}
