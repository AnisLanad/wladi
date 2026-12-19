"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { api } from "@/lib/api";

import type { TryOnSettingsValues } from "./schemas";
import type { TryOnSettings, TryOnStats } from "./types";

export const tryOnKeys = {
  all: ["tryon"] as const,
  settings: () => [...tryOnKeys.all, "settings"] as const,
  stats: () => [...tryOnKeys.all, "stats"] as const,
};

const SETTINGS_PATH = "admin/tryon/settings";

export function useTryOnSettings() {
  return useQuery({
    queryKey: tryOnKeys.settings(),
    queryFn: ({ signal }) => api.get<TryOnSettings>(SETTINGS_PATH, undefined, signal),
  });
}

export function useUpdateTryOnSettings() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (values: TryOnSettingsValues) => api.patch<TryOnSettings>(SETTINGS_PATH, values),
    onSuccess: (data) => {
      queryClient.setQueryData(tryOnKeys.settings(), data);
      // Le plafond du jour s'affiche aussi dans les statistiques.
      void queryClient.invalidateQueries({ queryKey: tryOnKeys.stats() });
    },
  });
}

/** Activité et coûts ; rafraîchis chaque minute tant que la page est ouverte. */
export function useTryOnStats() {
  return useQuery({
    queryKey: tryOnKeys.stats(),
    queryFn: ({ signal }) => api.get<TryOnStats>("admin/tryon/stats", undefined, signal),
    refetchInterval: 60_000,
  });
}
