"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { Plus, SquarePen, Trash2 } from "lucide-react";
import { useTranslations } from "next-intl";
import { useId, useState } from "react";
import { Controller, useForm, useWatch } from "react-hook-form";
import { toast } from "sonner";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { ConfirmDialog } from "@/components/shared/confirm-dialog";
import { CountTabs } from "@/components/shared/count-tabs";
import { FormField } from "@/components/shared/form-field";
import { StatusBadge, type StatusTone } from "@/components/shared/status-badge";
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
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Switch } from "@/components/ui/switch";
import { Textarea } from "@/components/ui/textarea";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useDeleteTemplate, useSaveTemplate, useTemplates } from "../hooks";
import {
  renderTemplatePreview,
  TEMPLATE_VARIABLES,
  templateSchema,
  type TemplateValues,
} from "../schemas";
import type { NotificationTemplate, TemplateTrigger } from "../types";

const TRIGGERS: TemplateTrigger[] = [
  "received",
  "confirmed",
  "preparing",
  "shipped",
  "out_for_delivery",
  "delivered",
  "cancelled",
  "receipt_approved",
  "receipt_rejected",
];

export const TRIGGER_TONES: Record<TemplateTrigger, StatusTone> = {
  received: "warning",
  confirmed: "success",
  preparing: "info",
  shipped: "info",
  out_for_delivery: "info",
  delivered: "success",
  cancelled: "error",
  receipt_approved: "success",
  receipt_rejected: "error",
};

/** Valeurs d'exemple de l'aperçu (mêmes variables que l'API). */
const SAMPLES: Record<string, string> = {
  order_id: "CMD-2026-001856",
  client_name: "Amira",
  tracking_number: "YAL-2024-88412",
  total: "12 500.00 DZD",
  reason: "Client injoignable",
};

/** Notifications › Transactional templates (Figma « Admin orders - 23 »). */
export function TemplatesManager() {
  const t = useTranslations("notifications.templates");
  const tt = useTranslations("notifications.triggers");
  const tch = useTranslations("notifications.channels");
  const tc = useTranslations("common");
  const table = useTableUrlState({ limit: 20, filterKeys: ["channel"] });
  const { data, isLoading, isError, refetch } = useTemplates(table.params);
  const save = useSaveTemplate();
  const [editing, setEditing] = useState<{ template?: NotificationTemplate } | null>(null);

  const columns: Column<NotificationTemplate>[] = [
    {
      id: "status",
      header: t("columns.status"),
      className: "w-48",
      cell: (row) => (
        <span className="flex flex-col items-start gap-1">
          <StatusBadge tone={TRIGGER_TONES[row.trigger]}>{tt(row.trigger)}</StatusBadge>
          <span className="text-label text-tertiary">{tch(row.channel)}</span>
        </span>
      ),
    },
    {
      id: "message",
      header: t("columns.message"),
      cell: (row) => (
        <span className="line-clamp-2 max-w-3xl text-body-3 text-secondary">{row.message_fr}</span>
      ),
    },
    {
      id: "active",
      header: t("columns.active"),
      className: "w-20",
      cell: (row) => (
        <Switch
          checked={row.is_active}
          aria-label={t("toggle", { trigger: tt(row.trigger), channel: tch(row.channel) })}
          disabled={save.isPending}
          onCheckedChange={(value) =>
            save.mutate(
              { id: row.id, values: { is_active: value } },
              {
                onSuccess: () => toast.success(value ? t("activated") : t("deactivated")),
                onError: (error) => toast.error(errorMessage(error, tc("saveError"))),
              },
            )
          }
        />
      ),
    },
    {
      id: "actions",
      header: t("columns.action"),
      className: "w-20",
      cell: (row) => (
        <Button
          variant="ghost"
          size="icon-sm"
          aria-label={t("editLabel", { trigger: tt(row.trigger), channel: tch(row.channel) })}
          onClick={() => setEditing({ template: row })}
        >
          <SquarePen />
        </Button>
      ),
    },
  ];

  const channel = table.filters.channel ?? "";

  return (
    <div className="flex flex-col gap-4">
      <div className="flex flex-wrap items-center gap-3">
        <CountTabs
          ariaLabel={t("channelFilter")}
          value={channel}
          onChange={(value) => table.setFilters({ channel: value })}
          tabs={[
            { value: "", label: tc("all") },
            { value: "push", label: tch("push") },
            { value: "sms", label: tch("sms") },
          ]}
        />
        <Button className="ms-auto" onClick={() => setEditing({})}>
          {t("add")}
          <Plus data-icon="inline-end" />
        </Button>
      </div>
      <p className="text-label text-secondary">{t("hint")}</p>
      <DataTable
        columns={columns}
        rows={data?.data}
        getRowId={(row) => String(row.id)}
        isLoading={isLoading}
        isError={isError}
        onRetry={() => refetch()}
        emptyTitle={t("empty")}
        pagination={
          data && data.meta.total > table.limit
            ? {
                page: table.page,
                limit: table.limit,
                total: data.meta.total,
                onPageChange: table.setPage,
              }
            : undefined
        }
      />
      {editing && (
        <TemplateDialog
          key={editing.template?.id ?? "new"}
          template={editing.template}
          onClose={() => setEditing(null)}
        />
      )}
    </div>
  );
}

