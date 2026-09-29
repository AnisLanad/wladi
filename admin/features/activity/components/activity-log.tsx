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
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";

import { useAuditLogFilters, useAuditLogs } from "../hooks";
import { AUDIT_FILTER_KEYS, type AuditFilterKey, type AuditLogEntry } from "../types";

type AuditActionKey = keyof Messages["activity"]["actions"];
type AuditDomainKey = keyof Messages["activity"]["domains"];
type Draft = Record<AuditFilterKey, string>;

const ALL = "__all__";
const EMPTY_DRAFT: Draft = { domain: "", action: "", actor: "", date_from: "", date_to: "" };

function FilterSelect({
  id,
  label,
  value,
  onChange,
  options,
  allLabel,
}: {
  id: string;
  label: string;
  value: string;
  onChange: (value: string) => void;
  options: { value: string; label: string }[];
  allLabel: string;
}) {
  return (
    <div className="flex flex-col gap-2">
      <Label htmlFor={id}>{label}</Label>
      <Select value={value || ALL} onValueChange={(next) => onChange(next === ALL ? "" : next)}>
        <SelectTrigger id={id} className="w-full">
          <SelectValue />
        </SelectTrigger>
        <SelectContent>
          <SelectItem value={ALL}>{allLabel}</SelectItem>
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

/**
 * Journal d'audit des actions admin (GET /api/admin/audit-logs) : recherche, tri,
 * filtres administrateur / domaine / action / période, export CSV.
 */
export function ActivityLog() {
  const t = useTranslations("activity");
  const tc = useTranslations("common");
  const format = useFormatter();
  const table = useTableUrlState({
    defaultSort: "-created_at",
    filterKeys: [...AUDIT_FILTER_KEYS],
  });
  const { data, isLoading, isError, refetch } = useAuditLogs(table.params);
  const { data: options } = useAuditLogFilters();
  const [draft, setDraft] = useState<Draft>({ ...EMPTY_DRAFT, ...table.filters });
  const setField = (key: AuditFilterKey) => (value: string) =>
    setDraft((current) => ({
      ...current,
      [key]: value,
      // Changer de domaine réinitialise une action qui n'en fait plus partie.
      ...(key === "domain" && value && !current.action.startsWith(`${value}.`)
        ? { action: "" }
        : {}),
    }));

  const actionLabel = (action: string) => {
    const key = `actions.${action.replaceAll(".", "_")}` as `actions.${AuditActionKey}`;
    return t.has(key) ? t(key) : action;
  };
  const domainLabel = (domain: string) => {
    const key = `domains.${domain}` as `domains.${AuditDomainKey}`;
    return t.has(key) ? t(key) : domain;
  };
  const actions = (options?.actions ?? []).filter(
    (action) => !draft.domain || action.startsWith(`${draft.domain}.`),
  );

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
          onApply={() => table.setFilters(draft)}
          onReset={() => {
            setDraft(EMPTY_DRAFT);
            table.setFilters({});
          }}
        >
          <FilterSelect
            id="filter-actor"
            label={t("columns.actor")}
            value={draft.actor}
            onChange={setField("actor")}
            allLabel={tc("all")}
            options={(options?.actors ?? []).map((actor) => ({
              value: actor.id,
              label: actor.email,
            }))}
          />
          <FilterSelect
            id="filter-domain"
            label={t("filters.domain")}
            value={draft.domain}
            onChange={setField("domain")}
            allLabel={tc("all")}
            options={(options?.domains ?? []).map((domain) => ({
              value: domain,
              label: domainLabel(domain),
            }))}
          />
          <FilterSelect
            id="filter-action"
            label={t("columns.action")}
            value={draft.action}
            onChange={setField("action")}
            allLabel={tc("all")}
            options={actions.map((action) => ({ value: action, label: actionLabel(action) }))}
          />
          <div className="grid grid-cols-2 gap-3">
            <div className="flex flex-col gap-2">
              <Label htmlFor="filter-date-from">{t("filters.dateFrom")}</Label>
              <Input
                id="filter-date-from"
                type="date"
                value={draft.date_from}
                max={draft.date_to || undefined}
                onChange={(event) => setField("date_from")(event.target.value)}
              />
            </div>
            <div className="flex flex-col gap-2">
              <Label htmlFor="filter-date-to">{t("filters.dateTo")}</Label>
              <Input
                id="filter-date-to"
                type="date"
                value={draft.date_to}
                min={draft.date_from || undefined}
                onChange={(event) => setField("date_to")(event.target.value)}
              />
            </div>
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
