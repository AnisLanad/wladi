"use client";

import { Check } from "lucide-react";
import Image from "next/image";
import { useTranslations } from "next-intl";
import { toast } from "sonner";

import { FormField } from "@/components/shared/form-field";
import { StatusBadge } from "@/components/shared/status-badge";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { errorMessage } from "@/lib/forms";
import { cn } from "@/lib/utils";

import { useUpdateProduct } from "../hooks";
import { TRYON_MODES, type AdminProduct, type ProductWrite, type TryOnMode } from "../types";

/**
 * Essayage virtuel (Module 15) dans l'onglet « Media » : type de pièce (auto / imposé /
 * jamais) et photo envoyée à l'IA. Enregistrement immédiat, comme les images.
 */
export function TryOnPanel({ product }: { product: AdminProduct }) {
  const t = useTranslations("catalog.tryon");
  const update = useUpdateProduct(product.id);
  const suggested = product.tryon_suggested_slot;
  // Photo effective : celle choisie, sinon l'image principale.
  const reference =
    product.images.find((image) => image.id === product.tryon_image)?.id ??
    product.images[0]?.id ??
    null;

  const save = (body: ProductWrite) =>
    update.mutate(body, {
      onSuccess: () => toast.success(t("saved")),
      onError: (error) => toast.error(errorMessage(error, t("saveError"))),
    });

  return (
    <section
      aria-labelledby="product-tryon-title"
      className="flex flex-col gap-4 rounded-lg border border-primary p-5"
    >
      <header className="flex items-start justify-between gap-4">
        <div className="flex flex-col gap-1">
          <h3 id="product-tryon-title" className="text-body-1 font-medium text-primary">
            {t("title")}
          </h3>
          <p className="text-label text-secondary">{t("description")}</p>
        </div>
        <StatusBadge tone={product.tryon_slot ? "success" : "neutral"}>
          {product.tryon_slot
            ? t("status", { slot: t(`slots.${product.tryon_slot}`) })
            : t("statusNone")}
        </StatusBadge>
      </header>

      <FormField
        id="product-tryon-mode"
        label={t("mode")}
        hint={
          suggested ? t("suggested", { slot: t(`slots.${suggested}`) }) : t("suggestedNone")
        }
        className="max-w-sm"
      >
        <Select
          value={product.tryon_mode}
          disabled={update.isPending}
          onValueChange={(mode) => save({ tryon_mode: mode as TryOnMode })}
        >
          <SelectTrigger id="product-tryon-mode" className="w-full">
            <SelectValue />
          </SelectTrigger>
          <SelectContent>
            {TRYON_MODES.map((mode) => (
              <SelectItem key={mode} value={mode}>
                {mode === "auto" && suggested
                  ? t("modes.autoWith", { slot: t(`slots.${suggested}`) })
                  : t(`modes.${mode}`)}
              </SelectItem>
            ))}
          </SelectContent>
        </Select>
      </FormField>

      {product.images.length === 0 ? (
        <p className="text-label text-secondary">{t("noImage")}</p>
      ) : (
        product.tryon_mode !== "none" && (
          <div className="flex flex-col gap-2">
            <p id="product-tryon-image" className="text-body-3 text-primary">
              {t("image")}
            </p>
            <p className="text-label text-secondary">{t("imageHint")}</p>
            <div
              role="radiogroup"
              aria-labelledby="product-tryon-image"
              className="flex flex-wrap gap-3"
            >
              {product.images.map((image, index) => {
                const checked = image.id === reference;
                return (
                  <button
                    key={image.id}
                    type="button"
                    role="radio"
                    aria-checked={checked}
                    aria-label={t("useImage", { position: index + 1 })}
                    disabled={update.isPending}
                    // La 1re image = « image principale » : suit les réordonnancements.
                    onClick={() => !checked && save({ tryon_image: index === 0 ? null : image.id })}
                    className={cn(
                      "relative size-20 overflow-hidden rounded-md border-2 bg-secondary transition-colors disabled:cursor-wait",
                      checked ? "border-main" : "border-transparent hover:border-strong",
                    )}
                  >
                    <Image
                      src={image.thumbnail ?? image.image}
                      alt=""
                      fill
                      unoptimized
                      sizes="80px"
                      className="object-cover"
                    />
                    {checked && (
                      <Check
                        className="absolute end-1 top-1 size-4 rounded-full bg-primary p-0.5 text-inverse"
                        aria-hidden
                      />
                    )}
                  </button>
                );
              })}
            </div>
          </div>
        )
      )}
    </section>
  );
}
