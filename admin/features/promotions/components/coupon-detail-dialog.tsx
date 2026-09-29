"use client";

import Link from "next/link";
import { useLocale, useTranslations } from "next-intl";

import { ErrorState } from "@/components/shared/states";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Skeleton } from "@/components/ui/skeleton";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { formatDateTime, formatPrice } from "@/lib/format";

import { useCoupon } from "../hooks";
import { PeriodLabel, PeriodStatusBadge, useCouponBenefit } from "./promotion-bits";

/** Statistiques d'utilisation d'un code promo + dernières utilisations. */
export function CouponDetailDialog({ id, onClose }: { id: number | null; onClose: () => void }) {
  const t = useTranslations("promotions.coupons");
  const tc = useTranslations("common");
  const locale = useLocale();
  const { data, isLoading, isError, refetch } = useCoupon(id);
  const benefit = useCouponBenefit();

  return (
    <Dialog open={id !== null} onOpenChange={(open) => !open && onClose()}>
      <DialogContent className="sm:max-w-3xl">
        <DialogHeader>
          <DialogTitle className="flex items-center gap-3">
            {data ? data.code : t("statsTitle")}
            {data && <PeriodStatusBadge status={data.status} />}
          </DialogTitle>
          <DialogDescription>
            {data ? `${data.name} · ${benefit(data)}` : t("statsTitle")}
          </DialogDescription>
        </DialogHeader>
        {isLoading && <Skeleton className="h-48" />}
        {isError && (
          <ErrorState title={t("loadError")} retryLabel={tc("retry")} onRetry={() => refetch()} />
        )}
        {data && (
          <div className="flex flex-col gap-5">
            <dl className="grid grid-cols-4 gap-3">
              {[
                {
                  label: t("stats.uses"),
                  value: data.max_uses
                    ? `${data.stats.uses} / ${data.max_uses}`
                    : String(data.stats.uses),
                },
                { label: t("stats.customers"), value: String(data.stats.customers) },
                {
                  label: t("stats.discountTotal"),
                  value: formatPrice(data.stats.discount_total, { locale }),
                },
                { label: t("stats.revenue"), value: formatPrice(data.stats.revenue, { locale }) },
              ].map((item) => (
                <div key={item.label} className="rounded-lg border border-primary p-3">
                  <dt className="text-label text-secondary">{item.label}</dt>
                  <dd className="text-body-2 font-medium text-primary">{item.value}</dd>
                </div>
              ))}
            </dl>
            <p className="text-label text-secondary">
              <PeriodLabel start={data.starts_at} end={data.ends_at} />
              {data.stats.cancelled > 0 &&
                ` · ${t("stats.cancelled", { count: data.stats.cancelled })}`}
            </p>
            <div>
              <h3 className="mb-2 text-body-2 font-medium text-primary">{t("recentTitle")}</h3>
              {data.recent_redemptions.length === 0 ? (
                <p className="text-body-3 text-secondary">{t("noRedemptions")}</p>
              ) : (
                <Table>
                  <TableHeader>
                    <TableRow>
                      <TableHead>{t("redemptions.order")}</TableHead>
                      <TableHead>{t("redemptions.customer")}</TableHead>
                      <TableHead>{t("redemptions.amount")}</TableHead>
                      <TableHead>{t("redemptions.date")}</TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {data.recent_redemptions.map((row) => (
                      <TableRow key={row.id}>
                        <TableCell>
                          <Link
                            href={`/orders/${row.order.id}`}
                            className="font-medium text-main hover:underline"
                          >
                            {row.order.number}
                          </Link>
                        </TableCell>
                        <TableCell>{row.customer?.name ?? "—"}</TableCell>
                        <TableCell>{formatPrice(row.amount, { locale })}</TableCell>
                        <TableCell className="whitespace-nowrap">
                          {formatDateTime(row.created_at, locale)}
                        </TableCell>
                      </TableRow>
                    ))}
                  </TableBody>
                </Table>
              )}
            </div>
          </div>
        )}
      </DialogContent>
    </Dialog>
  );
}
