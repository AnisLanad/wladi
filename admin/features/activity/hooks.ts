"use client";

import { keepPreviousData, useQuery } from "@tanstack/react-query";

import { api, type Paginated, type QueryParams } from "@/lib/api";

import type { AuditLogEntry } from "./types";

export const activityKeys = {
  all: ["audit-logs"] as const,
  list: (params: QueryParams) => [...activityKeys.all, "list", params] as const,
};

export function useAuditLogs(params: QueryParams) {
  return useQuery({
    queryKey: activityKeys.list(params),
    queryFn: ({ signal }) => api.get<Paginated<AuditLogEntry>>("admin/audit-logs", params, signal),
    placeholderData: keepPreviousData,
  });
}
