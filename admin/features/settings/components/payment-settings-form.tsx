"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useLocale, useTranslations } from "next-intl";
import { useId } from "react";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";

import { FormField } from "@/components/shared/form-field";
import { SectionCard } from "@/components/shared/section-card";
import { ErrorState } from "@/components/shared/states";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Separator } from "@/components/ui/separator";
import { Skeleton } from "@/components/ui/skeleton";
import { Switch } from "@/components/ui/switch";
import type { PaymentSettings } from "@/features/orders/types";
import { formatDateTime } from "@/lib/format";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { usePaymentSettings, useUpdatePaymentSettings } from "../hooks";
import {
  paymentSettingsSchema,
  type PaymentSettingsInput,
  type PaymentSettingsValues,
} from "../schemas";

function toFormValues(settings: PaymentSettings): PaymentSettingsInput {
  return {
    cod_enabled: settings.cod_enabled,
    bank_transfer_enabled: settings.bank_transfer_enabled,
    bank_name: settings.bank_name,
    ccp_account: settings.ccp_account,
    rib: settings.rib,
    account_holder: settings.account_holder,
    receipt_validation_hours: String(settings.receipt_validation_hours),
  };
}

/** Settings › Payment (Figma 30:13828) : moyens acceptés, coordonnées, délai de validation. */
export function PaymentSettingsForm() {
  const t = useTranslations("settings.payment");
  const tc = useTranslations("common");
  const settings = usePaymentSettings();

  if (settings.isLoading) {
    return (
      <div className="grid grid-cols-3 gap-6">
        <Skeleton className="col-span-2 h-96" />
        <Skeleton className="h-64" />
      </div>
    );
  }
  if (settings.isError || !settings.data) {
    return (
      <ErrorState
        title={t("loadError")}
        retryLabel={tc("retry")}
        onRetry={() => settings.refetch()}
      />
    );
  }
  return <PaymentSettingsEditor settings={settings.data} />;
}

function PaymentSettingsEditor({ settings }: { settings: PaymentSettings }) {
  const t = useTranslations("settings.payment");
  const tc = useTranslations("common");
  const locale = useLocale();
  const formId = useId();
  const update = useUpdatePaymentSettings();
  const translateError = useFieldErrorMessage();

  const form = useForm<PaymentSettingsInput, unknown, PaymentSettingsValues>({
    resolver: zodResolver(paymentSettingsSchema),
    defaultValues: toFormValues(settings),
  });
  const { errors, isDirty } = form.formState;
  const values = form.watch();
  const fieldError = (key: keyof PaymentSettingsInput) => translateError(errors[key]?.message);

  const onSubmit = form.handleSubmit(async (formValues) => {
    try {
      const saved = await update.mutateAsync(formValues);
      form.reset(toFormValues(saved));
      toast.success(t("saved"));
    } catch (error) {
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  const methods = [
    { name: "cod_enabled" as const, title: t("cod"), description: t("codDescription") },
    {
      name: "bank_transfer_enabled" as const,
      title: t("bankTransfer"),
      description: t("bankTransferDescription"),
    },
  ];
  const textFields = [
    { name: "bank_name" as const, label: t("bankName"), placeholder: t("bankNamePlaceholder") },
    { name: "ccp_account" as const, label: t("ccpAccount"), placeholder: "0012345678 — Clé 67" },
    { name: "rib" as const, label: t("rib"), placeholder: "002 00012 345678901 23" },
    { name: "account_holder" as const, label: t("accountHolder"), placeholder: "" },
  ];
  const preview = [
    { label: t("previewBank"), value: values.bank_name },
    { label: t("previewCcp"), value: values.ccp_account },
    { label: t("previewRib"), value: values.rib },
    { label: t("previewHolder"), value: values.account_holder },
  ];
  const active = [
    values.cod_enabled && t("cod"),
    values.bank_transfer_enabled && t("bankTransfer"),
  ].filter(Boolean);

  return (
    <div className="grid grid-cols-3 items-start gap-6">
      <form id={formId} onSubmit={onSubmit} noValidate className="col-span-2 flex flex-col gap-6">
        <SectionCard title={t("methods")} bodyClassName="gap-0 p-0">
          {methods.map((method, index) => (
            <div key={method.name}>
              {index > 0 && <Separator />}
              <Controller
                control={form.control}
                name={method.name}
                render={({ field }) => (
                  <label className="flex cursor-pointer items-center justify-between gap-6 px-6 py-5">
                    <span className="flex flex-col gap-1">
                      <span className="text-body-2 text-primary">{method.title}</span>
                      <span className="text-body-3 text-secondary">{method.description}</span>
                    </span>
                    <Switch
                      checked={field.value}
                      onCheckedChange={field.onChange}
                      aria-label={method.title}
                    />
                  </label>
                )}
              />
            </div>
          ))}
          {errors.cod_enabled && (
            <p role="alert" className="px-6 pb-5 text-label text-error">
              {translateError(errors.cod_enabled.message)}
            </p>
          )}
        </SectionCard>

        <SectionCard title={t("bankDetails")}>
          {textFields.map((field) => (
            <FormField
              key={field.name}
              id={field.name}
              label={field.label}
              error={fieldError(field.name)}
            >
              <Input
                id={field.name}
                placeholder={field.placeholder}
                aria-invalid={Boolean(errors[field.name])}
                {...form.register(field.name)}
              />
            </FormField>
          ))}
          <FormField
            id="receipt_validation_hours"
            label={t("validationHours")}
            hint={t("validationHoursHint")}
            error={fieldError("receipt_validation_hours")}
            required
          >
            <Input
              id="receipt_validation_hours"
              inputMode="numeric"
              aria-invalid={Boolean(errors.receipt_validation_hours)}
              {...form.register("receipt_validation_hours")}
            />
          </FormField>
        </SectionCard>
      </form>

      <div className="flex flex-col gap-6">
        <SectionCard title={t("preview")}>
          <dl className="grid grid-cols-[auto_1fr] gap-x-4 gap-y-2 text-body-3">
            {preview.map((row) => (
              <div key={row.label} className="contents">
                <dt className="text-secondary">{row.label}</dt>
                <dd className="text-right text-primary">{row.value?.trim() || "—"}</dd>
              </div>
            ))}
          </dl>
          <p className="text-body-3 text-error">
            {t("previewValidation", { hours: values.receipt_validation_hours || "—" })}
          </p>
        </SectionCard>
        <SectionCard title={t("activeModes")}>
          {active.length ? (
            <ul className="flex flex-col gap-1 text-body-3 text-success">
              {active.map((label) => (
                <li key={String(label)}>{label}</li>
              ))}
            </ul>
          ) : (
            <p className="text-body-3 text-error">{t("noActiveMode")}</p>
          )}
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
