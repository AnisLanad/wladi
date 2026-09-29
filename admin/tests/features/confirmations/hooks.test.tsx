import type { QueryClient } from "@tanstack/react-query";
import { act, renderHook, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import {
  confirmationKeys,
  useCommunes,
  useConfirmation,
  useConfirmations,
  useNextConfirmation,
  useReleaseConfirmation,
  useSaveCallResult,
} from "@/features/confirmations/hooks";
import { orderKeys } from "@/features/orders/hooks";

import { apiError, proxyUrl, server } from "../../msw/server";
import { createTestQueryClient, Providers } from "../../utils";
import { confirmationDetail, confirmationRow } from "./fixtures";

function wrapperFor(queryClient: QueryClient) {
  function Wrapper({ children }: { children: React.ReactNode }) {
    return <Providers queryClient={queryClient}>{children}</Providers>;
  }
  return Wrapper;
}

describe("confirmationKeys", () => {
  it("clés de cache par ressource", () => {
    expect(confirmationKeys.lists()).toEqual(["confirmations", "list"]);
    expect(confirmationKeys.list({ tab: "waiting" })).toEqual([
      "confirmations",
      "list",
      { tab: "waiting" },
    ]);
    expect(confirmationKeys.detail("o1")).toEqual(["confirmations", "detail", "o1"]);
    expect(confirmationKeys.communes(16)).toEqual(["geo", "communes", 16]);
  });
});

describe("useConfirmations", () => {
  it("envoie les paramètres et expose meta.counts / reminders_due / treated_session", async () => {
    let url: URL | null = null;
    server.use(
      http.get(proxyUrl("admin/confirmations"), ({ request }) => {
        url = new URL(request.url);
        return HttpResponse.json({
          data: [confirmationRow()],
          meta: {
            page: 1,
            limit: 20,
            total: 1,
            counts: { all: 1, waiting: 1 },
            reminders_due: 2,
            treated_session: 5,
          },
        });
      }),
    );
    const { result } = renderHook(() => useConfirmations({ tab: "waiting", q: "amine" }), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(url!.searchParams.get("tab")).toBe("waiting");
    expect(url!.searchParams.get("q")).toBe("amine");
    expect(result.current.data?.meta.reminders_due).toBe(2);
    expect(result.current.data?.meta.treated_session).toBe(5);
  });

  it("erreur API", async () => {
    server.use(
      http.get(proxyUrl("admin/confirmations"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
    );
    const { result } = renderHook(() => useConfirmations({}), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isError).toBe(true));
  });
});

describe("useConfirmation", () => {
  it("charge la fiche", async () => {
    server.use(
      http.get(proxyUrl("admin/confirmations/o1"), () =>
        HttpResponse.json(confirmationDetail({ locked_by: "autre@lajouzi.dz" })),
      ),
    );
    const { result } = renderHook(() => useConfirmation("o1"), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(result.current.data?.locked_by).toBe("autre@lajouzi.dz");
    expect(result.current.data?.version).toBe("2026-09-27T10:00:00Z");
  });

  it("404 : erreur", async () => {
    server.use(
      http.get(proxyUrl("admin/confirmations/zz"), () =>
        HttpResponse.json(apiError("NOT_FOUND", "Introuvable."), { status: 404 }),
      ),
    );
    const { result } = renderHook(() => useConfirmation("zz"), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isError).toBe(true));
  });
});

describe("useNextConfirmation", () => {
  it("envoie exclude et met la fiche en cache", async () => {
    let url: URL | null = null;
    server.use(
      http.get(proxyUrl("admin/confirmations/next"), ({ request }) => {
        url = new URL(request.url);
        return HttpResponse.json({ order: confirmationDetail({ id: "o9" }), remaining: 4 });
      }),
    );
    const queryClient = createTestQueryClient();
    const { result } = renderHook(() => useNextConfirmation(), {
      wrapper: wrapperFor(queryClient),
    });
    await act(async () => {
      await result.current.mutateAsync(["a", "b"]);
    });
    expect(url!.searchParams.get("exclude")).toBe("a,b");
    expect(queryClient.getQueryData(confirmationKeys.detail("o9"))).toMatchObject({ id: "o9" });
  });

  it("sans exclude : pas de paramètre ; file vide : rien en cache", async () => {
    let url: URL | null = null;
    server.use(
      http.get(proxyUrl("admin/confirmations/next"), ({ request }) => {
        url = new URL(request.url);
        return HttpResponse.json({ order: null, remaining: 0 });
      }),
    );
    const queryClient = createTestQueryClient();
    const { result } = renderHook(() => useNextConfirmation(), {
      wrapper: wrapperFor(queryClient),
    });
    await act(async () => {
      const next = await result.current.mutateAsync([]);
      expect(next).toEqual({ order: null, remaining: 0 });
    });
    expect(url!.searchParams.has("exclude")).toBe(false);
    expect(queryClient.getQueryCache().findAll({ queryKey: ["confirmations", "detail"] })).toEqual(
      [],
    );
  });
});

describe("useSaveCallResult", () => {
  it("POST du résultat, met la fiche en cache et invalide listes commandes/confirmations", async () => {
    let body: Record<string, unknown> = {};
    server.use(
      http.post(proxyUrl("admin/confirmations/o1/result"), async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(confirmationDetail({ status: "confirmed" }));
      }),
    );
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(confirmationKeys.list({ tab: "all" }), { stale: true });
    queryClient.setQueryData(orderKeys.list({ tab: "all" }), { stale: true });
    const { result } = renderHook(() => useSaveCallResult("o1"), {
      wrapper: wrapperFor(queryClient),
    });
    await act(async () => {
      await result.current.mutateAsync({ result: "confirmed", notes: "ok", version: "v1" });
    });
    expect(body).toEqual({ result: "confirmed", notes: "ok", version: "v1" });
    expect(queryClient.getQueryData(confirmationKeys.detail("o1"))).toMatchObject({
      status: "confirmed",
    });
    expect(queryClient.getQueryState(confirmationKeys.list({ tab: "all" }))?.isInvalidated).toBe(
      true,
    );
    expect(queryClient.getQueryState(orderKeys.list({ tab: "all" }))?.isInvalidated).toBe(true);
  });

  it("409 CONFIRMATION_CONFLICT : ApiError, cache inchangé", async () => {
    server.use(
      http.post(proxyUrl("admin/confirmations/o1/result"), () =>
        HttpResponse.json(apiError("CONFIRMATION_CONFLICT", "Modifiée."), { status: 409 }),
      ),
    );
    const queryClient = createTestQueryClient();
    const { result } = renderHook(() => useSaveCallResult("o1"), {
      wrapper: wrapperFor(queryClient),
    });
    await act(async () => {
      await expect(
        result.current.mutateAsync({ result: "confirmed", notes: "" }),
      ).rejects.toMatchObject({ status: 409, code: "CONFIRMATION_CONFLICT" });
    });
    expect(queryClient.getQueryData(confirmationKeys.detail("o1"))).toBeUndefined();
  });
});

describe("useReleaseConfirmation", () => {
  it("DELETE de la fiche", async () => {
    let called = "";
    server.use(
      http.delete(proxyUrl("admin/confirmations/o1"), ({ request }) => {
        called = request.method;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    const { result } = renderHook(() => useReleaseConfirmation(), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await act(async () => {
      await result.current.mutateAsync("o1");
    });
    expect(called).toBe("DELETE");
  });
});

describe("useCommunes", () => {
  it("désactivé sans wilaya", () => {
    const { result } = renderHook(() => useCommunes(undefined), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    expect(result.current.fetchStatus).toBe("idle");
  });

  it("charge les communes de la wilaya et renvoie la liste", async () => {
    let url: URL | null = null;
    server.use(
      http.get(proxyUrl("admin/geo/communes"), ({ request }) => {
        url = new URL(request.url);
        return HttpResponse.json({
          data: [{ id: 1, name: "Alger Centre", name_ar: "", wilaya: 16 }],
          meta: { page: 1, limit: 1, total: 1 },
        });
      }),
    );
    const { result } = renderHook(() => useCommunes(16), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(url!.searchParams.get("wilaya")).toBe("16");
    expect(result.current.data).toEqual([{ id: 1, name: "Alger Centre", name_ar: "", wilaya: 16 }]);
  });
});
