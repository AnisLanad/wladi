"use client";

import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { api, type Paginated, type QueryParams } from "@/lib/api";

import { orderKeys } from "@/features/orders/hooks";

import type {
  CallResultPayload,
  Commune,
  ConfirmationDetail,
  ConfirmationListResponse,
  NextConfirmation,
} from "./types";

export const confirmationKeys = {
  all: ["confirmations"] as const,
  lists: () => [...confirmationKeys.all, "list"] as const,
  list: (params: QueryParams) => [...confirmationKeys.lists(), params] as const,
  detail: (id: string) => [...confirmationKeys.all, "detail", id] as const,
  communes: (wilaya: number) => ["geo", "communes", wilaya] as const,
};

export function useConfirmations(params: QueryParams) {
  return useQuery({
    queryKey: confirmationKeys.list(params),
    queryFn: ({ signal }) =>
      api.get<ConfirmationListResponse>("admin/confirmations", params, signal),
    placeholderData: keepPreviousData,
  });
}

/** Fiche d'appel : l'ouvrir pose le verrou souple côté API (10 min). */
export function useConfirmation(id: string) {
  return useQuery({
    queryKey: confirmationKeys.detail(id),
    queryFn: ({ signal }) =>
      api.get<ConfirmationDetail>(`admin/confirmations/${id}`, undefined, signal),
    // Pas de rafraîchissement automatique : la version lue sert au verrouillage optimiste.
    refetchOnWindowFocus: false,
  });
}

/** Prochaine commande de la file (`exclude` : commandes passées sans résultat). */
export function useNextConfirmation() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (exclude: string[] = []) =>
      api.get<NextConfirmation>(
        "admin/confirmations/next",
        exclude.length ? { exclude: exclude.join(",") } : undefined,
      ),
    onSuccess: (next) => {
      if (next.order) queryClient.setQueryData(confirmationKeys.detail(next.order.id), next.order);
    },
  });
}

export function useSaveCallResult(id: string) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (payload: CallResultPayload) =>
      api.post<ConfirmationDetail>(`admin/confirmations/${id}/result`, payload),
    onSuccess: (detail) => {
      queryClient.setQueryData(confirmationKeys.detail(detail.id), detail);
      void queryClient.invalidateQueries({ queryKey: confirmationKeys.lists() });
      void queryClient.invalidateQueries({ queryKey: orderKeys.lists() });
      void queryClient.invalidateQueries({ queryKey: orderKeys.detail(detail.id) });
    },
  });
}

/** Libère le verrou quand l'admin quitte la fiche sans enregistrer. */
export function useReleaseConfirmation() {
  return useMutation({
    mutationFn: (id: string) => api.delete<void>(`admin/confirmations/${id}`),
  });
}

export function useCommunes(wilaya: number | undefined) {
  return useQuery({
    queryKey: confirmationKeys.communes(wilaya ?? 0),
    queryFn: ({ signal }) =>
      api.get<Paginated<Commune>>("admin/geo/communes", { wilaya: wilaya ?? 0 }, signal),
    select: (page) => page.data,
    enabled: Boolean(wilaya),
    staleTime: 60 * 60_000,
  });
}
