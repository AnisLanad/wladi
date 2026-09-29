"use client";

import { keepPreviousData, useQuery } from "@tanstack/react-query";

import { api, type Paginated, type QueryParams } from "@/lib/api";

import type { AuditLogEntry, AuditLogFilters } from "./types";

export const activityKeys = {
  all: ["audit-logs"] as const,
  list: (params: QueryParams) => [...activityKeys.all, "list", params] as const,
  filters: () => [...activityKeys.all, "filters"] as const,
};

export function useAuditLogs(params: QueryParams) {
  return useQuery({
    queryKey: activityKeys.list(params),
    queryFn: ({ signal }) => api.get<Paginated<AuditLogEntry>>("admin/audit-logs", params, signal),
    placeholderData: keepPreviousData,
  });
}

/** Valeurs des filtres (actions, domaines, administrateurs présents au journal). */
export function useAuditLogFilters() {
  return useQuery({
    queryKey: activityKeys.filters(),
    queryFn: ({ signal }) =>
      api.get<AuditLogFilters>("admin/audit-logs/filters", undefined, signal),
    staleTime: 5 * 60_000,
  });
}
