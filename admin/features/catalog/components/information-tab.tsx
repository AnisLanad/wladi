"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useTranslations } from "next-intl";
import type { Ref } from "react";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";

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
import { Separator } from "@/components/ui/separator";
import { Switch } from "@/components/ui/switch";
import { Textarea } from "@/components/ui/textarea";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useAllReferences, useCreateProduct, useUpdateProduct } from "../hooks";
import {
  EMPTY_PRODUCT_INFO,
  productInfoSchema,
  toProductInfoValues,
  toProductWrite,
  type ProductInfoValues,
} from "../schemas";
import {
  AGE_RANGES,
  AUDIENCES,
  type AdminBrand,
  type AdminProduct,
  type Audience,
  type ProductWrite,
} from "../types";
import { CategorySelect } from "./category-select";
import { useFormTabHandle, type TabHandle } from "./editor-tab";

const NO_BRAND = "__none__";

/** Onglet « Information » (maquette « Admin orders - 9 »). Premier enregistrement = création du brouillon. */
export function InformationTab({
  ref,
  product,
  createExtras,
}: {
  ref?: Ref<TabHandle>;
  product?: AdminProduct;
  /** Champs du panneau Publication à inclure lors de la création (date de lancement). */
  createExtras?: ProductWrite;
}) {
  const t = useTranslations("catalog.info");
  const te = useTranslations("catalog.editor");
  const tc = useTranslations("common");
  const create = useCreateProduct();
  const update = useUpdateProduct(product?.id ?? "");
  const { data: brands = [] } = useAllReferences<AdminBrand>("brands");

  const form = useForm<ProductInfoValues>({
    resolver: zodResolver(productInfoSchema),
    defaultValues: product ? toProductInfoValues(product) : EMPTY_PRODUCT_INFO,
  });
  const { errors } = form.formState;
  const translate = useFieldErrorMessage();
  const fieldError = (key: keyof ProductInfoValues) => translate(errors[key]?.message);
  const allowBackorder = form.watch("allow_backorder");

  useFormTabHandle(ref, form, async (values) => {
    try {
      const body = toProductWrite(values);
      const saved = product
        ? await update.mutateAsync(body)
        : await create.mutateAsync({ ...body, ...createExtras });
      form.reset(toProductInfoValues(saved));
      return { ok: true, created: product ? undefined : saved };
    } catch (error) {
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, te("saveError")));
      return { ok: false };
    }
  });

  return (
    <form noValidate onSubmit={(event) => event.preventDefault()} className="flex flex-col gap-5">
      <FormField id="product-name" label={t("name")} error={fieldError("name")} required>
        <Input
          id="product-name"
          placeholder={t("namePlaceholder")}
          aria-invalid={Boolean(errors.name)}
          {...form.register("name")}
        />
      </FormField>
      <div className="grid grid-cols-2 gap-5">
        <FormField id="product-brand" label={t("brand")} error={fieldError("brand")}>
          <Controller
            control={form.control}
            name="brand"
            render={({ field }) => (
              <Select
                value={field.value}
                onValueChange={(value) => field.onChange(value === NO_BRAND ? "" : value)}
              >
                <SelectTrigger id="product-brand" className="w-full">
                  <SelectValue placeholder={t("brandPlaceholder")} />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value={NO_BRAND}>{tc("none")}</SelectItem>
                  <SelectSeparator />
                  {brands.map((brand) => (
                    <SelectItem key={brand.id} value={String(brand.id)}>
                      {brand.name}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
        </FormField>
        <FormField
          id="product-category"
          label={t("category")}
          error={fieldError("category")}
          required
        >
          <Controller
            control={form.control}
            name="category"
            render={({ field }) => (
              <CategorySelect
                id="product-category"
                value={field.value}
                onChange={field.onChange}
                placeholder={t("categoryPlaceholder")}
                invalid={Boolean(errors.category)}
              />
            )}
          />
        </FormField>
      </div>
      <FormField
        id="product-description"
        label={t("description")}
        error={fieldError("description")}
      >
        <Textarea
          id="product-description"
          rows={5}
          placeholder={t("descriptionPlaceholder")}
          aria-invalid={Boolean(errors.description)}
          {...form.register("description")}
        />
      </FormField>
      <div className="grid grid-cols-2 gap-5">
        <FormField id="product-price" label={t("price")} error={fieldError("price")}>
          <Input
            id="product-price"
            inputMode="decimal"
            placeholder="3500.00"
            aria-invalid={Boolean(errors.price)}
            {...form.register("price")}
          />
        </FormField>
        <FormField
          id="product-compare"
          label={t("compareAtPrice")}
          hint={t("compareAtPriceHint")}
          error={fieldError("compare_at_price")}
        >
          <Input
            id="product-compare"
            inputMode="decimal"
            placeholder="4500.00"
            aria-invalid={Boolean(errors.compare_at_price)}
            {...form.register("compare_at_price")}
          />
        </FormField>
      </div>
      <div className="grid grid-cols-3 gap-5">
        <FormField id="product-sku" label={t("sku")} error={fieldError("sku")}>
          <Input
            id="product-sku"
            placeholder="SKU-001"
            aria-invalid={Boolean(errors.sku)}
            {...form.register("sku")}
          />
        </FormField>
        <FormField id="product-fit" label={t("fit")} error={fieldError("fit")}>
          <Input
            id="product-fit"
            placeholder={t("fitPlaceholder")}
            aria-invalid={Boolean(errors.fit)}
            {...form.register("fit")}
          />
        </FormField>
        <FormField id="product-season" label={t("season")} error={fieldError("season")}>
          <Input
            id="product-season"
            placeholder={t("seasonPlaceholder")}
            aria-invalid={Boolean(errors.season)}
            {...form.register("season")}
          />
        </FormField>
      </div>
      <div className="grid grid-cols-3 gap-5">
        <div className="col-span-2 flex flex-col gap-2">
          <span id="product-ages-label" className="text-body-3 font-medium text-primary">
            {t("ageRanges")}
          </span>
          <Controller
            control={form.control}
            name="age_ranges"
            render={({ field }) => (
              <div
                role="group"
                aria-labelledby="product-ages-label"
                className="flex flex-wrap gap-2"
              >
                {AGE_RANGES.map((range) => {
                  const selected = field.value.includes(range);
                  return (
                    <button
                      key={range}
                      type="button"
                      aria-pressed={selected}
                      onClick={() =>
                        field.onChange(
                          selected
                            ? field.value.filter((value) => value !== range)
                            : [...field.value, range],
                        )
                      }
                      className={
                        selected
                          ? "rounded-full border border-highlight bg-highlight px-4 py-1.5 text-body-3 font-medium text-inverse"
                          : "rounded-full border border-primary bg-surface px-4 py-1.5 text-body-3 text-secondary hover:bg-secondary"
                      }
                    >
                      {t("ageRange", { range })}
                    </button>
                  );
                })}
              </div>
            )}
          />
          <p className="text-label text-secondary">{t("ageRangesHint")}</p>
        </div>
        <FormField id="product-audience" label={t("audience")}>
          <Controller
            control={form.control}
            name="audience"
            render={({ field }) => (
              <Select
                value={field.value}
                onValueChange={(value) => field.onChange(value as Audience)}
              >
                <SelectTrigger id="product-audience" className="w-full">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  {AUDIENCES.map((audience) => (
                    <SelectItem key={audience} value={audience}>
                      {t(`audiences.${audience}`)}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
        </FormField>
      </div>
      <Separator />
      <div className="flex items-center justify-between gap-6">
        <div className="flex flex-col gap-1">
          <label htmlFor="product-backorder" className="text-body-3 font-medium text-primary">
            {t("backorder")}
          </label>
          <p className="text-label text-secondary">{t("backorderHint")}</p>
        </div>
        <Controller
          control={form.control}
          name="allow_backorder"
          render={({ field }) => (
            <Switch id="product-backorder" checked={field.value} onCheckedChange={field.onChange} />
          )}
        />
      </div>
      {allowBackorder && (
        <FormField
          id="product-lead-time"
          label={t("leadTime")}
          hint={t("leadTimeHint")}
          error={fieldError("backorder_lead_time")}
          className="max-w-xs"
        >
          <Input
            id="product-lead-time"
            inputMode="numeric"
            placeholder="7"
            aria-invalid={Boolean(errors.backorder_lead_time)}
            {...form.register("backorder_lead_time")}
          />
        </FormField>
      )}
    </form>
  );
}
