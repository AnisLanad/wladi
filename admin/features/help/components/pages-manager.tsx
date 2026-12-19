"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { Lock, Plus, SquarePen, Trash2 } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
import { useId, useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { ConfirmDialog } from "@/components/shared/confirm-dialog";
import { FormField } from "@/components/shared/form-field";
import { SearchInput } from "@/components/shared/search-input";
import { StatusBadge } from "@/components/shared/status-badge";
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
import { Switch } from "@/components/ui/switch";
import { Textarea } from "@/components/ui/textarea";
import { formatDateTime } from "@/lib/format";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useDeletePage, usePages, useSavePage } from "../hooks";
import { pageSchema, type PageFormInput, type PageValues } from "../schemas";
import type { ContentPage } from "../types";

type Editing = { page?: ContentPage };

/** Pages de contenu (CGU, FAQ, confidentialité…) lues par l'app mobile : /api/admin/pages. */
export function PagesManager() {
  const t = useTranslations("help.pages");
  const tc = useTranslations("common");
  const locale = useLocale();
  const table = useTableUrlState({ defaultSort: "position" });
  const { data, isLoading, isError, refetch } = usePages(table.params);
  const save = useSavePage();
  const [editing, setEditing] = useState<Editing | null>(null);
  const [toDelete, setToDelete] = useState<ContentPage | null>(null);
  const remove = useDeletePage();

  const columns: Column<ContentPage>[] = [
    {
      id: "title",
      header: t("columns.title"),
      sortField: "title_fr",
      cell: (row) => (
        <span className="flex items-center gap-2 font-medium">
          {row.is_system && (
            <Lock className="size-3.5 text-icon-secondary" aria-label={t("system")} />
          )}
          {locale === "en" && row.title_en ? row.title_en : row.title_fr}
        </span>
      ),
    },
    {
      id: "slug",
      header: t("columns.slug"),
      sortField: "slug",
      cell: (row) => <code className="text-label text-secondary">{row.slug}</code>,
    },
    {
      id: "translation",
      header: t("columns.translation"),
      cell: (row) =>
        row.body_en.trim() ? (
          <StatusBadge tone="success">{t("translated")}</StatusBadge>
        ) : (
          <StatusBadge tone="warning">{t("frenchOnly")}</StatusBadge>
        ),
    },
    {
      id: "updated_at",
      header: t("columns.updated"),
      sortField: "updated_at",
      cell: (row) => formatDateTime(row.updated_at, locale),
    },
    {
      id: "published",
      header: t("columns.published"),
      cell: (row) => (
        <Switch
          checked={row.is_published}
          aria-label={`${t("columns.published")} ${row.title_fr}`}
          disabled={save.isPending}
          onCheckedChange={(value) =>
            save.mutate(
              { id: row.id, values: { is_published: value } },
              { onError: (error) => toast.error(errorMessage(error, tc("saveError"))) },
            )
          }
        />
      ),
    },
    {
      id: "actions",
      header: <span className="sr-only">{tc("actions")}</span>,
      cell: (row) => (
        <span className="flex items-center justify-end gap-1">
          <Button
            variant="ghost"
            size="icon-sm"
            aria-label={`${tc("edit")} ${row.title_fr}`}
            onClick={() => setEditing({ page: row })}
          >
            <SquarePen />
          </Button>
          <Button
            variant="ghost"
            size="icon-sm"
            aria-label={`${tc("delete")} ${row.title_fr}`}
            title={row.is_system ? t("systemNoDelete") : undefined}
            disabled={row.is_system}
            onClick={() => setToDelete(row)}
          >
            <Trash2 className="text-icon-error" />
          </Button>
        </span>
      ),
    },
  ];

  return (
    <div className="flex flex-col gap-4">
      <div className="flex flex-wrap items-center gap-3">
        <SearchInput
          value={table.q}
          onChange={table.setQuery}
          placeholder={t("searchPlaceholder")}
          clearLabel={tc("clear")}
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
        <PageDialog
          key={editing.page?.id ?? "new"}
          page={editing.page}
          onClose={() => setEditing(null)}
        />
      )}
      <ConfirmDialog
        open={toDelete !== null}
        onOpenChange={(open) => !open && setToDelete(null)}
        title={t("deleteTitle", { name: toDelete?.title_fr ?? "" })}
        description={t("deleteDescription")}
        confirmLabel={remove.isPending ? tc("deleting") : tc("delete")}
        cancelLabel={tc("cancel")}
        destructive
        pending={remove.isPending}
        onConfirm={async () => {
          if (!toDelete) return;
          try {
            await remove.mutateAsync(toDelete.id);
            toast.success(t("deleted"));
          } catch (error) {
            toast.error(errorMessage(error, t("deleteError")));
          }
          setToDelete(null);
        }}
      />
    </div>
  );
}

