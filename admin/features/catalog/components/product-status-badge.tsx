"use client";

import { useTranslations } from "next-intl";

import { StatusBadge, type StatusTone } from "@/components/shared/status-badge";

import type { ProductStatus, StockStatus } from "../types";

const STATUS_TONES: Record<ProductStatus, StatusTone> = {
  published: "success",
  draft: "neutral",
  archived: "neutral",
};

/**
 * Statut produit (published / draft / archived, « Planifié » si une publication
 * est programmée) + disponibilité dérivée du stock (rupture, précommande).
 */
export function ProductStatusBadges({
  status,
  stockStatus,
  isScheduled,
}: {
  status: ProductStatus;
  stockStatus?: StockStatus;
  isScheduled?: boolean;
}) {
  const t = useTranslations("catalog.status");
  const scheduled = status === "draft" && isScheduled;
  return (
    <span className="flex flex-wrap items-center gap-1.5">
      <StatusBadge tone={scheduled ? "info" : STATUS_TONES[status]}>
        {scheduled ? t("scheduled") : t(status)}
      </StatusBadge>
      {status !== "archived" && stockStatus === "out_of_stock" && (
        <StatusBadge tone="error">{t("out_of_stock")}</StatusBadge>
      )}
      {status !== "archived" && stockStatus === "backorder" && (
        <StatusBadge tone="warning">{t("backorder")}</StatusBadge>
      )}
    </span>
  );
}
