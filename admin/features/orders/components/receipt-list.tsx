"use client";

import Link from "next/link";
import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { toast } from "sonner";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { CountTabs } from "@/components/shared/count-tabs";
import { ExportButton } from "@/components/shared/export-button";
import { SearchInput } from "@/components/shared/search-input";
import { SortMenu } from "@/components/shared/sort-menu";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { formatDate, formatPrice } from "@/lib/format";
import { errorMessage } from "@/lib/forms";

import { useReceiptDecision, useReceipts } from "../hooks";
import { RECEIPT_TABS, type AdminReceiptRow, type Receipt } from "../types";
import { ORDER_FILTER_KEYS, OrderFilterSheet } from "./order-filters";
import { ClientCell } from "./order-list";
import { ReceiptStatusBadge } from "./order-status-badge";
import { ReceiptViewer } from "./receipt-viewer";

/** Validation des reçus (Figma « Validations » 26:15152) : GET /api/admin/receipts. */
export function ReceiptList() {
  const t = useTranslations("validations");
  const tc = useTranslations("common");
  const locale = useLocale();
  const table = useTableUrlState({
    defaultSort: "-submitted_at",
    filterKeys: ["tab", ...ORDER_FILTER_KEYS],
  });
  const { data, isLoading, isError, refetch } = useReceipts(table.params);
  const [selected, setSelected] = useState<Set<string>>(new Set());
  const [viewing, setViewing] = useState<AdminReceiptRow | null>(null);

  const tab = table.filters.tab ?? "all";
  const counts = data?.meta.counts;

  const columns: Column<AdminReceiptRow>[] = [
    {
      id: "number",
      header: t("columns.number"),
      sortField: "number",
      cell: (row) => (
        <Link href={`/orders/${row.order.id}`} className="text-main hover:underline">
          <bdi dir="ltr">#{row.order.number}</bdi>
        </Link>
      ),
      className: "whitespace-nowrap",
    },
    {
      id: "client",
      header: t("columns.client"),
      sortField: "customer",
      cell: (row) => <ClientCell row={row.order} />,
    },
    {
      id: "wilaya",
      header: t("columns.wilaya"),
      sortField: "wilaya",
      cell: (row) => row.order.wilaya || "—",
    },
    {
      id: "date",
      header: t("columns.date"),
      sortField: "submitted_at",
      cell: (row) => formatDate(row.submitted_at, locale),
      className: "whitespace-nowrap",
    },
    {
      id: "total",
      header: t("columns.total"),
      sortField: "total",
      cell: (row) => formatPrice(row.order.total, { locale, currency: row.order.currency }),
      className: "whitespace-nowrap font-medium",
    },
    {
      id: "receipt",
      header: t("columns.receipt"),
      cell: (row) => (
        <Button variant="link" className="px-0 underline" onClick={() => setViewing(row)}>
          {t("seeReceipt")}
        </Button>
      ),
    },
    {
      id: "action",
      header: t("columns.action"),
      cell: (row) => <ReceiptActions receipt={row} />,
      className: "w-64",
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
            { value: "-submitted_at", label: t("sort.newest") },
            { value: "submitted_at", label: t("sort.oldest") },
            { value: "-total", label: t("sort.totalDesc") },
            { value: "total", label: t("sort.totalAsc") },
          ]}
        />
        <OrderFilterSheet
          filters={table.filters}
          showPayment={false}
          onApply={(filters) => table.setFilters({ ...filters, tab: table.filters.tab ?? "" })}
        />
        <ExportButton path="admin/receipts" params={table.params} label={tc("export")} />
      </div>

      <CountTabs
        ariaLabel={t("tabsLabel")}
        value={tab}
        onChange={(value) => {
          setSelected(new Set());
          table.setFilters({ ...table.filters, tab: value === "all" ? "" : value });
        }}
        tabs={RECEIPT_TABS.map((value) => ({
          value,
          label: t(`tabs.${value}`),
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
        selectedIds={selected}
        onSelectionChange={setSelected}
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
      <ReceiptViewer
        receipt={viewing as Receipt | null}
        orderNumber={viewing?.order.number}
        onOpenChange={(open) => !open && setViewing(null)}
      />
    </div>
  );
}

/** Actions d'une ligne : Approve en un clic, Reject avec motif inline. */
export function ReceiptActions({ receipt }: { receipt: AdminReceiptRow }) {
  const t = useTranslations("validations");
  const tc = useTranslations("common");
  const decide = useReceiptDecision();
  const [rejecting, setRejecting] = useState(false);
  const [reason, setReason] = useState("");
  const [error, setError] = useState<string | null>(null);

  if (receipt.status !== "pending") {
    return (
      <span className="flex flex-col gap-1">
        <ReceiptStatusBadge status={receipt.status} />
        {receipt.rejection_reason && (
          <span className="text-label text-secondary">{receipt.rejection_reason}</span>
        )}
      </span>
    );
  }

  const approve = async () => {
    try {
      await decide.mutateAsync({ id: receipt.id, decision: "approve" });
      toast.success(t("approved", { number: receipt.order.number }));
    } catch (err) {
      toast.error(errorMessage(err, t("actionError")));
    }
  };

  const reject = async () => {
    if (!reason.trim()) {
      setError(t("reasonRequired"));
      return;
    }
    try {
      await decide.mutateAsync({ id: receipt.id, decision: "reject", reason: reason.trim() });
      toast.success(t("rejected", { number: receipt.order.number }));
      setRejecting(false);
      setReason("");
    } catch (err) {
      toast.error(errorMessage(err, t("actionError")));
    }
  };

  if (rejecting) {
    return (
      <div className="flex flex-col gap-2">
        <Input
          autoFocus
          value={reason}
          maxLength={300}
          placeholder={t("reasonPlaceholder")}
          aria-label={t("reasonPlaceholder")}
          aria-invalid={Boolean(error)}
          onChange={(event) => {
            setReason(event.target.value);
            setError(null);
          }}
          onKeyDown={(event) => {
            if (event.key === "Enter") void reject();
          }}
          className="h-8"
        />
        {error && (
          <span role="alert" className="text-label text-error">
            {error}
          </span>
        )}
        <div className="grid grid-cols-2 gap-2">
          <Button
            size="xs"
            variant="outline"
            disabled={decide.isPending}
            onClick={() => {
              setRejecting(false);
              setReason("");
              setError(null);
            }}
          >
            {tc("cancel")}
          </Button>
          <Button
            size="xs"
            disabled={decide.isPending}
            onClick={reject}
            className="bg-alert-error-text text-inverse hover:bg-alert-error-border"
          >
            {t("confirmReject")}
          </Button>
        </div>
      </div>
    );
  }

  return (
    <div className="grid grid-cols-2 gap-2">
      <Button
        size="xs"
        variant="destructive"
        disabled={decide.isPending}
        onClick={() => setRejecting(true)}
      >
        {t("reject")}
      </Button>
      <Button
        size="xs"
        disabled={decide.isPending}
        onClick={approve}
        className="bg-button-success-bg text-button-success-text hover:bg-button-success-bg-hover"
      >
        {t("approve")}
      </Button>
    </div>
  );
}
