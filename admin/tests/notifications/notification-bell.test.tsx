import { fireEvent, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { NotificationBell } from "@/components/layout/notification-bell";
import type { AdminNotification } from "@/features/notifications/types";

import { proxyUrl, server } from "../msw/server";
import { renderWithProviders } from "../utils";

function notification(overrides: Partial<AdminNotification> = {}): AdminNotification {
  return {
    id: 1,
    kind: "new_order",
    title: "Nouvelle commande #1042",
    body: "Un client vient de passer commande.",
    link: "/orders/1042",
    is_read: false,
    read_at: null,
    created_at: "2026-09-28T10:00:00Z",
    ...overrides,
  };
}

function mockList(items: AdminNotification[], unread: number) {
  server.use(
    http.get(proxyUrl("admin/notifications"), () =>
      HttpResponse.json({ data: items, meta: { page: 1, limit: 20, total: items.length, unread } }),
    ),
  );
}

describe("NotificationBell", () => {
  it("affiche le nombre de non lues dans le badge", async () => {
    mockList([notification()], 3);
    renderWithProviders(<NotificationBell />);

    expect(await screen.findByText("3")).toBeInTheDocument();
  });

  it("affiche 9+ au-delà de neuf non lues", async () => {
    mockList([notification()], 12);
    renderWithProviders(<NotificationBell />);

    expect(await screen.findByText("9+")).toBeInTheDocument();
  });

  it("liste les notifications à l'ouverture", async () => {
    mockList([notification(), notification({ id: 2, title: "Reçu en attente" })], 2);
    renderWithProviders(<NotificationBell />);

    fireEvent.click(await screen.findByRole("button", { name: /Notifications/ }));

    expect(await screen.findByText("Nouvelle commande #1042")).toBeInTheDocument();
    expect(screen.getByText("Reçu en attente")).toBeInTheDocument();
  });

  it("affiche un état vide quand il n'y a aucune notification", async () => {
    mockList([], 0);
    renderWithProviders(<NotificationBell />);

    fireEvent.click(await screen.findByRole("button", { name: "Notifications" }));

    expect(await screen.findByText("Aucune notification.")).toBeInTheDocument();
  });

  it("« Tout marquer comme lu » appelle POST admin/notifications/read-all", async () => {
    mockList([notification()], 1);
    let called = false;
    server.use(
      http.post(proxyUrl("admin/notifications/read-all"), () => {
        called = true;
        return HttpResponse.json({ updated: 1 });
      }),
    );
    renderWithProviders(<NotificationBell />);

    fireEvent.click(await screen.findByRole("button", { name: /Notifications/ }));
    fireEvent.click(await screen.findByRole("button", { name: "Tout marquer comme lu" }));

    await waitFor(() => expect(called).toBe(true));
  });
});
