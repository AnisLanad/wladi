import type { QueryClient } from "@tanstack/react-query";
import { act, renderHook, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import {
  orderKeys,
  useOrder,
  useOrderAction,
  useOrders,
  useReceiptDecision,
  useReceipts,
} from "@/features/orders/hooks";

import { apiError, proxyUrl, server } from "../../msw/server";
import { createTestQueryClient, Providers } from "../../utils";
import { order, orderRow, receiptRow } from "./fixtures";

function wrapperFor(queryClient: QueryClient) {
  function Wrapper({ children }: { children: React.ReactNode }) {
    return <Providers queryClient={queryClient}>{children}</Providers>;
  }
  return Wrapper;
}

describe("orderKeys", () => {
  it("clés de cache par ressource", () => {
    expect(orderKeys.lists()).toEqual(["orders", "list"]);
    expect(orderKeys.list({ tab: "all" })).toEqual(["orders", "list", { tab: "all" }]);
    expect(orderKeys.detail("o1")).toEqual(["orders", "detail", "o1"]);
    expect(orderKeys.receipts()).toEqual(["receipts"]);
    expect(orderKeys.receiptList({ page: 2 })).toEqual(["receipts", "list", { page: 2 }]);
  });
});

describe("useOrders / useOrder / useReceipts", () => {
  it("useOrders envoie les paramètres et renvoie les compteurs", async () => {
    let url: URL | null = null;
    server.use(
      http.get(proxyUrl("admin/orders"), ({ request }) => {
        url = new URL(request.url);
        return HttpResponse.json({
          data: [orderRow()],
          meta: { page: 1, limit: 20, total: 1, counts: { all: 1, to_confirm: 1 } },
        });
      }),
    );
    const { result } = renderHook(() => useOrders({ tab: "to_confirm", q: "amine", page: 2 }), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(url!.searchParams.get("tab")).toBe("to_confirm");
    expect(url!.searchParams.get("q")).toBe("amine");
    expect(url!.searchParams.get("page")).toBe("2");
    expect(result.current.data?.meta.counts?.to_confirm).toBe(1);
  });

  it("useOrders : erreur API", async () => {
    server.use(
      http.get(proxyUrl("admin/orders"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
    );
    const { result } = renderHook(() => useOrders({}), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isError).toBe(true));
  });

  it("useOrder charge le détail", async () => {
    server.use(http.get(proxyUrl("admin/orders/o1"), () => HttpResponse.json(order())));
    const { result } = renderHook(() => useOrder("o1"), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(result.current.data?.number).toBe("CMD-2026-000001");
  });

  it("useOrder : 404", async () => {
    server.use(
      http.get(proxyUrl("admin/orders/nope"), () =>
        HttpResponse.json(apiError("NOT_FOUND", "Introuvable."), { status: 404 }),
      ),
    );
    const { result } = renderHook(() => useOrder("nope"), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isError).toBe(true));
  });

  it("useReceipts charge la file", async () => {
    server.use(
      http.get(proxyUrl("admin/receipts"), () =>
        HttpResponse.json({
          data: [receiptRow()],
          meta: { page: 1, limit: 20, total: 1, counts: { to_confirm: 1 } },
        }),
      ),
    );
    const { result } = renderHook(() => useReceipts({ tab: "to_confirm" }), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(result.current.data?.data[0].id).toBe(7);
  });
});

describe("useOrderAction", () => {
  const cases = [
    { action: { type: "confirm" } as const, path: "confirm", body: null },
    { action: { type: "cancel", reason: "doublon" } as const, path: "cancel", body: { reason: "doublon" } },
    {
      action: { type: "status", status: "preparing" } as const,
      path: "status",
      body: { status: "preparing", note: "" },
    },
    {
      action: { type: "status", status: "delivered", note: "ok" } as const,
      path: "status",
      body: { status: "delivered", note: "ok" },
    },
    {
      action: { type: "ship", tracking_number: "YAL-1" } as const,
      path: "ship",
      body: { tracking_number: "YAL-1" },
    },
  ];

  it.each(cases)("$path : POST vers le bon endpoint avec le bon corps", async ({ action, path, body }) => {
    let received: unknown = "unset";
    server.use(
      http.post(proxyUrl(`admin/orders/o1/${path}`), async ({ request }) => {
        const text = await request.text();
        received = text ? JSON.parse(text) : null;
        return HttpResponse.json(order({ status: "confirmed" }));
      }),
    );
    const { result } = renderHook(() => useOrderAction("o1"), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await act(async () => {
      await result.current.mutateAsync(action);
    });
    expect(received).toEqual(body);
  });

  it("succès : détail mis en cache, listes et reçus invalidés", async () => {
    server.use(
      http.post(proxyUrl("admin/orders/o1/confirm"), () =>
        HttpResponse.json(order({ status: "confirmed" })),
      ),
    );
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(orderKeys.list({}), { data: [], meta: {} });
    queryClient.setQueryData(orderKeys.receiptList({}), { data: [], meta: {} });
    const { result } = renderHook(() => useOrderAction("o1"), {
      wrapper: wrapperFor(queryClient),
    });
    await act(async () => {
      await result.current.mutateAsync({ type: "confirm" });
    });
    expect(queryClient.getQueryData<{ status: string }>(orderKeys.detail("o1"))?.status).toBe(
      "confirmed",
    );
    expect(queryClient.getQueryState(orderKeys.list({}))?.isInvalidated).toBe(true);
    expect(queryClient.getQueryState(orderKeys.receiptList({}))?.isInvalidated).toBe(true);
  });

  it("erreur 422 : rejetée, cache du détail inchangé", async () => {
    server.use(
      http.post(proxyUrl("admin/orders/o1/status"), () =>
        HttpResponse.json(apiError("PAYMENT_NOT_VALIDATED", "Reçu non approuvé."), { status: 422 }),
      ),
    );
    const queryClient = createTestQueryClient();
    const { result } = renderHook(() => useOrderAction("o1"), {
      wrapper: wrapperFor(queryClient),
    });
    await act(async () => {
      await expect(
        result.current.mutateAsync({ type: "status", status: "preparing" }),
      ).rejects.toMatchObject({ code: "PAYMENT_NOT_VALIDATED", status: 422 });
    });
    expect(queryClient.getQueryData(orderKeys.detail("o1"))).toBeUndefined();
  });
});

describe("useReceiptDecision", () => {
  it("approve : POST /approve puis invalidation des reçus, du détail et des listes", async () => {
    server.use(
      http.post(proxyUrl("admin/receipts/7/approve"), () =>
        HttpResponse.json(receiptRow({ status: "approved" })),
      ),
    );
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(orderKeys.receiptList({}), { data: [], meta: {} });
    queryClient.setQueryData(orderKeys.detail("o1"), order());
    queryClient.setQueryData(orderKeys.list({}), { data: [], meta: {} });
    const { result } = renderHook(() => useReceiptDecision(), {
      wrapper: wrapperFor(queryClient),
    });
    await act(async () => {
      await result.current.mutateAsync({ id: 7, decision: "approve" });
    });
    expect(queryClient.getQueryState(orderKeys.receiptList({}))?.isInvalidated).toBe(true);
    expect(queryClient.getQueryState(orderKeys.detail("o1"))?.isInvalidated).toBe(true);
    expect(queryClient.getQueryState(orderKeys.list({}))?.isInvalidated).toBe(true);
  });

  it("reject : envoie le motif", async () => {
    let body: unknown;
    server.use(
      http.post(proxyUrl("admin/receipts/7/reject"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(receiptRow({ status: "rejected" }));
      }),
    );
    const { result } = renderHook(() => useReceiptDecision(), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await act(async () => {
      await result.current.mutateAsync({ id: 7, decision: "reject", reason: "Illisible" });
    });
    expect(body).toEqual({ reason: "Illisible" });
  });

  it("409 déjà traité : erreur propagée", async () => {
    server.use(
      http.post(proxyUrl("admin/receipts/7/approve"), () =>
        HttpResponse.json(apiError("RECEIPT_ALREADY_PROCESSED", "Déjà traité."), { status: 409 }),
      ),
    );
    const { result } = renderHook(() => useReceiptDecision(), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await act(async () => {
      await expect(result.current.mutateAsync({ id: 7, decision: "approve" })).rejects.toMatchObject({
        status: 409,
      });
    });
  });
});
