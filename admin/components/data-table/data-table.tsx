"use client";

import { ArrowDown, ArrowUp, ArrowUpDown } from "lucide-react";
import { useTranslations } from "next-intl";
import type { ReactNode } from "react";

import { EmptyState, ErrorState } from "@/components/shared/states";
import { Checkbox } from "@/components/ui/checkbox";
import { Skeleton } from "@/components/ui/skeleton";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { cn } from "@/lib/utils";

import { Pagination } from "./pagination";

export type Column<T> = {
  id: string;
  header: ReactNode;
  cell: (row: T) => ReactNode;
  /** Champ de tri DRF (`?sort=<field>` / `-<field>`) ; absent = colonne non triable. */
  sortField?: string;
  className?: string;
  headerClassName?: string;
};

type Props<T> = {
  columns: Column<T>[];
  rows: T[] | undefined;
  getRowId: (row: T) => string;
  isLoading?: boolean;
  isError?: boolean;
  onRetry?: () => void;
  /** Tri courant au format DRF (`-created_at`). */
  sort?: string;
  onSortChange?: (sort: string) => void;
  /** Sélection multiple (cases à cocher). */
  selectedIds?: Set<string>;
  onSelectionChange?: (ids: Set<string>) => void;
  pagination?: { page: number; limit: number; total: number; onPageChange: (page: number) => void };
  onRowClick?: (row: T) => void;
  emptyTitle?: string;
  emptyDescription?: string;
  skeletonRows?: number;
  className?: string;
  /** Classes de la `<table>` (défaut `min-w-4xl` : scroll horizontal sous 896 px). */
  tableClassName?: string;
};

function SortIcon({ direction }: { direction: "asc" | "desc" | null }) {
  if (direction === "asc") return <ArrowUp className="size-3.5" aria-hidden />;
  if (direction === "desc") return <ArrowDown className="size-3.5" aria-hidden />;
  return <ArrowUpDown className="size-3.5 opacity-40" aria-hidden />;
}

/**
 * Table unique des listes admin (catalogue, commandes, validations,
 * confirmations, modèles…). Contrôlée : tri, sélection et page viennent de
 * l'appelant (en général l'URL, cf. `useTableUrlState`).
 */
export function DataTable<T>({
  columns,
  rows,
  getRowId,
  isLoading = false,
  isError = false,
  onRetry,
  sort = "",
  onSortChange,
  selectedIds,
  onSelectionChange,
  pagination,
  onRowClick,
  emptyTitle,
  emptyDescription,
  skeletonRows = 8,
  className,
  tableClassName,
}: Props<T>) {
  const t = useTranslations("table");
  const selectable = Boolean(selectedIds && onSelectionChange);
  const pageIds = rows?.map(getRowId) ?? [];
  const selectedOnPage = pageIds.filter((id) => selectedIds?.has(id)).length;
  const allSelected = pageIds.length > 0 && selectedOnPage === pageIds.length;
  const colSpan = columns.length + (selectable ? 1 : 0);

  const toggleAll = () => {
    if (!selectedIds || !onSelectionChange) return;
    const next = new Set(selectedIds);
    pageIds.forEach((id) => (allSelected ? next.delete(id) : next.add(id)));
    onSelectionChange(next);
  };
  const toggleRow = (id: string) => {
    if (!selectedIds || !onSelectionChange) return;
    const next = new Set(selectedIds);
    if (next.has(id)) next.delete(id);
    else next.add(id);
    onSelectionChange(next);
  };
  const nextSort = (field: string) =>
    sort === field ? `-${field}` : sort === `-${field}` ? "" : field;

  const pageCount = pagination ? Math.max(1, Math.ceil(pagination.total / pagination.limit)) : 1;

  return (
    <div className={cn("overflow-hidden rounded-lg border border-primary bg-surface", className)}>
      <div className="overflow-x-auto">
        <Table className={cn("min-w-4xl", tableClassName)}>
          <TableHeader className="bg-secondary">
            <TableRow className="hover:bg-transparent">
              {selectable && (
                <TableHead className="w-12 pl-4">
                  <Checkbox
                    checked={allSelected ? true : selectedOnPage > 0 ? "indeterminate" : false}
                    onCheckedChange={toggleAll}
                    aria-label={t("selectAll")}
                    disabled={pageIds.length === 0}
                  />
                </TableHead>
              )}
              {columns.map((column) => {
                const direction =
                  column.sortField && sort === column.sortField
                    ? "asc"
                    : column.sortField && sort === `-${column.sortField}`
                      ? "desc"
                      : null;
                return (
                  <TableHead
                    key={column.id}
                    aria-sort={
                      direction === "asc"
                        ? "ascending"
                        : direction === "desc"
                          ? "descending"
                          : undefined
                    }
                    className={cn(
                      "h-11 px-4 text-body-3 font-normal text-primary",
                      column.headerClassName,
                    )}
                  >
                    {column.sortField && onSortChange ? (
                      <button
                        type="button"
                        className="inline-flex items-center gap-1 hover:text-main"
                        onClick={() => onSortChange(nextSort(column.sortField!))}
                      >
                        {column.header}
                        <SortIcon direction={direction} />
                      </button>
                    ) : (
                      column.header
                    )}
                  </TableHead>
                );
              })}
            </TableRow>
          </TableHeader>
          <TableBody>
            {isLoading &&
              Array.from({ length: skeletonRows }, (_, index) => (
                <TableRow key={`skeleton-${index}`} data-testid="data-table-skeleton">
                  <TableCell colSpan={colSpan} className="px-4 py-4">
                    <Skeleton className="h-5 w-full" />
                  </TableCell>
                </TableRow>
              ))}
            {!isLoading && isError && (
              <TableRow className="hover:bg-transparent">
                <TableCell colSpan={colSpan}>
                  <ErrorState title={t("error")} retryLabel={t("retry")} onRetry={onRetry} />
                </TableCell>
              </TableRow>
            )}
            {!isLoading && !isError && rows?.length === 0 && (
              <TableRow className="hover:bg-transparent">
                <TableCell colSpan={colSpan}>
                  <EmptyState title={emptyTitle ?? t("empty")} description={emptyDescription} />
                </TableCell>
              </TableRow>
            )}
            {!isLoading &&
              !isError &&
              rows?.map((row) => {
                const id = getRowId(row);
                const selected = selectedIds?.has(id) ?? false;
                return (
                  <TableRow
                    key={id}
                    data-state={selected ? "selected" : undefined}
                    onClick={onRowClick ? () => onRowClick(row) : undefined}
                    className={cn("h-16", onRowClick && "cursor-pointer")}
                  >
                    {selectable && (
                      <TableCell className="w-12 pl-4" onClick={(event) => event.stopPropagation()}>
                        <Checkbox
                          checked={selected}
                          onCheckedChange={() => toggleRow(id)}
                          aria-label={t("selectRow")}
                        />
                      </TableCell>
                    )}
                    {columns.map((column) => (
                      <TableCell
                        key={column.id}
                        className={cn("px-4 text-body-3", column.className)}
                      >
                        {column.cell(row)}
                      </TableCell>
                    ))}
                  </TableRow>
                );
              })}
          </TableBody>
        </Table>
      </div>
      {pagination && (
        <div className="border-t border-primary py-3">
          <Pagination
            page={pagination.page}
            pageCount={pageCount}
            onPageChange={pagination.onPageChange}
            labels={{
              nav: t("pagination"),
              previous: t("previous"),
              next: t("next"),
              page: (page) => t("page", { page }),
            }}
          />
        </div>
      )}
    </div>
  );
}
