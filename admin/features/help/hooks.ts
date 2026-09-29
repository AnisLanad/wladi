"use client";

import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { api, type Paginated, type QueryParams } from "@/lib/api";

import type { PageValues } from "./schemas";
import type { ContentPage, SupportListResponse, SupportStatus, SupportTicket } from "./types";

export const helpKeys = {
  all: ["help"] as const,
  pages: () => [...helpKeys.all, "pages"] as const,
  pageList: (params: QueryParams) => [...helpKeys.pages(), "list", params] as const,
  support: () => [...helpKeys.all, "support"] as const,
  supportList: (params: QueryParams) => [...helpKeys.support(), "list", params] as const,
};

// --- Pages de contenu --------------------------------------------------------------

export function usePages(params: QueryParams) {
  return useQuery({
    queryKey: helpKeys.pageList(params),
    queryFn: ({ signal }) => api.get<Paginated<ContentPage>>("admin/pages", params, signal),
    placeholderData: keepPreviousData,
  });
}

export function useSavePage() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, values }: { id?: number; values: Partial<PageValues> }) =>
      id === undefined
        ? api.post<ContentPage>("admin/pages", values)
        : api.patch<ContentPage>(`admin/pages/${id}`, values),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: helpKeys.pages() }),
  });
}

export function useDeletePage() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: number) => api.delete(`admin/pages/${id}`),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: helpKeys.pages() }),
  });
}

// --- Support --------------------------------------------------------------------------

export function useSupportTickets(params: QueryParams) {
  return useQuery({
    queryKey: helpKeys.supportList(params),
    queryFn: ({ signal }) => api.get<SupportListResponse>("admin/support", params, signal),
    placeholderData: keepPreviousData,
  });
}

export type TicketPatch = { status?: SupportStatus; admin_note?: string };

export function useUpdateTicket() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, patch }: { id: number; patch: TicketPatch }) =>
      api.patch<SupportTicket>(`admin/support/${id}`, patch),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: helpKeys.support() }),
  });
}

export function useSupportTicket(id: number | null) {
  return useQuery({
    queryKey: [...helpKeys.support(), "detail", id],
    queryFn: ({ signal }) => api.get<SupportTicket>(`admin/support/${id}`, undefined, signal),
    enabled: id !== null,
  });
}
