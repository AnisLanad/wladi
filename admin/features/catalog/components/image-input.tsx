"use client";

import { ImageUp, Trash2 } from "lucide-react";
import { useTranslations } from "next-intl";
import { useEffect, useMemo, useRef, useState } from "react";

import { Button } from "@/components/ui/button";
import { ACCEPTED_IMAGE_TYPES, validateCatalogImage } from "@/lib/images";

import { Thumbnail } from "./product-thumbnail";

/**
 * Sélection d'une image de référentiel (catégorie, logo, bannière).
 * `value` : `undefined` = inchangée, `null` = à retirer, File = nouvelle image.
 */
export function ImageInput({
  id,
  current,
  value,
  onChange,
  removable = true,
  error,
}: {
  id: string;
  current: string | null | undefined;
  value: File | null | undefined;
  onChange: (value: File | null | undefined) => void;
  removable?: boolean;
  error?: string;
}) {
  const t = useTranslations("catalog.reference");
  const tv = useTranslations("validation");
  const input = useRef<HTMLInputElement>(null);
  const [problem, setProblem] = useState<string | null>(null);
  const preview = useMemo(() => (value ? URL.createObjectURL(value) : null), [value]);
  useEffect(
    () => () => {
      if (preview) URL.revokeObjectURL(preview);
    },
    [preview],
  );
  const src = value === null ? null : (preview ?? current ?? null);
  const message = problem ?? error;

  return (
    <div className="flex flex-col gap-2">
      <div className="flex items-center gap-3">
        <Thumbnail src={src} alt={t("image")} size="md" />
        <input
          ref={input}
          id={id}
          type="file"
          accept={ACCEPTED_IMAGE_TYPES.join(",")}
          className="sr-only"
          onChange={(event) => {
            const file = event.target.files?.[0];
            event.target.value = "";
            if (!file) return;
            const invalid = validateCatalogImage(file);
            setProblem(invalid ? tv(invalid) : null);
            if (!invalid) onChange(file);
          }}
        />
        <Button type="button" variant="outline" size="sm" onClick={() => input.current?.click()}>
          <ImageUp /> {t("changeImage")}
        </Button>
        {removable && src && (
          <Button
            type="button"
            variant="ghost"
            size="sm"
            onClick={() => onChange(current ? null : undefined)}
          >
            <Trash2 /> {t("removeImage")}
          </Button>
        )}
      </div>
      {message && (
        <p role="alert" className="text-label text-error">
          {message}
        </p>
      )}
    </div>
  );
}
