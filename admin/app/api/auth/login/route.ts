import { NextResponse } from "next/server";

import { API_BASE_URL, clientHeaders, setSessionCookies, type Tokens } from "@/lib/server/session";

/** POST /api/auth/login — connexion admin ; les jetons partent en cookies httpOnly. */
export async function POST(request: Request) {
  const body = await request.text();
  let upstream: Response;
  try {
    upstream = await fetch(`${API_BASE_URL}/api/admin/auth/login`, {
      method: "POST",
      headers: { "content-type": "application/json", ...clientHeaders(request) },
      body,
      cache: "no-store",
    });
  } catch {
    return NextResponse.json(
      { error: { code: "NETWORK_ERROR", message: "API injoignable." } },
      { status: 502 },
    );
  }

  const data = await upstream.json().catch(() => null);
  if (!upstream.ok) {
    return NextResponse.json(data, { status: upstream.status });
  }
  const { access, refresh, user } = data as Tokens & { user: unknown };
  const response = NextResponse.json({ user });
  setSessionCookies(response, { access, refresh });
  return response;
}
