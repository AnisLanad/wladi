"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useLocale, useTranslations } from "next-intl";
import { useId, useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";

import { FormField } from "@/components/shared/form-field";
import { Input } from "@/components/ui/input";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Skeleton } from "@/components/ui/skeleton";
import { Textarea } from "@/components/ui/textarea";
import { FormSwitch, ReferenceDialog } from "@/features/catalog/components/reference-kit";
import { fromLocalInput, toLocalInput } from "@/features/catalog/datetime";
import { ApiError } from "@/lib/api";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { formatPrice } from "@/lib/format";
import { useFieldErrorMessage } from "@/lib/i18n";

import { usePromotion, useSavePromotion } from "../hooks";
import { promotionSchema, toAmount, type PromotionValues } from "../schemas";
import {
  DISCOUNT_TYPES,
  type AdminPromotion,
  type PickedProduct,
  type PromotionWrite,
} from "../types";
import { ProductPicker } from "./product-picker";

/** Produits en conflit renvoyés par l'API (422 `PROMOTION_OVERLAP` / `PROMOTION_EXCEEDS_PRICE`). */
function conflictNames(error: unknown): string[] {
  if (!(error instanceof ApiError) || !error.details || Array.isArray(error.details)) return [];
  const products = error.details.products;
  if (!Array.isArray(products)) return [];
  return products
    .map((item) =>
      item && typeof item === "object" ? (item as { product?: unknown }).product : null,
    )
    .filter((name): name is string => typeof name === "string");
}

export function toPromotionWrite(values: PromotionValues): PromotionWrite {
  return {
    name: values.name.trim(),
    description: values.description.trim(),
    discount_type: values.discount_type,
    value: toAmount(values.value),
    starts_at: fromLocalInput(values.starts_at) ?? values.starts_at,
    ends_at: fromLocalInput(values.ends_at) ?? values.ends_at,
    is_active: values.is_active,
    product_ids: values.product_ids,
  };
}

/** Création / modification d'une promotion produit (pas de maquette). */
export function PromotionDialog({ id, onClose }: { id?: number; onClose: () => void }) {
  const t = useTranslations("promotions.products");
  const detail = usePromotion(id ?? null);
  if (id !== undefined && !detail.data) {
    return (
      <ReferenceDialog
        open
        onOpenChange={(open) => !open && onClose()}
        title={t("editTitle")}
        formId="promotion-loading"
        pending
      >
        <Skeleton className="h-64" />
      </ReferenceDialog>
    );
  }
  return <PromotionForm promotion={detail.data} onClose={onClose} />;
}

