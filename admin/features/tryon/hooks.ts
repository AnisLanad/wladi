"use client";

import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { api, type QueryParams } from "@/lib/api";

import type { TryOnSettingsValues } from "./schemas";
import type {
  TryOnReport,
  TryOnReportListResponse,
  TryOnReportStatus,
  TryOnSettings,
  TryOnStats,
} from "./types";

export const tryOnKeys = {
  all: ["tryon"] as const,
  settings: () => [...tryOnKeys.all, "settings"] as const,
  stats: () => [...tryOnKeys.all, "stats"] as const,
  reports: () => [...tryOnKeys.all, "reports"] as const,
  reportList: (params: QueryParams) => [...tryOnKeys.reports(), params] as const,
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

/** Images signalées par les clients, rafraîchies chaque minute comme l'activité. */
export function useTryOnReports(params: QueryParams) {
  return useQuery({
    queryKey: tryOnKeys.reportList(params),
    queryFn: ({ signal }) =>
      api.get<TryOnReportListResponse>("admin/tryon/reports", params, signal),
    placeholderData: keepPreviousData,
    refetchInterval: 60_000,
  });
}

export type TryOnReportDecision = {
  id: number;
  status: Exclude<TryOnReportStatus, "open">;
};

/** Garder ou retirer l'image : vaut pour tous les signalements ouverts de cette image. */
export function useTryOnReportDecision() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, status }: TryOnReportDecision) =>
      api.patch<TryOnReport>(`admin/tryon/reports/${id}`, { status }),
    onSettled: () => {
      void queryClient.invalidateQueries({ queryKey: tryOnKeys.reports() });
      // Une image retirée disparaît aussi des derniers rendus.
      void queryClient.invalidateQueries({ queryKey: tryOnKeys.stats() });
    },
  });
}
