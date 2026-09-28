import { NextRequest } from "next/server";
import { describe, expect, it } from "vitest";

import { middleware } from "@/middleware";

function requestTo(path: string, { withSession = false }: { withSession?: boolean } = {}) {
  const request = new NextRequest(`http://localhost:3001${path}`);
  if (withSession) request.cookies.set("lj_admin_refresh", "refresh-token");
  return request;
}

describe("middleware", () => {
  it("redirige vers /login?next=... sans cookie de session", () => {
    const response = middleware(requestTo("/settings/general"));

    expect(response.status).toBe(307);
    const location = new URL(response.headers.get("location")!);
    expect(location.pathname).toBe("/login");
    expect(location.searchParams.get("next")).toBe("/settings/general");
  });

  it("/login avec une session existante redirige vers /dashboard", () => {
    const response = middleware(requestTo("/login", { withSession: true }));

    expect(response.status).toBe(307);
    const location = new URL(response.headers.get("location")!);
    expect(location.pathname).toBe("/dashboard");
  });

  it("laisse passer une page protégée avec une session", () => {
    const response = middleware(requestTo("/settings/general", { withSession: true }));

    expect(response.status).toBe(200);
  });

  it("laisse passer /login sans session", () => {
    const response = middleware(requestTo("/login"));

    expect(response.status).toBe(200);
  });
});