function PromotionForm({
  promotion,
  onClose,
}: {
  promotion?: AdminPromotion;
  onClose: () => void;
}) {
  const t = useTranslations("promotions.products");
  const tc = useTranslations("common");
  const locale = useLocale();
  const formId = useId();
  const save = useSavePromotion();
  const translate = useFieldErrorMessage();
  const [picked, setPicked] = useState<PickedProduct[]>(
    () =>
      promotion?.products?.map((product) => ({
        id: product.id,
        name: product.name,
        thumbnail: product.thumbnail,
        price: product.original_price,
      })) ?? [],
  );
  const form = useForm<PromotionValues>({
    resolver: zodResolver(promotionSchema),
    defaultValues: {
      name: promotion?.name ?? "",
      description: promotion?.description ?? "",
      discount_type: promotion?.discount_type ?? "percent",
      value: promotion?.value ?? "",
      starts_at: toLocalInput(promotion?.starts_at),
      ends_at: toLocalInput(promotion?.ends_at),
      is_active: promotion?.is_active ?? true,
      product_ids: promotion?.products?.map((product) => product.id) ?? [],
    },
  });
  const { errors } = form.formState;
  const discountType = form.watch("discount_type");
  const value = Number(toAmount(form.watch("value") || "0"));

  const preview = (price: string) => {
    const base = Number(price);
    if (!Number.isFinite(base) || !(value > 0)) return null;
    const reduced = discountType === "percent" ? base * (1 - value / 100) : base - value;
    return formatPrice(Math.max(reduced, 0), { locale });
  };

  const onPick = (products: PickedProduct[]) => {
    setPicked(products);
    form.setValue(
      "product_ids",
      products.map((product) => product.id),
      { shouldValidate: form.formState.isSubmitted },
    );
  };

  const onSubmit = form.handleSubmit(async (values) => {
    try {
      await save.mutateAsync({ id: promotion?.id, values: toPromotionWrite(values) });
      toast.success(t("saved"));
      onClose();
    } catch (error) {
      const names = conflictNames(error);
      if (names.length > 0) {
        form.setError("product_ids", {
          type: "server",
          message: `${errorMessage(error, tc("saveError"))} ${names.join(", ")}`,
        });
        return;
      }
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  return (
    <ReferenceDialog
      open
      onOpenChange={(open) => !open && onClose()}
      title={promotion ? t("editTitle") : t("createTitle")}
      description={t("dialogDescription")}
      formId={formId}
      pending={save.isPending}
    >
      <form
        id={formId}
        noValidate
        onSubmit={onSubmit}
        className="grid max-h-[65vh] grid-cols-2 gap-4 overflow-y-auto pe-1"
      >
        <FormField
          id="promotion-name"
          label={t("fields.name")}
          error={translate(errors.name?.message)}
          className="col-span-2"
          required
        >
          <Input
            id="promotion-name"
            aria-invalid={Boolean(errors.name)}
            {...form.register("name")}
          />
        </FormField>
        <FormField
          id="promotion-description"
          label={t("fields.description")}
          hint={t("hints.description")}
          error={translate(errors.description?.message)}
          className="col-span-2"
        >
          <Textarea
            id="promotion-description"
            rows={2}
            aria-invalid={Boolean(errors.description)}
            {...form.register("description")}
          />
        </FormField>
        <FormField id="promotion-type" label={t("fields.discountType")} required>
          <Controller
            control={form.control}
            name="discount_type"
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger id="promotion-type" className="w-full">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  {DISCOUNT_TYPES.map((type) => (
                    <SelectItem key={type} value={type}>
                      {t(`types.${type}`)}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
        </FormField>
        <FormField
          id="promotion-value"
          label={discountType === "percent" ? t("fields.percent") : t("fields.amount")}
          error={translate(errors.value?.message)}
          required
        >
          <Input
            id="promotion-value"
            inputMode="decimal"
            aria-invalid={Boolean(errors.value)}
            {...form.register("value")}
          />
        </FormField>
        <FormField
          id="promotion-starts"
          label={t("fields.startsAt")}
          error={translate(errors.starts_at?.message)}
          required
        >
          <Input
            id="promotion-starts"
            type="datetime-local"
            aria-invalid={Boolean(errors.starts_at)}
            {...form.register("starts_at")}
          />
        </FormField>
        <FormField
          id="promotion-ends"
          label={t("fields.endsAt")}
          error={translate(errors.ends_at?.message)}
          required
        >
          <Input
            id="promotion-ends"
            type="datetime-local"
            aria-invalid={Boolean(errors.ends_at)}
            {...form.register("ends_at")}
          />
        </FormField>
        <div className="col-span-2">
          <FormSwitch
            control={form.control}
            name="is_active"
            id="promotion-active"
            label={t("fields.active")}
          />
        </div>
        <FormField
          id="promotion-products"
          label={t("fields.products")}
          hint={t("hints.products")}
          error={translate(errors.product_ids?.message)}
          className="col-span-2"
          required
        >
          <ProductPicker value={picked} onChange={onPick} invalid={Boolean(errors.product_ids)} />
        </FormField>
        {picked.length > 0 && value > 0 && (
          <ul className="col-span-2 flex flex-col gap-1 text-label" aria-label={t("pricePreview")}>
            {picked.slice(0, 5).map((product) => (
              <li key={product.id} className="flex justify-between gap-3">
                <span className="truncate text-secondary">{product.name}</span>
                <span className="whitespace-nowrap">
                  <s className="text-tertiary">{formatPrice(product.price, { locale })}</s>{" "}
                  <span className="font-medium text-main">{preview(product.price)}</span>
                </span>
              </li>
            ))}
            {picked.length > 5 && (
              <li className="text-tertiary">{t("more", { count: picked.length - 5 })}</li>
            )}
          </ul>
        )}
      </form>
    </ReferenceDialog>
  );
}