export function TemplateDialog({
  template,
  onClose,
}: {
  template?: NotificationTemplate;
  onClose: () => void;
}) {
  const t = useTranslations("notifications.templates");
  const tt = useTranslations("notifications.triggers");
  const tch = useTranslations("notifications.channels");
  const tc = useTranslations("common");
  const formId = useId();
  const translate = useFieldErrorMessage();
  const save = useSaveTemplate();
  const remove = useDeleteTemplate();
  const [confirmDelete, setConfirmDelete] = useState(false);
  const form = useForm<TemplateValues>({
    resolver: zodResolver(templateSchema),
    defaultValues: {
      trigger: template?.trigger ?? "received",
      channel: template?.channel ?? "push",
      title_fr: template?.title_fr ?? "",
      title_en: template?.title_en ?? "",
      message_fr: template?.message_fr ?? "",
      message_en: template?.message_en ?? "",
      is_active: template?.is_active ?? true,
    },
  });
  const { errors } = form.formState;
  const values = useWatch({ control: form.control }) as TemplateValues;
  const isPush = values.channel === "push";

  const insertVariable = (name: string) => {
    const current = form.getValues("message_fr");
    form.setValue(
      "message_fr",
      `${current}${current.endsWith(" ") || !current ? "" : " "}{${name}}`,
      {
        shouldDirty: true,
      },
    );
  };

  const onSubmit = form.handleSubmit(async (formValues) => {
    const payload = template
      ? {
          title_fr: formValues.title_fr,
          title_en: formValues.title_en,
          message_fr: formValues.message_fr,
          message_en: formValues.message_en,
          is_active: formValues.is_active,
        }
      : formValues;
    try {
      await save.mutateAsync({ id: template?.id, values: payload });
      toast.success(t("saved"));
      onClose();
    } catch (error) {
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  return (
    <Dialog open onOpenChange={(open) => !open && onClose()}>
      <DialogContent className="sm:max-w-3xl">
        <DialogHeader>
          <DialogTitle>
            {template
              ? t("editTitle", { trigger: tt(template.trigger), channel: tch(template.channel) })
              : t("createTitle")}
          </DialogTitle>
          <DialogDescription>{t("dialogHint")}</DialogDescription>
        </DialogHeader>
        <form
          id={formId}
          noValidate
          onSubmit={onSubmit}
          className="flex max-h-[65vh] flex-col gap-4 overflow-y-auto pe-1"
        >
          {!template && (
            <div className="grid grid-cols-2 gap-4">
              <FormField id="template-trigger" label={t("fields.trigger")} required>
                <Controller
                  control={form.control}
                  name="trigger"
                  render={({ field }) => (
                    <Select value={field.value} onValueChange={field.onChange}>
                      <SelectTrigger id="template-trigger">
                        <SelectValue />
                      </SelectTrigger>
                      <SelectContent>
                        {TRIGGERS.map((trigger) => (
                          <SelectItem key={trigger} value={trigger}>
                            {tt(trigger)}
                          </SelectItem>
                        ))}
                      </SelectContent>
                    </Select>
                  )}
                />
              </FormField>
              <FormField id="template-channel" label={t("fields.channel")} required>
                <Controller
                  control={form.control}
                  name="channel"
                  render={({ field }) => (
                    <Select value={field.value} onValueChange={field.onChange}>
                      <SelectTrigger id="template-channel">
                        <SelectValue />
                      </SelectTrigger>
                      <SelectContent>
                        <SelectItem value="push">{tch("push")}</SelectItem>
                        <SelectItem value="sms">{tch("sms")}</SelectItem>
                      </SelectContent>
                    </Select>
                  )}
                />
              </FormField>
            </div>
          )}
          {isPush && (
            <div className="grid grid-cols-2 gap-4">
              <FormField
                id="template-title-fr"
                label={t("fields.titleFr")}
                error={translate(errors.title_fr?.message)}
              >
                <Input
                  id="template-title-fr"
                  maxLength={65}
                  aria-invalid={Boolean(errors.title_fr)}
                  {...form.register("title_fr")}
                />
              </FormField>
              <FormField
                id="template-title-en"
                label={t("fields.titleEn")}
                error={translate(errors.title_en?.message)}
              >
                <Input
                  id="template-title-en"
                  maxLength={65}
                  aria-invalid={Boolean(errors.title_en)}
                  {...form.register("title_en")}
                />
              </FormField>
            </div>
          )}
          <FormField
            id="template-message-fr"
            label={t("fields.messageFr")}
            error={translate(errors.message_fr?.message)}
            required
          >
            <Textarea
              id="template-message-fr"
              rows={3}
              aria-invalid={Boolean(errors.message_fr)}
              {...form.register("message_fr")}
            />
          </FormField>
          <div className="flex flex-wrap items-center gap-2">
            <span className="text-label text-secondary">{t("variables")}</span>
            {TEMPLATE_VARIABLES.map((name) => (
              <button
                key={name}
                type="button"
                onClick={() => insertVariable(name)}
                title={t(`variableHints.${name}`)}
                className="rounded-md border border-primary bg-secondary px-2 py-1 font-mono text-label text-primary hover:border-main"
              >
                {`{${name}}`}
              </button>
            ))}
          </div>
          <FormField
            id="template-message-en"
            label={t("fields.messageEn")}
            hint={t("messageEnHint")}
            error={translate(errors.message_en?.message)}
          >
            <Textarea
              id="template-message-en"
              rows={3}
              aria-invalid={Boolean(errors.message_en)}
              {...form.register("message_en")}
            />
          </FormField>
          <div className="flex flex-col gap-1 rounded-md bg-secondary p-4">
            <span className="text-label text-secondary">{t("preview")}</span>
            {isPush && values.title_fr && (
              <span className="text-body-3 font-medium text-primary">
                {renderTemplatePreview(values.title_fr, SAMPLES)}
              </span>
            )}
            <span className="text-body-3 text-primary">
              {renderTemplatePreview(values.message_fr || "", SAMPLES) || "—"}
            </span>
          </div>
          <div className="flex items-center gap-3">
            <Controller
              control={form.control}
              name="is_active"
              render={({ field }) => (
                <Switch
                  id="template-active"
                  checked={Boolean(field.value)}
                  onCheckedChange={field.onChange}
                />
              )}
            />
            <label htmlFor="template-active" className="text-body-3">
              {t("fields.active")}
            </label>
          </div>
        </form>
        <DialogFooter className="sm:justify-between">
          {template ? (
            <Button
              type="button"
              variant="ghost"
              className="text-error"
              onClick={() => setConfirmDelete(true)}
            >
              <Trash2 />
              {tc("delete")}
            </Button>
          ) : (
            <span />
          )}
          <div className="flex gap-2">
            <Button type="button" variant="outline" onClick={onClose}>
              {tc("cancel")}
            </Button>
            <Button type="submit" form={formId} disabled={save.isPending}>
              {save.isPending ? tc("saving") : tc("save")}
            </Button>
          </div>
        </DialogFooter>
        {template && (
          <ConfirmDialog
            open={confirmDelete}
            onOpenChange={setConfirmDelete}
            title={t("deleteTitle")}
            description={t("deleteDescription")}
            confirmLabel={remove.isPending ? tc("deleting") : tc("delete")}
            cancelLabel={tc("cancel")}
            destructive
            pending={remove.isPending}
            onConfirm={async () => {
              try {
                await remove.mutateAsync(template.id);
                toast.success(t("deleted"));
                onClose();
              } catch (error) {
                toast.error(errorMessage(error, tc("saveError")));
              }
              setConfirmDelete(false);
            }}
          />
        )}
      </DialogContent>
    </Dialog>
  );
}
