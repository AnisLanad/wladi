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
import { colorSchema, HEX_PATTERN, type ColorValues } from "../schemas";
import type { AdminColor } from "../types";
import {
  DeleteReferenceDialog,
  ReferenceDialog,
  ReferenceToolbar,
  RowActions,
} from "./reference-kit";

/** Pastille de couleur : la teinte vient des données (référentiel), pas du design system. */
export function Swatch({ hex, label }: { hex: string; label?: string }) {
  return (
    <span
      role={label ? "img" : undefined}
      aria-label={label}
      aria-hidden={label ? undefined : true}
      className="inline-block size-6 shrink-0 rounded-full border border-primary"
      style={{ backgroundColor: hex }}
    />
  );
}

/** Référentiel des couleurs de variantes (nom + hex) : /api/admin/colors. */
export function ColorsManager() {
  const t = useTranslations("catalog.colors");
  const tr = useTranslations("catalog.reference");
  const tc = useTranslations("common");
  const table = useTableUrlState({ defaultSort: "position" });
  const { data, isLoading, isError, refetch } = useReferenceList<AdminColor>(
    "colors",
    table.params,
  );
  const [editing, setEditing] = useState<{ color?: AdminColor } | null>(null);
  const [toDelete, setToDelete] = useState<AdminColor | null>(null);

  const columns: Column<AdminColor>[] = [
    {
      id: "swatch",
      header: t("swatch"),
      cell: (row) => <Swatch hex={row.hex} label={row.hex} />,
    },
    {
      id: "name",
      header: tr("name"),
      sortField: "name",
      cell: (row) => row.name,
      className: "font-medium",
    },
    { id: "hex", header: t("hex"), cell: (row) => row.hex, className: "font-mono text-secondary" },
    { id: "position", header: tr("position"), sortField: "position", cell: (row) => row.position },
    {
      id: "actions",
      header: <span className="sr-only">{tc("actions")}</span>,
      cell: (row) => (
        <RowActions
          name={row.name}
          onEdit={() => setEditing({ color: row })}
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
        <ColorDialog
          key={editing.color?.id ?? "new"}
          color={editing.color}
          nextPosition={data?.meta.total ?? 0}
          onClose={() => setEditing(null)}
        />
      )}
      <DeleteReferenceDialog
        resource="colors"
        target={toDelete}
        onClose={() => setToDelete(null)}
      />
    </div>
  );
}

function ColorDialog({
  color,
  nextPosition,
  onClose,
}: {
  color?: AdminColor;
  nextPosition: number;
  onClose: () => void;
}) {
  const t = useTranslations("catalog.colors");
  const tr = useTranslations("catalog.reference");
  const tc = useTranslations("common");
  const formId = useId();
  const save = useSaveReference<AdminColor>("colors");
  const translate = useFieldErrorMessage();
  const form = useForm<ColorValues>({
    resolver: zodResolver(colorSchema),
    defaultValues: {
      name: color?.name ?? "",
      hex: color?.hex ?? "#000000",
      position: String(color?.position ?? nextPosition),
    },
  });
  const { errors } = form.formState;
  const hex = form.watch("hex");
  const validHex = HEX_PATTERN.test(hex);

  const onSubmit = form.handleSubmit(async (values) => {
    try {
      await save.mutateAsync({
        id: color?.id,
        values: {
          name: values.name,
          hex: values.hex.toUpperCase(),
          position: Number(values.position),
        },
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
      title={color ? t("editTitle") : t("createTitle")}
      formId={formId}
      pending={save.isPending}
    >
      <form id={formId} noValidate onSubmit={onSubmit} className="flex flex-col gap-4">
        <FormField
          id="color-name"
          label={tr("name")}
          error={translate(errors.name?.message)}
          required
        >
          <Input id="color-name" aria-invalid={Boolean(errors.name)} {...form.register("name")} />
        </FormField>
        <FormField id="color-hex" label={t("hex")} error={translate(errors.hex?.message)} required>
          <div className="flex items-center gap-3">
            <input
              type="color"
              aria-label={t("picker")}
              value={validHex ? hex : "#000000"}
              onChange={(event) =>
                form.setValue("hex", event.target.value.toUpperCase(), {
                  shouldDirty: true,
                  shouldValidate: true,
                })
              }
              className="size-10 shrink-0 cursor-pointer rounded-md border border-primary bg-surface p-0.5"
            />
            <Input
              id="color-hex"
              placeholder="#1A1A1A"
              className="font-mono"
              aria-invalid={Boolean(errors.hex)}
              {...form.register("hex")}
            />
            {validHex && <Swatch hex={hex} />}
          </div>
        </FormField>
        <FormField
          id="color-position"
          label={tr("position")}
          error={translate(errors.position?.message)}
        >
          <Input
            id="color-position"
            inputMode="numeric"
            className="max-w-32"
            aria-invalid={Boolean(errors.position)}
            {...form.register("position")}
          />
        </FormField>
      </form>
    </ReferenceDialog>
  );
}
