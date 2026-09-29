"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { X } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
import { useId, useMemo } from "react";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";

import { FormField } from "@/components/shared/form-field";
import { SectionCard } from "@/components/shared/section-card";
import { ErrorState } from "@/components/shared/states";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Separator } from "@/components/ui/separator";
import { Skeleton } from "@/components/ui/skeleton";
import { formatDateTime, formatPrice } from "@/lib/format";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useDeliverySettings, useUpdateDeliverySettings, useWilayas } from "../hooks";
import {
  deliverySettingsSchema,
  type DeliverySettingsInput,
  type DeliverySettingsValues,
} from "../schemas";
import type { DeliverySettings, Wilaya } from "../types";

/** « 600.00 » -> « 600 » : les montants sont saisis en dinars entiers sur la maquette. */
function amountInput(value: string | null): string {
  if (value === null) return "";
  return value.endsWith(".00") ? value.slice(0, -3) : value;
}

function toFormValues(settings: DeliverySettings): DeliverySettingsInput {
  return {
    home_delivery_fee: amountInput(settings.home_delivery_fee),
    stopdesk_fee: amountInput(settings.stopdesk_fee),
    free_delivery_from: amountInput(settings.free_delivery_from),
    home_delivery_days: settings.home_delivery_days,
    stopdesk_delivery_days: settings.stopdesk_delivery_days,
    excluded_wilayas: [...settings.excluded_wilayas].sort((a, b) => a - b),
  };
}

/** Settings › Delivery (Figma « Admin orders - 17 ») : tarifs, délais, wilayas exclues. */
export function DeliverySettingsForm() {
  const t = useTranslations("settings.delivery");
  const tc = useTranslations("common");
  const settings = useDeliverySettings();
  const wilayas = useWilayas();

  if (settings.isLoading || wilayas.isLoading) {
    return (
      <div className="grid grid-cols-3 gap-6">
        <Skeleton className="col-span-2 h-96" />
        <Skeleton className="h-64" />
      </div>
    );
  }
  if (settings.isError || !settings.data || wilayas.isError || !wilayas.data) {
    return (
      <ErrorState
        title={t("loadError")}
        retryLabel={tc("retry")}
        onRetry={() => {
          void settings.refetch();
          void wilayas.refetch();
        }}
      />
    );
  }
  return <DeliverySettingsEditor settings={settings.data} wilayas={wilayas.data} />;
}

