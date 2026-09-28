import { NextRequest } from "next/server";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("server-only", () => ({}));

const cookieStore = new Map<string, string>();

vi.mock("next/headers", () => ({
  cookies: async () => ({
    get: (name: string) => (cookieStore.has(name) ? { value: cookieStore.get(name)! } : undefined),
  }),
}));

function setCookies({ access, refresh }: { access?: string; refresh?: string }) {
  cookieStore.clear();
  if (access) cookieStore.set("lj_admin_access", access);
  if (refresh) cookieStore.set("lj_admin_refresh", refresh);
}

function makeRequest(path: string, init?: ConstructorParameters<typeof NextRequest>[1]) {
  return new NextRequest(`http://localhost:3000/api/proxy/${path}`, init);
}

describe("route handler /api/proxy/[...path]", () => {
  beforeEach(() => {
    cookieStore.clear();
    vi.resetModules();
  });

  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it("401 sans aucun cookie", async () => {
    const { GET } = await import("@/app/api/proxy/[...path]/route");

    const response = await GET(makeRequest("admin/profile"), {
      params: Promise.resolve({ path: ["admin", "profile"] }),
    });

    expect(response.status).toBe(401);
  });

  it("404 pour un chemin hors du préfixe admin/", async () => {
    const { GET } = await import("@/app/api/proxy/[...path]/route");
    setCookies({ access: "abc" });

    const response = await GET(makeRequest("auth/me"), {
      params: Promise.resolve({ path: ["auth", "me"] }),
    });

    expect(response.status).toBe(404);
  });

  it("ajoute le Bearer à partir du cookie d'accès", async () => {
    setCookies({ access: "access-123" });
    let receivedAuth: string | null = null;
    vi.stubGlobal(
      "fetch",
      vi.fn(async (_url: string, options: RequestInit) => {
        receivedAuth = (options.headers as Record<string, string>).authorization;
        return new Response(JSON.stringify({ ok: true }), {
          status: 200,
          headers: { "content-type": "application/json" },
        });
      }),
    );
    const { GET } = await import("@/app/api/proxy/[...path]/route");

    const response = await GET(makeRequest("admin/profile"), {
      params: Promise.resolve({ path: ["admin", "profile"] }),
    });

    expect(response.status).toBe(200);
    expect(receivedAuth).toBe("Bearer access-123");
  });

  it("rafraîchit si l'access est absent et pose les cookies", async () => {
    setCookies({ refresh: "refresh-abc" });
    const fetchMock = vi.fn(async (url: string) => {
      if (url.includes("/api/auth/refresh")) {
        return new Response(JSON.stringify({ access: "new-access", refresh: "new-refresh" }), {
          status: 200,
        });
      }
      return new Response(JSON.stringify({ ok: true }), {
        status: 200,
        headers: { "content-type": "application/json" },
      });
    });
    vi.stubGlobal("fetch", fetchMock);
    const { GET } = await import("@/app/api/proxy/[...path]/route");

    const response = await GET(makeRequest("admin/profile"), {
      params: Promise.resolve({ path: ["admin", "profile"] }),
    });

    expect(response.status).toBe(200);
    expect(response.cookies.get("lj_admin_access")?.value).toBe("new-access");
    expect(response.cookies.get("lj_admin_refresh")?.value).toBe("new-refresh");
  });

  it("rafraîchit puis rejoue une fois quand l'upstream répond 401", async () => {
    setCookies({ access: "expired-access", refresh: "refresh-def" });
    let profileCalls = 0;
    const fetchMock = vi.fn(async (url: string) => {
      if (url.includes("/api/auth/refresh")) {
        return new Response(JSON.stringify({ access: "fresh-access", refresh: "fresh-refresh" }), {
          status: 200,
        });
      }
      profileCalls += 1;
      if (profileCalls === 1) return new Response(JSON.stringify({}), { status: 401 });
      return new Response(JSON.stringify({ ok: true }), {
        status: 200,
        headers: { "content-type": "application/json" },
      });
    });
    vi.stubGlobal("fetch", fetchMock);
    const { GET } = await import("@/app/api/proxy/[...path]/route");

    const response = await GET(makeRequest("admin/profile"), {
      params: Promise.resolve({ path: ["admin", "profile"] }),
    });

    expect(response.status).toBe(200);
    expect(profileCalls).toBe(2);
    expect(response.cookies.get("lj_admin_access")?.value).toBe("fresh-access");
  });

  it("refresh échoué -> 401 et cookies effacés", async () => {
    setCookies({ access: "expired-access", refresh: "refresh-dead" });
    const fetchMock = vi.fn(async (url: string) => {
      if (url.includes("/api/auth/refresh")) return new Response(JSON.stringify({}), { status: 401 });
      return new Response(JSON.stringify({}), { status: 401 });
    });
    vi.stubGlobal("fetch", fetchMock);
    const { GET } = await import("@/app/api/proxy/[...path]/route");

    const response = await GET(makeRequest("admin/profile"), {
      params: Promise.resolve({ path: ["admin", "profile"] }),
    });

    expect(response.status).toBe(401);
    expect(response.cookies.get("lj_admin_access")?.value).toBe("");
    expect(response.cookies.get("lj_admin_refresh")?.value).toBe("");
  });
});
