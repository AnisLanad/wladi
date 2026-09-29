import type { QueryClient } from "@tanstack/react-query";
import { act, renderHook, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import {
  reviewKeys,
  useDeleteReview,
  useReview,
  useReviewDecision,
  useReviews,
} from "@/features/reviews/hooks";

import { apiError, proxyUrl, server } from "../../msw/server";
import { createTestQueryClient, Providers } from "../../utils";
import { COUNTS, mockReviewList, reviewRow } from "./fixtures";

function wrapperFor(queryClient: QueryClient) {
  function Wrapper({ children }: { children: React.ReactNode }) {
    return <Providers queryClient={queryClient}>{children}</Providers>;
  }
  return Wrapper;
}

describe("reviewKeys", () => {
  it("clés de cache par ressource", () => {
    expect(reviewKeys.lists()).toEqual(["reviews", "list"]);
    expect(reviewKeys.list({ tab: "pending" })).toEqual(["reviews", "list", { tab: "pending" }]);
    expect(reviewKeys.detail(5)).toEqual(["reviews", "detail", 5]);
  });
});

describe("useReviews", () => {
  it("envoie les paramètres et renvoie les compteurs par onglet", async () => {
    const requests = mockReviewList();
    const { result } = renderHook(
      () => useReviews({ tab: "pending", q: "robe", rating: "4", sort: "-rating", page: 2 }),
      { wrapper: wrapperFor(createTestQueryClient()) },
    );
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    const params = requests[0].searchParams;
    expect(params.get("tab")).toBe("pending");
    expect(params.get("q")).toBe("robe");
    expect(params.get("rating")).toBe("4");
    expect(params.get("sort")).toBe("-rating");
    expect(params.get("page")).toBe("2");
    expect(result.current.data?.meta.counts).toEqual(COUNTS);
    expect(result.current.data?.data[0].id).toBe(5);
  });

  it("erreur API", async () => {
    server.use(
      http.get(proxyUrl("admin/reviews"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
    );
    const { result } = renderHook(() => useReviews({}), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isError).toBe(true));
  });
});

describe("useReview", () => {
  it("id nul : requête désactivée, aucun appel", async () => {
    let called = 0;
    server.use(
      http.get(proxyUrl("admin/reviews/0"), () => {
        called++;
        return HttpResponse.json(reviewRow());
      }),
    );
    const { result } = renderHook(() => useReview(null), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    expect(result.current.fetchStatus).toBe("idle");
    await new Promise((resolve) => setTimeout(resolve, 20));
    expect(called).toBe(0);
    expect(result.current.data).toBeUndefined();
  });

  it("charge le détail par id", async () => {
    server.use(
      http.get(proxyUrl("admin/reviews/5"), () =>
        HttpResponse.json(reviewRow({ comment: "Texte complet" })),
      ),
    );
    const { result } = renderHook(() => useReview(5), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(result.current.data?.comment).toBe("Texte complet");
  });

  it("404 : erreur", async () => {
    server.use(
      http.get(proxyUrl("admin/reviews/9"), () =>
        HttpResponse.json(apiError("NOT_FOUND", "Introuvable."), { status: 404 }),
      ),
    );
    const { result } = renderHook(() => useReview(9), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isError).toBe(true));
  });
});

describe("useReviewDecision", () => {
  it("approve : POST /approve sans corps, met le détail en cache et invalide les listes", async () => {
    let body: string | null = "unset";
    server.use(
      http.post(proxyUrl("admin/reviews/5/approve"), async ({ request }) => {
        body = await request.text();
        return HttpResponse.json(reviewRow({ status: "approved" }));
      }),
    );
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(reviewKeys.list({}), { data: [], meta: {} });
    const { result } = renderHook(() => useReviewDecision(), {
      wrapper: wrapperFor(queryClient),
    });
    await act(() => result.current.mutateAsync({ id: 5, decision: "approve" }));
    expect(body).toBe("");
    expect(queryClient.getQueryData<{ status: string }>(reviewKeys.detail(5))?.status).toBe(
      "approved",
    );
    expect(queryClient.getQueryState(reviewKeys.list({}))?.isInvalidated).toBe(true);
  });

  it("reject : POST /reject avec { reason }", async () => {
    let body: unknown;
    server.use(
      http.post(proxyUrl("admin/reviews/5/reject"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(reviewRow({ status: "rejected", rejection_reason: "Spam" }));
      }),
    );
    const queryClient = createTestQueryClient();
    const { result } = renderHook(() => useReviewDecision(), {
      wrapper: wrapperFor(queryClient),
    });
    await act(() => result.current.mutateAsync({ id: 5, decision: "reject", reason: "Spam" }));
    expect(body).toEqual({ reason: "Spam" });
    expect(
      queryClient.getQueryData<{ rejection_reason: string }>(reviewKeys.detail(5))
        ?.rejection_reason,
    ).toBe("Spam");
  });

  it("422 ALREADY_MODERATED : erreur, cache inchangé", async () => {
    server.use(
      http.post(proxyUrl("admin/reviews/5/approve"), () =>
        HttpResponse.json(apiError("ALREADY_MODERATED", "Cet avis est déjà approuvé."), {
          status: 422,
        }),
      ),
    );
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(reviewKeys.list({}), { data: [], meta: {} });
    const { result } = renderHook(() => useReviewDecision(), {
      wrapper: wrapperFor(queryClient),
    });
    await act(async () => {
      await expect(result.current.mutateAsync({ id: 5, decision: "approve" })).rejects.toThrow();
    });
    expect(queryClient.getQueryData(reviewKeys.detail(5))).toBeUndefined();
    expect(queryClient.getQueryState(reviewKeys.list({}))?.isInvalidated).toBe(false);
  });
});

describe("useDeleteReview", () => {
  it("DELETE /admin/reviews/<id> : retire le détail du cache, invalide les listes", async () => {
    let called = 0;
    server.use(
      http.delete(proxyUrl("admin/reviews/5"), () => {
        called++;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(reviewKeys.detail(5), reviewRow());
    queryClient.setQueryData(reviewKeys.list({}), { data: [], meta: {} });
    const { result } = renderHook(() => useDeleteReview(), { wrapper: wrapperFor(queryClient) });
    await act(() => result.current.mutateAsync(5));
    expect(called).toBe(1);
    expect(queryClient.getQueryData(reviewKeys.detail(5))).toBeUndefined();
    expect(queryClient.getQueryState(reviewKeys.list({}))?.isInvalidated).toBe(true);
  });

  it("erreur 404 : la mutation échoue", async () => {
    server.use(
      http.delete(proxyUrl("admin/reviews/5"), () =>
        HttpResponse.json(apiError("NOT_FOUND", "Introuvable."), { status: 404 }),
      ),
    );
    const { result } = renderHook(() => useDeleteReview(), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await act(async () => {
      await expect(result.current.mutateAsync(5)).rejects.toThrow();
    });
  });
});
