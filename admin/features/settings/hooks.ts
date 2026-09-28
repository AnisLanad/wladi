"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { api, toFormData } from "@/lib/api";

import type { GeneralSettingsValues } from "./schemas";
import type { StoreSettings } from "./types";

export const settingsKeys = {
  all: ["settings"] as const,
  general: () => [...settingsKeys.all, "general"] as const,
};

export function useGeneralSettings() {
  return useQuery({
    queryKey: settingsKeys.general(),
    queryFn: ({ signal }) => api.get<StoreSettings>("admin/settings/general", undefined, signal),
    staleTime: 5 * 60_000,
  });
}

export type GeneralSettingsPatch = Partial<GeneralSettingsValues> & { logo?: File | null };

export function useUpdateGeneralSettings() {
  const queryClient = useQueryClient();
  return useMutation({
    // Multipart uniquement pour envoyer un fichier ; `logo: null` (JSON) retire le logo.
    mutationFn: (patch: GeneralSettingsPatch) =>
      api.patch<StoreSettings>(
        "admin/settings/general",
        patch.logo instanceof File ? toFormData(patch) : patch,
      ),
    onSuccess: (data) => queryClient.setQueryData(settingsKeys.general(), data),
  });
}
