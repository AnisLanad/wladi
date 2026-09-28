"use client";

import { useFormatter, useTranslations, type Messages } from "next-intl";
import { useState } from "react";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { ExportButton } from "@/components/shared/export-button";
import { FilterSheet } from "@/components/shared/filter-sheet";
import { SearchInput } from "@/components/shared/search-input";
import { SortMenu } from "@/components/shared/sort-menu";
import { StatusBadge } from "@/components/shared/status-badge";
import { Label } from "@/components/ui/label";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";

import { useAuditLogs } from "../hooks";
import { AUDIT_ACTIONS, type AuditLogEntry } from "../types";

type AuditActionKey = keyof Messages["activity"]["actions"];

const ALL = "__all__";

/** Journal d'audit des actions admin (GET /api/admin/audit-logs). */
export function ActivityLog() {
  const t = useTranslations("activity");
  const tc = useTranslations("common");
  const format = useFormatter();
  const table = useTableUrlState({ defaultSort: "-created_at", filterKeys: ["action"] });
  const { data, isLoading, isError, refetch } = useAuditLogs(table.params);
  const [draftAction, setDraftAction] = useState(table.filters.action ?? "");

  const actionLabel = (action: string) => {
    const key = `actions.${action.replace(".", "_")}` as `actions.${AuditActionKey}`;
    return t.has(key) ? t(key) : action;
  };

  const columns: Column<AuditLogEntry>[] = [
    {
      id: "created_at",
      header: t("columns.date"),
      sortField: "created_at",
      cell: (row) =>
        format.dateTime(new Date(row.created_at), { dateStyle: "short", timeStyle: "short" }),
      className: "whitespace-nowrap",
    },
    {
      id: "actor",
      header: t("columns.actor"),
      sortField: "actor_email",
      cell: (row) => row.actor_email || "—",
    },
    {
      id: "action",
      header: t("columns.action"),
      sortField: "action",
      cell: (row) => <StatusBadge tone="info">{actionLabel(row.action)}</StatusBadge>,
    },
    { id: "target", header: t("columns.target"), cell: (row) => row.target_label || "—" },
    {
      id: "changes",
      header: t("columns.changes"),
      cell: (row) => {
        const fields = Object.keys(row.changes ?? {});
        return fields.length ? <span className="text-secondary">{fields.join(", ")}</span> : "—";
      },
    },
    {
      id: "ip",
      header: t("columns.ip"),
      cell: (row) => row.ip_address ?? "—",
      className: "text-secondary",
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
            { value: "action", label: t("sort.action") },
            { value: "actor_email", label: t("sort.actor") },
          ]}
        />
        <FilterSheet
          label={tc("filter")}
          title={t("filters.title")}
          applyLabel={tc("apply")}
          resetLabel={tc("reset")}
          activeCount={Object.keys(table.filters).length}
          onApply={() => table.setFilters({ action: draftAction })}
          onReset={() => {
            setDraftAction("");
            table.setFilters({});
          }}
        >
          <div className="flex flex-col gap-2">
            <Label htmlFor="filter-action">{t("columns.action")}</Label>
            <Select
              value={draftAction || ALL}
              onValueChange={(value) => setDraftAction(value === ALL ? "" : value)}
            >
              <SelectTrigger id="filter-action" className="w-full">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value={ALL}>{tc("all")}</SelectItem>
                {AUDIT_ACTIONS.map((action) => (
                  <SelectItem key={action} value={action}>
                    {actionLabel(action)}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>
        </FilterSheet>
        <ExportButton path="admin/audit-logs" params={table.params} label={tc("export")} />
      </div>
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
    </div>
  );
}
