import { act, renderHook, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { customerKeys, useCustomer, useSetCustomerActive } from "@/features/customers/hooks";
import { deactivateSchema } from "@/features/customers/schemas";

import { apiError, proxyUrl, server } from "../../msw/server";
import { createTestQueryClient, Providers } from "../../utils";
import { customerDetail } from "./fixtures";

describe("deactivateSchema", () => {
  it("motif facultatif : vide accepté", () => {
    expect(deactivateSchema.safeParse({ reason: "" }).success).toBe(true);
    expect(deactivateSchema.safeParse({ reason: "   " }).success).toBe(true);
  });

  it("300 caractères acceptés, 301 refusés (tooLong)", () => {
    expect(deactivateSchema.safeParse({ reason: "x".repeat(300) }).success).toBe(true);
    const result = deactivateSchema.safeParse({ reason: "x".repeat(301) });
    expect(result.success).toBe(false);
    expect(result.error?.issues[0]?.message).toBe("tooLong");
  });

  it("trim avant la limite", () => {
    const parsed = deactivateSchema.parse({ reason: `  ${"x".repeat(300)}  ` });
    expect(parsed.reason).toHaveLength(300);
  });
});

function wrap(queryClient = createTestQueryClient()) {
  return {
    queryClient,
    wrapper: ({ children }: { children: React.ReactNode }) => (
      <Providers queryClient={queryClient}>{children}</Providers>
    ),
  };
}

describe("customer hooks", () => {
  it("clés de cache", () => {
    expect(customerKeys.lists()).toEqual(["customers", "list"]);
    expect(customerKeys.detail("c1")).toEqual(["customers", "detail", "c1"]);
  });

  it("useCustomer charge la fiche", async () => {
    server.use(http.get(proxyUrl("admin/users/c1"), () => HttpResponse.json(customerDetail())));
    const { wrapper } = wrap();
    const { result } = renderHook(() => useCustomer("c1"), { wrapper });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(result.current.data?.email).toBe("sara@example.com");
  });

  it("désactivation : POST deactivate {reason}, met à jour le cache et invalide les listes", async () => {
    let body: unknown = null;
    server.use(
      http.post(proxyUrl("admin/users/c1/deactivate"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(customerDetail({ is_active: false, status: "inactive" }));
      }),
    );
    const { wrapper, queryClient } = wrap();
    queryClient.setQueryData(customerKeys.list({ tab: "all" }), { data: [] });
    const { result } = renderHook(() => useSetCustomerActive("c1"), { wrapper });
    await act(async () => {
      await result.current.mutateAsync({ active: false, reason: "Fraude" });
    });
    expect(body).toEqual({ reason: "Fraude" });
    expect(queryClient.getQueryData<{ status: string }>(customerKeys.detail("c1"))?.status).toBe(
      "inactive",
    );
    expect(queryClient.getQueryState(customerKeys.list({ tab: "all" }))?.isInvalidated).toBe(true);
  });

  it("réactivation : POST activate avec corps vide", async () => {
    let body: unknown = "unset";
    server.use(
      http.post(proxyUrl("admin/users/c1/activate"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(customerDetail());
      }),
    );
    const { wrapper } = wrap();
    const { result } = renderHook(() => useSetCustomerActive("c1"), { wrapper });
    await act(async () => {
      await result.current.mutateAsync({ active: true });
    });
    expect(body).toEqual({});
  });

  it("erreur 422 : rejet, cache inchangé", async () => {
    server.use(
      http.post(proxyUrl("admin/users/c1/deactivate"), () =>
        HttpResponse.json(apiError("ACCOUNT_DELETED", "Supprimé."), { status: 422 }),
      ),
    );
    const { wrapper, queryClient } = wrap();
    const { result } = renderHook(() => useSetCustomerActive("c1"), { wrapper });
    await act(async () => {
      await expect(result.current.mutateAsync({ active: false })).rejects.toBeDefined();
    });
    expect(queryClient.getQueryData(customerKeys.detail("c1"))).toBeUndefined();
  });
});