function PageDialog({ page, onClose }: { page?: ContentPage; onClose: () => void }) {
  const t = useTranslations("help.pages");
  const tc = useTranslations("common");
  const formId = useId();
  const save = useSavePage();
  const translate = useFieldErrorMessage();
  const form = useForm<PageFormInput, unknown, PageValues>({
    resolver: zodResolver(pageSchema),
    defaultValues: {
      slug: page?.slug ?? "",
      title_fr: page?.title_fr ?? "",
      title_en: page?.title_en ?? "",
      body_fr: page?.body_fr ?? "",
      body_en: page?.body_en ?? "",
      is_published: page?.is_published ?? true,
      position: page?.position ?? 0,
    },
  });
  const { errors } = form.formState;

  const onSubmit = form.handleSubmit(async (values) => {
    try {
      await save.mutateAsync({ id: page?.id, values });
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
          <DialogTitle>{page ? t("editTitle") : t("createTitle")}</DialogTitle>
          <DialogDescription>{t("bodyHint")}</DialogDescription>
        </DialogHeader>
        <form
          id={formId}
          noValidate
          onSubmit={onSubmit}
          className="flex max-h-[65vh] flex-col gap-4 overflow-y-auto pe-1"
        >
          <div className="grid grid-cols-[1fr_8rem] gap-4">
            <FormField
              id="page-slug"
              label={t("fields.slug")}
              hint={page?.is_system ? t("systemSlug") : t("slugHint")}
              error={translate(errors.slug?.message)}
              required
            >
              <Input
                id="page-slug"
                readOnly={page?.is_system}
                aria-invalid={Boolean(errors.slug)}
                {...form.register("slug")}
              />
            </FormField>
            <FormField
              id="page-position"
              label={t("fields.position")}
              error={translate(errors.position?.message)}
            >
              <Input
                id="page-position"
                type="number"
                min={0}
                aria-invalid={Boolean(errors.position)}
                {...form.register("position")}
              />
            </FormField>
          </div>
          <div className="grid grid-cols-2 gap-4">
            <FormField
              id="page-title-fr"
              label={t("fields.titleFr")}
              error={translate(errors.title_fr?.message)}
              required
            >
              <Input
                id="page-title-fr"
                aria-invalid={Boolean(errors.title_fr)}
                {...form.register("title_fr")}
              />
            </FormField>
            <FormField
              id="page-title-en"
              label={t("fields.titleEn")}
              error={translate(errors.title_en?.message)}
            >
              <Input
                id="page-title-en"
                aria-invalid={Boolean(errors.title_en)}
                {...form.register("title_en")}
              />
            </FormField>
          </div>
          <FormField
            id="page-body-fr"
            label={t("fields.bodyFr")}
            error={translate(errors.body_fr?.message)}
          >
            <Textarea id="page-body-fr" rows={10} {...form.register("body_fr")} />
          </FormField>
          <FormField
            id="page-body-en"
            label={t("fields.bodyEn")}
            hint={t("bodyEnHint")}
            error={translate(errors.body_en?.message)}
          >
            <Textarea id="page-body-en" rows={6} {...form.register("body_en")} />
          </FormField>
          <div className="flex items-center gap-3">
            <Controller
              control={form.control}
              name="is_published"
              render={({ field }) => (
                <Switch
                  id="page-published"
                  checked={Boolean(field.value)}
                  onCheckedChange={field.onChange}
                />
              )}
            />
            <label htmlFor="page-published" className="text-body-3">
              {t("fields.published")}
            </label>
          </div>
        </form>
        <DialogFooter>
          <Button type="button" variant="outline" onClick={onClose}>
            {tc("cancel")}
          </Button>
          <Button type="submit" form={formId} disabled={save.isPending}>
            {save.isPending ? tc("saving") : tc("save")}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
