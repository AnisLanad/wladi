"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { api, toFormData, type Paginated } from "@/lib/api";

import type { PaymentSettings } from "@/features/orders/types";

import type {
  DeliverySettingsValues,
  FcmCredentialsValues,
  GeneralSettingsValues,
  PaymentSettingsValues,
  SmsCredentialsValues,
  SmtpCredentialsValues,
  WorkflowSettingsValues,
  YalidineCredentialsValues,
} from "./schemas";
import type {
  DeliverySettings,
  FcmIntegration,
  SmsIntegration,
  SmtpIntegration,
  StoreSettings,
  Wilaya,
  WorkflowSettings,
  YalidineIntegration,
} from "./types";

export const settingsKeys = {
  all: ["settings"] as const,
  general: () => [...settingsKeys.all, "general"] as const,
  delivery: () => [...settingsKeys.all, "delivery"] as const,
  payment: () => [...settingsKeys.all, "payment"] as const,
  workflow: () => [...settingsKeys.all, "workflow"] as const,
  wilayas: () => [...settingsKeys.all, "wilayas"] as const,
  yalidine: () => [...settingsKeys.all, "integrations", "yalidine"] as const,
  fcm: () => [...settingsKeys.all, "integrations", "fcm"] as const,
  sms: () => [...settingsKeys.all, "integrations", "sms"] as const,
  smtp: () => [...settingsKeys.all, "integrations", "smtp"] as const,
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

// --- Livraison (Module 6) -----------------------------------------------------

export function useDeliverySettings() {
  return useQuery({
    queryKey: settingsKeys.delivery(),
    queryFn: ({ signal }) =>
      api.get<DeliverySettings>("admin/settings/delivery", undefined, signal),
  });
}

export function useUpdateDeliverySettings() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (values: DeliverySettingsValues) =>
      api.patch<DeliverySettings>("admin/settings/delivery", values),
    onSuccess: (data) => {
      queryClient.setQueryData(settingsKeys.delivery(), data);
      void queryClient.invalidateQueries({ queryKey: settingsKeys.wilayas() });
    },
  });
}

/** Référentiel des 58 wilayas (sélecteur des wilayas exclues). */
export function useWilayas() {
  return useQuery({
    queryKey: settingsKeys.wilayas(),
    queryFn: ({ signal }) => api.get<Paginated<Wilaya>>("admin/geo/wilayas", undefined, signal),
    select: (page) => page.data,
    staleTime: 60 * 60_000,
  });
}

// --- Intégration Yalidine ---------------------------------------------------------

const YALIDINE_PATH = "admin/settings/integrations/yalidine";

export function useYalidineIntegration() {
  return useQuery({
    queryKey: settingsKeys.yalidine(),
    queryFn: ({ signal }) => api.get<YalidineIntegration>(YALIDINE_PATH, undefined, signal),
  });
}

export function useConnectYalidine() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (values: YalidineCredentialsValues) =>
      api.patch<YalidineIntegration>(YALIDINE_PATH, values),
    onSuccess: (data) => queryClient.setQueryData(settingsKeys.yalidine(), data),
  });
}

export function useDisconnectYalidine() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: () => api.delete<YalidineIntegration>(YALIDINE_PATH),
    onSuccess: (data) => queryClient.setQueryData(settingsKeys.yalidine(), data),
  });
}

export function useTestYalidine() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: () => api.post<{ ok: boolean; message: string }>(`${YALIDINE_PATH}/test`, {}),
    onSettled: () => queryClient.invalidateQueries({ queryKey: settingsKeys.yalidine() }),
  });
}

// --- Intégrations FCM / SMTP / SMS (Module 10) ------------------------------------------

const FCM_PATH = "admin/settings/integrations/fcm";
const SMS_PATH = "admin/settings/integrations/sms";
const SMTP_PATH = "admin/settings/integrations/smtp";

export function useFcmIntegration() {
  return useQuery({
    queryKey: settingsKeys.fcm(),
    queryFn: ({ signal }) => api.get<FcmIntegration>(FCM_PATH, undefined, signal),
  });
}

export function useSmsIntegration() {
  return useQuery({
    queryKey: settingsKeys.sms(),
    queryFn: ({ signal }) => api.get<SmsIntegration>(SMS_PATH, undefined, signal),
  });
}

export function useSmtpIntegration() {
  return useQuery({
    queryKey: settingsKeys.smtp(),
    queryFn: ({ signal }) => api.get<SmtpIntegration>(SMTP_PATH, undefined, signal),
  });
}

/** Connexion (`PATCH`), déconnexion (`DELETE`) et test (`POST …/test`) d'une intégration. */
function useIntegrationMutations<TStatus, TValues>(path: string, key: readonly unknown[]) {
  const queryClient = useQueryClient();
  const setStatus = (data: TStatus) => queryClient.setQueryData(key, data);
  return {
    connect: useMutation({
      mutationFn: (values: TValues) => api.patch<TStatus>(path, values),
      onSuccess: setStatus,
    }),
    disconnect: useMutation({
      mutationFn: () => api.delete<TStatus>(path),
      onSuccess: setStatus,
    }),
    test: useMutation({
      mutationFn: () => api.post<TStatus & { ok: boolean }>(`${path}/test`, {}),
      onSettled: () => queryClient.invalidateQueries({ queryKey: key }),
    }),
  };
}

export const useFcmMutations = () =>
  useIntegrationMutations<FcmIntegration, FcmCredentialsValues>(FCM_PATH, settingsKeys.fcm());

export const useSmsMutations = () =>
  useIntegrationMutations<SmsIntegration, SmsCredentialsValues>(SMS_PATH, settingsKeys.sms());

export const useSmtpMutations = () =>
  useIntegrationMutations<SmtpIntegration, SmtpCredentialsValues>(SMTP_PATH, settingsKeys.smtp());

// --- Paiement (Module 7) ------------------------------------------------------

export function usePaymentSettings() {
  return useQuery({
    queryKey: settingsKeys.payment(),
    queryFn: ({ signal }) => api.get<PaymentSettings>("admin/settings/payment", undefined, signal),
  });
}

export function useUpdatePaymentSettings() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (values: PaymentSettingsValues) =>
      api.patch<PaymentSettings>("admin/settings/payment", values),
    onSuccess: (data) => queryClient.setQueryData(settingsKeys.payment(), data),
  });
}

// --- Workflow (Module 8) ------------------------------------------------------

export function useWorkflowSettings() {
  return useQuery({
    queryKey: settingsKeys.workflow(),
    queryFn: ({ signal }) =>
      api.get<WorkflowSettings>("admin/settings/workflow", undefined, signal),
  });
}

export function useUpdateWorkflowSettings() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (values: WorkflowSettingsValues) =>
      api.patch<WorkflowSettings>("admin/settings/workflow", values),
    onSuccess: (data) => queryClient.setQueryData(settingsKeys.workflow(), data),
  });
}
