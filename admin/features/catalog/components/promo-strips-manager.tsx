"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useTranslations } from "next-intl";
import { useId, useState } from "react";
import { useForm } from "react-hook-form";
import { toast } from "sonner";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { FormField } from "@/components/shared/form-field";
import { Input } from "@/components/ui/input";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useReferenceList, useSaveReference } from "../hooks";
import { promoStripSchema, type PromoStripValues } from "../schemas";
import type { AdminPromoStrip } from "../types";
import {
  DeleteReferenceDialog,
  FormSwitch,
  InlineSwitch,
  ReferenceDialog,
  ReferenceToolbar,
  RowActions,
} from "./reference-kit";

/** Bandeaux promo (texte + lien) affichés en haut de l'accueil : /api/admin/promo-strips. */
export function PromoStripsManager() {
  const t = useTranslations("catalog.promoStrips");
  const tr = useTranslations("catalog.reference");
  const tc = useTranslations("common");
  const table = useTableUrlState({ defaultSort: "position" });
  const { data, isLoading, isError, refetch } = useReferenceList<AdminPromoStrip>(
    "promo-strips",
    table.params,
  );
  const [editing, setEditing] = useState<{ strip?: AdminPromoStrip } | null>(null);
  const [toDelete, setToDelete] = useState<AdminPromoStrip | null>(null);

  const columns: Column<AdminPromoStrip>[] = [
    { id: "text", header: t("text"), cell: (row) => row.text, className: "font-medium" },
    {
      id: "link",
      header: t("link"),
      cell: (row) => row.link || "—",
      className: "max-w-60 truncate text-secondary",
    },
    { id: "position", header: tr("position"), sortField: "position", cell: (row) => row.position },
    {
      id: "active",
      header: tr("active"),
      cell: (row) => (
        <InlineSwitch
          resource="promo-strips"
          id={row.id}
          field="is_active"
          checked={row.is_active}
          label={`${tr("active")} ${row.text}`}
        />
      ),
    },
    {
      id: "actions",
      header: <span className="sr-only">{tc("actions")}</span>,
      cell: (row) => (
        <RowActions
          name={row.text}
          onEdit={() => setEditing({ strip: row })}
          onDelete={() => setToDelete(row)}
        />
      ),
    },
  ];

  return (
    <div className="flex flex-col gap-4">
      <ReferenceToolbar
        q={table.q}
        onQueryChange={table.setQuery}
        searchPlaceholder={t("searchPlaceholder")}
        addLabel={t("add")}
        onAdd={() => setEditing({})}
      />
      <DataTable
        columns={columns}
        rows={data?.data}
        getRowId={(row) => String(row.id)}
        isLoading={isLoading}
        isError={isError}
        onRetry={() => refetch()}
        sort={table.sort}
        onSortChange={table.setSort}
        emptyTitle={t("empty")}
        pagination={
          data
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
        <PromoStripDialog
          key={editing.strip?.id ?? "new"}
          strip={editing.strip}
          onClose={() => setEditing(null)}
        />
      )}
      <DeleteReferenceDialog
        resource="promo-strips"
        target={toDelete ? { id: toDelete.id, name: toDelete.text } : null}
        onClose={() => setToDelete(null)}
      />
    </div>
  );
}

function PromoStripDialog({ strip, onClose }: { strip?: AdminPromoStrip; onClose: () => void }) {
  const t = useTranslations("catalog.promoStrips");
  const tb = useTranslations("catalog.banners");
  const tr = useTranslations("catalog.reference");
  const tc = useTranslations("common");
  const formId = useId();
  const save = useSaveReference<AdminPromoStrip>("promo-strips");
  const translate = useFieldErrorMessage();
  const form = useForm<PromoStripValues>({
    resolver: zodResolver(promoStripSchema),
    defaultValues: {
      text: strip?.text ?? "",
      link: strip?.link ?? "",
      position: String(strip?.position ?? 0),
      is_active: strip?.is_active ?? true,
    },
  });
  const { errors } = form.formState;

  const onSubmit = form.handleSubmit(async (values) => {
    try {
      await save.mutateAsync({
        id: strip?.id,
        values: { ...values, position: Number(values.position) },
      });
      toast.success(tr("saved"));
      onClose();
    } catch (error) {
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  return (
    <ReferenceDialog
      open
      onOpenChange={(open) => !open && onClose()}
      title={strip ? t("editTitle") : t("createTitle")}
      formId={formId}
      pending={save.isPending}
    >
      <form id={formId} noValidate onSubmit={onSubmit} className="flex flex-col gap-4">
        <FormField
          id="strip-text"
          label={t("text")}
          error={translate(errors.text?.message)}
          required
        >
          <Input id="strip-text" aria-invalid={Boolean(errors.text)} {...form.register("text")} />
        </FormField>
        <FormField
          id="strip-link"
          label={t("link")}
          hint={tb("linkHint")}
          error={translate(errors.link?.message)}
        >
          <Input id="strip-link" aria-invalid={Boolean(errors.link)} {...form.register("link")} />
        </FormField>
        <FormField
          id="strip-position"
          label={tr("position")}
          error={translate(errors.position?.message)}
        >
          <Input
            id="strip-position"
            inputMode="numeric"
            className="max-w-32"
            aria-invalid={Boolean(errors.position)}
            {...form.register("position")}
          />
        </FormField>
        <FormSwitch
          control={form.control}
          name="is_active"
          id="strip-active"
          label={tr("active")}
        />
      </form>
    </ReferenceDialog>
  );
}
