"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { api } from "@/lib/api";

import type { ImageSearchSettingsValues } from "./schemas";
import type { ImageSearchReindexResult, ImageSearchSettings, ImageSearchStats } from "./types";

export const imageSearchKeys = {
  all: ["image-search"] as const,
  settings: () => [...imageSearchKeys.all, "settings"] as const,
  stats: () => [...imageSearchKeys.all, "stats"] as const,
};

const SETTINGS_PATH = "admin/image-search/settings";

export function useImageSearchSettings() {
  return useQuery({
    queryKey: imageSearchKeys.settings(),
    queryFn: ({ signal }) => api.get<ImageSearchSettings>(SETTINGS_PATH, undefined, signal),
  });
}

export function useUpdateImageSearchSettings() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (values: ImageSearchSettingsValues) =>
      api.patch<ImageSearchSettings>(SETTINGS_PATH, values),
    onSuccess: (data) => {
      queryClient.setQueryData(imageSearchKeys.settings(), data);
    },
  });
}

/** Activité, coûts et index ; rafraîchis chaque minute (l'index avance en tâche de fond). */
export function useImageSearchStats() {
  return useQuery({
    queryKey: imageSearchKeys.stats(),
    queryFn: ({ signal }) =>
      api.get<ImageSearchStats>("admin/image-search/stats", undefined, signal),
    refetchInterval: 60_000,
  });
}

/** Remet en file les photos en échec (`failedOnly`) ou tout le catalogue. */
export function useReindexImageSearch() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (failedOnly: boolean) =>
      api.post<ImageSearchReindexResult>("admin/image-search/reindex", {
        failed_only: failedOnly,
      }),
    onSuccess: (data) => {
      queryClient.setQueryData<ImageSearchStats>(imageSearchKeys.stats(), (stats) =>
        stats ? { ...stats, index: data.index } : stats,
      );
      void queryClient.invalidateQueries({ queryKey: imageSearchKeys.settings() });
    },
  });
}
