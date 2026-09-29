"use client";

import { useLocale, useTranslations } from "next-intl";

import { StatusBadge, type StatusTone } from "@/components/shared/status-badge";
import { formatDate, formatNumber, formatPrice } from "@/lib/format";

import type { AdminCoupon, PeriodStatus } from "../types";

const TONES: Record<PeriodStatus, StatusTone> = {
  active: "success",
  scheduled: "info",
  expired: "neutral",
  inactive: "error",
};

export function PeriodStatusBadge({ status }: { status: PeriodStatus }) {
  const t = useTranslations("promotions.status");
  return <StatusBadge tone={TONES[status]}>{t(status)}</StatusBadge>;
}

/** « 01/10/26 → 31/10/26 », « Dès le … », « Sans limite ». */
export function PeriodLabel({ start, end }: { start: string | null; end: string | null }) {
  const t = useTranslations("promotions");
  const locale = useLocale();
  if (!start && !end) return <span className="text-secondary">{t("noLimit")}</span>;
  if (start && end) {
    return (
      <span className="whitespace-nowrap">
        {formatDate(start, locale)} → {formatDate(end, locale)}
      </span>
    );
  }
  return (
    <span className="whitespace-nowrap">
      {start
        ? t("from", { date: formatDate(start, locale) })
        : t("until", { date: formatDate(end!, locale) })}
    </span>
  );
}

/** Avantage d'un code : « 10 % », « 500,00 DZD », « Livraison offerte ». */
export function useCouponBenefit() {
  const t = useTranslations("promotions.coupons");
  const locale = useLocale();
  return (coupon: Pick<AdminCoupon, "type" | "value" | "max_discount">) => {
    if (coupon.type === "free_shipping") return t("types.free_shipping");
    if (coupon.type === "fixed") return formatPrice(coupon.value, { locale });
    const percent = `${formatNumber(Number(coupon.value), locale, 2)} %`;
    return coupon.max_discount
      ? t("percentCapped", { percent, cap: formatPrice(coupon.max_discount, { locale }) })
      : percent;
  };
}
