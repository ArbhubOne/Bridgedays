import { type NextRequest, NextResponse } from "next/server";
import { updateSession } from "@/lib/supabase/middleware";

/**
 * Middleware (Next.js 15 — Edge Runtime).
 *
 * Macht zwei Dinge in dieser Reihenfolge:
 * 1. HTTP Basic Auth während Mock-Phase (entfernen sobald Impressum/Datenschutz live)
 * 2. Supabase Auth-Cookies refreshen
 */
export async function middleware(request: NextRequest) {
  // ───── 1. Basic Auth Gate (Mock-Phase) ─────
  // Hardcoded weil @cloudflare/next-on-pages ENV-Vars nicht
  // an Edge-Middleware durchreicht. Wird entfernt sobald
  // Impressum/Datenschutz live sind und Site öffentlich werden darf.
  const BASIC_AUTH_USER = "Daniel";
  const BASIC_AUTH_PASS = "EinManneinWort";

  const authHeader = request.headers.get("authorization");
  const expected = "Basic " + btoa(`${BASIC_AUTH_USER}:${BASIC_AUTH_PASS}`);

  if (authHeader !== expected) {
    return new NextResponse("Authentication required", {
      status: 401,
      headers: {
        "WWW-Authenticate": 'Basic realm="Bridgedays Preview"',
        "Content-Type": "text/plain; charset=utf-8",
      },
    });
  }

  // ───── 2. Supabase Session refresh ─────
  return await updateSession(request);
}

export const config = {
  matcher: [
    "/((?!_next/static|_next/image|favicon.ico|.*\\.(?:svg|png|jpg|jpeg|webp)$).*)",
  ],
};
