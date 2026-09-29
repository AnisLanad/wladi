import type { QueryClient } from "@tanstack/react-query";
import { renderHook, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import {
  settingsKeys,
  useConnectYalidine,
  useDeliverySettings,
  useDisconnectYalidine,
  useTestYalidine,
  useUpdateDeliverySettings,
  useWilayas,
  useYalidineIntegration,
} from "@/features/settings/hooks";
import type { DeliverySettings, YalidineIntegration } from "@/features/settings/types";

import { apiError, proxyUrl, server } from "../../msw/server";
import { createTestQueryClient, Providers } from "../../utils";

const DELIVERY: DeliverySettings = {
  home_delivery_fee: "600.00",
  stopdesk_fee: "400.00",
  free_delivery_from: null,
  home_delivery_days: "2-4",
  stopdesk_delivery_days: "2-3",
  excluded_wilayas: [],
  updated_at: "2026-09-01T10:00:00Z",
  updated_by: null,
};

const YAL: YalidineIntegration = {
  provider: "yalidine",
  name: "Yalidine Express",
  is_connected: false,
  api_id: "",
  api_token_masked: "",
  connected_at: null,
  connected_by: null,
  last_checked_at: null,
  last_error: "",
  stats: null,
};

function wrapperFor(queryClient: QueryClient) {
  function Wrapper({ children }: { children: React.ReactNode }) {
    return <Providers queryClient={queryClient}>{children}</Providers>;
  }
  return Wrapper;
}

describe("settings keys", () => {
  it("clés de cache par ressource", () => {
    expect(settingsKeys.delivery()).toEqual(["settings", "delivery"]);
    expect(settingsKeys.wilayas()).toEqual(["settings", "wilayas"]);
    expect(settingsKeys.yalidine()).toEqual(["settings", "integrations", "yalidine"]);
  });
});

describe("useDeliverySettings / useWilayas", () => {
  it("charge les paramètres de livraison", async () => {
    server.use(http.get(proxyUrl("admin/settings/delivery"), () => HttpResponse.json(DELIVERY)));
    const { result } = renderHook(() => useDeliverySettings(), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(result.current.data?.home_delivery_fee).toBe("600.00");
  });

  it("erreur API : isError", async () => {
    server.use(
      http.get(proxyUrl("admin/settings/delivery"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
    );
    const { result } = renderHook(() => useDeliverySettings(), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isError).toBe(true));
  });

  it("useWilayas renvoie directement la liste `data`", async () => {
    server.use(
      http.get(proxyUrl("admin/geo/wilayas"), () =>
        HttpResponse.json({
          data: [{ code: 1, name: "Adrar", name_ar: "", is_delivered: true }],
          meta: { page: 1, limit: 1, total: 1 },
        }),
      ),
    );
    const { result } = renderHook(() => useWilayas(), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(result.current.data).toEqual([{ code: 1, name: "Adrar", name_ar: "", is_delivered: true }]);
  });
});

describe("useUpdateDeliverySettings", () => {
  it("met le cache à jour avec la réponse et invalide les wilayas", async () => {
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(settingsKeys.delivery(), DELIVERY);
    queryClient.setQueryData(settingsKeys.wilayas(), []);
    server.use(
      http.patch(proxyUrl("admin/settings/delivery"), () =>
        HttpResponse.json({ ...DELIVERY, home_delivery_fee: "700.00", excluded_wilayas: [1] }),
      ),
    );
    const { result } = renderHook(() => useUpdateDeliverySettings(), {
      wrapper: wrapperFor(queryClient),
    });

    result.current.mutate({
      home_delivery_fee: "700",
      stopdesk_fee: "400",
      free_delivery_from: null,
      home_delivery_days: "2-4",
      stopdesk_delivery_days: "2-3",
      excluded_wilayas: [1],
    });

    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(queryClient.getQueryData<DeliverySettings>(settingsKeys.delivery())?.home_delivery_fee).toBe(
      "700.00",
    );
    expect(queryClient.getQueryState(settingsKeys.wilayas())?.isInvalidated).toBe(true);
  });

  it("échec : cache inchangé", async () => {
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(settingsKeys.delivery(), DELIVERY);
    server.use(
      http.patch(proxyUrl("admin/settings/delivery"), () =>
        HttpResponse.json(apiError("VALIDATION_ERROR", "Invalide.", { stopdesk_fee: ["x"] }), {
          status: 400,
        }),
      ),
    );
    const { result } = renderHook(() => useUpdateDeliverySettings(), {
      wrapper: wrapperFor(queryClient),
    });
    result.current.mutate({
      home_delivery_fee: "700",
      stopdesk_fee: "-1",
      free_delivery_from: null,
      home_delivery_days: "2-4",
      stopdesk_delivery_days: "2-3",
      excluded_wilayas: [],
    });
    await waitFor(() => expect(result.current.isError).toBe(true));
    expect(queryClient.getQueryData<DeliverySettings>(settingsKeys.delivery())).toEqual(DELIVERY);
  });
});

describe("hooks Yalidine", () => {
  const url = proxyUrl("admin/settings/integrations/yalidine");

  it("useYalidineIntegration charge l'état", async () => {
    server.use(http.get(url, () => HttpResponse.json(YAL)));
    const { result } = renderHook(() => useYalidineIntegration(), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(result.current.data?.is_connected).toBe(false);
  });

  it("useConnectYalidine : PATCH puis cache mis à jour", async () => {
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(settingsKeys.yalidine(), YAL);
    let body: unknown = null;
    server.use(
      http.patch(url, async ({ request }) => {
        body = await request.json();
        return HttpResponse.json({ ...YAL, is_connected: true, api_id: "A" });
      }),
    );
    const { result } = renderHook(() => useConnectYalidine(), { wrapper: wrapperFor(queryClient) });
    result.current.mutate({ api_id: "A", api_token: "T" });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(body).toEqual({ api_id: "A", api_token: "T" });
    expect(queryClient.getQueryData<YalidineIntegration>(settingsKeys.yalidine())?.is_connected).toBe(true);
  });

  it("useConnectYalidine : 422 INVALID_CREDENTIALS -> erreur, cache intact", async () => {
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(settingsKeys.yalidine(), YAL);
    server.use(
      http.patch(url, () =>
        HttpResponse.json(apiError("INVALID_CREDENTIALS", "Refusés."), { status: 422 }),
      ),
    );
    const { result } = renderHook(() => useConnectYalidine(), { wrapper: wrapperFor(queryClient) });
    result.current.mutate({ api_id: "A", api_token: "T" });
    await waitFor(() => expect(result.current.isError).toBe(true));
    expect(queryClient.getQueryData<YalidineIntegration>(settingsKeys.yalidine())?.is_connected).toBe(false);
  });

  it("useDisconnectYalidine : DELETE puis cache déconnecté", async () => {
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(settingsKeys.yalidine(), { ...YAL, is_connected: true });
    server.use(http.delete(url, () => HttpResponse.json(YAL)));
    const { result } = renderHook(() => useDisconnectYalidine(), {
      wrapper: wrapperFor(queryClient),
    });
    result.current.mutate();
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(queryClient.getQueryData<YalidineIntegration>(settingsKeys.yalidine())?.is_connected).toBe(false);
  });

  it("useTestYalidine : POST {} et invalidation (succès comme échec)", async () => {
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(settingsKeys.yalidine(), YAL);
    let body: unknown = "unset";
    server.use(
      http.post(`${url}/test`, async ({ request }) => {
        body = await request.json();
        return HttpResponse.json({ ok: true, message: "ok" });
      }),
    );
    const { result } = renderHook(() => useTestYalidine(), { wrapper: wrapperFor(queryClient) });
    result.current.mutate();
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(body).toEqual({});
    expect(queryClient.getQueryState(settingsKeys.yalidine())?.isInvalidated).toBe(true);

    queryClient.setQueryData(settingsKeys.yalidine(), YAL);
    server.use(
      http.post(`${url}/test`, () =>
        HttpResponse.json(apiError("INTEGRATION_NOT_CONFIGURED", "Aucun."), { status: 422 }),
      ),
    );
    result.current.mutate();
    await waitFor(() => expect(result.current.isError).toBe(true));
    expect(queryClient.getQueryState(settingsKeys.yalidine())?.isInvalidated).toBe(true);
  });
});
