"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { useRouter } from "next/navigation";

import { ApiError, type ApiErrorBody } from "@/lib/api";

import type { LoginValues } from "./schemas";
import type { AdminUser } from "./types";

/** Connexion : route handler Next qui pose les cookies httpOnly (hors proxy). */
export async function loginRequest(values: LoginValues): Promise<AdminUser> {
  let response: Response;
  try {
    response = await fetch("/api/auth/login", {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify(values),
    });
  } catch {
    throw new ApiError(0, "NETWORK_ERROR", "Impossible de joindre le serveur.");
  }
  const body = (await response.json().catch(() => null)) as
    ({ user: AdminUser } & ApiErrorBody) | null;
  if (!response.ok || !body?.user) {
    throw new ApiError(
      response.status,
      body?.error?.code ?? "UNKNOWN_ERROR",
      body?.error?.message ?? "Connexion impossible.",
      body?.error?.details,
    );
  }
  return body.user;
}

export function useLogin() {
  return useMutation({ mutationFn: loginRequest });
}

export function useLogout() {
  const queryClient = useQueryClient();
  const router = useRouter();
  return useMutation({
    mutationFn: async () => {
      await fetch("/api/auth/logout", { method: "POST" }).catch(() => undefined);
    },
    onSettled: () => {
      queryClient.clear();
      router.replace("/login");
      router.refresh();
    },
  });
}
