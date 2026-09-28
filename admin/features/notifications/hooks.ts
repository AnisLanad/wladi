"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { api, type Paginated } from "@/lib/api";

import type { AdminNotification } from "./types";

export const notificationKeys = {
  all: ["admin-notifications"] as const,
  list: () => [...notificationKeys.all, "list"] as const,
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
