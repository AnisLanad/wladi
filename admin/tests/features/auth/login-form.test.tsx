import { fireEvent, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { LoginForm, safeNext } from "@/features/auth/components/login-form";

import { navigationState, routerMock } from "../../setup";
import { server } from "../../msw/server";
import { renderWithProviders } from "../../utils";

describe("safeNext", () => {
  it("refuse les redirections externes (protocol-relative)", () => {
    expect(safeNext("//evil.com")).toBe("/dashboard");
  });

  it("refuse les URLs absolues http(s)", () => {
    expect(safeNext("http://evil.com")).toBe("/dashboard");
  });

  it("accepte un chemin interne", () => {
    expect(safeNext("/settings/general")).toBe("/settings/general");
  });

  it("retombe sur /dashboard si absent", () => {
    expect(safeNext(null)).toBe("/dashboard");
  });
});

describe("LoginForm", () => {
  it("affiche des erreurs de validation FR sans appeler l'API", async () => {
    renderWithProviders(<LoginForm />);

    fireEvent.click(screen.getByRole("button", { name: "Se connecter" }));

    expect(await screen.findByText("Adresse email invalide.")).toBeInTheDocument();
  });

  it("affiche le message ADMIN_ONLY quand l'API refuse un compte client", async () => {
    server.use(
      http.post("http://localhost:3000/api/auth/login", () =>
        HttpResponse.json(
          { error: { code: "ADMIN_ONLY", message: "Accès réservé aux administrateurs." } },
          { status: 403 },
        ),
      ),
    );
    renderWithProviders(<LoginForm />);

    fireEvent.change(screen.getByLabelText("Email"), { target: { value: "client@lajouzi.dev" } });
    fireEvent.change(screen.getByLabelText("Mot de passe"), { target: { value: "secret123" } });
    fireEvent.click(screen.getByRole("button", { name: "Se connecter" }));

    expect(
      await screen.findByText("Ce compte n'a pas accès au back-office."),
    ).toBeInTheDocument();
  });

  it("connexion réussie redirige vers next (sûr)", async () => {
    navigationState.searchParams = new URLSearchParams("next=/settings/general");
    server.use(
      http.post("http://localhost:3000/api/auth/login", () =>
        HttpResponse.json({ user: { id: "1", email: "admin@lajouzi.dev" } }),
      ),
    );
    renderWithProviders(<LoginForm />);

    fireEvent.change(screen.getByLabelText("Email"), { target: { value: "admin@lajouzi.dev" } });
    fireEvent.change(screen.getByLabelText("Mot de passe"), { target: { value: "secret123" } });
    fireEvent.click(screen.getByRole("button", { name: "Se connecter" }));

    await waitFor(() => expect(routerMock.replace).toHaveBeenCalledWith("/settings/general"));
  });
});
