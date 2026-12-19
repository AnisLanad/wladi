"use client";

import { ImageOff } from "lucide-react";
import Image from "next/image";
import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { toast } from "sonner";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { CountTabs } from "@/components/shared/count-tabs";
import { ExportButton } from "@/components/shared/export-button";
import { SearchInput } from "@/components/shared/search-input";
import { SectionCard } from "@/components/shared/section-card";
import { StatusBadge, type StatusTone } from "@/components/shared/status-badge";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { formatDateTime } from "@/lib/format";
import { errorMessage } from "@/lib/forms";
import { cn } from "@/lib/utils";

import { useTryOnReportDecision, useTryOnReports, type TryOnReportDecision } from "../hooks";
import { TRYON_REPORT_TABS, type TryOnReport, type TryOnReportStatus } from "../types";

const STATUS_TONES: Record<TryOnReportStatus, StatusTone> = {
  open: "warning",
  kept: "success",
  withdrawn: "error",
};

function itemNames(report: TryOnReport) {
  return report.render.items.map((item) => item.name).join(" · ");
}

function RenderImage({ report, className }: { report: TryOnReport; className?: string }) {
  const t = useTranslations("settings.tryon.reports");
  const { image_url } = report.render;
  return (
    <div
      className={cn(
        "relative aspect-3/4 shrink-0 overflow-hidden rounded-md bg-secondary",
        className,
      )}
    >
      {image_url ? (
        <Image
          src={image_url}
          alt={itemNames(report)}
          fill
          unoptimized
          sizes="320px"
          className="object-contain"
        />
      ) : (
        <span
          role="img"
          aria-label={t("imageRemoved")}
          className="flex size-full items-center justify-center text-tertiary"
        >
          <ImageOff className="size-5" aria-hidden />
        </span>
      )}
    </div>
  );
}

/** Images IA signalées depuis l'app : /api/admin/tryon/reports (Paramètres › Essayage IA). */
export function TryOnReports() {
  const t = useTranslations("settings.tryon.reports");
  const tc = useTranslations("common");
  const locale = useLocale();
  const table = useTableUrlState({ defaultSort: "-created_at", filterKeys: ["tab"] });
  // Onglet par défaut : signalements à traiter.
  const tab = table.filters.tab ?? "open";
  const params = { ...table.params, tab };
  const { data, isLoading, isError, refetch } = useTryOnReports(params);
  const [viewing, setViewing] = useState<TryOnReport | null>(null);
  const counts = data?.meta.counts;

  const columns: Column<TryOnReport>[] = [
    {
      id: "image",
      header: t("columns.image"),
      cell: (row) => (
        <span className="flex items-center gap-3">
          <RenderImage report={row} className="w-14" />
          <span className="line-clamp-3 text-primary">{itemNames(row)}</span>
        </span>
      ),
      className: "min-w-56",
    },
    {
      id: "reason",
      header: t("columns.reason"),
      sortField: "reason",
      cell: (row) => (
        <span className="flex max-w-72 flex-col">
          <span className="font-medium text-primary">{t(`reasons.${row.reason}`)}</span>
          {row.comment && (
            <span className="line-clamp-2 text-label text-secondary">{row.comment}</span>
          )}
        </span>
      ),
    },
    {
      id: "client",
      header: t("columns.client"),
      cell: (row) => (
        <span className="flex flex-col">
          <span className="font-medium text-primary">{row.customer.name}</span>
          <span className="text-label text-secondary">{row.customer.email}</span>
        </span>
      ),
    },
    {
      id: "created_at",
      header: t("columns.date"),
      sortField: "created_at",
      cell: (row) => formatDateTime(row.created_at, locale),
      className: "whitespace-nowrap",
    },
    {
      id: "status",
      header: t("columns.status"),
      sortField: "status",
      cell: (row) => (
        <StatusBadge tone={STATUS_TONES[row.status]}>{t(`status.${row.status}`)}</StatusBadge>
      ),
    },
    {
      id: "actions",
      header: <span className="sr-only">{tc("actions")}</span>,
      cell: (row) => (
        <Button variant="outline" size="sm" onClick={() => setViewing(row)}>
          {t(row.status === "open" ? "review" : "view")}
        </Button>
      ),
    },
  ];

  return (
    <SectionCard title={t("title")} description={t("description")}>
      <div className="flex flex-wrap items-center gap-3">
        <CountTabs
          ariaLabel={t("tabsLabel")}
          value={tab}
          onChange={(value) => table.setFilters({ tab: value === "open" ? "" : value })}
          tabs={TRYON_REPORT_TABS.map((value) => ({
            value,
            label: t(`tabs.${value}`),
            count: counts?.[value],
          }))}
        />
        <SearchInput
          value={table.q}
          onChange={table.setQuery}
          placeholder={t("searchPlaceholder")}
          clearLabel={tc("clear")}
        />
        <div className="ms-auto">
          <ExportButton path="admin/tryon/reports" params={params} label={tc("export")} />
        </div>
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
        emptyTitle={t(tab === "open" ? "emptyOpen" : "empty")}
        skeletonRows={2}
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
      {viewing && <ReportDialog report={viewing} onClose={() => setViewing(null)} />}
    </SectionCard>
  );
}

