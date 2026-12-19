"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { CornerDownRight, FolderPlus, Star } from "lucide-react";
import { useTranslations } from "next-intl";
import { useId, useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { FormField } from "@/components/shared/form-field";
import { Button } from "@/components/ui/button";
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
import { cn } from "@/lib/utils";

import { useAllCategories, useSaveReference } from "../hooks";
import { categorySchema, type CategoryValues } from "../schemas";
import { buildCategoryTree } from "../tree";
import { TRYON_MODES, type AdminCategory } from "../types";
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

type Row = AdminCategory & { depth: 0 | 1 };
type Editing = { category?: AdminCategory; parent?: AdminCategory };

const ROOT = "__root__";

/** Catégories et sous-catégories (arbre à 2 niveaux) : /api/admin/categories. */
export function CategoriesManager() {
  const t = useTranslations("catalog.categories");
  const tr = useTranslations("catalog.reference");
  const tt = useTranslations("catalog.tryon");
  const tc = useTranslations("common");
  const table = useTableUrlState();
  const { data: categories, isLoading, isError, refetch } = useAllCategories();
  const [editing, setEditing] = useState<Editing | null>(null);
  const [toDelete, setToDelete] = useState<AdminCategory | null>(null);

  const tree = buildCategoryTree(categories ?? []);
  const q = table.q.trim().toLowerCase();
  const matches = (category: AdminCategory) =>
    !q || category.name.toLowerCase().includes(q) || category.slug.includes(q);
  const rows: Row[] | undefined = categories
    ? tree.flatMap((root) => {
        const children = root.children.filter((child) => matches(child) || matches(root));
        if (!matches(root) && children.length === 0) return [];
        return [
          { ...root, depth: 0 as const },
          ...children.map((c) => ({ ...c, depth: 1 as const })),
        ];
      })
    : undefined;

  const columns: Column<Row>[] = [
    {
      id: "name",
      header: tr("name"),
      cell: (row) => (
        <span className={cn("flex items-center gap-3", row.depth === 1 && "ps-8")}>
          {row.depth === 1 && <CornerDownRight className="size-4 text-icon-tertiary" aria-hidden />}
          <Thumbnail src={row.image} alt={row.name} />
          <span className={cn(row.depth === 0 && "font-medium")}>{row.name}</span>
          {row.is_featured && (
            <Star className="size-3.5 fill-current text-icon-warning" aria-label={t("featured")} />
          )}
        </span>
      ),
    },
    { id: "slug", header: tr("slug"), cell: (row) => row.slug, className: "text-secondary" },
    { id: "position", header: tr("position"), cell: (row) => row.position },
    { id: "products", header: tr("products"), cell: (row) => row.product_count },
    {
      id: "children",
      header: t("children"),
      cell: (row) => (row.depth === 0 ? row.children_count : "—"),
    },
    {
      id: "tryon",
      header: t("tryon"),
      cell: (row) =>
        row.tryon_slot ? (
          <span className={cn(row.tryon_mode === "auto" && "text-secondary")}>
            {tt(`slots.${row.tryon_slot}`)}
          </span>
        ) : (
          <span className="text-tertiary">—</span>
        ),
    },
    {
      id: "active",
      header: tr("active"),
      cell: (row) => (
        <InlineSwitch
          resource="categories"
          id={row.id}
          field="is_active"
          checked={row.is_active}
          label={`${tr("active")} ${row.name}`}
        />
      ),
    },
    {
      id: "featured",
      header: t("featured"),
      cell: (row) => (
        <InlineSwitch
          resource="categories"
          id={row.id}
          field="is_featured"
          checked={row.is_featured}
          label={`${t("featured")} ${row.name}`}
        />
      ),
    },
    {
      id: "actions",
      header: <span className="sr-only">{tc("actions")}</span>,
      cell: (row) => (
        <RowActions
          name={row.name}
          onEdit={() => setEditing({ category: row })}
          onDelete={() => setToDelete(row)}
        >
          {row.depth === 0 && (
            <Button
              variant="ghost"
              size="icon-sm"
              aria-label={`${t("addChild")} ${row.name}`}
              onClick={() => setEditing({ parent: row })}
            >
              <FolderPlus />
            </Button>
          )}
        </RowActions>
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
        rows={rows}
        getRowId={(row) => String(row.id)}
        isLoading={isLoading}
        isError={isError}
        onRetry={() => refetch()}
        emptyTitle={t("empty")}
      />
      {editing && (
        <CategoryDialog
          key={editing.category?.id ?? `new-${editing.parent?.id ?? "root"}`}
          editing={editing}
          roots={tree}
          onClose={() => setEditing(null)}
        />
      )}
      <DeleteReferenceDialog
        resource="categories"
        target={toDelete}
        onClose={() => setToDelete(null)}
      />
    </div>
  );
}

function CategoryDialog({
  editing,
  roots,
  onClose,
}: {
  editing: Editing;
  roots: AdminCategory[];
  onClose: () => void;
}) {
  const t = useTranslations("catalog.categories");
  const tr = useTranslations("catalog.reference");
  const tt = useTranslations("catalog.tryon");
  const tc = useTranslations("common");
  const formId = useId();
  const save = useSaveReference<AdminCategory>("categories");
  const translate = useFieldErrorMessage();
  const { category, parent } = editing;
  const [image, setImage] = useState<File | null | undefined>(undefined);

  const form = useForm<CategoryValues>({
    resolver: zodResolver(categorySchema),
    defaultValues: {
      name: category?.name ?? "",
      parent: String(category?.parent ?? parent?.id ?? ""),
      position: String(category?.position ?? 0),
      is_active: category?.is_active ?? true,
      is_featured: category?.is_featured ?? false,
      tryon_mode: category?.tryon_mode ?? "auto",
    },
  });
  const { errors } = form.formState;

  const onSubmit = form.handleSubmit(async (values) => {
    try {
      await save.mutateAsync({
        id: category?.id,
        values: {
          name: values.name,
          parent: values.parent ? Number(values.parent) : null,
          position: Number(values.position),
          is_active: values.is_active,
          is_featured: values.is_featured,
          tryon_mode: values.tryon_mode,
          ...(image !== undefined ? { image } : {}),
        },
      });
      toast.success(tr("saved"));
      onClose();
    } catch (error) {
      if (!applyApiErrors(error, form.setError, { image: "root.image" }))
        toast.error(errorMessage(error, tc("saveError")));
    }
  });

  const title = category
    ? t("editTitle")
    : parent
      ? t("createChildTitle", { parent: parent.name })
      : t("createTitle");

  return (
    <ReferenceDialog
      open
      onOpenChange={(open) => !open && onClose()}
      title={title}
      description={t("depthHint")}
      formId={formId}
      pending={save.isPending}
    >
      <form id={formId} noValidate onSubmit={onSubmit} className="flex flex-col gap-4">
        <FormField
          id="category-name"
          label={tr("name")}
          error={translate(errors.name?.message)}
          required
        >
          <Input
            id="category-name"
            aria-invalid={Boolean(errors.name)}
            {...form.register("name")}
          />
        </FormField>
        <FormField
          id="category-parent"
          label={t("parent")}
          error={translate(errors.parent?.message)}
        >
          <Controller
            control={form.control}
            name="parent"
            render={({ field }) => (
              <Select
                value={field.value || ROOT}
                onValueChange={(value) => field.onChange(value === ROOT ? "" : value)}
              >
                <SelectTrigger id="category-parent" className="w-full">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value={ROOT}>{t("root")}</SelectItem>
                  <SelectSeparator />
                  {roots
                    .filter((root) => root.id !== category?.id)
                    .map((root) => (
                      <SelectItem key={root.id} value={String(root.id)}>
                        {root.name}
                      </SelectItem>
                    ))}
                </SelectContent>
              </Select>
            )}
          />
        </FormField>
        <FormField
          id="category-position"
          label={tr("position")}
          error={translate(errors.position?.message)}
        >
          <Input
            id="category-position"
            inputMode="numeric"
            className="max-w-32"
            aria-invalid={Boolean(errors.position)}
            {...form.register("position")}
          />
        </FormField>
        <FormField
          id="category-tryon"
          label={tt("mode")}
          hint={
            category && category.tryon_mode === "auto"
              ? category.tryon_slot
                ? tt("categoryAutoHint", { slot: tt(`slots.${category.tryon_slot}`) })
                : tt("categoryAutoNone")
              : tt("categoryHint")
          }
        >
          <Controller
            control={form.control}
            name="tryon_mode"
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger id="category-tryon" className="w-full">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  {TRYON_MODES.map((mode) => (
                    <SelectItem key={mode} value={mode}>
                      {tt(`modes.${mode}`)}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
        </FormField>
        <FormField id="category-image" label={tr("image")}>
          <ImageInput
            id="category-image"
            current={category?.image}
            value={image}
            onChange={setImage}
            error={errors.root?.image?.message}
          />
        </FormField>
        <div className="flex gap-8">
          <FormSwitch
            control={form.control}
            name="is_active"
            id="category-active"
            label={tr("active")}
          />
          <FormSwitch
            control={form.control}
            name="is_featured"
            id="category-featured"
            label={t("featured")}
          />
        </div>
      </form>
    </ReferenceDialog>
  );
}
