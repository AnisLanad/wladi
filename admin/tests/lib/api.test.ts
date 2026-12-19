import { http, HttpResponse } from "msw";
import { afterEach, describe, expect, it, vi } from "vitest";

import { ApiError, api, buildUrl, request, setUnauthenticatedHandler, toFormData } from "@/lib/api";

import { apiError, proxyUrl, server } from "../msw/server";

describe("buildUrl", () => {
  it("prefixe /api/proxy/ et retire les slashs initiaux", () => {
    expect(buildUrl("admin/profile")).toBe("/api/proxy/admin/profile");
    expect(buildUrl("/admin/profile")).toBe("/api/proxy/admin/profile");
  });

  it("ignore les paramètres vides, undefined ou null", () => {
    expect(buildUrl("admin/audit-logs", { q: "", page: 2, action: undefined, sort: null })).toBe(
      "/api/proxy/admin/audit-logs?page=2",
    );
  });

  it("sans params retourne l'url nue", () => {
    expect(buildUrl("admin/profile")).toBe("/api/proxy/admin/profile");
  });
});

describe("request / api", () => {
  afterEach(() => setUnauthenticatedHandler(() => {}));

  it("retourne le JSON en cas de succès", async () => {
    server.use(http.get(proxyUrl("admin/profile"), () => HttpResponse.json({ email: "a@b.c" })));

    await expect(api.get<{ email: string }>("admin/profile")).resolves.toEqual({
      email: "a@b.c",
    });
  });

  it("204 retourne undefined", async () => {
    server.use(
      http.delete(proxyUrl("admin/sessions/1"), () => new HttpResponse(null, { status: 204 })),
    );

    await expect(api.delete("admin/sessions/1")).resolves.toBeUndefined();
  });

  it("erreur API -> ApiError(status, code, message, details)", async () => {
    server.use(
      http.patch(proxyUrl("admin/settings/general"), () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", { timezone: ["Fuseau horaire inconnu."] }),
          {
            status: 400,
          },
        ),
      ),
    );

    const error = await api.patch("admin/settings/general", {}).catch((e) => e);
    expect(error).toBeInstanceOf(ApiError);
    expect(error).toMatchObject({
      status: 400,
      code: "VALIDATION_ERROR",
      message: "Invalide.",
      details: { timezone: ["Fuseau horaire inconnu."] },
    });
  });

  it("erreur réseau -> NETWORK_ERROR", async () => {
    server.use(http.get(proxyUrl("admin/profile"), () => HttpResponse.error()));

    const error = await api.get("admin/profile").catch((e) => e);
    expect(error).toBeInstanceOf(ApiError);
    expect((error as ApiError).code).toBe("NETWORK_ERROR");
  });

  it("401 appelle le handler configuré via setUnauthenticatedHandler", async () => {
    server.use(
      http.get(proxyUrl("admin/profile"), () =>
        HttpResponse.json(apiError("UNAUTHENTICATED", "Session expirée."), { status: 401 }),
      ),
    );
    const handler = vi.fn();
    setUnauthenticatedHandler(handler);

    await expect(api.get("admin/profile")).rejects.toBeInstanceOf(ApiError);
    expect(handler).toHaveBeenCalledTimes(1);
  });

  it("envoie un FormData sans content-type JSON", async () => {
    let receivedContentType: string | null = null;
    server.use(
      http.patch(proxyUrl("admin/settings/general"), async ({ request: req }) => {
        receivedContentType = req.headers.get("content-type");
        return HttpResponse.json({ ok: true });
      }),
    );

    await request("PATCH", "admin/settings/general", { body: toFormData({ store_name: "Ecom" }) });

    expect(receivedContentType).not.toBeNull();
    expect(receivedContentType).toContain("multipart/form-data");
  });
});

describe("toFormData", () => {
  it("envoie null comme chaîne vide (effacement)", () => {
    const form = toFormData({ logo: null, store_name: "Ecom" });
    expect(form.get("logo")).toBe("");
    expect(form.get("store_name")).toBe("Ecom");
  });

  it("ignore les valeurs undefined", () => {
    const form = toFormData({ contact_phone: undefined, store_name: "Ecom" });
    expect(form.has("contact_phone")).toBe(false);
  });

  it("ajoute un Blob/File tel quel", () => {
    const file = new File(["x"], "logo.png", { type: "image/png" });
    const form = toFormData({ logo: file });
    expect(form.get("logo")).toBe(file);
  });
});
