"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { ArrowLeft, ChevronRight } from "lucide-react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";
import { useId, useState } from "react";
import { useForm } from "react-hook-form";
import { toast } from "sonner";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { usePageMeta } from "@/components/layout/page-meta";
import { ConfirmDialog } from "@/components/shared/confirm-dialog";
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
import { Skeleton } from "@/components/ui/skeleton";
import { Textarea } from "@/components/ui/textarea";
import { OrderStatusBadge } from "@/features/orders/components/order-status-badge";
import type { AdminOrderRow } from "@/features/orders/types";
import { formatDate, formatDateTime, formatPrice } from "@/lib/format";
import { errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useCustomer, useCustomerOrders, useSetCustomerActive } from "../hooks";
import { deactivateSchema, type DeactivateValues } from "../schemas";
import type { CustomerDetail as Customer, CustomerInterest } from "../types";
import { CustomerStatusBadge } from "./customer-list";

const ORDERS_PER_PAGE = 10;

/** Fiche client (pas de maquette) : informations, statistiques, adresses, commandes. */
export function CustomerDetail({ customerId }: { customerId: string }) {
  const t = useTranslations("customers.detail");
  const tc = useTranslations("common");
  const { data: customer, isLoading, isError, refetch } = useCustomer(customerId);

  if (isLoading) {
    return (
      <div className="grid grid-cols-3 gap-6">
        <Skeleton className="col-span-2 h-96" />
        <Skeleton className="h-96" />
      </div>
    );
  }
  if (isError || !customer) {
    return <ErrorState title={t("loadError")} retryLabel={tc("retry")} onRetry={() => refetch()} />;
  }
  return <CustomerDetailView customer={customer} />;
}

