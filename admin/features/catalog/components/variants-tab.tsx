"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { Plus, Trash2 } from "lucide-react";
import { useTranslations } from "next-intl";
import type { Ref } from "react";
import { Controller, useFieldArray, useForm } from "react-hook-form";
import { toast } from "sonner";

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
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { ApiError } from "@/lib/api";
import { applyApiListErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useAllColors, useSaveVariants } from "../hooks";
import {
  EMPTY_VARIANT,
  toVariantRow,
  toVariantWrite,
  variantsSchema,
  type VariantRow,
  type VariantsValues,
} from "../schemas";
import type { AdminProduct } from "../types";
import { Swatch } from "./colors-manager";
import { useFormTabHandle, type TabHandle } from "./editor-tab";

const NO_COLOR = "__none__";

/** Onglet « Variants & Stock » (maquette « Admin orders - 12 ») : table éditable, enregistrée par PUT. */
export function VariantsTab({ ref, product }: { ref?: Ref<TabHandle>; product: AdminProduct }) {
  const t = useTranslations("catalog.variants");
  const te = useTranslations("catalog.editor");
  const save = useSaveVariants(product.id);
  const { data: colors = [] } = useAllColors();
  const translate = useFieldErrorMessage();

  const form = useForm<VariantsValues>({
    resolver: zodResolver(variantsSchema),
    defaultValues: { variants: product.variants.map(toVariantRow) },
  });
  const { fields, append, remove } = useFieldArray({
    control: form.control,
    name: "variants",
    keyName: "key",
  });
  const errors = form.formState.errors.variants;
  const rows = form.watch("variants");
  const totalStock = rows.reduce((sum, row) => sum + (Number(row.stock) || 0), 0);

  useFormTabHandle(ref, form, async (values) => {
    try {
      const saved = await save.mutateAsync(values.variants.map(toVariantWrite));
      form.reset({ variants: saved.data.map(toVariantRow) });
      return { ok: true };
    } catch (error) {
      if (error instanceof ApiError && error.code === "SKU_TAKEN") toast.error(t("skuTaken"));
      else if (!applyApiListErrors(error, form.setError, "variants", { options: "size" }))
        toast.error(errorMessage(error, te("saveError")));
      return { ok: false };
    }
  });

  const cellError = (index: number, key: keyof VariantRow) => {
    const message = translate(errors?.[index]?.[key]?.message);
    return message ? (
      <p role="alert" className="mt-1 text-label text-error">
        {message}
      </p>
    ) : null;
  };

  return (
    <form noValidate onSubmit={(event) => event.preventDefault()} className="flex flex-col gap-4">
      <div className="flex items-center justify-between gap-4">
        <h2 className="text-body-2 font-medium text-primary">
          {t("title", { count: fields.length })}
        </h2>
        <Button
          type="button"
          variant="link"
          className="h-auto p-0"
          onClick={() => append({ ...EMPTY_VARIANT })}
        >
          <Plus /> {t("add")}
        </Button>
      </div>
      {fields.length === 0 ? (
        <p className="text-body-3 text-secondary">{t("empty")}</p>
      ) : (
        <div className="overflow-x-auto rounded-lg border border-primary">
          <Table className="min-w-3xl">
            <TableHeader className="bg-secondary">
              <TableRow className="hover:bg-transparent">
                <TableHead className="px-3 text-body-3 font-normal">{t("size")}</TableHead>
                <TableHead className="px-3 text-body-3 font-normal">{t("color")}</TableHead>
                <TableHead className="px-3 text-body-3 font-normal">{t("sku")}</TableHead>
                <TableHead className="px-3 text-body-3 font-normal">{t("price")}</TableHead>
                <TableHead className="px-3 text-body-3 font-normal">{t("stock")}</TableHead>
                <TableHead className="px-3 text-body-3 font-normal">{t("sold")}</TableHead>
                <TableHead className="w-12" />
              </TableRow>
            </TableHeader>
            <TableBody>
              {fields.map((field, index) => (
                <TableRow key={field.key} className="align-top hover:bg-transparent">
                  <TableCell className="px-3 py-2">
                    <Input
                      aria-label={`${t("size")} ${index + 1}`}
                      placeholder={t("sizePlaceholder")}
                      {...form.register(`variants.${index}.size`)}
                    />
                    {cellError(index, "size")}
                  </TableCell>
                  <TableCell className="px-3 py-2">
                    <Controller
                      control={form.control}
                      name={`variants.${index}.color`}
                      render={({ field: colorField }) => (
                        <Select
                          value={colorField.value || NO_COLOR}
                          onValueChange={(value) =>
                            colorField.onChange(value === NO_COLOR ? "" : value)
                          }
                        >
                          <SelectTrigger aria-label={`${t("color")} ${index + 1}`} className="w-40">
                            <SelectValue />
                          </SelectTrigger>
                          <SelectContent>
                            <SelectItem value={NO_COLOR}>{t("noColor")}</SelectItem>
                            <SelectSeparator />
                            {colors.map((color) => (
                              <SelectItem key={color.id} value={color.name}>
                                <Swatch hex={color.hex} />
                                {color.name}
                              </SelectItem>
                            ))}
                            {colorField.value &&
                              !colors.some((color) => color.name === colorField.value) && (
                                <SelectItem value={colorField.value}>{colorField.value}</SelectItem>
                              )}
                          </SelectContent>
                        </Select>
                      )}
                    />
                  </TableCell>
                  <TableCell className="px-3 py-2">
                    <Input
                      aria-label={`${t("sku")} ${index + 1}`}
                      placeholder="SKU-001"
                      {...form.register(`variants.${index}.sku`)}
                    />
                    {cellError(index, "sku")}
                  </TableCell>
                  <TableCell className="px-3 py-2">
                    <Input
                      aria-label={`${t("price")} ${index + 1}`}
                      inputMode="decimal"
                      placeholder={t("pricePlaceholder")}
                      {...form.register(`variants.${index}.price`)}
                    />
                    {cellError(index, "price")}
                  </TableCell>
                  <TableCell className="px-3 py-2">
                    <Input
                      aria-label={`${t("stock")} ${index + 1}`}
                      inputMode="numeric"
                      className="w-24"
                      {...form.register(`variants.${index}.stock`)}
                    />
                    {cellError(index, "stock")}
                  </TableCell>
                  <TableCell className="px-3 py-2">
                    <span className="flex h-10 items-center text-secondary">
                      {rows[index]?.sold_count ?? 0}
                    </span>
                  </TableCell>
                  <TableCell className="px-1 py-2">
                    <Button
                      type="button"
                      variant="ghost"
                      size="icon"
                      aria-label={t("remove")}
                      onClick={() => remove(index)}
                    >
                      <Trash2 className="text-icon-error" />
                    </Button>
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      )}
      <p className="text-body-3 text-secondary">{t("total", { stock: totalStock })}</p>
    </form>
  );
}
