import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("server-only", () => ({}));

function makeJwt(exp: number): string {
  const header = Buffer.from(JSON.stringify({ alg: "none" })).toString("base64url");
  const payload = Buffer.from(JSON.stringify({ exp })).toString("base64url");
  return `${header}.${payload}.signature`;
}

describe("secondsUntilExpiry", () => {
  it("calcule les secondes restantes à partir du claim exp", async () => {
    const { secondsUntilExpiry } = await import("@/lib/server/session");
    const exp = Math.floor(Date.now() / 1000) + 120;
    expect(secondsUntilExpiry(makeJwt(exp))).toBeGreaterThan(100);
    expect(secondsUntilExpiry(makeJwt(exp))).toBeLessThanOrEqual(120);
  });

  it("retourne 0 pour un jeton illisible", async () => {
    const { secondsUntilExpiry } = await import("@/lib/server/session");
    expect(secondsUntilExpiry("pas-un-jwt")).toBe(0);
  });

  it("ne descend jamais sous 0 pour un jeton déjà expiré", async () => {
    const { secondsUntilExpiry } = await import("@/lib/server/session");
    expect(secondsUntilExpiry(makeJwt(Math.floor(Date.now() / 1000) - 100))).toBe(0);
  });
});

describe("refreshTokens", () => {
  beforeEach(() => {
    vi.stubGlobal(
      "fetch",
      vi.fn(async () => ({
        ok: true,
        json: async () => ({ access: "new-access", refresh: "new-refresh" }),
      })),
    );
  });

  afterEach(() => {
    vi.unstubAllGlobals();
    vi.resetModules();
  });

  it("dédoublonne deux appels simultanés pour le même refresh token (un seul fetch)", async () => {
    const { refreshTokens } = await import("@/lib/server/session");

    const [first, second] = await Promise.all([
      refreshTokens("token-abc"),
      refreshTokens("token-abc"),
    ]);

    expect(fetch).toHaveBeenCalledTimes(1);
    expect(first).toEqual({ access: "new-access", refresh: "new-refresh" });
    expect(second).toEqual({ access: "new-access", refresh: "new-refresh" });
  });

  it("retourne null si l'API répond en échec", async () => {
    vi.stubGlobal("fetch", vi.fn(async () => ({ ok: false, json: async () => ({}) })));
    const { refreshTokens } = await import("@/lib/server/session");

    await expect(refreshTokens("token-fail")).resolves.toBeNull();
  });

  it("forgetRefresh oublie le cache pour un jeton donné", async () => {
    const { forgetRefresh, refreshTokens } = await import("@/lib/server/session");

    await refreshTokens("token-xyz");
    expect(fetch).toHaveBeenCalledTimes(1);

    forgetRefresh("token-xyz");
    await refreshTokens("token-xyz");
    expect(fetch).toHaveBeenCalledTimes(2);
  });
});
