import type { QueryClient } from "@tanstack/react-query";
import { act, renderHook, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import {
  promotionKeys,
  useCoupon,
  useCoupons,
  useDeleteCoupon,
  useDeletePromotion,
  usePromotion,
  usePromotions,
  useSaveCoupon,
  useSavePromotion,
} from "@/features/promotions/hooks";
import type { CouponWrite, PromotionWrite } from "@/features/promotions/types";

import { apiError, proxyUrl, server } from "../../msw/server";
import { createTestQueryClient, Providers } from "../../utils";
import {
  couponDetail,
  mockCouponList,
  mockPromotionList,
  PERIOD_COUNTS,
  promotionRow,
} from "./fixtures";

function wrapperFor(queryClient: QueryClient) {
  function Wrapper({ children }: { children: React.ReactNode }) {
    return <Providers queryClient={queryClient}>{children}</Providers>;
  }
  return Wrapper;
}

const COUPON_WRITE: Partial<CouponWrite> = { code: "ETE25", name: "Été", type: "percent" };
const PROMO_WRITE: Partial<PromotionWrite> = { name: "Soldes", product_ids: ["p1"] };

describe("promotionKeys", () => {
  it("clés de cache par ressource", () => {
    expect(promotionKeys.couponLists()).toEqual(["coupons", "list"]);
    expect(promotionKeys.couponList({ tab: "active" })).toEqual([
      "coupons",
      "list",
      { tab: "active" },
    ]);
    expect(promotionKeys.coupon(3)).toEqual(["coupons", "detail", 3]);
    expect(promotionKeys.promotionLists()).toEqual(["promotions", "list"]);
    expect(promotionKeys.promotion(4)).toEqual(["promotions", "detail", 4]);
  });
});

describe("useCoupons / usePromotions", () => {
  it("useCoupons envoie les paramètres et renvoie les compteurs", async () => {
    const requests = mockCouponList();
    const { result } = renderHook(
      () => useCoupons({ tab: "active", q: "back", type: "percent", sort: "-uses", page: 2 }),
      { wrapper: wrapperFor(createTestQueryClient()) },
    );
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    const params = requests[0].searchParams;
    expect(params.get("tab")).toBe("active");
    expect(params.get("q")).toBe("back");
    expect(params.get("type")).toBe("percent");
    expect(params.get("sort")).toBe("-uses");
    expect(params.get("page")).toBe("2");
    expect(result.current.data?.meta.counts).toEqual(PERIOD_COUNTS);
  });

  it("usePromotions : liste et compteurs", async () => {
    const requests = mockPromotionList();
    const { result } = renderHook(() => usePromotions({ tab: "scheduled" }), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(requests[0].searchParams.get("tab")).toBe("scheduled");
    expect(result.current.data?.data[0].name).toBe("Summer sale");
  });

  it("erreur API", async () => {
    server.use(
      http.get(proxyUrl("admin/coupons"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
      http.get(proxyUrl("admin/promotions"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
    );
    const wrapper = wrapperFor(createTestQueryClient());
    const coupons = renderHook(() => useCoupons({}), { wrapper });
    const promotions = renderHook(() => usePromotions({}), { wrapper });
    await waitFor(() => expect(coupons.result.current.isError).toBe(true));
    await waitFor(() => expect(promotions.result.current.isError).toBe(true));
  });
});

describe("useCoupon / usePromotion", () => {
  it("id nul : aucune requête", async () => {
    let called = 0;
    server.use(
      http.get(proxyUrl("admin/coupons/0"), () => {
        called++;
        return HttpResponse.json(couponDetail());
      }),
      http.get(proxyUrl("admin/promotions/0"), () => {
        called++;
        return HttpResponse.json(promotionRow());
      }),
    );
    const wrapper = wrapperFor(createTestQueryClient());
    const coupon = renderHook(() => useCoupon(null), { wrapper });
    const promotion = renderHook(() => usePromotion(null), { wrapper });
    expect(coupon.result.current.fetchStatus).toBe("idle");
    expect(promotion.result.current.fetchStatus).toBe("idle");
    await new Promise((resolve) => setTimeout(resolve, 20));
    expect(called).toBe(0);
  });

  it("charge les détails par id", async () => {
    server.use(
      http.get(proxyUrl("admin/coupons/1"), () => HttpResponse.json(couponDetail())),
      http.get(proxyUrl("admin/promotions/3"), () => HttpResponse.json(promotionRow())),
    );
    const wrapper = wrapperFor(createTestQueryClient());
    const coupon = renderHook(() => useCoupon(1), { wrapper });
    const promotion = renderHook(() => usePromotion(3), { wrapper });
    await waitFor(() => expect(coupon.result.current.isSuccess).toBe(true));
    await waitFor(() => expect(promotion.result.current.isSuccess).toBe(true));
    expect(coupon.result.current.data?.stats.uses).toBe(12);
    expect(promotion.result.current.data?.label).toBe("-30%");
  });

  it("404 : erreur", async () => {
    server.use(
      http.get(proxyUrl("admin/coupons/9"), () =>
        HttpResponse.json(apiError("NOT_FOUND", "Introuvable."), { status: 404 }),
      ),
    );
    const { result } = renderHook(() => useCoupon(9), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isError).toBe(true));
  });
});

describe("useSaveCoupon", () => {
  it("création : POST, détail mis en cache, listes invalidées", async () => {
    let body: unknown;
    server.use(
      http.post(proxyUrl("admin/coupons"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(couponDetail({ id: 7 }), { status: 201 });
      }),
    );
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(promotionKeys.couponList({}), { data: [], meta: {} });
    const { result } = renderHook(() => useSaveCoupon(), { wrapper: wrapperFor(queryClient) });
    await act(() => result.current.mutateAsync({ values: COUPON_WRITE }));
    expect(body).toEqual(COUPON_WRITE);
    expect(queryClient.getQueryData(promotionKeys.coupon(7))).toBeDefined();
    expect(queryClient.getQueryState(promotionKeys.couponList({}))?.isInvalidated).toBe(true);
  });

  it("modification : PATCH /admin/coupons/<id>", async () => {
    let method = "";
    server.use(
      http.patch(proxyUrl("admin/coupons/1"), ({ request }) => {
        method = request.method;
        return HttpResponse.json(couponDetail());
      }),
    );
    const { result } = renderHook(() => useSaveCoupon(), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await act(() => result.current.mutateAsync({ id: 1, values: { name: "Nouveau" } }));
    expect(method).toBe("PATCH");
  });

  it("409 COUPON_CODE_TAKEN : erreur, cache inchangé", async () => {
    server.use(
      http.post(proxyUrl("admin/coupons"), () =>
        HttpResponse.json(apiError("COUPON_CODE_TAKEN", "Ce code existe déjà."), { status: 409 }),
      ),
    );
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(promotionKeys.couponList({}), { data: [], meta: {} });
    const { result } = renderHook(() => useSaveCoupon(), { wrapper: wrapperFor(queryClient) });
    await act(async () => {
      await expect(result.current.mutateAsync({ values: COUPON_WRITE })).rejects.toThrow(
        "Ce code existe déjà.",
      );
    });
    expect(queryClient.getQueryState(promotionKeys.couponList({}))?.isInvalidated).toBe(false);
  });
});

describe("useDeleteCoupon", () => {
  it("DELETE : retire le détail, invalide les listes", async () => {
    server.use(
      http.delete(proxyUrl("admin/coupons/1"), () => new HttpResponse(null, { status: 204 })),
    );
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(promotionKeys.coupon(1), couponDetail());
    queryClient.setQueryData(promotionKeys.couponList({}), { data: [], meta: {} });
    const { result } = renderHook(() => useDeleteCoupon(), { wrapper: wrapperFor(queryClient) });
    await act(() => result.current.mutateAsync(1));
    expect(queryClient.getQueryData(promotionKeys.coupon(1))).toBeUndefined();
    expect(queryClient.getQueryState(promotionKeys.couponList({}))?.isInvalidated).toBe(true);
  });

  it("422 COUPON_USED : la mutation échoue, le cache est conservé", async () => {
    server.use(
      http.delete(proxyUrl("admin/coupons/1"), () =>
        HttpResponse.json(apiError("COUPON_USED", "Déjà utilisé."), { status: 422 }),
      ),
    );
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(promotionKeys.coupon(1), couponDetail());
    const { result } = renderHook(() => useDeleteCoupon(), { wrapper: wrapperFor(queryClient) });
    await act(async () => {
      await expect(result.current.mutateAsync(1)).rejects.toThrow("Déjà utilisé.");
    });
    expect(queryClient.getQueryData(promotionKeys.coupon(1))).toBeDefined();
  });
});

describe("useSavePromotion / useDeletePromotion", () => {
  it("création : POST, invalide les listes de promotions ET le catalogue", async () => {
    server.use(
      http.post(proxyUrl("admin/promotions"), () =>
        HttpResponse.json(promotionRow({ id: 8 }), { status: 201 }),
      ),
    );
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(promotionKeys.promotionList({}), { data: [], meta: {} });
    queryClient.setQueryData(["catalog", "products", "list", {}], { data: [] });
    const { result } = renderHook(() => useSavePromotion(), {
      wrapper: wrapperFor(queryClient),
    });
    await act(() => result.current.mutateAsync({ values: PROMO_WRITE }));
    expect(queryClient.getQueryData(promotionKeys.promotion(8))).toBeDefined();
    expect(queryClient.getQueryState(promotionKeys.promotionList({}))?.isInvalidated).toBe(true);
    expect(queryClient.getQueryState(["catalog", "products", "list", {}])?.isInvalidated).toBe(
      true,
    );
  });

  it("modification : PATCH /admin/promotions/<id>", async () => {
    let method = "";
    server.use(
      http.patch(proxyUrl("admin/promotions/3"), ({ request }) => {
        method = request.method;
        return HttpResponse.json(promotionRow());
      }),
    );
    const { result } = renderHook(() => useSavePromotion(), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await act(() => result.current.mutateAsync({ id: 3, values: { value: "40" } }));
    expect(method).toBe("PATCH");
  });

  it("422 PROMOTION_OVERLAP : erreur avec détails, rien d'invalidé", async () => {
    server.use(
      http.post(proxyUrl("admin/promotions"), () =>
        HttpResponse.json(
          apiError("PROMOTION_OVERLAP", "Déjà dans une promotion.", {
            products: [{ product: "Tee coton" }],
          }),
          { status: 422 },
        ),
      ),
    );
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(promotionKeys.promotionList({}), { data: [], meta: {} });
    const { result } = renderHook(() => useSavePromotion(), {
      wrapper: wrapperFor(queryClient),
    });
    await act(async () => {
      await expect(result.current.mutateAsync({ values: PROMO_WRITE })).rejects.toThrow(
        "Déjà dans une promotion.",
      );
    });
    expect(queryClient.getQueryState(promotionKeys.promotionList({}))?.isInvalidated).toBe(false);
  });

  it("suppression : retire le détail, invalide promotions et catalogue", async () => {
    server.use(
      http.delete(proxyUrl("admin/promotions/3"), () => new HttpResponse(null, { status: 204 })),
    );
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(promotionKeys.promotion(3), promotionRow());
    queryClient.setQueryData(promotionKeys.promotionList({}), { data: [], meta: {} });
    queryClient.setQueryData(["catalog", "products", "list", {}], { data: [] });
    const { result } = renderHook(() => useDeletePromotion(), {
      wrapper: wrapperFor(queryClient),
    });
    await act(() => result.current.mutateAsync(3));
    expect(queryClient.getQueryData(promotionKeys.promotion(3))).toBeUndefined();
    expect(queryClient.getQueryState(promotionKeys.promotionList({}))?.isInvalidated).toBe(true);
    expect(queryClient.getQueryState(["catalog", "products", "list", {}])?.isInvalidated).toBe(
      true,
    );
  });
});
