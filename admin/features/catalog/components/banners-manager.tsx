"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useTranslations } from "next-intl";
import { useId, useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { FormField } from "@/components/shared/form-field";
import { Input } from "@/components/ui/input";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectSeparator,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useAllCategories, useReferenceList, useSaveReference } from "../hooks";
import { bannerSchema, type BannerValues } from "../schemas";
import { buildCategoryTree } from "../tree";
import type { AdminBanner } from "../types";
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

const ALL_TABS = "__all__";

/** Bannières du carrousel d'accueil : /api/admin/banners. */
export function BannersManager() {
  const t = useTranslations("catalog.banners");
  const tr = useTranslations("catalog.reference");
  const tc = useTranslations("common");
  const table = useTableUrlState({ defaultSort: "position" });
  const { data, isLoading, isError, refetch } = useReferenceList<AdminBanner>(
    "banners",
    table.params,
  );
  const [editing, setEditing] = useState<{ banner?: AdminBanner } | null>(null);
  const [toDelete, setToDelete] = useState<AdminBanner | null>(null);

  const columns: Column<AdminBanner>[] = [
    {
      id: "title",
      header: t("title"),
      sortField: "title",
      cell: (row) => (
        <span className="flex items-center gap-3">
          <Thumbnail src={row.image} alt={row.title} size="md" />
          <span className="flex min-w-0 flex-col">
            <span className="truncate font-medium">{row.title}</span>
            {row.subtitle && (
              <span className="truncate text-label text-secondary">{row.subtitle}</span>
            )}
          </span>
        </span>
      ),
    },
    {
      id: "link",
      header: t("link"),
      cell: (row) => row.link || "—",
      className: "max-w-60 truncate text-secondary",
    },
    { id: "tab", header: t("tab"), cell: (row) => row.tab || t("allTabs") },
    { id: "position", header: tr("position"), sortField: "position", cell: (row) => row.position },
    {
      id: "active",
      header: tr("active"),
      cell: (row) => (
        <InlineSwitch
          resource="banners"
          id={row.id}
          field="is_active"
          checked={row.is_active}
          label={`${tr("active")} ${row.title}`}
        />
      ),
    },
    {
      id: "actions",
      header: <span className="sr-only">{tc("actions")}</span>,
      cell: (row) => (
        <RowActions
          name={row.title}
          onEdit={() => setEditing({ banner: row })}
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
        <BannerDialog
          key={editing.banner?.id ?? "new"}
          banner={editing.banner}
          onClose={() => setEditing(null)}
        />
      )}
      <DeleteReferenceDialog
        resource="banners"
        target={toDelete ? { id: toDelete.id, name: toDelete.title } : null}
        onClose={() => setToDelete(null)}
      />
    </div>
  );
}

function BannerDialog({ banner, onClose }: { banner?: AdminBanner; onClose: () => void }) {
  const t = useTranslations("catalog.banners");
  const tr = useTranslations("catalog.reference");
  const tc = useTranslations("common");
  const tv = useTranslations("validation");
  const formId = useId();
  const save = useSaveReference<AdminBanner>("banners");
  const translate = useFieldErrorMessage();
  const { data: categories = [] } = useAllCategories();
  const roots = buildCategoryTree(categories);
  const [image, setImage] = useState<File | null | undefined>(undefined);
  const form = useForm<BannerValues>({
    resolver: zodResolver(bannerSchema),
    defaultValues: {
      title: banner?.title ?? "",
      subtitle: banner?.subtitle ?? "",
      link: banner?.link ?? "",
      tab: banner?.tab ?? "",
      position: String(banner?.position ?? 0),
      is_active: banner?.is_active ?? true,
    },
  });
  const { errors } = form.formState;

  const onSubmit = form.handleSubmit(async (values) => {
    if (!banner && !image) {
      form.setError("root.image", { message: tv("imageRequired") });
      return;
    }
    try {
      await save.mutateAsync({
        id: banner?.id,
        values: {
          ...values,
          position: Number(values.position),
          ...(image ? { image } : {}),
        },
      });
      toast.success(tr("saved"));
      onClose();
    } catch (error) {
      if (!applyApiErrors(error, form.setError, { image: "root.image" }))
        toast.error(errorMessage(error, tc("saveError")));
    }
  });

  return (
    <ReferenceDialog
      open
      onOpenChange={(open) => !open && onClose()}
      title={banner ? t("editTitle") : t("createTitle")}
      formId={formId}
      pending={save.isPending}
    >
      <form id={formId} noValidate onSubmit={onSubmit} className="flex flex-col gap-4">
        <FormField id="banner-image" label={tr("image")} required>
          <ImageInput
            id="banner-image"
            current={banner?.image}
            value={image}
            onChange={setImage}
            removable={false}
            error={errors.root?.image?.message}
          />
        </FormField>
        <FormField
          id="banner-title"
          label={t("title")}
          error={translate(errors.title?.message)}
          required
        >
          <Input
            id="banner-title"
            aria-invalid={Boolean(errors.title)}
            {...form.register("title")}
          />
        </FormField>
        <FormField
          id="banner-subtitle"
          label={t("subtitle")}
          error={translate(errors.subtitle?.message)}
        >
          <Input
            id="banner-subtitle"
            aria-invalid={Boolean(errors.subtitle)}
            {...form.register("subtitle")}
          />
        </FormField>
        <FormField
          id="banner-link"
          label={t("link")}
          hint={t("linkHint")}
          error={translate(errors.link?.message)}
        >
          <Input
            id="banner-link"
            placeholder="category:electronics"
            aria-invalid={Boolean(errors.link)}
            {...form.register("link")}
          />
        </FormField>
        <div className="grid grid-cols-2 gap-4">
          <FormField id="banner-tab" label={t("tab")} error={translate(errors.tab?.message)}>
            <Controller
              control={form.control}
              name="tab"
              render={({ field }) => (
                <Select
                  value={field.value || ALL_TABS}
                  onValueChange={(value) => field.onChange(value === ALL_TABS ? "" : value)}
                >
                  <SelectTrigger id="banner-tab" className="w-full">
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value={ALL_TABS}>{t("allTabs")}</SelectItem>
                    <SelectSeparator />
                    {roots.map((root) => (
                      <SelectItem key={root.id} value={root.slug}>
                        {root.name}
                      </SelectItem>
                    ))}
                    {field.value && !roots.some((root) => root.slug === field.value) && (
                      <SelectItem value={field.value}>{field.value}</SelectItem>
                    )}
                  </SelectContent>
                </Select>
              )}
            />
          </FormField>
          <FormField
            id="banner-position"
            label={tr("position")}
            error={translate(errors.position?.message)}
          >
            <Input
              id="banner-position"
              inputMode="numeric"
              aria-invalid={Boolean(errors.position)}
              {...form.register("position")}
            />
          </FormField>
        </div>
        <FormSwitch
          control={form.control}
          name="is_active"
          id="banner-active"
          label={tr("active")}
        />
      </form>
    </ReferenceDialog>
  );
}
