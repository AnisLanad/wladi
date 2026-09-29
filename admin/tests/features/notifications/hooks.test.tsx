import type { QueryClient } from "@tanstack/react-query";
import { act, renderHook, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import {
  type AudienceQuery,
  audienceParams,
  campaignKeys,
  templateKeys,
  useAudienceEstimate,
  useCampaignAction,
  useCampaigns,
  useCreateCampaign,
  useDeleteTemplate,
  useSaveTemplate,
  useTemplates,
} from "@/features/notifications/hooks";

import { apiError, proxyUrl, server } from "../../msw/server";
import { createTestQueryClient, Providers } from "../../utils";
import { campaign, ESTIMATE, META, template } from "./fixtures";

function wrapperFor(queryClient: QueryClient) {
  function Wrapper({ children }: { children: React.ReactNode }) {
    return <Providers queryClient={queryClient}>{children}</Providers>;
  }
  return Wrapper;
}

describe("audienceParams", () => {
  const base: AudienceQuery = { audience: "all", wilayas: [], categories: [], language: "all" };

  it("segment complet : paramètres de requête", () => {
    expect(audienceParams(base)).toEqual({
      audience: "all",
      language: "all",
      wilayas: "",
      categories: "",
    });
    expect(audienceParams({ ...base, audience: "by_wilaya", wilayas: [16, 31] })).toMatchObject({
      audience: "by_wilaya",
      wilayas: "16,31",
      categories: "",
    });
    expect(
      audienceParams({ ...base, audience: "by_category_interest", categories: [3, 5] }),
    ).toMatchObject({ categories: "3,5", wilayas: "" });
  });

  it("segment incomplet : null", () => {
    expect(audienceParams({ ...base, audience: "by_wilaya" })).toBeNull();
    expect(audienceParams({ ...base, audience: "by_category_interest" })).toBeNull();
  });

  it("ignore les wilayas restées en mémoire pour une autre audience", () => {
    expect(audienceParams({ ...base, audience: "active_30d", wilayas: [16] })).toMatchObject({
      wilayas: "",
    });
  });
});

describe("useAudienceEstimate", () => {
  it("appelle audience-count avec le segment", async () => {
    let url: URL | null = null;
    server.use(
      http.get(proxyUrl("admin/campaigns/audience-count"), ({ request }) => {
        url = new URL(request.url);
        return HttpResponse.json(ESTIMATE);
      }),
    );
    const { result } = renderHook(
      () =>
        useAudienceEstimate({
          audience: "by_wilaya",
          wilayas: [16, 31],
          categories: [],
          language: "fr",
        }),
      { wrapper: wrapperFor(createTestQueryClient()) },
    );
    await waitFor(() => expect(result.current.data).toEqual(ESTIMATE));
    expect(url!.searchParams.get("audience")).toBe("by_wilaya");
    expect(url!.searchParams.get("wilayas")).toBe("16,31");
    expect(url!.searchParams.get("language")).toBe("fr");
  });

  it("segment incomplet : aucune requête", async () => {
    let called = false;
    server.use(
      http.get(proxyUrl("admin/campaigns/audience-count"), () => {
        called = true;
        return HttpResponse.json(ESTIMATE);
      }),
    );
    const { result } = renderHook(
      () =>
        useAudienceEstimate({ audience: "by_wilaya", wilayas: [], categories: [], language: "all" }),
      { wrapper: wrapperFor(createTestQueryClient()) },
    );
    await new Promise((resolve) => setTimeout(resolve, 30));
    expect(called).toBe(false);
    expect(result.current.fetchStatus).toBe("idle");
  });
});

describe("useCampaigns / useTemplates", () => {
  it("useCampaigns : liste et meta.counts", async () => {
    server.use(
      http.get(proxyUrl("admin/campaigns"), () =>
        HttpResponse.json({
          data: [campaign()],
          meta: { page: 1, limit: 5, total: 1, counts: { draft: 0, scheduled: 0, sent: 1, cancelled: 0 } },
        }),
      ),
    );
    const { result } = renderHook(() => useCampaigns({ page: 1 }), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(result.current.data?.data[0].title).toBe("Soldes d'été");
    expect(result.current.data?.meta.counts.sent).toBe(1);
  });

  it("useCampaigns : erreur API", async () => {
    server.use(
      http.get(proxyUrl("admin/campaigns"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Oups"), { status: 500 }),
      ),
    );
    const { result } = renderHook(() => useCampaigns({}), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isError).toBe(true));
  });

  it("useTemplates : transmet les filtres", async () => {
    let url: URL | null = null;
    server.use(
      http.get(proxyUrl("admin/notification-templates"), ({ request }) => {
        url = new URL(request.url);
        return HttpResponse.json({ data: [template()], meta: META });
      }),
    );
    const { result } = renderHook(() => useTemplates({ channel: "sms", page: 2 }), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(url!.searchParams.get("channel")).toBe("sms");
    expect(url!.searchParams.get("page")).toBe("2");
  });
});

describe("useCreateCampaign", () => {
  const payload = {
    title: "T",
    body: "B",
    audience: "all" as const,
    language: "all" as const,
    scheduled_at: null,
  };

  it("sans date : crée puis envoie la campagne", async () => {
    const calls: string[] = [];
    let created: unknown = null;
    server.use(
      http.post(proxyUrl("admin/campaigns"), async ({ request }) => {
        calls.push("create");
        created = await request.json();
        return HttpResponse.json(campaign({ id: 7, status: "draft" }), { status: 201 });
      }),
      http.post(proxyUrl("admin/campaigns/7/send"), () => {
        calls.push("send");
        return HttpResponse.json(campaign({ id: 7, status: "sent", recipients_count: 42 }));
      }),
    );
    const { result } = renderHook(() => useCreateCampaign(), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    let sent;
    await act(async () => {
      sent = await result.current.mutateAsync(payload);
    });
    expect(calls).toEqual(["create", "send"]);
    expect(created).toEqual(payload);
    expect(sent).toMatchObject({ status: "sent", recipients_count: 42 });
  });

  it("avec date : crée seulement (programmée)", async () => {
    const calls: string[] = [];
    server.use(
      http.post(proxyUrl("admin/campaigns"), () => {
        calls.push("create");
        return HttpResponse.json(campaign({ id: 8, status: "scheduled" }), { status: 201 });
      }),
      http.post(proxyUrl("admin/campaigns/8/send"), () => {
        calls.push("send");
        return HttpResponse.json(campaign());
      }),
    );
    const { result } = renderHook(() => useCreateCampaign(), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await act(async () => {
      await result.current.mutateAsync({ ...payload, scheduled_at: "2030-01-01T10:00:00Z" });
    });
    expect(calls).toEqual(["create"]);
  });

  it("erreur 400 à la création : rejet, pas d'envoi, cache invalidé", async () => {
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(campaignKeys.list({}), { data: [] });
    let sendCalled = false;
    server.use(
      http.post(proxyUrl("admin/campaigns"), () =>
        HttpResponse.json(apiError("VALIDATION_ERROR", "Invalide", { title: ["Trop long."] }), {
          status: 400,
        }),
      ),
      http.post(proxyUrl("admin/campaigns/:id/send"), () => {
        sendCalled = true;
        return HttpResponse.json(campaign());
      }),
    );
    const { result } = renderHook(() => useCreateCampaign(), {
      wrapper: wrapperFor(queryClient),
    });
    await act(async () => {
      await expect(result.current.mutateAsync(payload)).rejects.toMatchObject({ status: 400 });
    });
    expect(sendCalled).toBe(false);
    expect(queryClient.getQueryState(campaignKeys.list({}))?.isInvalidated).toBe(true);
  });

  it("l'envoi échoue après la création : rejet et cache invalidé", async () => {
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(campaignKeys.list({}), { data: [] });
    server.use(
      http.post(proxyUrl("admin/campaigns"), () =>
        HttpResponse.json(campaign({ id: 9, status: "draft" }), { status: 201 }),
      ),
      http.post(proxyUrl("admin/campaigns/9/send"), () =>
        HttpResponse.json(apiError("CAMPAIGN_NOT_EDITABLE", "Déjà envoyée"), { status: 409 }),
      ),
    );
    const { result } = renderHook(() => useCreateCampaign(), {
      wrapper: wrapperFor(queryClient),
    });
    await act(async () => {
      await expect(result.current.mutateAsync(payload)).rejects.toMatchObject({ status: 409 });
    });
    expect(queryClient.getQueryState(campaignKeys.list({}))?.isInvalidated).toBe(true);
  });
});

describe("useCampaignAction", () => {
  it("cancel : POST puis invalidation de la liste", async () => {
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(campaignKeys.list({}), { data: [] });
    server.use(
      http.post(proxyUrl("admin/campaigns/4/cancel"), () =>
        HttpResponse.json(campaign({ id: 4, status: "cancelled" })),
      ),
    );
    const { result } = renderHook(() => useCampaignAction(), { wrapper: wrapperFor(queryClient) });
    await act(async () => {
      await result.current.mutateAsync({ id: 4, action: "cancel" });
    });
    expect(queryClient.getQueryState(campaignKeys.list({}))?.isInvalidated).toBe(true);
  });

  it("send : erreur 409 propagée", async () => {
    server.use(
      http.post(proxyUrl("admin/campaigns/4/send"), () =>
        HttpResponse.json(apiError("CAMPAIGN_NOT_EDITABLE", "Déjà envoyée"), { status: 409 }),
      ),
    );
    const { result } = renderHook(() => useCampaignAction(), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await act(async () => {
      await expect(result.current.mutateAsync({ id: 4, action: "send" })).rejects.toMatchObject({
        code: "CAMPAIGN_NOT_EDITABLE",
      });
    });
  });
});

describe("useSaveTemplate / useDeleteTemplate", () => {
  it("sans id : POST (création) et invalidation", async () => {
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(templateKeys.list({}), { data: [] });
    let body: unknown = null;
    server.use(
      http.post(proxyUrl("admin/notification-templates"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(template({ id: 5 }), { status: 201 });
      }),
    );
    const { result } = renderHook(() => useSaveTemplate(), { wrapper: wrapperFor(queryClient) });
    await act(async () => {
      await result.current.mutateAsync({ values: { trigger: "shipped", message_fr: "x" } });
    });
    expect(body).toEqual({ trigger: "shipped", message_fr: "x" });
    expect(queryClient.getQueryState(templateKeys.list({}))?.isInvalidated).toBe(true);
  });

  it("avec id : PATCH", async () => {
    let body: unknown = null;
    server.use(
      http.patch(proxyUrl("admin/notification-templates/3"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(template({ id: 3, is_active: false }));
      }),
    );
    const { result } = renderHook(() => useSaveTemplate(), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await act(async () => {
      await result.current.mutateAsync({ id: 3, values: { is_active: false } });
    });
    expect(body).toEqual({ is_active: false });
  });

  it("409 TEMPLATE_EXISTS propagé", async () => {
    server.use(
      http.post(proxyUrl("admin/notification-templates"), () =>
        HttpResponse.json(apiError("TEMPLATE_EXISTS", "Un modèle existe déjà."), { status: 409 }),
      ),
    );
    const { result } = renderHook(() => useSaveTemplate(), {
      wrapper: wrapperFor(createTestQueryClient()),
    });
    await act(async () => {
      await expect(result.current.mutateAsync({ values: {} })).rejects.toMatchObject({
        status: 409,
        code: "TEMPLATE_EXISTS",
      });
    });
  });

  it("delete : DELETE puis invalidation", async () => {
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(templateKeys.list({}), { data: [] });
    let deleted = false;
    server.use(
      http.delete(proxyUrl("admin/notification-templates/6"), () => {
        deleted = true;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    const { result } = renderHook(() => useDeleteTemplate(), { wrapper: wrapperFor(queryClient) });
    await act(async () => {
      await result.current.mutateAsync(6);
    });
    expect(deleted).toBe(true);
    expect(queryClient.getQueryState(templateKeys.list({}))?.isInvalidated).toBe(true);
  });
});
