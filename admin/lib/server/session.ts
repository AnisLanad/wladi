import "server-only";

import type { NextResponse } from "next/server";

/**
 * Jetons JWT de l'admin, stockés en cookies httpOnly (jamais exposés au JS
 * du navigateur). Seuls les route handlers `/api/auth/*` et `/api/proxy/*`
 * les lisent et les transmettent à l'API Django.
 */
export const ACCESS_COOKIE = "lj_admin_access";
export const REFRESH_COOKIE = "lj_admin_refresh";

export const API_BASE_URL = (
  process.env.NEXT_PUBLIC_API_BASE_URL ?? "http://localhost:3000"
).replace(/\/$/, "");

export type Tokens = { access: string; refresh: string };

/** Secondes restantes avant l'expiration d'un JWT (lecture du claim `exp`, sans vérification). */
export function secondsUntilExpiry(token: string): number {
  try {
    const payload = JSON.parse(Buffer.from(token.split(".")[1] ?? "", "base64url").toString());
    return Math.max(0, Math.floor(Number(payload.exp) - Date.now() / 1000));
  } catch {
    return 0;
  }
}

const cookieOptions = {
  httpOnly: true,
  sameSite: "lax" as const,
  secure: process.env.NODE_ENV === "production",
  path: "/",
};

export function setSessionCookies(response: NextResponse, tokens: Tokens) {
  // L'access expire 30 s avant le JWT : le proxy rafraîchit avant un 401.
  response.cookies.set(ACCESS_COOKIE, tokens.access, {
    ...cookieOptions,
    maxAge: Math.max(0, secondsUntilExpiry(tokens.access) - 30),
  });
  response.cookies.set(REFRESH_COOKIE, tokens.refresh, {
    ...cookieOptions,
    maxAge: secondsUntilExpiry(tokens.refresh),
  });
}

export function clearSessionCookies(response: NextResponse) {
  response.cookies.set(ACCESS_COOKIE, "", { ...cookieOptions, maxAge: 0 });
  response.cookies.set(REFRESH_COOKIE, "", { ...cookieOptions, maxAge: 0 });
}

/** En-têtes transmis à l'API pour identifier l'appareil (sessions actives). */
export function clientHeaders(request: Request): Record<string, string> {
  const headers: Record<string, string> = {};
  const userAgent = request.headers.get("user-agent");
  const forwardedFor = request.headers.get("x-forwarded-for");
  if (userAgent) headers["user-agent"] = userAgent;
  if (forwardedFor) headers["x-forwarded-for"] = forwardedFor;
  return headers;
}

// Rotation des refresh tokens : l'API blackliste l'ancien jeton. Plusieurs
// requêtes parallèles doivent donc partager le même rafraîchissement, et une
// requête arrivée juste après doit réutiliser son résultat (fenêtre courte).
const REFRESH_REUSE_MS = 10_000;
type CacheEntry = { promise: Promise<Tokens | null>; result?: Tokens | null };
// Sur globalThis : chaque route handler a sa propre instance de ce module.
const globalCache = globalThis as typeof globalThis & { __ljRefreshes?: Map<string, CacheEntry> };
const recentRefreshes = (globalCache.__ljRefreshes ??= new Map<string, CacheEntry>());

async function requestRefresh(refresh: string): Promise<Tokens | null> {
  try {
    const response = await fetch(`${API_BASE_URL}/api/auth/refresh`, {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ refresh }),
      cache: "no-store",
    });
    if (!response.ok) return null;
    const data = (await response.json()) as Tokens;
    return data.access && data.refresh ? data : null;
  } catch {
    return null;
  }
}

export function refreshTokens(refresh: string): Promise<Tokens | null> {
  const cached = recentRefreshes.get(refresh);
  if (cached) return cached.promise;
  const entry: CacheEntry = { promise: requestRefresh(refresh) };
  entry.promise.then((result) => (entry.result = result));
  recentRefreshes.set(refresh, entry);
  setTimeout(() => recentRefreshes.delete(refresh), REFRESH_REUSE_MS);
  return entry.promise;
}

/** Au logout : oublie les rafraîchissements liés à ce jeton (avant ou après rotation). */
export function forgetRefresh(refresh: string) {
  for (const [key, entry] of recentRefreshes) {
    if (key === refresh || entry.result?.refresh === refresh) recentRefreshes.delete(key);
  }
}