function DeliverySettingsEditor({
  settings,
  wilayas,
}: {
  settings: DeliverySettings;
  wilayas: Wilaya[];
}) {
  const t = useTranslations("settings.delivery");
  const tc = useTranslations("common");
  const locale = useLocale();
  const formId = useId();
  const update = useUpdateDeliverySettings();

  const form = useForm<DeliverySettingsInput, unknown, DeliverySettingsValues>({
    resolver: zodResolver(deliverySettingsSchema),
    defaultValues: toFormValues(settings),
  });
  const { errors, isDirty } = form.formState;
  const values = form.watch();
  const translateError = useFieldErrorMessage();
  const fieldError = (key: keyof DeliverySettingsInput) => translateError(errors[key]?.message);

  const byCode = useMemo(() => new Map(wilayas.map((w) => [w.code, w])), [wilayas]);
  const excluded = values.excluded_wilayas ?? [];
  const available = wilayas.filter((w) => !excluded.includes(w.code));

  const onSubmit = form.handleSubmit(async (formValues) => {
    try {
      const saved = await update.mutateAsync(formValues);
      form.reset(toFormValues(saved));
      toast.success(t("saved"));
    } catch (error) {
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  const price = (value: string | undefined) => {
    const normalized = (value ?? "").replace(",", ".").replace(/\s/g, "");
    return normalized && Number.isFinite(Number(normalized))
      ? formatPrice(normalized, { locale })
      : "—";
  };
  const daysLabel = (value: string | undefined) => (value ? t("daysValue", { days: value }) : "—");

  return (
    <div className="grid grid-cols-3 items-start gap-6">
      <form id={formId} onSubmit={onSubmit} noValidate className="col-span-2 flex flex-col gap-6">
        <SectionCard title={t("rates")}>
          <div className="grid grid-cols-2 gap-3">
            <FormField
              id="home_delivery_fee"
              label={t("homeFee")}
              error={fieldError("home_delivery_fee")}
              required
            >
              <Input
                id="home_delivery_fee"
                inputMode="decimal"
                aria-invalid={Boolean(errors.home_delivery_fee)}
                {...form.register("home_delivery_fee")}
              />
            </FormField>
            <FormField
              id="stopdesk_fee"
              label={t("stopdeskFee")}
              error={fieldError("stopdesk_fee")}
              required
            >
              <Input
                id="stopdesk_fee"
                inputMode="decimal"
                aria-invalid={Boolean(errors.stopdesk_fee)}
                {...form.register("stopdesk_fee")}
              />
            </FormField>
          </div>
          <FormField
            id="free_delivery_from"
            label={t("freeFrom")}
            error={fieldError("free_delivery_from")}
          >
            <Input
              id="free_delivery_from"
              inputMode="decimal"
              placeholder={t("freeFromPlaceholder")}
              aria-invalid={Boolean(errors.free_delivery_from)}
              {...form.register("free_delivery_from")}
            />
          </FormField>
          <Separator className="-mx-6 w-auto!" />
          <div className="grid grid-cols-2 gap-3">
            <FormField
              id="home_delivery_days"
              label={t("homeDays")}
              hint={t("daysHint")}
              error={fieldError("home_delivery_days")}
              required
            >
              <Input
                id="home_delivery_days"
                placeholder="2-4"
                aria-invalid={Boolean(errors.home_delivery_days)}
                {...form.register("home_delivery_days")}
              />
            </FormField>
            <FormField
              id="stopdesk_delivery_days"
              label={t("stopdeskDays")}
              hint={t("daysHint")}
              error={fieldError("stopdesk_delivery_days")}
              required
            >
              <Input
                id="stopdesk_delivery_days"
                placeholder="2-3"
                aria-invalid={Boolean(errors.stopdesk_delivery_days)}
                {...form.register("stopdesk_delivery_days")}
              />
            </FormField>
          </div>
        </SectionCard>

        <SectionCard title={t("excluded")} description={t("excludedHint")}>
          <Controller
            control={form.control}
            name="excluded_wilayas"
            render={({ field }) => (
              <div className="flex flex-col gap-4">
                <Select
                  value=""
                  onValueChange={(code) =>
                    field.onChange([...field.value, Number(code)].sort((a, b) => a - b))
                  }
                >
                  <SelectTrigger aria-label={t("addWilaya")} className="w-72">
                    <SelectValue placeholder={t("addWilaya")} />
                  </SelectTrigger>
                  <SelectContent>
                    {available.map((wilaya) => (
                      <SelectItem key={wilaya.code} value={String(wilaya.code)}>
                        {String(wilaya.code).padStart(2, "0")} — {wilaya.name}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
                {field.value.length === 0 ? (
                  <p className="text-body-3 text-secondary">{t("noneExcluded")}</p>
                ) : (
                  <ul className="flex flex-wrap gap-3" aria-label={t("excluded")}>
                    {field.value.map((code) => (
                      <li key={code}>
                        <button
                          type="button"
                          onClick={() => field.onChange(field.value.filter((c) => c !== code))}
                          aria-label={t("removeWilaya", { name: byCode.get(code)?.name ?? code })}
                          className="flex items-center gap-1 rounded-md border-2 border-error bg-error px-4 py-2.5 text-body-2 font-medium text-error transition-colors hover:bg-alert-error-bg"
                        >
                          <X className="size-4" />
                          {byCode.get(code)?.name ?? code}
                        </button>
                      </li>
                    ))}
                  </ul>
                )}
              </div>
            )}
          />
        </SectionCard>
      </form>

      <div className="flex flex-col gap-6">
        <SectionCard title={t("summary")}>
          <dl className="grid grid-cols-[auto_1fr] gap-x-4 gap-y-2 text-body-3">
            <dt className="text-secondary">{t("summaryHome")}</dt>
            <dd className="text-right">
              {price(values.home_delivery_fee)} · {daysLabel(values.home_delivery_days)}
            </dd>
            <dt className="text-secondary">{t("summaryStopdesk")}</dt>
            <dd className="text-right">
              {price(values.stopdesk_fee)} · {daysLabel(values.stopdesk_delivery_days)}
            </dd>
            <dt className="text-secondary">{t("summaryFree")}</dt>
            <dd className="text-right">
              {values.free_delivery_from?.trim() ? price(values.free_delivery_from) : t("never")}
            </dd>
            <dt className="text-secondary">{t("summaryExcluded")}</dt>
            <dd className="text-right font-medium text-warning">{excluded.length}</dd>
          </dl>
          <p className="text-label text-secondary">
            {settings.updated_by
              ? t("lastUpdateBy", {
                  date: formatDateTime(settings.updated_at, locale),
                  user: settings.updated_by,
                })
              : t("lastUpdate", { date: formatDateTime(settings.updated_at, locale) })}
          </p>
        </SectionCard>
        <Button
          type="submit"
          form={formId}
          size="lg"
          className="w-full"
          disabled={update.isPending || !isDirty}
        >
          {update.isPending ? tc("saving") : tc("save")}
        </Button>
      </div>
    </div>
  );
}
