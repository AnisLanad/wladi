import { screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { ActivityLog } from "@/features/activity/components/activity-log";
import type { AuditLogEntry } from "@/features/activity/types";

import { navigationState } from "../setup";
import { proxyUrl, server } from "../msw/server";
import { renderWithProviders } from "../utils";

function entry(overrides: Partial<AuditLogEntry> = {}): AuditLogEntry {
  return {
    id: 1,
    actor: "1",
    actor_email: "admin@lajouzi.dev",
    action: "settings.update",
    target_type: "StoreSettings",
    target_id: "1",
    target_label: "Paramètres généraux",
    changes: { store_name: "Lajouzi Store" },
    ip_address: "41.111.0.1",
    created_at: "2026-09-28T10:00:00Z",
    ...overrides,
  };
}

function mockLogs(items: AuditLogEntry[], total = items.length) {
  server.use(
    http.get(proxyUrl("admin/audit-logs"), () =>
      HttpResponse.json({ data: items, meta: { page: 1, limit: 10, total } }),
    ),
  );
}

describe("ActivityLog", () => {
  it("affiche les colonnes du journal", async () => {
    mockLogs([entry()]);
    renderWithProviders(<ActivityLog />);

    expect(await screen.findByText("Date")).toBeInTheDocument();
    expect(screen.getByText("Administrateur")).toBeInTheDocument();
    expect(screen.getByText("Action")).toBeInTheDocument();
    expect(screen.getByText("Cible")).toBeInTheDocument();
    expect(screen.getByText("Champs modifiés")).toBeInTheDocument();
    expect(screen.getByText("IP")).toBeInTheDocument();
  });

  it("traduit une action connue en libellé lisible", async () => {
    mockLogs([entry({ action: "settings.update" })]);
    renderWithProviders(<ActivityLog />);

    expect(await screen.findByText("Paramètres modifiés")).toBeInTheDocument();
  });

  it("affiche une action inconnue brute", async () => {
    mockLogs([entry({ action: "catalog.product_created" })]);
    renderWithProviders(<ActivityLog />);

    expect(await screen.findByText("catalog.product_created")).toBeInTheDocument();
  });

  it("transmet ?q= et ?sort= depuis l'état de navigation à l'API", async () => {
    navigationState.searchParams = new URLSearchParams("q=amine&sort=action");
    let receivedUrl: URL | null = null;
    server.use(
      http.get(proxyUrl("admin/audit-logs"), ({ request }) => {
        receivedUrl = new URL(request.url);
        return HttpResponse.json({ data: [entry()], meta: { page: 1, limit: 10, total: 1 } });
      }),
    );
    renderWithProviders(<ActivityLog />);

    await waitFor(() => expect(receivedUrl).not.toBeNull());
    expect(receivedUrl!.searchParams.get("q")).toBe("amine");
    expect(receivedUrl!.searchParams.get("sort")).toBe("action");
  });

  it("affiche un état vide quand il n'y a aucune entrée", async () => {
    mockLogs([]);
    renderWithProviders(<ActivityLog />);

    expect(await screen.findByText("Aucune action enregistrée.")).toBeInTheDocument();
  });
});