function CustomerDetailView({ customer }: { customer: Customer }) {
  const t = useTranslations("customers.detail");
  const tn = useTranslations("nav");
  const locale = useLocale();

  usePageMeta({
    title: tn("customers"),
    crumbs: [
      { label: tn("dashboard"), href: "/dashboard" },
      { label: tn("customers"), href: "/customers" },
    ],
  });

  const stats = [
    { label: t("stats.orders"), value: String(customer.stats.orders) },
    { label: t("stats.delivered"), value: String(customer.stats.delivered) },
    { label: t("stats.cancelled"), value: String(customer.stats.cancelled) },
    { label: t("stats.inProgress"), value: String(customer.stats.in_progress) },
    { label: t("stats.totalSpent"), value: formatPrice(customer.stats.total_spent, { locale }) },
    {
      label: t("stats.averageOrder"),
      value: formatPrice(customer.stats.average_order_value, { locale }),
    },
  ];

  return (
    <div className="flex flex-col gap-6">
      <div className="flex items-center justify-between gap-4">
        <nav aria-label={t("breadcrumb")} className="flex items-center gap-2 text-body-2">
          <Link href="/customers" className="flex items-center gap-2 text-main hover:underline">
            <ArrowLeft className="size-5" aria-hidden />
            {tn("customers")}
          </Link>
          <ChevronRight className="size-4 text-icon-secondary" aria-hidden />
          <span className="text-body-3 text-secondary">{customer.full_name || customer.email}</span>
          <CustomerStatusBadge status={customer.status} />
        </nav>
        {customer.status !== "deleted" && <ActivationAction customer={customer} />}
      </div>

      <div className="grid grid-cols-3 items-start gap-6">
        <div className="col-span-2 flex flex-col gap-6">
          <SectionCard title={t("statsTitle")}>
            <dl className="grid grid-cols-3 gap-6">
              {stats.map((stat) => (
                <div key={stat.label} className="flex flex-col gap-1">
                  <dt className="text-body-3 text-secondary">{stat.label}</dt>
                  <dd className="text-headline-3 font-medium text-primary">{stat.value}</dd>
                </div>
              ))}
            </dl>
          </SectionCard>
          <CustomerOrders customerId={customer.id} />
        </div>
        <div className="flex flex-col gap-6">
          <SectionCard title={t("infoTitle")}>
            <dl className="flex flex-col gap-4 text-body-3">
              <Info label={t("info.name")} value={customer.full_name} />
              <Info label={t("info.email")} value={customer.email} />
              <Info label={t("info.phone")} value={customer.phone} />
              <Info
                label={t("info.verified")}
                value={customer.is_verified ? t("info.yes") : t("info.no")}
              />
              <Info label={t("info.createdAt")} value={formatDate(customer.created_at, locale)} />
              <Info
                label={t("info.lastLogin")}
                value={customer.last_login ? formatDateTime(customer.last_login, locale) : ""}
              />
              <Info label={t("info.sessions")} value={String(customer.active_sessions)} />
            </dl>
          </SectionCard>
          <SectionCard title={t("addressesTitle")}>
            {customer.addresses.length === 0 ? (
              <p className="text-body-3 text-secondary">{t("noAddress")}</p>
            ) : (
              <ul className="flex flex-col gap-4">
                {customer.addresses.map((address) => (
                  <li key={address.id} className="flex flex-col gap-0.5 text-body-3">
                    <span className="font-medium text-primary">
                      {address.full_name}
                      {address.is_default && (
                        <span className="ms-2 text-label text-main">{t("defaultAddress")}</span>
                      )}
                    </span>
                    <span className="text-secondary">{address.street}</span>
                    <span className="text-secondary">
                      {address.postcode} {address.commune}, {address.wilaya}
                    </span>
                    <span className="text-secondary">
                      <bdi dir="ltr">{address.phone}</bdi>
                    </span>
                  </li>
                ))}
              </ul>
            )}
          </SectionCard>
          <SectionCard title={t("childrenTitle")}>
            {(customer.children ?? []).length === 0 ? (
              <p className="text-body-3 text-secondary">{t("noChildren")}</p>
            ) : (
              <ul className="flex flex-col gap-2">
                {(customer.children ?? []).map((child, index) => (
                  <li
                    key={child.id}
                    className="flex items-center justify-between gap-4 text-body-3"
                  >
                    <span className="font-medium text-primary">
                      {child.first_name || t("childUnnamed", { index: index + 1 })}
                    </span>
                    <span className="text-secondary">
                      {t(`childGender.${child.gender}`)} ·{" "}
                      {t("childAge", { range: child.age_range })}
                    </span>
                  </li>
                ))}
              </ul>
            )}
          </SectionCard>
          <SectionCard title={t("interestsTitle")}>
            {(customer.interests ?? []).length === 0 ? (
              <p className="text-body-3 text-secondary">{t("noInterests")}</p>
            ) : (
              <ul className="flex flex-wrap gap-2">
                {(customer.interests ?? []).map((interest) => (
                  <li
                    key={interest.slug}
                    className="rounded-full bg-highlight-subtle px-3 py-1 text-label text-highlight"
                  >
                    {interestName(interest, locale)}
                  </li>
                ))}
              </ul>
            )}
          </SectionCard>
        </div>
      </div>
    </div>
  );
}

function interestName(interest: CustomerInterest, locale: string) {
  if (locale === "en" && interest.name_en) return interest.name_en;
  if (locale === "ar" && interest.name_ar) return interest.name_ar;
  return interest.name;
}

function Info({ label, value }: { label: string; value: string }) {
  return (
    <div className="flex items-center justify-between gap-4">
      <dt className="text-secondary">{label}</dt>
      <dd className="text-end text-primary">
        <bdi>{value || "—"}</bdi>
      </dd>
    </div>
  );
}

