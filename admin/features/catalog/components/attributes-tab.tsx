"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { Plus, Trash2 } from "lucide-react";
import { useTranslations } from "next-intl";
import type { Ref } from "react";
import { useFieldArray, useForm } from "react-hook-form";
import { toast } from "sonner";

import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { applyApiListErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useAllCategories, useSaveAttributes } from "../hooks";
import { attributesSchema, type AttributesValues } from "../schemas";
import { ATTRIBUTE_SUGGESTIONS, type AdminProduct } from "../types";
import { useFormTabHandle, type TabHandle } from "./editor-tab";

/** Onglet « Attributes » (maquette « Admin orders - 11 ») : caractéristiques libres clé / valeur. */
export function AttributesTab({ ref, product }: { ref?: Ref<TabHandle>; product: AdminProduct }) {
  const t = useTranslations("catalog.attributes");
  const te = useTranslations("catalog.editor");
  const save = useSaveAttributes(product.id);
  const { data: categories = [] } = useAllCategories();
  const translate = useFieldErrorMessage();

  const toValues = (items: { name: string; value: string }[]): AttributesValues => ({
    attributes: items.map(({ name, value }) => ({ name, value })),
  });
  const form = useForm<AttributesValues>({
    resolver: zodResolver(attributesSchema),
    defaultValues: toValues(product.attributes),
  });
  const { fields, append, remove } = useFieldArray({ control: form.control, name: "attributes" });
  const rows = form.watch("attributes");
  const errors = form.formState.errors.attributes;

  // Gabarit indicatif de la catégorie racine (ex. Electronics : Power, Dimensions…).
  const rootId = product.category ? (product.category.parent ?? product.category.id) : null;
  const root = categories.find((category) => category.id === rootId);
  const used = new Set(rows.map((row) => row.name.trim().toLowerCase()));
  const suggestions = (root ? (ATTRIBUTE_SUGGESTIONS[root.slug] ?? []) : []).filter(
    (name) => !used.has(name.toLowerCase()),
  );

  useFormTabHandle(ref, form, async (values) => {
    const items = values.attributes.filter((row) => row.name && row.value);
    try {
      const saved = await save.mutateAsync(items);
      form.reset(toValues(saved.data));
      return { ok: true };
    } catch (error) {
      if (!applyApiListErrors(error, form.setError, "attributes"))
        toast.error(errorMessage(error, te("saveError")));
      return { ok: false };
    }
  });

  return (
    <form noValidate onSubmit={(event) => event.preventDefault()} className="flex flex-col gap-5">
      <h2 className="text-body-2 font-medium text-primary">
        {root ? t("titleFor", { category: root.name }) : t("title")}
      </h2>
      {fields.length === 0 && <p className="text-body-3 text-secondary">{t("empty")}</p>}
      {fields.length > 0 && (
        <div className="grid grid-cols-[1fr_2fr_auto] items-start gap-x-4 gap-y-3">
          <span className="text-body-3 text-primary">{t("name")}</span>
          <span className="text-body-3 text-primary">{t("value")}</span>
          <span />
          {fields.map((field, index) => {
            const nameError = translate(errors?.[index]?.name?.message);
            const valueError = translate(errors?.[index]?.value?.message);
            return (
              <div key={field.id} className="contents">
                <div className="flex flex-col gap-1">
                  <Input
                    aria-label={`${t("name")} ${index + 1}`}
                    placeholder={t("namePlaceholder")}
                    aria-invalid={Boolean(nameError)}
                    {...form.register(`attributes.${index}.name`)}
                  />
                  {nameError && (
                    <p role="alert" className="text-label text-error">
                      {nameError}
                    </p>
                  )}
                </div>
                <div className="flex flex-col gap-1">
                  <Input
                    aria-label={`${t("value")} ${index + 1}`}
                    placeholder={t("valuePlaceholder")}
                    aria-invalid={Boolean(valueError)}
                    {...form.register(`attributes.${index}.value`)}
                  />
                  {valueError && (
                    <p role="alert" className="text-label text-error">
                      {valueError}
                    </p>
                  )}
                </div>
                <Button
                  type="button"
                  variant="ghost"
                  size="icon"
                  aria-label={t("remove")}
                  onClick={() => remove(index)}
                >
                  <Trash2 className="text-icon-error" />
                </Button>
              </div>
            );
          })}
        </div>
      )}
      {suggestions.length > 0 && (
        <div className="flex flex-wrap items-center gap-2">
          <span className="text-label text-secondary">{t("suggestions")}</span>
          {suggestions.map((name) => (
            <Button
              key={name}
              type="button"
              variant="secondary"
              size="xs"
              onClick={() => append({ name, value: "" }, { shouldFocus: false })}
            >
              <Plus /> {name}
            </Button>
          ))}
        </div>
      )}
      <Button
        type="button"
        variant="link"
        className="h-auto self-start p-0"
        onClick={() => append({ name: "", value: "" })}
      >
        <Plus /> {t("add")}
      </Button>
    </form>
  );
}
