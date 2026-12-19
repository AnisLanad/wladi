import { fireEvent, renderHook, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { ActivityLog } from "@/features/activity/components/activity-log";
import { activityKeys, useAuditLogFilters } from "@/features/activity/hooks";
import type { AuditLogFilters } from "@/features/activity/types";

import { navigationState, routerMock } from "../setup";
import { apiError, proxyUrl, server } from "../msw/server";
import { createTestQueryClient, Providers, renderWithProviders } from "../utils";

const FILTERS: AuditLogFilters = {
  actions: ["customer.deactivate", "order.cancel", "order.status_shipped", "settings.update"],
  domains: ["customer", "order", "settings"],
  actors: [
    { id: "1", email: "admin@demo.app" },
    { id: "2", email: "second@demo.app" },
  ],
};

function mockApi() {
  const logRequests: URL[] = [];
  server.use(
    http.get(proxyUrl("admin/audit-logs/filters"), () => HttpResponse.json(FILTERS)),
    http.get(proxyUrl("admin/audit-logs"), ({ request }) => {
      logRequests.push(new URL(request.url));
      return HttpResponse.json({ data: [], meta: { page: 1, limit: 10, total: 0 } });
    }),
  );
  return logRequests;
}

async function openFilters() {
  fireEvent.click(await screen.findByRole("button", { name: /Filtrer/ }));
  return screen.findByRole("dialog");
}

async function choose(dialog: HTMLElement, label: string, option: string) {
  fireEvent.click(within(dialog).getByRole("combobox", { name: label }));
  fireEvent.click(await screen.findByRole("option", { name: option }));
}

describe("ActivityLog — filtres du Module 13", () => {
  it("les filtres de l'URL sont envoyés à l'API", async () => {
    navigationState.searchParams = new URLSearchParams(
      "domain=order&action=order.cancel&actor=2&date_from=2026-09-01&date_to=2026-09-28",
    );
    const requests = mockApi();
    renderWithProviders(<ActivityLog />);
    await waitFor(() => expect(requests.length).toBeGreaterThan(0));
    const params = requests.at(-1)!.searchParams;
    expect(params.get("domain")).toBe("order");
    expect(params.get("action")).toBe("order.cancel");
    expect(params.get("actor")).toBe("2");
    expect(params.get("date_from")).toBe("2026-09-01");
    expect(params.get("date_to")).toBe("2026-09-28");
  });

  it("appliquer le panneau pousse domaine / admin / période dans l'URL", async () => {
    mockApi();
    renderWithProviders(<ActivityLog />);
    const dialog = await openFilters();
    await choose(dialog, "Domaine", "Commandes");
    await choose(dialog, "Administrateur", "second@demo.app");
    fireEvent.change(within(dialog).getByLabelText("Du"), { target: { value: "2026-09-01" } });
    fireEvent.change(within(dialog).getByLabelText("Au"), { target: { value: "2026-09-28" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Appliquer" }));

    await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
    const url = String(routerMock.replace.mock.calls.at(-1)?.[0]);
    expect(url).toContain("domain=order");
    expect(url).toContain("actor=2");
    expect(url).toContain("date_from=2026-09-01");
    expect(url).toContain("date_to=2026-09-28");
  });

  it("les actions proposées sont filtrées par domaine", async () => {
    mockApi();
    renderWithProviders(<ActivityLog />);
    const dialog = await openFilters();

    // Sans domaine : toutes les actions.
    fireEvent.click(within(dialog).getByRole("combobox", { name: "Action" }));
    expect(await screen.findByRole("option", { name: "Client désactivé" })).toBeInTheDocument();
    expect(screen.getByRole("option", { name: "Commande annulée" })).toBeInTheDocument();
    expect(screen.getByRole("option", { name: "Commande expédiée" })).toBeInTheDocument();
    fireEvent.keyDown(screen.getByRole("listbox"), { key: "Escape" });

    await choose(dialog, "Domaine", "Commandes");
    fireEvent.click(within(dialog).getByRole("combobox", { name: "Action" }));
    expect(await screen.findByRole("option", { name: "Commande annulée" })).toBeInTheDocument();
    expect(screen.getByRole("option", { name: "Commande expédiée" })).toBeInTheDocument();
    expect(screen.queryByRole("option", { name: "Client désactivé" })).toBeNull();
    expect(screen.queryByRole("option", { name: "Paramètres modifiés" })).toBeNull();
  });

  it("changer de domaine réinitialise une action qui n'en fait plus partie", async () => {
    mockApi();
    renderWithProviders(<ActivityLog />);
    const dialog = await openFilters();
    await choose(dialog, "Domaine", "Commandes");
    await choose(dialog, "Action", "Commande annulée");
    expect(within(dialog).getByRole("combobox", { name: "Action" })).toHaveTextContent(
      "Commande annulée",
    );
    await choose(dialog, "Domaine", "Clients");
    expect(within(dialog).getByRole("combobox", { name: "Action" })).toHaveTextContent("Tous");
    fireEvent.click(within(dialog).getByRole("button", { name: "Appliquer" }));
    await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
    const url = String(routerMock.replace.mock.calls.at(-1)?.[0]);
    expect(url).toContain("domain=customer");
    expect(url).not.toContain("action=");
  });

  it("les domaines sont libellés, un domaine inconnu reste brut", async () => {
    server.use(
      http.get(proxyUrl("admin/audit-logs/filters"), () =>
        HttpResponse.json({ ...FILTERS, domains: ["order", "mystere"] }),
      ),
      http.get(proxyUrl("admin/audit-logs"), () =>
        HttpResponse.json({ data: [], meta: { page: 1, limit: 10, total: 0 } }),
      ),
    );
    renderWithProviders(<ActivityLog />);
    const dialog = await openFilters();
    fireEvent.click(within(dialog).getByRole("combobox", { name: "Domaine" }));
    expect(await screen.findByRole("option", { name: "Commandes" })).toBeInTheDocument();
    expect(screen.getByRole("option", { name: "mystere" })).toBeInTheDocument();
  });

  it("réinitialiser efface les filtres de l'URL", async () => {
    navigationState.searchParams = new URLSearchParams("domain=order");
    mockApi();
    renderWithProviders(<ActivityLog />);
    const dialog = await openFilters();
    fireEvent.click(within(dialog).getByRole("button", { name: "Réinitialiser" }));
    await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
    expect(String(routerMock.replace.mock.calls.at(-1)?.[0])).not.toContain("domain=");
  });

  it("la pastille indique le nombre de filtres actifs", async () => {
    navigationState.searchParams = new URLSearchParams("domain=order&actor=1");
    mockApi();
    renderWithProviders(<ActivityLog />);
    const button = await screen.findByRole("button", { name: /Filtrer/ });
    expect(within(button).getByText("2")).toBeInTheDocument();
  });

  it("libellé des actions du module 13", async () => {
    server.use(
      http.get(proxyUrl("admin/audit-logs/filters"), () => HttpResponse.json(FILTERS)),
      http.get(proxyUrl("admin/audit-logs"), () =>
        HttpResponse.json({
          data: [
            {
              id: 1,
              actor: "1",
              actor_email: "admin@demo.app",
              action: "customer.deactivate",
              target_type: "accounts.user",
              target_id: "c1",
              target_label: "sara@example.com",
              changes: { is_active: [true, false], reason: "Fraude" },
              ip_address: null,
              created_at: "2026-09-28T10:00:00Z",
            },
          ],
          meta: { page: 1, limit: 10, total: 1 },
        }),
      ),
    );
    renderWithProviders(<ActivityLog />);
    expect(await screen.findByText("Client désactivé")).toBeInTheDocument();
    expect(screen.getByText("is_active, reason")).toBeInTheDocument();
  });
});

describe("useAuditLogFilters", () => {
  it("charge actions / domaines / admins", async () => {
    server.use(http.get(proxyUrl("admin/audit-logs/filters"), () => HttpResponse.json(FILTERS)));
    const queryClient = createTestQueryClient();
    const { result } = renderHook(() => useAuditLogFilters(), {
      wrapper: ({ children }) => <Providers queryClient={queryClient}>{children}</Providers>,
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(result.current.data).toEqual(FILTERS);
    expect(queryClient.getQueryData(activityKeys.filters())).toEqual(FILTERS);
  });

  it("erreur API → isError", async () => {
    server.use(
      http.get(proxyUrl("admin/audit-logs/filters"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "x"), { status: 500 }),
      ),
    );
    const { result } = renderHook(() => useAuditLogFilters(), {
      wrapper: ({ children }) => <Providers>{children}</Providers>,
    });
    await waitFor(() => expect(result.current.isError).toBe(true));
  });
});
