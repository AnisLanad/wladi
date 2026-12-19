"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import {
  ArrowLeft,
  Check,
  ChevronRight,
  CircleAlert,
  CornerDownLeft,
  GripVertical,
  House,
  X,
  type LucideIcon,
} from "lucide-react";
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";
import { useId } from "react";
import { Controller, useForm, type UseFormReturn } from "react-hook-form";
import { toast } from "sonner";

import { usePageMeta } from "@/components/layout/page-meta";
import { FormField } from "@/components/shared/form-field";
import { SectionCard } from "@/components/shared/section-card";
import { ErrorState } from "@/components/shared/states";
import { Button } from "@/components/ui/button";
import { Checkbox } from "@/components/ui/checkbox";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Skeleton } from "@/components/ui/skeleton";
import { Textarea } from "@/components/ui/textarea";
import { fromLocalInput } from "@/features/catalog/datetime";
import { OrderStatusBadge } from "@/features/orders/components/order-status-badge";
import { useWilayas } from "@/features/settings/hooks";
import { ApiError } from "@/lib/api";
import { formatDate, formatDateTime, formatPrice } from "@/lib/format";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";
import { cn } from "@/lib/utils";

import {
  useCommunes,
  useConfirmation,
  useNextConfirmation,
  useReleaseConfirmation,
  useSaveCallResult,
} from "../hooks";
import { callResultSchema, type CallResultInput, type CallResultValues } from "../schemas";
import {
  CALL_RESULTS,
  type CallResult,
  type CallResultPayload,
  type ConfirmationDetail,
} from "../types";

const RESULT_ICONS: Record<CallResult, LucideIcon> = {
  confirmed: Check,
  cancelled_by_client: X,
  unreachable: CircleAlert,
  wrong_number: GripVertical,
  callback_requested: CornerDownLeft,
  address_change_requested: House,
};

const RESULT_ICON_TONES: Record<CallResult, string> = {
  confirmed: "text-icon-success",
  cancelled_by_client: "text-icon-error",
  unreachable: "text-icon-warning",
  wrong_number: "text-icon-main",
  callback_requested: "text-icon-primary",
  address_change_requested: "text-icon-secondary",
};

/** Fiche « Order to be confirmed » (Figma 29:10656), en mode file d'appels si `?queue=1`. */
export function ConfirmationCall({ orderId }: { orderId: string }) {
  const t = useTranslations("confirmations.call");
  const tc = useTranslations("common");
  const { data, isLoading, isError, refetch } = useConfirmation(orderId);

  if (isLoading) {
    return (
      <div className="grid grid-cols-2 gap-6">
        <Skeleton className="h-[28rem]" />
        <Skeleton className="h-[28rem]" />
      </div>
    );
  }
  if (isError || !data) {
    return <ErrorState title={t("loadError")} retryLabel={tc("retry")} onRetry={() => refetch()} />;
  }
  // `key` : formulaire réinitialisé à chaque commande de la file.
  return <ConfirmationCallView key={`${data.id}-${data.version}`} order={data} />;
}

function toFormValues(order: ConfirmationDetail): CallResultInput {
  const ship = order.shipping;
  return {
    result: undefined as unknown as CallResult,
    notes: "",
    callback_at: "",
    first_name: ship.first_name ?? "",
    last_name: ship.last_name ?? "",
    phone: ship.phone ?? order.customer_phone,
    wilaya_code: ship.wilaya ? String(ship.wilaya.code) : "",
    commune_id: ship.commune ? String(ship.commune.id) : "",
    street: ship.street ?? "",
    postcode: ship.postcode ?? "",
    confirm_after_update: true,
  };
}

function toPayload(values: CallResultValues, version: string): CallResultPayload {
  const payload: CallResultPayload = { result: values.result, notes: values.notes, version };
  if (values.result === "callback_requested") {
    payload.callback_at = fromLocalInput(values.callback_at);
  }
  if (values.result === "address_change_requested") {
    payload.address = {
      first_name: values.first_name,
      last_name: values.last_name,
      phone: values.phone,
      wilaya_code: Number(values.wilaya_code),
      commune_id: Number(values.commune_id),
      street: values.street,
      postcode: values.postcode,
    };
    payload.confirm_after_update = values.confirm_after_update;
  }
  return payload;
}

