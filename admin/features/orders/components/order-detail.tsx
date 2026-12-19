"use client";

import { ArrowLeft, Check, ChevronRight, CircleDot, CloudUpload, Truck } from "lucide-react";
import Link from "next/link";
import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { toast } from "sonner";

import { usePageMeta } from "@/components/layout/page-meta";
import { FormField } from "@/components/shared/form-field";
import { SectionCard } from "@/components/shared/section-card";
import { ErrorState } from "@/components/shared/states";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { Thumbnail } from "@/features/catalog/components/product-thumbnail";
import { buildUrl } from "@/lib/api";
import { formatDate, formatDateTime, formatPrice } from "@/lib/format";
import { errorMessage } from "@/lib/forms";
import { cn } from "@/lib/utils";

import { useOrder, useOrderAction, type OrderAction } from "../hooks";
import type { AdminOrder, OrderStatus, Receipt } from "../types";
import { OrderStatusBadge, PaymentStatusBadge, ReceiptStatusBadge } from "./order-status-badge";
import { ReasonDialog } from "./reason-dialog";
import { ReceiptViewer } from "./receipt-viewer";

/** Détail d'une commande (Figma « Order detail » 30:11283). */
export function OrderDetail({ orderId }: { orderId: string }) {
  const t = useTranslations("orders.detail");
  const tc = useTranslations("common");
  const { data: order, isLoading, isError, refetch } = useOrder(orderId);

  if (isLoading) {
    return (
      <div className="grid grid-cols-3 gap-6">
        <Skeleton className="col-span-2 h-[32rem]" />
        <Skeleton className="h-96" />
      </div>
    );
  }
  if (isError || !order) {
    return <ErrorState title={t("loadError")} retryLabel={tc("retry")} onRetry={() => refetch()} />;
  }
  return <OrderDetailView order={order} />;
}

function OrderDetailView({ order }: { order: AdminOrder }) {
  const t = useTranslations("orders.detail");
  const tn = useTranslations("nav");
  const locale = useLocale();
  const [viewing, setViewing] = useState<Receipt | null>(null);

  usePageMeta({
    title: tn("orders"),
    crumbs: [
      { label: tn("dashboard"), href: "/dashboard" },
      { label: tn("orders"), href: "/orders" },
    ],
  });

  return (
    <div className="flex flex-col gap-6">
      <div className="flex items-center justify-between gap-4">
        <nav aria-label={t("breadcrumb")} className="flex items-center gap-2 text-body-2">
          <Link href="/orders" className="flex items-center gap-2 text-main hover:underline">
            <ArrowLeft className="size-5" aria-hidden />
            {tn("orders")}
          </Link>
          <ChevronRight className="size-4 text-icon-secondary" aria-hidden />
          <span className="text-body-3 text-secondary">
            <bdi dir="ltr">#{order.number}</bdi>
          </span>
          <OrderStatusBadge status={order.status} />
        </nav>
        <Button variant="outline" asChild>
          <a href={buildUrl(`admin/orders/${order.id}/receipt.pdf`)} download>
            {t("exportReceipt")}
            <CloudUpload data-icon="inline-end" />
          </a>
        </Button>
      </div>

      <div className="grid grid-cols-3 items-start gap-6">
        <div className="col-span-2 flex flex-col gap-6">
          <CustomerCard order={order} />
          <OrderInfoCard order={order} locale={locale} />
          <ItemsTable order={order} locale={locale} />
        </div>
        <div className="flex flex-col gap-6">
          <StatusPanel order={order} />
          {order.payment_method === "bank_transfer" && (
            <PaymentPanel order={order} locale={locale} onView={setViewing} />
          )}
          <Timeline order={order} locale={locale} />
        </div>
      </div>
      <ReceiptViewer
        receipt={viewing}
        orderNumber={order.number}
        onOpenChange={(open) => !open && setViewing(null)}
      />
    </div>
  );
}

function InfoBox({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="flex min-w-0 flex-col gap-0.5 rounded-sm border border-primary px-3 py-2">
      <span className="text-label text-secondary">{label}</span>
      <span className="truncate text-body-2 text-primary">{children}</span>
    </div>
  );
}

