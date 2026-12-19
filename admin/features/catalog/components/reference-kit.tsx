"use client";

import { Plus, SquarePen, Trash2 } from "lucide-react";
import { useTranslations } from "next-intl";
import type { ReactNode } from "react";
import { Controller, type Control, type FieldValues, type Path } from "react-hook-form";
import { toast } from "sonner";

import { ConfirmDialog } from "@/components/shared/confirm-dialog";
import { SearchInput } from "@/components/shared/search-input";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Switch } from "@/components/ui/switch";
import { errorMessage } from "@/lib/forms";

import { useDeleteReference, useSaveReference } from "../hooks";
import type { ReferenceResource } from "../types";

/** Barre d'outils des référentiels : recherche + bouton « Nouveau ». */
export function ReferenceToolbar({
  q,
  onQueryChange,
  searchPlaceholder,
  addLabel,
  onAdd,
  children,
}: {
  q: string;
  onQueryChange: (q: string) => void;
  searchPlaceholder: string;
  addLabel: string;
  onAdd: () => void;
  children?: ReactNode;
}) {
  const tc = useTranslations("common");
  return (
    <div className="flex flex-wrap items-center gap-3">
      <SearchInput
        value={q}
        onChange={onQueryChange}
        placeholder={searchPlaceholder}
        clearLabel={tc("clear")}
      />
      {children}
      <Button className="ms-auto" onClick={onAdd}>
        {addLabel}
        <Plus data-icon="inline-end" />
      </Button>
    </div>
  );
}

/** Boutons « Modifier » / « Supprimer » d'une ligne. */
export function RowActions({
  name,
  onEdit,
  onDelete,
  children,
}: {
  name: string;
  onEdit: () => void;
  onDelete: () => void;
  children?: ReactNode;
}) {
  const tc = useTranslations("common");
  return (
    <span className="flex items-center justify-end gap-1">
      {children}
      <Button variant="ghost" size="icon-sm" aria-label={`${tc("edit")} ${name}`} onClick={onEdit}>
        <SquarePen />
      </Button>
      <Button
        variant="ghost"
        size="icon-sm"
        aria-label={`${tc("delete")} ${name}`}
        onClick={onDelete}
      >
        <Trash2 className="text-icon-error" />
      </Button>
    </span>
  );
}

/** Interrupteur enregistré immédiatement (`PATCH { [field]: checked }`). */
export function InlineSwitch({
  resource,
  id,
  field,
  checked,
  label,
}: {
  resource: ReferenceResource;
  id: number;
  field: string;
  checked: boolean;
  label: string;
}) {
  const t = useTranslations("catalog.reference");
  const save = useSaveReference(resource);
  return (
    <Switch
      checked={checked}
      aria-label={label}
      disabled={save.isPending}
      onCheckedChange={(value) =>
        save.mutate(
          { id, values: { [field]: value } },
          { onError: (error) => toast.error(errorMessage(error, t("toggleError"))) },
        )
      }
    />
  );
}

/** Confirmation de suppression ; les erreurs métier (CATEGORY_NOT_EMPTY…) sont affichées en toast. */
export function DeleteReferenceDialog({
  resource,
  target,
  onClose,
}: {
  resource: ReferenceResource;
  target: { id: number; name: string } | null;
  onClose: () => void;
}) {
  const t = useTranslations("catalog.reference");
  const tc = useTranslations("common");
  const remove = useDeleteReference(resource);
  return (
    <ConfirmDialog
      open={target !== null}
      onOpenChange={(open) => !open && onClose()}
      title={t("deleteTitle", { name: target?.name ?? "" })}
      description={t("deleteDescription")}
      confirmLabel={remove.isPending ? tc("deleting") : tc("delete")}
      cancelLabel={tc("cancel")}
      destructive
      pending={remove.isPending}
      onConfirm={async () => {
        if (!target) return;
        try {
          await remove.mutateAsync(target.id);
          toast.success(t("deleted"));
          onClose();
        } catch (error) {
          toast.error(errorMessage(error, t("deleteError")));
          onClose();
        }
      }}
    />
  );
}

/** Dialog de création / modification d'un élément de référentiel. */
export function ReferenceDialog({
  open,
  onOpenChange,
  title,
  description,
  formId,
  pending,
  children,
}: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title: string;
  description?: string;
  formId: string;
  pending: boolean;
  children: ReactNode;
}) {
  const tc = useTranslations("common");
  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>{title}</DialogTitle>
          {description && <DialogDescription>{description}</DialogDescription>}
        </DialogHeader>
        {children}
        <DialogFooter>
          <Button type="button" variant="outline" onClick={() => onOpenChange(false)}>
            {tc("cancel")}
          </Button>
          <Button type="submit" form={formId} disabled={pending}>
            {pending ? tc("saving") : tc("save")}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}

/** Interrupteur d'un formulaire de référentiel (actif, mis en avant…). */
export function FormSwitch<T extends FieldValues>({
  control,
  name,
  id,
  label,
}: {
  control: Control<T>;
  name: Path<T>;
  id: string;
  label: string;
}) {
  return (
    <div className="flex items-center gap-3">
      <Controller
        control={control}
        name={name}
        render={({ field }) => (
          <Switch id={id} checked={Boolean(field.value)} onCheckedChange={field.onChange} />
        )}
      />
      <label htmlFor={id} className="text-body-3">
        {label}
      </label>
    </div>
  );
}
