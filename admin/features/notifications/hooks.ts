"use client";

import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { api, type Paginated, type QueryParams } from "@/lib/api";

import type {
  AdminNotification,
  AudienceEstimate,
  CampaignAudience,
  CampaignLanguage,
  CampaignListResponse,
  NotificationTemplate,
  PushCampaign,
  TemplateListResponse,
} from "./types";

export const notificationKeys = {
  all: ["admin-notifications"] as const,
  list: () => [...notificationKeys.all, "list"] as const,
};

export const campaignKeys = {
  all: ["campaigns"] as const,
  list: (params: QueryParams) => [...campaignKeys.all, "list", params] as const,
  audience: (params: QueryParams) => [...campaignKeys.all, "audience", params] as const,
};

export const templateKeys = {
  all: ["notification-templates"] as const,
  list: (params: QueryParams) => [...templateKeys.all, "list", params] as const,
};

const POLL_INTERVAL_MS = 60_000;

/** Alertes de la cloche (20 plus récentes) + nombre de non lues, rafraîchies chaque minute. */
export function useAdminNotifications() {
  return useQuery({
    queryKey: notificationKeys.list(),
    queryFn: ({ signal }) =>
      api.get<Paginated<AdminNotification>>("admin/notifications", { limit: 20 }, signal),
    refetchInterval: POLL_INTERVAL_MS,
    select: (response) => ({
      items: response.data,
      unread: response.meta.unread ?? 0,
    }),
  });
}

export function useMarkNotificationRead() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: number) => api.post<AdminNotification>(`admin/notifications/${id}/read`),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: notificationKeys.all }),
  });
}

export function useMarkAllNotificationsRead() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: () => api.post<{ updated: number }>("admin/notifications/read-all"),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: notificationKeys.all }),
  });
}

// --- Campagnes push ---------------------------------------------------------------------

export type AudienceQuery = {
  audience: CampaignAudience;
  wilayas: number[];
  categories: number[];
  language: CampaignLanguage;
};

/** Paramètres de l'estimation ; `null` tant que le segment est incomplet. */
export function audienceParams(query: AudienceQuery): QueryParams | null {
  if (query.audience === "by_wilaya" && query.wilayas.length === 0) return null;
  if (query.audience === "by_category_interest" && query.categories.length === 0) return null;
  return {
    audience: query.audience,
    language: query.language,
    wilayas: query.audience === "by_wilaya" ? query.wilayas.join(",") : "",
    categories: query.audience === "by_category_interest" ? query.categories.join(",") : "",
  };
}

/** Estimation « Estimate: 12,480 users » recalculée à chaque changement de segment. */
export function useAudienceEstimate(query: AudienceQuery) {
  const params = audienceParams(query);
  return useQuery({
    queryKey: campaignKeys.audience(params ?? {}),
    queryFn: ({ signal }) =>
      api.get<AudienceEstimate>("admin/campaigns/audience-count", params ?? {}, signal),
    enabled: params !== null,
    placeholderData: keepPreviousData,
  });
}

export function useCampaigns(params: QueryParams) {
  return useQuery({
    queryKey: campaignKeys.list(params),
    queryFn: ({ signal }) => api.get<CampaignListResponse>("admin/campaigns", params, signal),
    placeholderData: keepPreviousData,
  });
}

export type CampaignPayload = {
  title: string;
  body: string;
  audience: CampaignAudience;
  wilayas?: number[];
  categories?: number[];
  language: CampaignLanguage;
  scheduled_at: string | null;
};

/** Crée la campagne puis l'envoie aussitôt si elle n'est pas programmée. */
export function useCreateCampaign() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: async (payload: CampaignPayload) => {
      const campaign = await api.post<PushCampaign>("admin/campaigns", payload);
      if (payload.scheduled_at) return campaign;
      return api.post<PushCampaign>(`admin/campaigns/${campaign.id}/send`);
    },
    onSettled: () => queryClient.invalidateQueries({ queryKey: campaignKeys.all }),
  });
}

export function useCampaignAction() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, action }: { id: number; action: "send" | "cancel" }) =>
      api.post<PushCampaign>(`admin/campaigns/${id}/${action}`),
    onSettled: () => queryClient.invalidateQueries({ queryKey: campaignKeys.all }),
  });
}

// --- Modèles transactionnels ---------------------------------------------------------

export function useTemplates(params: QueryParams) {
  return useQuery({
    queryKey: templateKeys.list(params),
    queryFn: ({ signal }) =>
      api.get<TemplateListResponse>("admin/notification-templates", params, signal),
    placeholderData: keepPreviousData,
  });
}

export function useSaveTemplate() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, values }: { id?: number; values: Partial<NotificationTemplate> }) =>
      id === undefined
        ? api.post<NotificationTemplate>("admin/notification-templates", values)
        : api.patch<NotificationTemplate>(`admin/notification-templates/${id}`, values),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: templateKeys.all }),
  });
}

export function useDeleteTemplate() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: number) => api.delete(`admin/notification-templates/${id}`),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: templateKeys.all }),
  });
}
