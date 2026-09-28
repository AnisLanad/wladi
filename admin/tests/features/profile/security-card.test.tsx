import { fireEvent, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { SecurityCard } from "@/features/profile/components/security-card";
import type { DeviceSession } from "@/features/profile/types";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";

const CURRENT: DeviceSession = {
  id: "session-1",
  user_agent: "Mozilla/5.0 Chrome/120.0",
  ip_address: "41.111.0.1",
  created_at: "2026-01-01T00:00:00Z",
  last_seen_at: "2026-01-01T00:00:00Z",
  is_current: true,
};

const OTHER: DeviceSession = {
  id: "session-2",
  user_agent: "Dart/3.0",
  ip_address: "41.111.0.2",
  created_at: "2026-01-01T00:00:00Z",
  last_seen_at: "2026-01-01T00:00:00Z",
  is_current: false,
};

function mockSessions(sessions: DeviceSession[]) {
  server.use(
    http.get(proxyUrl("admin/sessions"), () =>
      HttpResponse.json({ data: sessions, meta: { page: 1, limit: 10, total: sessions.length } }),
    ),
  );
}

describe("SecurityCard", () => {
  it("affiche « Actuelle » pour la session courante et « Révoquer » pour les autres", async () => {
    mockSessions([CURRENT, OTHER]);
    renderWithProviders(<SecurityCard />);

    expect(await screen.findByText("Actuelle")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Révoquer" })).toBeInTheDocument();
  });

  it("le switch 2FA est désactivé", async () => {
    mockSessions([CURRENT]);
    renderWithProviders(<SecurityCard />);

    await screen.findByText("Actuelle");
    expect(screen.getByRole("switch", { name: "Double authentification (2FA)" })).toBeDisabled();
  });

  it("révoque une session via ConfirmDialog puis rafraîchit la liste", async () => {
    mockSessions([CURRENT, OTHER]);
    let deleted = false;
    server.use(
      http.delete(proxyUrl(`admin/sessions/${OTHER.id}`), () => {
        deleted = true;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    renderWithProviders(
      <>
        <SecurityCard />
        <Toaster />
      </>,
    );

    await screen.findByText("Actuelle");
    fireEvent.click(screen.getByRole("button", { name: "Révoquer" }));

    expect(await screen.findByText("Révoquer cette session ?")).toBeInTheDocument();
    fireEvent.click(screen.getAllByRole("button", { name: "Révoquer" }).at(-1)!);

    await waitFor(() => expect(deleted).toBe(true));
    await waitFor(() => expect(screen.getByText("Session révoquée.")).toBeInTheDocument());
  });

  it("affiche une erreur si la révocation échoue", async () => {
    mockSessions([CURRENT, OTHER]);
    server.use(
      http.delete(proxyUrl(`admin/sessions/${OTHER.id}`), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
    );
    renderWithProviders(
      <>
        <SecurityCard />
        <Toaster />
      </>,
    );

    await screen.findByText("Actuelle");
    fireEvent.click(screen.getByRole("button", { name: "Révoquer" }));
    fireEvent.click(screen.getAllByRole("button", { name: "Révoquer" }).at(-1)!);

    expect(await screen.findByText("Erreur.")).toBeInTheDocument();
  });
});
