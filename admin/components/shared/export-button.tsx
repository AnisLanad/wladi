"use client";

import { CloudUpload } from "lucide-react";

import { Button } from "@/components/ui/button";
import { buildUrl, type QueryParams } from "@/lib/api";

/**
 * Bouton « Export » : télécharge la liste courante en CSV (`?export=csv`),
 * avec les mêmes filtres, recherche et tri que la table (hors pagination).
 */
export function ExportButton({
  path,
  params,
  label,
}: {
  path: string;
  params: QueryParams;
  label: string;
}) {
  const href = buildUrl(path, { ...params, page: undefined, limit: undefined, export: "csv" });
  return (
    <Button variant="outline" asChild>
      <a href={href} download>
        {label}
        <CloudUpload data-icon="inline-end" />
      </a>
    </Button>
  );
}
