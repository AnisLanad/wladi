"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import type { AdminUser } from "@/features/auth/types";
import { api, toFormData, type Paginated } from "@/lib/api";

import type { PasswordValues, ProfileValues } from "./schemas";
import type { AdminPreferences, DeviceSession } from "./types";

export const profileKeys = {
  all: ["profile"] as const,
  me: () => [...profileKeys.all, "me"] as const,
  preferences: () => [...profileKeys.all, "preferences"] as const,
  sessions: () => [...profileKeys.all, "sessions"] as const,
};

/** Administrateur connecté (header, menu, page Mon profil). */
export function useProfile() {
  return useQuery({
    queryKey: profileKeys.me(),
    queryFn: ({ signal }) => api.get<AdminUser>("admin/profile", undefined, signal),
    staleTime: 5 * 60_000,
  });
}

export type ProfilePatch = Partial<ProfileValues> & { avatar?: File | null };

export function useUpdateProfile() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (patch: ProfilePatch) =>
      api.patch<AdminUser>(
        "admin/profile",
        patch.avatar instanceof File ? toFormData(patch) : patch,
      ),
    onSuccess: (user) => queryClient.setQueryData(profileKeys.me(), user),
  });
}

export function useChangePassword() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ current_password, new_password }: PasswordValues) =>
      api.post<{ message: string }>("admin/profile/password", { current_password, new_password }),
    // Les autres sessions sont révoquées par l'API.
    onSuccess: () => queryClient.invalidateQueries({ queryKey: profileKeys.sessions() }),
  });
}

export function usePreferences() {
  return useQuery({
    queryKey: profileKeys.preferences(),
    queryFn: ({ signal }) =>
      api.get<AdminPreferences>("admin/profile/preferences", undefined, signal),
  });
}

/** Mise à jour optimiste d'une préférence (switch), annulée en cas d'erreur. */
export function useUpdatePreferences() {
  const queryClient = useQueryClient();
  const key = profileKeys.preferences();
  return useMutation({
    mutationFn: (patch: Partial<AdminPreferences>) =>
      api.patch<AdminPreferences>("admin/profile/preferences", patch),
    onMutate: async (patch) => {
      await queryClient.cancelQueries({ queryKey: key });
      const previous = queryClient.getQueryData<AdminPreferences>(key);
      if (previous) queryClient.setQueryData(key, { ...previous, ...patch });
      return { previous };
    },
    onError: (_error, _patch, context) => {
      if (context?.previous) queryClient.setQueryData(key, context.previous);
    },
    onSuccess: (data) => queryClient.setQueryData(key, data),
  });
}

export function useSessions() {
  return useQuery({
    queryKey: profileKeys.sessions(),
    queryFn: ({ signal }) => api.get<Paginated<DeviceSession>>("admin/sessions", undefined, signal),
    select: (response) => response.data,
  });
}

export function useRevokeSession() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => api.delete(`admin/sessions/${id}`),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: profileKeys.sessions() }),
  });
}

export function useDeleteAccount() {
  return useMutation({ mutationFn: () => api.delete("admin/profile") });
}