function ReportDialog({ report, onClose }: { report: TryOnReport; onClose: () => void }) {
  const t = useTranslations("settings.tryon.reports");
  const tc = useTranslations("common");
  const locale = useLocale();
  const decision = useTryOnReportDecision();

  const decide = async (status: TryOnReportDecision["status"]) => {
    try {
      await decision.mutateAsync({ id: report.id, status });
      toast.success(t(`toast.${status}`));
      onClose();
    } catch (error) {
      toast.error(errorMessage(error, tc("saveError")));
    }
  };

  return (
    <Dialog open onOpenChange={(open) => !open && onClose()}>
      <DialogContent className="sm:max-w-2xl">
        <DialogHeader>
          <DialogTitle>{t(`reasons.${report.reason}`)}</DialogTitle>
          <DialogDescription>{formatDateTime(report.created_at, locale)}</DialogDescription>
        </DialogHeader>
        <div className="flex items-start gap-6">
          <RenderImage report={report} className="w-64" />
          <dl className="flex min-w-0 flex-col gap-4 text-body-3">
            <Detail label={t("columns.status")}>
              <StatusBadge tone={STATUS_TONES[report.status]}>
                {t(`status.${report.status}`)}
              </StatusBadge>
            </Detail>
            <Detail label={t("comment")}>
              <span className="break-words whitespace-pre-line">
                {report.comment || t("noComment")}
              </span>
            </Detail>
            <Detail label={t("columns.client")}>
              {report.customer.name}
              <br />
              <a href={`mailto:${report.customer.email}`} className="text-main hover:underline">
                {report.customer.email}
              </a>
            </Detail>
            <Detail label={t("items")}>
              {t("itemsMeta", { items: itemNames(report), mannequin: report.render.mannequin })}
            </Detail>
            {report.resolved_at && (
              <Detail label={t("resolved")}>
                {t("resolvedMeta", {
                  date: formatDateTime(report.resolved_at, locale),
                  admin: report.resolved_by ?? "—",
                })}
              </Detail>
            )}
          </dl>
        </div>
        {report.status === "open" && (
          <>
            <p className="text-body-3 text-secondary">{t("withdrawHint")}</p>
            <DialogFooter>
              <Button
                variant="outline"
                disabled={decision.isPending}
                onClick={() => decide("kept")}
              >
                {t("keep")}
              </Button>
              <Button
                variant="destructive"
                disabled={decision.isPending}
                onClick={() => decide("withdrawn")}
              >
                {t("withdraw")}
              </Button>
            </DialogFooter>
          </>
        )}
      </DialogContent>
    </Dialog>
  );
}

function Detail({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="flex flex-col gap-1">
      <dt className="text-label text-secondary">{label}</dt>
      <dd className="text-primary">{children}</dd>
    </div>
  );
}
