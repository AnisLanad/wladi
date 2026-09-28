"use client";

import { useImperativeHandle, type Ref } from "react";
import type { FieldValues, UseFormReturn } from "react-hook-form";

import type { AdminProduct } from "../types";

export type TabSaveResult = { ok: boolean; created?: AdminProduct };

/**
 * Poignée exposée par l'onglet actif de l'éditeur : l'éditeur l'interroge à la
 * sortie de l'onglet (sauvegarde automatique du brouillon) et avant
 * « Register as Draft » / « Publish ».
 */
export type TabHandle = { isDirty: () => boolean; save: () => Promise<TabSaveResult> };

/** Branche un formulaire react-hook-form sur la poignée d'onglet. */
export function useFormTabHandle<T extends FieldValues>(
  ref: Ref<TabHandle> | undefined,
  form: UseFormReturn<T>,
  submit: (values: T) => Promise<TabSaveResult>,
  extraDirty = false,
) {
  const dirty = form.formState.isDirty || extraDirty;
  useImperativeHandle(
    ref,
    () => ({
      isDirty: () => dirty,
      save: () =>
        new Promise<TabSaveResult>((resolve) => {
          void form.handleSubmit(
            async (values) => resolve(await submit(values)),
            () => resolve({ ok: false }),
          )();
        }),
    }),
    [dirty, form, submit],
  );
}
