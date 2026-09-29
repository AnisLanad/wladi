"use client";

import { keepPreviousData, useQuery } from "@tanstack/react-query";

import { api } from "@/lib/api";

import type { DashboardData, DashboardQuery, StatsData } from "./types";

export const dashboardKeys = {
  all: ["dashboard"] as const,
  overview: (query: DashboardQuery) => [...dashboardKeys.all, "overview", query] as const,
  stats: (range: { from: string; to: string }) => [...dashboardKeys.all, "stats", range] as const,
};

/** GET /api/admin/dashboard — rafraîchi toutes les minutes (alertes, commandes récentes). */
export function useDashboard(query: DashboardQuery) {
  return useQuery({
    queryKey: dashboardKeys.overview(query),
    queryFn: ({ signal }) => api.get<DashboardData>("admin/dashboard", query, signal),
    placeholderData: keepPreviousData,
    refetchInterval: 60_000,
  });
}

/** GET /api/admin/stats?from=&to= (désactivé tant que la période n'est pas connue). */
export function useStats(range: { from: string; to: string } | undefined) {
  return useQuery({
    queryKey: dashboardKeys.stats(range ?? { from: "", to: "" }),
    queryFn: ({ signal }) => api.get<StatsData>("admin/stats", range, signal),
    enabled: Boolean(range),
    placeholderData: keepPreviousData,
  });
}