function CustomerCard({ order }: { order: AdminOrder }) {
  const t = useTranslations("orders.detail");
  const tp = useTranslations("orders.paymentMethod");
  return (
    <SectionCard title={t("customer")}>
      <div className="grid grid-cols-4 gap-2">
        <InfoBox label={t("clientName")}>{order.customer_name}</InfoBox>
        <InfoBox label={t("phone")}>
          <a href={`tel:${order.customer_phone}`} className="text-main hover:underline">
            <bdi dir="ltr">{order.customer_phone}</bdi>
          </a>
        </InfoBox>
        <InfoBox label={t("wilaya")}>{order.wilaya || "—"}</InfoBox>
        <InfoBox label={t("payment")}>{tp(order.payment_method)}</InfoBox>
      </div>
      <p className="text-label text-secondary">
        {t("history", {
          orders: order.customer.orders,
          delivered: order.customer.delivered,
          cancelled: order.customer.cancelled,
        })}{" "}
        · {order.customer.email}
      </p>
    </SectionCard>
  );
}

function Row({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <>
      <dt className="text-secondary">{label}</dt>
      <dd className="text-end text-primary">{children}</dd>
    </>
  );
}

function OrderInfoCard({ order, locale }: { order: AdminOrder; locale: string }) {
  const t = useTranslations("orders.detail");
  const ship = order.shipping;
  const address = [ship.street, ship.commune?.name, ship.wilaya?.name, ship.postcode]
    .filter(Boolean)
    .join(", ");
  const money = (value: string) => formatPrice(value, { locale, currency: order.currency });
  return (
    <SectionCard title={t("details")}>
      <dl className="grid grid-cols-[auto_1fr] gap-x-6 gap-y-3 text-body-2">
        <Row label={t("number")}>{order.number}</Row>
        <Row label={t("date")}>{formatDate(order.created_at, locale)}</Row>
        <Row label={t("address")}>{address || "—"}</Row>
        <Row label={t("deliveryService")}>Yalidine</Row>
        <Row label={t("deliveryMode")}>
          {ship.mode === "stopdesk" ? t("modeStopdesk") : t("modeHome")}
          {ship.stopdesk?.name ? ` — ${ship.stopdesk.name}` : ""}
        </Row>
        {order.tracking_number && <Row label={t("tracking")}>{order.tracking_number}</Row>}
        {order.notes && <Row label={t("notes")}>{order.notes}</Row>}
        <Row label={t("subtotal")}>{money(order.subtotal)}</Row>
        <Row label={t("shippingFee")}>{money(order.shipping_fee)}</Row>
        {Number(order.discount) > 0 && (
          <Row
            label={
              order.discount_label ? `${t("discount")} (${order.discount_label})` : t("discount")
            }
          >
            - {money(order.discount)}
          </Row>
        )}
        <dt className="self-center text-secondary">{t("total")}</dt>
        <dd className="text-end text-headline-3 font-semibold text-highlight">{money(order.total)}</dd>
      </dl>
    </SectionCard>
  );
}

function ItemsTable({ order, locale }: { order: AdminOrder; locale: string }) {
  const t = useTranslations("orders.detail");
  const money = (value: string) => formatPrice(value, { locale, currency: order.currency });
  return (
    <div className="overflow-x-auto rounded-lg border border-primary bg-surface">
      <Table>
        <TableHeader>
          <TableRow className="bg-secondary">
            <TableHead>{t("product")}</TableHead>
            <TableHead>{t("unitPrice")}</TableHead>
            <TableHead>{t("qty")}</TableHead>
            <TableHead>{t("lineTotal")}</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {order.items.map((item) => {
            const options = Object.values(item.options).filter(Boolean).join(" / ");
            return (
              <TableRow key={item.id}>
                <TableCell>
                  <span className="flex items-center gap-3">
                    <Thumbnail src={item.image} alt={item.name} />
                    <span className="flex flex-col">
                      <span className="font-medium text-primary">{item.name}</span>
                      <span className="text-label text-secondary">
                        {[item.category, options].filter(Boolean).join(" · ")}
                        {item.is_backorder && ` · ${t("backorder")}`}
                      </span>
                    </span>
                  </span>
                </TableCell>
                <TableCell className="whitespace-nowrap">{money(item.unit_price)}</TableCell>
                <TableCell>×{item.quantity}</TableCell>
                <TableCell className="font-medium whitespace-nowrap">
                  {money(item.line_total)}
                </TableCell>
              </TableRow>
            );
          })}
        </TableBody>
      </Table>
    </div>
  );
}

