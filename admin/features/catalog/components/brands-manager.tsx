"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useLocale, useTranslations } from "next-intl";
import { useId, useState } from "react";
import { useForm } from "react-hook-form";
import { toast } from "sonner";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { FormField } from "@/components/shared/form-field";
import { Input } from "@/components/ui/input";
import { formatDate } from "@/lib/format";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useReferenceList, useSaveReference } from "../hooks";
import { brandSchema, type BrandValues } from "../schemas";
import type { AdminBrand } from "../types";
import { ImageInput } from "./image-input";
import { Thumbnail } from "./product-thumbnail";
import {
  DeleteReferenceDialog,
  FormSwitch,
  InlineSwitch,
  ReferenceDialog,
  ReferenceToolbar,
  RowActions,
} from "./reference-kit";

type Editing = { brand?: AdminBrand };

/** Marques (nom + logo) : /api/admin/brands. */
export function BrandsManager() {
  const t = useTranslations("catalog.brands");
  const tr = useTranslations("catalog.reference");
  const tc = useTranslations("common");
  const tl = useTranslations("catalog.list");
  const locale = useLocale();
  const table = useTableUrlState({ defaultSort: "name" });
  const { data, isLoading, isError, refetch } = useReferenceList<AdminBrand>(
    "brands",
    table.params,
  );
  const [editing, setEditing] = useState<Editing | null>(null);
  const [toDelete, setToDelete] = useState<AdminBrand | null>(null);

  const columns: Column<AdminBrand>[] = [
    {
      id: "name",
      header: tr("name"),
      sortField: "name",
      cell: (row) => (
        <span className="flex items-center gap-3">
          <Thumbnail src={row.logo} alt={row.name} />
          <span className="font-medium">{row.name}</span>
        </span>
      ),
    },
    { id: "slug", header: tr("slug"), cell: (row) => row.slug, className: "text-secondary" },
    { id: "products", header: tr("products"), cell: (row) => row.product_count },
    {
      id: "created_at",
      header: tl("columns.date"),
      sortField: "created_at",
      cell: (row) => formatDate(row.created_at, locale),
    },
    {
      id: "active",
      header: tr("active"),
      cell: (row) => (
        <InlineSwitch
          resource="brands"
          id={row.id}
          field="is_active"
          checked={row.is_active}
          label={`${tr("active")} ${row.name}`}
        />
      ),
    },
    {
      id: "actions",
      header: <span className="sr-only">{tc("actions")}</span>,
      cell: (row) => (
        <RowActions
          name={row.name}
          onEdit={() => setEditing({ brand: row })}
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
        <BrandDialog
          key={editing.brand?.id ?? "new"}
          brand={editing.brand}
          onClose={() => setEditing(null)}
        />
      )}
      <DeleteReferenceDialog
        resource="brands"
        target={toDelete}
        onClose={() => setToDelete(null)}
      />
    </div>
  );
}

function BrandDialog({ brand, onClose }: { brand?: AdminBrand; onClose: () => void }) {
  const t = useTranslations("catalog.brands");
  const tr = useTranslations("catalog.reference");
  const tc = useTranslations("common");
  const formId = useId();
  const save = useSaveReference<AdminBrand>("brands");
  const translate = useFieldErrorMessage();
  const [logo, setLogo] = useState<File | null | undefined>(undefined);
  const form = useForm<BrandValues>({
    resolver: zodResolver(brandSchema),
    defaultValues: { name: brand?.name ?? "", is_active: brand?.is_active ?? true },
  });
  const { errors } = form.formState;

  const onSubmit = form.handleSubmit(async (values) => {
    try {
      await save.mutateAsync({
        id: brand?.id,
        values: { ...values, ...(logo !== undefined ? { logo } : {}) },
      });
      toast.success(tr("saved"));
      onClose();
    } catch (error) {
      if (!applyApiErrors(error, form.setError, { logo: "root.logo" }))
        toast.error(errorMessage(error, tc("saveError")));
    }
  });

  return (
    <ReferenceDialog
      open
      onOpenChange={(open) => !open && onClose()}
      title={brand ? t("editTitle") : t("createTitle")}
      formId={formId}
      pending={save.isPending}
    >
      <form id={formId} noValidate onSubmit={onSubmit} className="flex flex-col gap-4">
        <FormField
          id="brand-name"
          label={tr("name")}
          error={translate(errors.name?.message)}
          required
        >
          <Input id="brand-name" aria-invalid={Boolean(errors.name)} {...form.register("name")} />
        </FormField>
        <FormField id="brand-logo" label={t("logo")}>
          <ImageInput
            id="brand-logo"
            current={brand?.logo}
            value={logo}
            onChange={setLogo}
            error={errors.root?.logo?.message}
          />
        </FormField>
        <FormSwitch
          control={form.control}
          name="is_active"
          id="brand-active"
          label={tr("active")}
        />
      </form>
    </ReferenceDialog>
  );
}
