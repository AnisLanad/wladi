"use client";

import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { toast } from "sonner";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { ConfirmDialog } from "@/components/shared/confirm-dialog";
import { SectionCard } from "@/components/shared/section-card";
import { StatusBadge, type StatusTone } from "@/components/shared/status-badge";
import { Button } from "@/components/ui/button";
import { formatDateTime, formatNumber } from "@/lib/format";
import { errorMessage } from "@/lib/forms";

import { useCampaignAction, useCampaigns } from "../hooks";
import type { CampaignStatus, PushCampaign } from "../types";

const STATUS_TONES: Record<CampaignStatus, StatusTone> = {
  draft: "neutral",
  scheduled: "info",
  sent: "success",
  cancelled: "error",
};

/** Campagnes récentes (hors maquette) : suivi des envois et annulation des programmées. */
export function CampaignHistory() {
  const t = useTranslations("notifications.history");
  const ta = useTranslations("notifications.audiences");
  const ts = useTranslations("notifications.campaignStatus");
  const tc = useTranslations("common");
  const locale = useLocale();
  const [page, setPage] = useState(1);
  const params = { page, limit: 5, sort: "-created_at" };
  const { data, isLoading, isError, refetch } = useCampaigns(params);
  const action = useCampaignAction();
  const [toCancel, setToCancel] = useState<PushCampaign | null>(null);

  const columns: Column<PushCampaign>[] = [
    {
      id: "title",
      header: t("columns.title"),
      cell: (row) => (
        <span className="flex max-w-80 flex-col">
          <span className="truncate font-medium">{row.title}</span>
          <span className="truncate text-label text-secondary">{row.body}</span>
        </span>
      ),
    },
    { id: "audience", header: t("columns.audience"), cell: (row) => ta(row.audience) },
    {
      id: "status",
      header: t("columns.status"),
      cell: (row) => <StatusBadge tone={STATUS_TONES[row.status]}>{ts(row.status)}</StatusBadge>,
    },
    {
      id: "date",
      header: t("columns.date"),
      cell: (row) => {
        const date = row.sent_at ?? row.scheduled_at;
        return date ? formatDateTime(date, locale) : "—";
      },
    },
    {
      id: "recipients",
      header: t("columns.recipients"),
      cell: (row) =>
        row.status === "sent"
          ? t("delivered", {
              recipients: formatNumber(row.recipients_count, locale),
              pushed: formatNumber(row.pushed_count, locale),
            })
          : "—",
    },
    {
      id: "actions",
      header: <span className="sr-only">{tc("actions")}</span>,
      cell: (row) =>
        row.status === "scheduled" ? (
          <Button variant="outline" size="sm" onClick={() => setToCancel(row)}>
            {t("cancel")}
          </Button>
        ) : null,
    },
  ];

  return (
    <SectionCard title={t("title")} description={t("description")}>
      <DataTable
        columns={columns}
        rows={data?.data}
        getRowId={(row) => String(row.id)}
        isLoading={isLoading}
        isError={isError}
        onRetry={() => refetch()}
        emptyTitle={t("empty")}
        skeletonRows={3}
        pagination={
          data && data.meta.total > params.limit
            ? { page, limit: params.limit, total: data.meta.total, onPageChange: setPage }
            : undefined
        }
      />
      <ConfirmDialog
        open={toCancel !== null}
        onOpenChange={(open) => !open && setToCancel(null)}
        title={t("cancelTitle")}
        description={t("cancelDescription", { title: toCancel?.title ?? "" })}
        confirmLabel={t("cancel")}
        cancelLabel={tc("back")}
        destructive
        pending={action.isPending}
        onConfirm={async () => {
          if (!toCancel) return;
          try {
            await action.mutateAsync({ id: toCancel.id, action: "cancel" });
            toast.success(t("cancelled"));
          } catch (error) {
            toast.error(errorMessage(error, tc("saveError")));
          }
          setToCancel(null);
        }}
      />
    </SectionCard>
  );
}