function ConfirmationCallView({ order }: { order: ConfirmationDetail }) {
  const t = useTranslations("confirmations.call");
  const tn = useTranslations("nav");
  const tc = useTranslations("common");
  const locale = useLocale();
  const router = useRouter();
  const searchParams = useSearchParams();
  const queueMode = searchParams.get("queue") === "1";
  const skipped = (searchParams.get("skip") ?? "").split(",").filter(Boolean);
  const formId = useId();
  const translateError = useFieldErrorMessage();

  const save = useSaveCallResult(order.id);
  const next = useNextConfirmation();
  const release = useReleaseConfirmation();

  usePageMeta({
    title: tn("confirmations"),
    crumbs: [
      { label: tn("dashboard"), href: "/dashboard" },
      { label: tn("confirmations"), href: "/confirmations" },
    ],
  });

  const form = useForm<CallResultInput, unknown, CallResultValues>({
    resolver: zodResolver(callResultSchema),
    defaultValues: toFormValues(order),
  });
  const result = form.watch("result");
  const pending = order.status === "received";
  const busy = save.isPending || next.isPending;

  const goToNext = async (exclude: string[]) => {
    const upcoming = await next.mutateAsync(exclude);
    if (!upcoming.order) {
      toast.success(t("queueDone"));
      router.push("/confirmations");
      return;
    }
    const skip = exclude.filter((id) => id !== upcoming.order?.id);
    const query = new URLSearchParams({ queue: "1" });
    if (skip.length) query.set("skip", skip.join(","));
    router.replace(`/confirmations/${upcoming.order.id}?${query.toString()}`);
  };

  const onSubmit = form.handleSubmit(async (values) => {
    try {
      const saved = await save.mutateAsync(toPayload(values, order.version));
      toast.success(t(`saved.${values.result}`, { number: saved.number }));
      if (queueMode) await goToNext(skipped);
    } catch (error) {
      if (error instanceof ApiError && error.status === 409) {
        toast.error(errorMessage(error, t("conflict")));
        return;
      }
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  const skip = async () => {
    release.mutate(order.id);
    try {
      await goToNext([...skipped, order.id]);
    } catch (error) {
      toast.error(errorMessage(error, t("queueError")));
    }
  };

  return (
    <div className="flex flex-col gap-6">
      <nav aria-label={t("breadcrumb")} className="flex items-center gap-2">
        <Link
          href="/confirmations"
          onClick={() => pending && release.mutate(order.id)}
          className="flex items-center gap-3 text-body-1 font-medium text-main hover:underline"
        >
          <ArrowLeft className="size-5" aria-hidden />
          {tn("confirmations")}
        </Link>
        <ChevronRight className="size-4 text-icon-secondary" aria-hidden />
        <span className="text-body-3 text-secondary">
          <bdi dir="ltr">#{order.number}</bdi>
        </span>
        {queueMode && (
          <span className="ms-auto text-body-3 text-success" role="status">
            {t("queueMode")}
          </span>
        )}
      </nav>

      {order.locked_by && (
        <p
          role="alert"
          className="rounded-lg border border-warning bg-alert-warning-bg px-5 py-3 text-body-3 text-alert-warning-text"
        >
          {t("lockedBy", { user: order.locked_by })}
        </p>
      )}

      <div className="grid grid-cols-2 items-start gap-6">
        <div className="flex flex-col gap-4">
          <OrderCard order={order} locale={locale} />
          <HistoryCard order={order} />
          <AttemptsCard order={order} locale={locale} />
        </div>

        <div className="flex flex-col gap-4">
          {pending ? (
            <form id={formId} onSubmit={onSubmit} noValidate className="flex flex-col gap-4">
              <SectionCard title={t("callResult")} bodyClassName="gap-3 pt-3">
                <Controller
                  control={form.control}
                  name="result"
                  render={({ field }) => (
                    <div
                      role="radiogroup"
                      aria-label={t("callResult")}
                      className="flex flex-col gap-3"
                    >
                      {CALL_RESULTS.map((value) => {
                        const Icon = RESULT_ICONS[value];
                        const checked = field.value === value;
                        return (
                          <button
                            key={value}
                            type="button"
                            role="radio"
                            aria-checked={checked}
                            onClick={() => field.onChange(value)}
                            className={cn(
                              "flex items-center gap-3 rounded-lg border px-3 py-4 text-start text-body-2 transition-colors",
                              checked
                                ? "border-2 border-main bg-main-subtle text-main"
                                : "border-primary bg-surface text-secondary hover:bg-secondary",
                            )}
                          >
                            <Icon
                              className={cn(
                                "size-5",
                                checked ? "text-icon-main" : RESULT_ICON_TONES[value],
                              )}
                              aria-hidden
                            />
                            {t(`results.${value}`)}
                          </button>
                        );
                      })}
                    </div>
                  )}
                />
                {form.formState.errors.result && (
                  <p role="alert" className="text-label text-error">
                    {translateError(form.formState.errors.result.message)}
                  </p>
                )}
                {result === "callback_requested" && (
                  <FormField
                    id="callback_at"
                    label={t("callbackAt")}
                    error={translateError(form.formState.errors.callback_at?.message)}
                    required
                  >
                    <Input
                      id="callback_at"
                      type="datetime-local"
                      aria-invalid={Boolean(form.formState.errors.callback_at)}
                      {...form.register("callback_at")}
                    />
                  </FormField>
                )}
                {result === "unreachable" || result === "wrong_number" ? (
                  <p className="text-label text-secondary">
                    {t("attemptsLeft", {
                      done: order.confirmation_attempts + 1,
                      max: order.workflow.max_attempts_before_cancellation,
                    })}
                  </p>
                ) : null}
                {result === "address_change_requested" && <AddressFields form={form} />}
              </SectionCard>

              <SectionCard title={t("notes")}>
                <Textarea
                  id="notes"
                  rows={4}
                  placeholder={t("notesPlaceholder")}
                  aria-label={t("notes")}
                  aria-invalid={Boolean(form.formState.errors.notes)}
                  {...form.register("notes")}
                />
                {form.formState.errors.notes && (
                  <p role="alert" className="text-label text-error">
                    {translateError(form.formState.errors.notes.message)}
                  </p>
                )}
              </SectionCard>

              <div className="flex gap-3">
                {queueMode && (
                  <Button type="button" variant="outline" size="lg" onClick={skip} disabled={busy}>
                    {t("skip")}
                  </Button>
                )}
                <Button type="submit" size="lg" className="flex-1" disabled={busy || !result}>
                  {queueMode ? t("saveAndNext") : t("save")}
                  <ChevronRight data-icon="inline-end" />
                </Button>
              </div>
            </form>
          ) : (
            <SectionCard title={t("callResult")}>
              <p className="flex items-center gap-2 text-body-3 text-secondary">
                {t("alreadyProcessed")}
                <OrderStatusBadge status={order.status} />
              </p>
              <div className="flex gap-3">
                <Button variant="outline" asChild>
                  <Link href={`/orders/${order.id}`}>{t("openOrder")}</Link>
                </Button>
                {queueMode && (
                  <Button onClick={() => goToNext(skipped)} disabled={busy}>
                    {t("next")}
                    <ChevronRight data-icon="inline-end" />
                  </Button>
                )}
              </div>
            </SectionCard>
          )}
        </div>
      </div>
    </div>
  );
}

function InfoBox({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="flex min-w-0 flex-1 flex-col gap-0.5 rounded-sm border border-primary bg-page p-3">
      <span className="text-label text-tertiary">{label}</span>
      <span className="truncate text-body-2 text-primary">{children}</span>
    </div>
  );
}

function OrderCard({ order, locale }: { order: ConfirmationDetail; locale: string }) {
  const t = useTranslations("confirmations.call");
  const tp = useTranslations("orders.paymentMethod");
  const ship = order.shipping;
  const address = [ship.street, ship.commune?.name, ship.postcode].filter(Boolean).join(", ");
  return (
    <SectionCard title={t("orderToConfirm")}>
      <div className="flex items-start justify-between gap-4">
        <div className="flex min-w-0 flex-col">
          <p className="truncate text-headline-2 font-bold text-primary">{order.customer_name}</p>
          <a href={`tel:${order.customer_phone}`} className="text-body-1 text-main hover:underline">
            <bdi dir="ltr">{order.customer_phone}</bdi>
          </a>
        </div>
        <div className="flex flex-col items-end">
          <p className="text-body-1 font-bold whitespace-nowrap text-primary">
            {formatPrice(order.total, { locale, currency: order.currency })}
          </p>
          <p className="text-label text-tertiary">{t("items", { count: order.item_count })}</p>
        </div>
      </div>
      <div className="flex gap-2">
        <InfoBox label={t("wilaya")}>{order.wilaya || "—"}</InfoBox>
        <InfoBox label={t("number")}>{order.number}</InfoBox>
        <InfoBox label={t("payment")}>{tp(order.payment_method)}</InfoBox>
        <InfoBox label={t("date")}>{formatDate(order.created_at, locale)}</InfoBox>
      </div>
      <div className="flex flex-col gap-1 rounded-sm border border-primary bg-page p-3">
        <span className="text-label text-tertiary">{t("address")}</span>
        <span className="text-body-3 text-primary">{address || "—"}</span>
        <span className="text-label text-secondary">
          {ship.mode_label}
          {ship.stopdesk?.name ? ` · ${ship.stopdesk.name}` : ""}
        </span>
      </div>
      <ul className="flex flex-col gap-1 text-body-3 text-secondary">
        {order.items.map((item) => (
          <li key={item.id} className="flex justify-between gap-3">
            <span className="truncate">
              {item.quantity} × {item.name}
              {item.size ? ` · ${item.size}` : ""}
              {item.color ? ` · ${item.color}` : ""}
            </span>
            <span className="whitespace-nowrap text-primary">
              {formatPrice(item.line_total, { locale, currency: order.currency })}
            </span>
          </li>
        ))}
      </ul>
    </SectionCard>
  );
}

function HistoryCard({ order }: { order: ConfirmationDetail }) {
  const t = useTranslations("confirmations.call");
  const { orders, delivered, cancelled } = order.customer;
  const reliable = delivered > 0 && cancelled === 0;
  const risky = cancelled > delivered;
  const stats = [
    { label: t("history.orders"), value: orders, tone: "text-primary" },
    { label: t("history.delivered"), value: delivered, tone: "text-success" },
    { label: t("history.cancelled"), value: cancelled, tone: "text-alert-error-text" },
  ];
  return (
    <section className="rounded-lg border border-primary bg-surface">
      <header className="flex items-center justify-between gap-4 p-6">
        <h2 className="text-body-1 font-medium text-primary">{t("history.title")}</h2>
        {(reliable || risky) && (
          <p className={cn("text-label", reliable ? "text-success" : "text-error")}>
            {reliable ? t("history.reliable") : t("history.risky")}
          </p>
        )}
      </header>
      <div className="grid grid-cols-3 border-t border-primary">
        {stats.map((stat, index) => (
          <div
            key={stat.label}
            className={cn(
              "flex items-end justify-between gap-2 px-6 py-3",
              index > 0 && "border-s border-primary",
            )}
          >
            <span className="self-start text-body-2 text-secondary">{stat.label}</span>
            <span className={cn("text-headline-2", stat.tone)}>{stat.value}</span>
          </div>
        ))}
      </div>
    </section>
  );
}

function AttemptsCard({ order, locale }: { order: ConfirmationDetail; locale: string }) {
  const t = useTranslations("confirmations.call");
  if (!order.attempts.length) return null;
  return (
    <SectionCard title={t("attemptsTitle", { count: order.attempts.length })}>
      <ol className="flex flex-col gap-3">
        {order.attempts.map((attempt) => (
          <li key={attempt.id} className="flex flex-col gap-0.5 border-s-2 border-main ps-3">
            <span className="text-body-3 text-primary">{t(`results.${attempt.result}`)}</span>
            <span className="text-label text-secondary">
              {formatDateTime(attempt.created_at, locale)}
              {attempt.admin ? ` · ${attempt.admin}` : ""}
            </span>
            {attempt.callback_at && (
              <span className="text-label text-main">
                {t("callbackOn", { date: formatDateTime(attempt.callback_at, locale) })}
              </span>
            )}
            {attempt.notes && <span className="text-label text-secondary">{attempt.notes}</span>}
          </li>
        ))}
      </ol>
    </SectionCard>
  );
}

function AddressFields({
  form,
}: {
  form: UseFormReturn<CallResultInput, unknown, CallResultValues>;
}) {
  const t = useTranslations("confirmations.call.addressForm");
  const translateError = useFieldErrorMessage();
  const { data: wilayas = [] } = useWilayas();
  const wilaya = form.watch("wilaya_code");
  const { data: communes = [], isLoading } = useCommunes(wilaya ? Number(wilaya) : undefined);
  const errors = form.formState.errors;
  const text = (name: "first_name" | "last_name" | "phone" | "street" | "postcode") => (
    <FormField id={name} label={t(name)} error={translateError(errors[name]?.message)}>
      <Input id={name} aria-invalid={Boolean(errors[name])} {...form.register(name)} />
    </FormField>
  );

  return (
    <div className="flex flex-col gap-4 rounded-lg border border-primary p-4">
      <div className="grid grid-cols-2 gap-3">
        {text("first_name")}
        {text("last_name")}
      </div>
      {text("phone")}
      <div className="grid grid-cols-2 gap-3">
        <FormField
          id="wilaya_code"
          label={t("wilaya")}
          error={translateError(errors.wilaya_code?.message)}
        >
          <Controller
            control={form.control}
            name="wilaya_code"
            render={({ field }) => (
              <Select
                value={field.value}
                onValueChange={(value) => {
                  field.onChange(value);
                  form.setValue("commune_id", "");
                }}
              >
                <SelectTrigger id="wilaya_code" className="w-full">
                  <SelectValue placeholder={t("choose")} />
                </SelectTrigger>
                <SelectContent>
                  {wilayas.map((item) => (
                    <SelectItem
                      key={item.code}
                      value={String(item.code)}
                      disabled={!item.is_delivered}
                    >
                      {String(item.code).padStart(2, "0")} - {item.name}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
        </FormField>
        <FormField
          id="commune_id"
          label={t("commune")}
          error={translateError(errors.commune_id?.message)}
        >
          <Controller
            control={form.control}
            name="commune_id"
            render={({ field }) => (
              <Select
                value={field.value}
                onValueChange={field.onChange}
                disabled={!wilaya || isLoading}
              >
                <SelectTrigger id="commune_id" className="w-full">
                  <SelectValue placeholder={t("choose")} />
                </SelectTrigger>
                <SelectContent>
                  {communes.map((item) => (
                    <SelectItem key={item.id} value={String(item.id)}>
                      {item.name}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
        </FormField>
      </div>
      {text("street")}
      {text("postcode")}
      <Controller
        control={form.control}
        name="confirm_after_update"
        render={({ field }) => (
          <div className="flex items-center gap-2">
            <Checkbox
              id="confirm_after_update"
              checked={field.value}
              onCheckedChange={(checked) => field.onChange(checked === true)}
            />
            <Label htmlFor="confirm_after_update" className="text-body-3 font-normal text-primary">
              {t("confirmAfterUpdate")}
            </Label>
          </div>
        )}
      />
      <p className="text-label text-secondary">{t("feeNotice")}</p>
    </div>
  );
}
