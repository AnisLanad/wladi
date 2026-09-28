import { fireEvent, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { AccountCard } from "@/features/profile/components/account-card";
import type { AdminUser } from "@/features/auth/types";

import { routerMock } from "../../setup";
import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";

const USER: AdminUser = {
  id: "1",
  email: "admin@lajouzi.dev",
  phone: null,
  first_name: "Amine",
  last_name: "Lajouzi",
  avatar_url: "",
  role: "admin",
  created_at: "2025-01-01T00:00:00Z",
  last_login: "2026-01-01T00:00:00Z",
};

function openConfirm() {
  fireEvent.click(screen.getByRole("button", { name: "Supprimer ce compte" }));
  return screen.findByText("Supprimer votre compte administrateur ?");
}

describe("AccountCard", () => {
  it("affiche le rôle, la date de création et la dernière connexion", () => {
    renderWithProviders(<AccountCard user={USER} />);

    expect(screen.getByText("Super Admin")).toBeInTheDocument();
    expect(screen.getByText("Rôle")).toBeInTheDocument();
    expect(screen.getByText("Dernière connexion")).toBeInTheDocument();
  });

  it("mappe l'erreur 422 LAST_ADMIN sur un message dédié", async () => {
    server.use(
      http.delete(proxyUrl("admin/profile"), () =>
        HttpResponse.json(apiError("LAST_ADMIN", "Dernier admin."), { status: 422 }),
      ),
    );
    renderWithProviders(
      <>
        <AccountCard user={USER} />
        <Toaster />
      </>,
    );

    await openConfirm();
    fireEvent.click(screen.getAllByRole("button", { name: "Supprimer" }).at(-1)!);

    expect(
      await screen.findByText("Impossible de supprimer le dernier compte administrateur."),
    ).toBeInTheDocument();
    expect(routerMock.replace).not.toHaveBeenCalled();
  });

  it("succès : déconnecte puis redirige vers /login", async () => {
    let logoutCalled = false;
    server.use(
      http.delete(proxyUrl("admin/profile"), () => new HttpResponse(null, { status: 204 })),
      http.post("http://localhost:3000/api/auth/logout", () => {
        logoutCalled = true;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    renderWithProviders(<AccountCard user={USER} />);

    await openConfirm();
    fireEvent.click(screen.getAllByRole("button", { name: "Supprimer" }).at(-1)!);

    await waitFor(() => expect(routerMock.replace).toHaveBeenCalledWith("/login"));
    expect(logoutCalled).toBe(true);
    expect(routerMock.refresh).toHaveBeenCalled();
  });
});
