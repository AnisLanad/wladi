import { QueryClient } from "@tanstack/react-query";
import { renderHook, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it, vi } from "vitest";

import { profileKeys, useChangePassword, useUpdatePreferences } from "@/features/profile/hooks";
import type { AdminPreferences } from "@/features/profile/types";

import { apiError, proxyUrl, server } from "../../msw/server";
import { createTestQueryClient, Providers } from "../../utils";

const PREFERENCES: AdminPreferences = {
  notify_new_orders: true,
  notify_pending_receipts: true,
  notify_stock_alerts: false,
  notify_weekly_reports: false,
};

function wrapperFor(queryClient: QueryClient) {
  function Wrapper({ children }: { children: React.ReactNode }) {
    return <Providers queryClient={queryClient}>{children}</Providers>;
  }
  return Wrapper;
}

describe("useUpdatePreferences", () => {
  it("met à jour le cache de façon optimiste puis confirme avec la réponse serveur", async () => {
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(profileKeys.preferences(), PREFERENCES);
    server.use(
      http.patch(proxyUrl("admin/profile/preferences"), async ({ request }) => {
        const patch = (await request.json()) as Partial<AdminPreferences>;
        return HttpResponse.json({ ...PREFERENCES, ...patch });
      }),
    );

    const { result } = renderHook(() => useUpdatePreferences(), { wrapper: wrapperFor(queryClient) });

    result.current.mutate({ notify_stock_alerts: true });

    await waitFor(() =>
      expect(queryClient.getQueryData<AdminPreferences>(profileKeys.preferences())).toEqual({
        ...PREFERENCES,
        notify_stock_alerts: true,
      }),
    );

    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(queryClient.getQueryData<AdminPreferences>(profileKeys.preferences())).toEqual({
      ...PREFERENCES,
      notify_stock_alerts: true,
    });
  });

  it("annule la mise à jour optimiste (rollback) en cas d'erreur 500", async () => {
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(profileKeys.preferences(), PREFERENCES);
    const setQueryDataSpy = vi.spyOn(queryClient, "setQueryData");
    server.use(
      http.patch(proxyUrl("admin/profile/preferences"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
    );

    const { result } = renderHook(() => useUpdatePreferences(), { wrapper: wrapperFor(queryClient) });

    result.current.mutate({ notify_stock_alerts: true });

    await waitFor(() => expect(result.current.isError).toBe(true));

    // La mise à jour optimiste a bien été appliquée avant le rollback.
    const optimisticValues = setQueryDataSpy.mock.calls
      .filter(([key]) => JSON.stringify(key) === JSON.stringify(profileKeys.preferences()))
      .map(([, updater]) =>
        typeof updater === "function"
          ? (updater as (previous: AdminPreferences) => AdminPreferences)(PREFERENCES)
          : updater,
      );
    expect(optimisticValues).toContainEqual({ ...PREFERENCES, notify_stock_alerts: true });

    // Après l'erreur, le cache est revenu à l'état initial.
    expect(queryClient.getQueryData<AdminPreferences>(profileKeys.preferences())).toEqual(
      PREFERENCES,
    );
  });
});

describe("useChangePassword", () => {
  it("invalide la query des sessions après un changement de mot de passe réussi", async () => {
    const queryClient = createTestQueryClient();
    const invalidateSpy = vi.spyOn(queryClient, "invalidateQueries");
    server.use(
      http.post(proxyUrl("admin/profile/password"), () =>
        HttpResponse.json({ message: "ok" }),
      ),
    );

    const { result } = renderHook(() => useChangePassword(), { wrapper: wrapperFor(queryClient) });

    result.current.mutate({
      current_password: "old-secret",
      new_password: "new-secret1",
      confirm_password: "new-secret1",
    });

    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(invalidateSpy).toHaveBeenCalledWith({ queryKey: profileKeys.sessions() });
  });
});
