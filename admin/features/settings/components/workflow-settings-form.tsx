"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useLocale, useTranslations } from "next-intl";
import { useId } from "react";
import { Controller, useForm, type Control } from "react-hook-form";
import { toast } from "sonner";

import { FormField } from "@/components/shared/form-field";
import { SectionCard } from "@/components/shared/section-card";
import { ErrorState } from "@/components/shared/states";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Separator } from "@/components/ui/separator";
import { Skeleton } from "@/components/ui/skeleton";
import { Switch } from "@/components/ui/switch";
import { formatDateTime } from "@/lib/format";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useUpdateWorkflowSettings, useWorkflowSettings } from "../hooks";
import {
  workflowSettingsSchema,
  type WorkflowSettingsInput,
  type WorkflowSettingsValues,
} from "../schemas";
import type { WorkflowSettings } from "../types";

type NumberField = Exclude<
  keyof WorkflowSettingsInput,
  "auto_confirmation" | "auto_unpublish_out_of_stock"
>;

function toFormValues(settings: WorkflowSettings): WorkflowSettingsInput {
  return {
    auto_confirmation: settings.auto_confirmation,
    callback_delay_minutes: String(settings.callback_delay_minutes),
    max_attempts_before_cancellation: String(settings.max_attempts_before_cancellation),
    confirmation_deadline_hours: String(settings.confirmation_deadline_hours),
    critical_stock_threshold: String(settings.critical_stock_threshold),
    auto_cancel_hours_without_restock: String(settings.auto_cancel_hours_without_restock),
    auto_unpublish_out_of_stock: settings.auto_unpublish_out_of_stock,
  };
}

/** Settings › Workflow (Figma 30:14253) : confirmation téléphonique et gestion du stock. */
export function WorkflowSettingsForm() {
  const t = useTranslations("settings.workflow");
  const tc = useTranslations("common");
  const settings = useWorkflowSettings();

  if (settings.isLoading) {
    return (
      <div className="grid grid-cols-3 gap-6">
        <Skeleton className="col-span-2 h-96" />
        <Skeleton className="h-48" />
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
  return <WorkflowSettingsEditor settings={settings.data} />;
}

function ToggleRow({
  control,
  name,
  title,
  description,
}: {
  control: Control<WorkflowSettingsInput, unknown, WorkflowSettingsValues>;
  name: "auto_confirmation" | "auto_unpublish_out_of_stock";
  title: string;
  description: string;
}) {
  return (
    <Controller
      control={control}
      name={name}
      render={({ field }) => (
        <label className="flex cursor-pointer items-center justify-between gap-6">
          <span className="flex flex-col gap-1">
            <span className="text-body-2 text-primary">{title}</span>
            <span className="text-body-3 text-secondary">{description}</span>
          </span>
          <Switch checked={field.value} onCheckedChange={field.onChange} aria-label={title} />
        </label>
      )}
    />
  );
}

function WorkflowSettingsEditor({ settings }: { settings: WorkflowSettings }) {
  const t = useTranslations("settings.workflow");
  const tc = useTranslations("common");
  const locale = useLocale();
  const formId = useId();
  const update = useUpdateWorkflowSettings();
  const translateError = useFieldErrorMessage();

  const form = useForm<WorkflowSettingsInput, unknown, WorkflowSettingsValues>({
    resolver: zodResolver(workflowSettingsSchema),
    defaultValues: toFormValues(settings),
  });
  const { errors, isDirty } = form.formState;
  const values = form.watch();

  const onSubmit = form.handleSubmit(async (formValues) => {
    try {
      const saved = await update.mutateAsync(formValues);
      form.reset(toFormValues(saved));
      toast.success(t("saved"));
    } catch (error) {
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  const numberField = (name: NumberField, hint?: string) => (
    <FormField
      id={name}
      label={t(`fields.${name}`)}
      hint={hint}
      error={translateError(errors[name]?.message)}
      className="flex-1"
    >
      <Input
        id={name}
        inputMode="numeric"
        aria-invalid={Boolean(errors[name])}
        {...form.register(name)}
      />
    </FormField>
  );

  return (
    <div className="grid grid-cols-3 items-start gap-6">
      <form id={formId} onSubmit={onSubmit} noValidate className="col-span-2 flex flex-col gap-6">
        <SectionCard title={t("phoneConfirmation")}>
          <ToggleRow
            control={form.control}
            name="auto_confirmation"
            title={t("autoConfirmation")}
            description={t("autoConfirmationDescription")}
          />
          <Separator />
          <div className="flex gap-3">
            {numberField("callback_delay_minutes", t("hints.callback_delay_minutes"))}
            {numberField("max_attempts_before_cancellation")}
          </div>
          {numberField("confirmation_deadline_hours", t("hints.confirmation_deadline_hours"))}
        </SectionCard>

        <SectionCard title={t("stockManagement")}>
          <div className="flex gap-3">
            {numberField("critical_stock_threshold", t("hints.critical_stock_threshold"))}
            {numberField(
              "auto_cancel_hours_without_restock",
              t("hints.auto_cancel_hours_without_restock"),
            )}
          </div>
          <Separator />
          <ToggleRow
            control={form.control}
            name="auto_unpublish_out_of_stock"
            title={t("autoUnpublish")}
            description={t("autoUnpublishDescription")}
          />
        </SectionCard>
      </form>

      <div className="flex flex-col gap-6">
        <SectionCard title={t("summary")}>
          <ul className="flex flex-col gap-2 text-body-3">
            <li className={values.auto_confirmation ? "text-warning" : "text-success"}>
              {values.auto_confirmation ? t("summaryAuto") : t("summaryPhone")}
            </li>
            <li className="text-secondary">
              {t("summaryAttempts", {
                attempts: values.max_attempts_before_cancellation || "—",
                minutes: values.callback_delay_minutes || "—",
              })}
            </li>
            <li className="text-secondary">
              {values.auto_unpublish_out_of_stock ? t("summaryUnpublish") : t("summaryKeep")}
            </li>
          </ul>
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
