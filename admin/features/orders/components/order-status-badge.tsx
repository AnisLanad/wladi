"use client";

import { useTranslations } from "next-intl";

import { StatusBadge, type StatusTone } from "@/components/shared/status-badge";

import type { OrderStatus, PaymentStatus, ReceiptStatus } from "../types";

const ORDER_TONES: Record<OrderStatus, StatusTone> = {
  received: "warning",
  confirmed: "info",
  preparing: "info",
  shipped: "info",
  out_for_delivery: "info",
  delivered: "success",
  cancelled: "error",
};

const PAYMENT_TONES: Record<PaymentStatus, StatusTone> = {
  pending: "neutral",
  receipt_submitted: "warning",
  approved: "success",
  rejected: "error",
  paid: "success",
};

const RECEIPT_TONES: Record<ReceiptStatus, StatusTone> = {
  pending: "warning",
  approved: "success",
  rejected: "error",
};

/** Component set Figma « orderStatus ». */
export function OrderStatusBadge({ status }: { status: OrderStatus }) {
  const t = useTranslations("orders.status");
  return <StatusBadge tone={ORDER_TONES[status]}>{t(status)}</StatusBadge>;
}

export function PaymentStatusBadge({ status }: { status: PaymentStatus }) {
  const t = useTranslations("orders.paymentStatus");
  return <StatusBadge tone={PAYMENT_TONES[status]}>{t(status)}</StatusBadge>;
}

export function ReceiptStatusBadge({ status }: { status: ReceiptStatus }) {
  const t = useTranslations("validations.status");
  return <StatusBadge tone={RECEIPT_TONES[status]}>{t(status)}</StatusBadge>;
}