const NEXT_STATUS_KEYS = {
  preparing: "toPreparing",
  out_for_delivery: "toOutForDelivery",
  delivered: "toDelivered",
} as const satisfies Partial<Record<OrderStatus, string>>;

function nextStatusKey(status: OrderStatus) {
  return status in NEXT_STATUS_KEYS
    ? NEXT_STATUS_KEYS[status as keyof typeof NEXT_STATUS_KEYS]
    : "toPreparing";
}

function StatusPanel({ order }: { order: AdminOrder }) {
  const t = useTranslations("orders.detail");
  const action = useOrderAction(order.id);
  const [cancelOpen, setCancelOpen] = useState(false);
  const [shipOpen, setShipOpen] = useState(false);
  const { actions } = order;

  const run = async (input: OrderAction, success: string) => {
    try {
      await action.mutateAsync(input);
      toast.success(success);
      return true;
    } catch (error) {
      toast.error(errorMessage(error, t("actionError")));
      return false;
    }
  };

  const nextStatuses = actions.next_statuses.filter(
    (status) => status !== "confirmed" && status !== "shipped",
  );
  const hasAction =
    actions.confirm || actions.cancel || actions.can_ship || nextStatuses.length > 0;

  return (
    <SectionCard title={t("statusTitle")}>
      {order.status === "cancelled" && (
        <p className="text-body-3 text-secondary">
          {t(order.cancelled_by === "customer" ? "cancelledByCustomer" : "cancelledByAdmin")}
          {order.cancel_reason_label && ` — ${order.cancel_reason_label}`}
          {order.cancel_note && ` : ${order.cancel_note}`}
        </p>
      )}
      {actions.payment_blocked && (
        <p className="rounded-md bg-alert-warning-bg px-3 py-2 text-body-3 text-alert-warning-text">
          {t("paymentBlocked")}{" "}
          <Link href="/validations?tab=to_confirm" className="underline">
            {t("goToValidations")}
          </Link>
        </p>
      )}
      {!hasAction && order.status !== "cancelled" && (
        <p className="text-body-3 text-secondary">{t("noAction")}</p>
      )}
      <div className="flex flex-col gap-3">
        {actions.confirm && (
          <Button
            size="lg"
            disabled={action.isPending}
            onClick={() => run({ type: "confirm" }, t("confirmed"))}
          >
            {t("confirm")}
          </Button>
        )}
        {nextStatuses.map((status) => (
          <Button
            key={status}
            size="lg"
            disabled={action.isPending || (status === "preparing" && actions.payment_blocked)}
            onClick={() => run({ type: "status", status }, t("statusUpdated"))}
          >
            {t(nextStatusKey(status))}
          </Button>
        ))}
        {actions.can_ship && (
          <Button size="lg" disabled={action.isPending} onClick={() => setShipOpen(true)}>
            <Truck data-icon="inline-start" />
            {t("ship")}
          </Button>
        )}
        {actions.cancel && (
          <Button
            size="lg"
            variant="outline"
            disabled={action.isPending}
            onClick={() => setCancelOpen(true)}
          >
            {t("cancel")}
          </Button>
        )}
      </div>
      <ReasonDialog
        open={cancelOpen}
        onOpenChange={setCancelOpen}
        title={t("cancelTitle", { number: order.number })}
        description={t("cancelDescription")}
        label={t("cancelReason")}
        confirmLabel={t("cancelConfirm")}
        pending={action.isPending}
        onConfirm={async (reason) => {
          if (await run({ type: "cancel", reason }, t("cancelled"))) setCancelOpen(false);
        }}
      />
      <ShipDialog
        open={shipOpen}
        onOpenChange={setShipOpen}
        pending={action.isPending}
        onConfirm={async (tracking) => {
          if (await run({ type: "ship", tracking_number: tracking }, t("shipped"))) {
            setShipOpen(false);
          }
        }}
      />
    </SectionCard>
  );
}

