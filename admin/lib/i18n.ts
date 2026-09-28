"use client";

import { useTranslations, type Messages } from "next-intl";

export type NavKey = Exclude<keyof Messages["nav"], "languages">;
type ValidationKey = keyof Messages["validation"];

/**
 * Traduit un message d'erreur de champ : clé `validation.*` (schémas zod) ou
 * message déjà rédigé (erreurs `details` renvoyées par l'API).
 */
export function useFieldErrorMessage() {
  const t = useTranslations("validation");
  return (message: string | undefined): string | undefined => {
    if (!message) return undefined;
    return t.has(message as ValidationKey) ? t(message as ValidationKey) : message;
  };
}
