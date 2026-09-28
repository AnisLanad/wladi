import { cookies } from "next/headers";
import { NextResponse } from "next/server";

import {
  API_BASE_URL,
  REFRESH_COOKIE,
  clearSessionCookies,
  forgetRefresh,
} from "@/lib/server/session";

/** POST /api/auth/logout — révoque le refresh token côté API et efface les cookies. */
export async function POST() {
  const refresh = (await cookies()).get(REFRESH_COOKIE)?.value;
  if (refresh) {
    forgetRefresh(refresh);
    await fetch(`${API_BASE_URL}/api/auth/logout`, {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ refresh }),
      cache: "no-store",
    }).catch(() => undefined);
  }
  const response = new NextResponse(null, { status: 204 });
  clearSessionCookies(response);
  return response;
}