function ShipDialog({
  open,
  onOpenChange,
  pending,
  onConfirm,
}: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  pending: boolean;
  onConfirm: (tracking: string) => Promise<void>;
}) {
  const t = useTranslations("orders.detail");
  const tc = useTranslations("common");
  const [tracking, setTracking] = useState("");
  return (
    <Dialog
      open={open}
      onOpenChange={(next) => {
        if (!next) setTracking("");
        onOpenChange(next);
      }}
    >
      <DialogContent>
        <form
          className="flex flex-col gap-4"
          onSubmit={(event) => {
            event.preventDefault();
            void onConfirm(tracking.trim());
          }}
        >
          <DialogHeader>
            <DialogTitle>{t("shipTitle")}</DialogTitle>
            <DialogDescription>{t("shipDescription")}</DialogDescription>
          </DialogHeader>
          <FormField id="tracking_number" label={t("trackingLabel")} hint={t("trackingHint")}>
            <Input
              id="tracking_number"
              value={tracking}
              maxLength={64}
              onChange={(event) => setTracking(event.target.value)}
            />
          </FormField>
          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              disabled={pending}
              onClick={() => onOpenChange(false)}
            >
              {tc("cancel")}
            </Button>
            <Button type="submit" disabled={pending}>
              {t("shipConfirm")}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}

function PaymentPanel({
  order,
  locale,
  onView,
}: {
  order: AdminOrder;
  locale: string;
  onView: (receipt: Receipt) => void;
}) {
  const t = useTranslations("orders.detail");
  const receipt = order.receipt;
  return (
    <SectionCard
      title={t("paymentTitle")}
      action={<PaymentStatusBadge status={order.payment_status} />}
    >
      {receipt ? (
        <div className="flex flex-col gap-2 text-body-3">
          <div className="flex items-center justify-between gap-2">
            <span className="text-secondary">
              {t("receiptSubmitted", { date: formatDateTime(receipt.submitted_at, locale) })}
            </span>
            <ReceiptStatusBadge status={receipt.status} />
          </div>
          {receipt.rejection_reason && (
            <p className="text-error">
              {t("rejectionReason", { reason: receipt.rejection_reason })}
            </p>
          )}
          <div className="flex gap-2">
            <Button variant="link" className="px-0" onClick={() => onView(receipt)}>
              {t("seeReceipt")}
            </Button>
            {receipt.status === "pending" && (
              <Button variant="link" asChild className="px-0">
                <Link href="/validations?tab=to_confirm">{t("goToValidations")}</Link>
              </Button>
            )}
          </div>
        </div>
      ) : (
        <p className="text-body-3 text-secondary">{t("noReceipt")}</p>
      )}
    </SectionCard>
  );
}

function Timeline({ order, locale }: { order: AdminOrder; locale: string }) {
  const t = useTranslations("orders.detail");
  const ts = useTranslations("orders.timeline");
  return (
    <SectionCard title={t("progress")}>
      <ol className="flex flex-col">
        {order.timeline.map((step, index) => {
          const last = index === order.timeline.length - 1;
          const cancelled = step.status === "cancelled";
          return (
            <li key={step.status} className="flex gap-3">
              <span className="flex flex-col items-center">
                <span
                  className={cn(
                    "flex size-7 items-center justify-center rounded-full border",
                    !step.done && "border-primary text-icon-tertiary",
                    step.done && !cancelled && "border-main text-icon-main",
                    cancelled && "border-error text-icon-error",
                  )}
                >
                  {step.done ? (
                    <Check className="size-4" aria-hidden />
                  ) : (
                    <CircleDot className="size-3" aria-hidden />
                  )}
                </span>
                {!last && (
                  <span className={cn("w-px flex-1", step.done ? "bg-main" : "bg-tertiary")} />
                )}
              </span>
              <span className="flex flex-col pb-5">
                <span className={cn("text-body-2", step.done ? "text-primary" : "text-tertiary")}>
                  {ts(step.status)}
                </span>
                <span className={cn("text-body-3", step.done ? "text-secondary" : "text-light")}>
                  {step.at ? formatDateTime(step.at, locale) : ts("pending")}
                </span>
              </span>
            </li>
          );
        })}
      </ol>
    </SectionCard>
  );
}
