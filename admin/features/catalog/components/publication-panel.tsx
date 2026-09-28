"use client";

import { CalendarClock } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";

import { SectionCard } from "@/components/shared/section-card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { formatDateTime } from "@/lib/format";

import type { AdminProduct } from "../types";
import { ProductStatusBadges } from "./product-status-badge";

/**
 * Panneau « Publication » : date de lancement planifiée, « Register as Draft »,
 * « Publish » (désactivé tant que la complétion API < 100 %).
 */
export function PublicationPanel({
  product,
  launchAt,
  onLaunchAtChange,
  onSaveDraft,
  onPublish,
  pending,
}: {
  product?: AdminProduct;
  launchAt: string;
  onLaunchAtChange: (value: string) => void;
  onSaveDraft: () => void;
  onPublish: () => void;
  pending: boolean;
}) {
  const t = useTranslations("catalog.publication");
  const locale = useLocale();
  const canPublish = (product?.completion.percent ?? 0) >= 100;
  const scheduled = product?.status === "draft" && product.is_scheduled;

  return (
    <SectionCard title={t("title")} bodyClassName="gap-4">
      {product && (
        <div className="flex items-center justify-between gap-2 text-body-3">
          <span className="whitespace-nowrap text-secondary">{t("statusLabel")}</span>
          <ProductStatusBadges
            status={product.status}
            stockStatus={product.stock_status}
            isScheduled={product.is_scheduled}
          />
        </div>
      )}
      <div className="flex flex-col gap-2">
        <Label htmlFor="product-launch" className="text-body-3 font-normal">
          {t("launchDate")}
        </Label>
        <Input
          id="product-launch"
          type="datetime-local"
          value={launchAt}
          onChange={(event) => onLaunchAtChange(event.target.value)}
        />
        {scheduled && product.planned_launch_at && (
          <p className="flex items-center gap-1.5 text-label text-main">
            <CalendarClock className="size-3.5" aria-hidden />
            {t("scheduled", { date: formatDateTime(product.planned_launch_at, locale) })}
          </p>
        )}
      </div>
      <div className="flex flex-wrap gap-3">
        <Button
          type="button"
          variant="outline"
          className="flex-1"
          disabled={pending}
          onClick={onSaveDraft}
        >
          {t("saveDraft")}
        </Button>
        <Button
          type="button"
          className="flex-1"
          disabled={pending || !canPublish || product?.status === "published"}
          onClick={onPublish}
        >
          {t("publish")}
        </Button>
      </div>
      {!canPublish && <p className="text-label text-secondary">{t("incomplete")}</p>}
    </SectionCard>
  );
}