function CustomerOrders({ customerId }: { customerId: string }) {
  const t = useTranslations("customers.detail.orders");
  const locale = useLocale();
  const router = useRouter();
  const [page, setPage] = useState(1);
  const { data, isLoading, isError, refetch } = useCustomerOrders(customerId, {
    page,
    limit: ORDERS_PER_PAGE,
  });

  const columns: Column<AdminOrderRow>[] = [
    {
      id: "number",
      header: t("columns.number"),
      cell: (row) => (
        <Link
          href={`/orders/${row.id}`}
          className="text-main hover:underline"
          onClick={(event) => event.stopPropagation()}
        >
          <bdi dir="ltr">#{row.number}</bdi>
        </Link>
      ),
      className: "whitespace-nowrap",
    },
    {
      id: "date",
      header: t("columns.date"),
      cell: (row) => formatDate(row.created_at, locale),
      className: "whitespace-nowrap",
    },
    { id: "wilaya", header: t("columns.wilaya"), cell: (row) => row.wilaya || "—" },
    {
      id: "status",
      header: t("columns.status"),
      cell: (row) => <OrderStatusBadge status={row.status} />,
    },
    {
      id: "total",
      header: t("columns.total"),
      cell: (row) => formatPrice(row.total, { locale, currency: row.currency }),
      className: "whitespace-nowrap font-medium",
    },
  ];

  return (
    <SectionCard title={t("title")} bodyClassName="p-0 pt-5">
      <DataTable
        columns={columns}
        rows={data?.data}
        getRowId={(row) => row.id}
        isLoading={isLoading}
        isError={isError}
        onRetry={() => refetch()}
        onRowClick={(row) => router.push(`/orders/${row.id}`)}
        emptyTitle={t("empty")}
        className="rounded-none rounded-b-lg border-x-0 border-b-0"
        pagination={
          data && data.meta.total > ORDERS_PER_PAGE
            ? { page, limit: ORDERS_PER_PAGE, total: data.meta.total, onPageChange: setPage }
            : undefined
        }
      />
    </SectionCard>
  );
}

function ActivationAction({ customer }: { customer: Customer }) {
  const t = useTranslations("customers.detail.activation");
  const tc = useTranslations("common");
  const mutation = useSetCustomerActive(customer.id);
  const [open, setOpen] = useState(false);

  const submit = async (active: boolean, reason?: string) => {
    try {
      await mutation.mutateAsync({ active, reason });
      toast.success(active ? t("activated") : t("deactivated"));
      setOpen(false);
    } catch (error) {
      toast.error(errorMessage(error, t("error")));
    }
  };

  if (!customer.is_active) {
    return (
      <ConfirmDialog
        open={open}
        onOpenChange={setOpen}
        trigger={<Button variant="outline">{t("activate")}</Button>}
        title={t("activateTitle")}
        description={t("activateDescription")}
        confirmLabel={t("activate")}
        cancelLabel={tc("cancel")}
        pending={mutation.isPending}
        onConfirm={() => void submit(true)}
      />
    );
  }
  return (
    <>
      <Button variant="destructive" onClick={() => setOpen(true)}>
        {t("deactivate")}
      </Button>
      <DeactivateDialog
        open={open}
        onOpenChange={setOpen}
        pending={mutation.isPending}
        onConfirm={(reason) => submit(false, reason)}
      />
    </>
  );
}

function DeactivateDialog({
  open,
  onOpenChange,
  pending,
  onConfirm,
}: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  pending: boolean;
  onConfirm: (reason: string) => Promise<void>;
}) {
  const t = useTranslations("customers.detail.activation");
  const tc = useTranslations("common");
  const id = useId();
  const translateError = useFieldErrorMessage();
  const form = useForm<DeactivateValues>({
    resolver: zodResolver(deactivateSchema),
    defaultValues: { reason: "" },
  });
  const error = translateError(form.formState.errors.reason?.message);

  const close = (next: boolean) => {
    if (!next) form.reset();
    onOpenChange(next);
  };

  return (
    <Dialog open={open} onOpenChange={close}>
      <DialogContent>
        <form
          noValidate
          className="flex flex-col gap-4"
          onSubmit={form.handleSubmit(async ({ reason }) => {
            await onConfirm(reason);
          })}
        >
          <DialogHeader>
            <DialogTitle>{t("deactivateTitle")}</DialogTitle>
            <DialogDescription>{t("deactivateDescription")}</DialogDescription>
          </DialogHeader>
          <FormField id={id} label={t("reason")} error={error}>
            <Textarea id={id} rows={3} aria-invalid={Boolean(error)} {...form.register("reason")} />
          </FormField>
          <DialogFooter>
            <Button type="button" variant="outline" disabled={pending} onClick={() => close(false)}>
              {tc("cancel")}
            </Button>
            <Button type="submit" variant="destructive" disabled={pending}>
              {t("deactivate")}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
