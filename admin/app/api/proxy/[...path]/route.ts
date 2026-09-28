import { cookies } from "next/headers";
import { NextResponse, type NextRequest } from "next/server";

import {
  ACCESS_COOKIE,
  API_BASE_URL,
  REFRESH_COOKIE,
  clearSessionCookies,
  clientHeaders,
  refreshTokens,
  setSessionCookies,
  type Tokens,
} from "@/lib/server/session";

/**
 * Proxy authentifié vers l'API Django : `/api/proxy/admin/<...>` -> `/api/admin/<...>`.
 *
 * Ajoute le Bearer lu dans le cookie httpOnly, rafraîchit les jetons quand
 * l'access a expiré (ou sur 401) et rejoue la requête une fois.
 */
const ALLOWED_PREFIXES = ["admin/"];
const FORWARDED_RESPONSE_HEADERS = ["content-type", "content-disposition", "cache-control"];

type Context = { params: Promise<{ path: string[] }> };

function unauthenticated() {
  const response = NextResponse.json(
    { error: { code: "UNAUTHENTICATED", message: "Session expirée. Reconnectez-vous." } },
    { status: 401 },
  );
  clearSessionCookies(response);
  return response;
}

async function handle(request: NextRequest, { params }: Context) {
  const path = (await params).path.map(encodeURIComponent).join("/");
  if (!ALLOWED_PREFIXES.some((prefix) => path.startsWith(prefix))) {
    return NextResponse.json(
      { error: { code: "NOT_FOUND", message: "Ressource introuvable." } },
      { status: 404 },
    );
  }

  const store = await cookies();
  let access = store.get(ACCESS_COOKIE)?.value;
  const refresh = store.get(REFRESH_COOKIE)?.value;
  if (!access && !refresh) return unauthenticated();

  let refreshed: Tokens | null = null;
  if (!access && refresh) {
    refreshed = await refreshTokens(refresh);
    if (!refreshed) return unauthenticated();
    access = refreshed.access;
  }

  const url = `${API_BASE_URL}/api/${path}${request.nextUrl.search}`;
  const body = ["GET", "HEAD"].includes(request.method) ? undefined : await request.arrayBuffer();
  const send = (token: string) => {
    const headers: Record<string, string> = {
      ...clientHeaders(request),
      authorization: `Bearer ${token}`,
      accept: request.headers.get("accept") ?? "application/json",
    };
    const contentType = request.headers.get("content-type");
    if (contentType) headers["content-type"] = contentType;
    return fetch(url, { method: request.method, headers, body, cache: "no-store" });
  };

  let upstream: Response;
  try {
    upstream = await send(access!);
    if (upstream.status === 401 && refresh && !refreshed) {
      refreshed = await refreshTokens(refresh);
      if (!refreshed) return unauthenticated();
      upstream = await send(refreshed.access);
    }
  } catch {
    return NextResponse.json(
      { error: { code: "NETWORK_ERROR", message: "API injoignable." } },
      { status: 502 },
    );
  }

  const headers = new Headers();
  for (const name of FORWARDED_RESPONSE_HEADERS) {
    const value = upstream.headers.get(name);
    if (value) headers.set(name, value);
  }
  const response = new NextResponse(upstream.status === 204 ? null : upstream.body, {
    status: upstream.status,
    headers,
  });
  if (refreshed) setSessionCookies(response, refreshed);
  return response;
}

export { handle as GET, handle as POST, handle as PATCH, handle as PUT, handle as DELETE };
