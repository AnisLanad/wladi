import type { FieldValues, Path, UseFormSetError } from "react-hook-form";

import { ApiError } from "./api";

function firstMessage(value: unknown): string | undefined {
  if (typeof value === "string") return value;
  if (Array.isArray(value)) return firstMessage(value[0]);
  return undefined;
}

/**
 * Reporte les `details` d'une erreur 400 VALIDATION_ERROR sur les champs du
 * formulaire. Retourne `true` si au moins un champ a été annoté ; les erreurs
 * non rattachables (`non_field_errors`, autre code) restent à afficher en toast.
 */
export function applyApiErrors<T extends FieldValues>(
  error: unknown,
  setError: UseFormSetError<T>,
  fieldMap: Partial<Record<string, Path<T> | `root.${string}`>> = {},
): boolean {
  if (!(error instanceof ApiError) || !error.details || Array.isArray(error.details)) return false;
  let applied = false;
  for (const [key, value] of Object.entries(error.details)) {
    const message = firstMessage(value);
    if (!message || key === "non_field_errors") continue;
    const field = fieldMap[key] ?? (key as Path<T>);
    setError(field, { type: "server", message });
    applied = true;
  }
  return applied;
}

/** Message lisible d'une erreur quelconque (toasts). */
export function errorMessage(error: unknown, fallback: string): string {
  if (error instanceof ApiError) {
    const details = error.details;
    const nonField =
      details && !Array.isArray(details) ? firstMessage(details.non_field_errors) : undefined;
    return nonField ?? error.message ?? fallback;
  }
  return fallback;
}

/**
 * Erreurs d'un `PUT` de liste (`details: [{champ: [msg]}, …]`, une entrée par
 * ligne) reportées sur `<arrayName>.<index>.<champ>`. Retourne `true` si au
 * moins un champ a été annoté.
 */
export function applyApiListErrors<T extends FieldValues>(
  error: unknown,
  setError: UseFormSetError<T>,
  arrayName: string,
  fieldMap: Partial<Record<string, string>> = {},
): boolean {
  if (!(error instanceof ApiError) || !Array.isArray(error.details)) return false;
  let applied = false;
  (error.details as unknown[]).forEach((row, index) => {
    if (!row || typeof row !== "object") return;
    for (const [key, value] of Object.entries(row as Record<string, unknown>)) {
      const message = firstMessage(value);
      if (!message) continue;
      const field = fieldMap[key] ?? key;
      setError(`${arrayName}.${index}.${field}` as Path<T>, { type: "server", message });
      applied = true;
    }
  });
  return applied;
}
