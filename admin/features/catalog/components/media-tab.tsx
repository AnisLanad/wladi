"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { ArrowDown, ArrowUp, GripVertical, Loader2, Trash2, Upload } from "lucide-react";
import Image from "next/image";
import { useTranslations } from "next-intl";
import { useEffect, useRef, useState, type DragEvent, type Ref } from "react";
import { useForm } from "react-hook-form";
import { toast } from "sonner";

import { FormField } from "@/components/shared/form-field";
import { StatusBadge } from "@/components/shared/status-badge";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";
import { ACCEPTED_IMAGE_TYPES, validateCatalogImage } from "@/lib/images";
import { cn } from "@/lib/utils";

import { useDeleteImage, useReorderImages, useUpdateProduct, useUploadImages } from "../hooks";
import { mediaSchema, type MediaValues } from "../schemas";
import type { AdminProduct, ProductImage } from "../types";
import { useFormTabHandle, type TabHandle } from "./editor-tab";

/** Limite de fichiers par requête côté API. */
const BATCH_SIZE = 20;

/** Onglet « Media » (maquette « Admin orders - 10 ») : images (envoi immédiat) + URL vidéo. */
export function MediaTab({ ref, product }: { ref?: Ref<TabHandle>; product: AdminProduct }) {
  const t = useTranslations("catalog.media");
  const te = useTranslations("catalog.editor");
  const tv = useTranslations("validation");
  const upload = useUploadImages(product.id);
  const reorder = useReorderImages(product.id);
  const remove = useDeleteImage(product.id);
  const update = useUpdateProduct(product.id);
  const fileInput = useRef<HTMLInputElement>(null);
  const [dragOver, setDragOver] = useState(false);
  const [dragIndex, setDragIndex] = useState<number | null>(null);

  // Ordre local (optimiste) resynchronisé avec le produit en cache.
  const [images, setImages] = useState<ProductImage[]>(product.images);
  useEffect(() => setImages(product.images), [product.images]);

  const form = useForm<MediaValues>({
    resolver: zodResolver(mediaSchema),
    defaultValues: { video_url: product.video_url },
  });
  const translate = useFieldErrorMessage();

  useFormTabHandle(ref, form, async (values) => {
    try {
      const saved = await update.mutateAsync({ video_url: values.video_url });
      form.reset({ video_url: saved.video_url });
      return { ok: true };
    } catch (error) {
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, te("saveError")));
      return { ok: false };
    }
  });

  const addFiles = async (files: File[]) => {
    const accepted: File[] = [];
    for (const file of files) {
      const problem = validateCatalogImage(file);
      if (problem) toast.error(t("rejected", { name: file.name, reason: tv(problem) }));
      else accepted.push(file);
    }
    if (!accepted.length) return;
    try {
      for (let start = 0; start < accepted.length; start += BATCH_SIZE) {
        await upload.mutateAsync(accepted.slice(start, start + BATCH_SIZE));
      }
      toast.success(t("uploaded", { count: accepted.length }));
    } catch (error) {
      toast.error(errorMessage(error, t("uploadError")));
    }
  };

  const applyOrder = (next: ProductImage[]) => {
    const previous = images;
    setImages(next);
    reorder.mutate(
      next.map((image) => image.id),
      {
        onError: (error) => {
          setImages(previous);
          toast.error(errorMessage(error, t("reorderError")));
        },
      },
    );
  };

  const move = (from: number, to: number) => {
    if (to < 0 || to >= images.length || from === to) return;
    const next = [...images];
    const [item] = next.splice(from, 1);
    next.splice(to, 0, item!);
    applyOrder(next);
  };

  const onDelete = (image: ProductImage) => {
    remove.mutate(image.id, {
      onError: (error) => toast.error(errorMessage(error, t("deleteError"))),
    });
  };

  const onDropZone = (event: DragEvent) => {
    event.preventDefault();
    setDragOver(false);
    if (dragIndex !== null) return;
    void addFiles(Array.from(event.dataTransfer.files));
  };

  return (
    <div className="flex flex-col gap-6">
      <div
        onDragOver={(event) => {
          if (dragIndex !== null) return;
          event.preventDefault();
          setDragOver(true);
        }}
        onDragLeave={() => setDragOver(false)}
        onDrop={onDropZone}
        className={cn(
          "flex flex-col items-center justify-center gap-2 rounded-lg border border-dashed border-main bg-main-subtle px-6 py-10 text-center transition-colors",
          dragOver && "bg-alert-info-bg",
        )}
      >
        {upload.isPending ? (
          <Loader2 className="size-6 animate-spin text-icon-main" aria-hidden />
        ) : (
          <Upload className="size-6 text-icon-primary" aria-hidden />
        )}
        <p className="text-body-3 font-medium text-primary">
          {upload.isPending ? t("uploading") : t("drop")}
        </p>
        <input
          ref={fileInput}
          id="product-images"
          type="file"
          multiple
          accept={ACCEPTED_IMAGE_TYPES.join(",")}
          className="sr-only"
          onChange={(event) => {
            const files = Array.from(event.target.files ?? []);
            event.target.value = "";
            void addFiles(files);
          }}
        />
        <Button
          type="button"
          variant="link"
          className="h-auto p-0"
          disabled={upload.isPending}
          onClick={() => fileInput.current?.click()}
        >
          {t("browse")}
        </Button>
        <p className="text-label text-secondary">{t("constraints")}</p>
      </div>

      <section aria-label={t("images")} className="flex flex-col gap-3">
        {images.length === 0 ? (
          <p className="text-body-3 text-secondary">{t("empty")}</p>
        ) : (
          <>
            <p className="text-label text-secondary">{t("reorderHint")}</p>
            <ol className="grid grid-cols-4 gap-4">
              {images.map((image, index) => (
                <li
                  key={image.id}
                  draggable
                  onDragStart={(event) => {
                    setDragIndex(index);
                    event.dataTransfer.effectAllowed = "move";
                  }}
                  onDragOver={(event) => {
                    if (dragIndex === null) return;
                    event.preventDefault();
                  }}
                  onDrop={(event) => {
                    event.preventDefault();
                    event.stopPropagation();
                    if (dragIndex !== null) move(dragIndex, index);
                    setDragIndex(null);
                  }}
                  onDragEnd={() => setDragIndex(null)}
                  className={cn(
                    "flex flex-col overflow-hidden rounded-lg border bg-surface",
                    index === 0 ? "border-main" : "border-primary",
                    dragIndex === index && "opacity-50",
                  )}
                >
                  <div className="relative aspect-square bg-secondary">
                    <Image
                      src={image.thumbnail ?? image.image}
                      alt=""
                      fill
                      unoptimized
                      sizes="200px"
                      className="object-cover"
                    />
                    {index === 0 && (
                      <StatusBadge tone="info" className="absolute top-2 left-2">
                        {t("main")}
                      </StatusBadge>
                    )}
                  </div>
                  <div className="flex items-center justify-between gap-1 px-2 py-1.5">
                    <GripVertical className="size-4 cursor-grab text-icon-tertiary" aria-hidden />
                    <span className="flex items-center">
                      <Button
                        type="button"
                        variant="ghost"
                        size="icon-xs"
                        aria-label={t("moveUp")}
                        disabled={index === 0 || reorder.isPending}
                        onClick={() => move(index, index - 1)}
                      >
                        <ArrowUp />
                      </Button>
                      <Button
                        type="button"
                        variant="ghost"
                        size="icon-xs"
                        aria-label={t("moveDown")}
                        disabled={index === images.length - 1 || reorder.isPending}
                        onClick={() => move(index, index + 1)}
                      >
                        <ArrowDown />
                      </Button>
                      <Button
                        type="button"
                        variant="ghost"
                        size="icon-xs"
                        aria-label={t("delete")}
                        disabled={remove.isPending}
                        onClick={() => onDelete(image)}
                      >
                        <Trash2 className="text-icon-error" />
                      </Button>
                    </span>
                  </div>
                </li>
              ))}
            </ol>
          </>
        )}
      </section>

      <form noValidate onSubmit={(event) => event.preventDefault()}>
        <FormField
          id="product-video"
          label={t("video")}
          error={translate(form.formState.errors.video_url?.message)}
        >
          <Input
            id="product-video"
            type="url"
            placeholder={t("videoPlaceholder")}
            aria-invalid={Boolean(form.formState.errors.video_url)}
            {...form.register("video_url")}
          />
        </FormField>
      </form>
    </div>
  );
}
