import { fireEvent, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { GeneralSettingsForm } from "@/features/settings/components/general-settings-form";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";

const SETTINGS = {
  store_name: "Lajouzi",
  contact_email: "contact@lajouzi.dz",
  contact_phone: "0555123456",
  timezone: "Africa/Algiers",
  currency: "DZD",
  default_language: "fr" as const,
  logo: null,
  updated_at: "2026-01-01T00:00:00Z",
};

describe("GeneralSettingsForm", () => {
  it("affiche un skeleton pendant le chargement", () => {
    server.use(http.get(proxyUrl("admin/settings/general"), () => new Promise(() => {})));
    const { container } = renderWithProviders(<GeneralSettingsForm />);

    expect(container.querySelectorAll('[data-slot="skeleton"]').length).toBeGreaterThan(0);
  });

  it("affiche un état d'erreur avec bouton de nouvelle tentative", async () => {
    server.use(
      http.get(proxyUrl("admin/settings/general"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
    );
    renderWithProviders(<GeneralSettingsForm />);

    expect(await screen.findByText("Impossible de charger les paramètres.")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Réessayer" })).toBeInTheDocument();
  });

  it("enregistre en JSON (sans logo) quand seul le nom change", async () => {
    server.use(http.get(proxyUrl("admin/settings/general"), () => HttpResponse.json(SETTINGS)));
    let receivedContentType: string | null = null;
    let receivedBody: unknown = null;
    server.use(
      http.patch(proxyUrl("admin/settings/general"), async ({ request }) => {
        receivedContentType = request.headers.get("content-type");
        receivedBody = await request.json();
        return HttpResponse.json({ ...SETTINGS, store_name: "Lajouzi Store" });
      }),
    );
    renderWithProviders(
      <>
        <GeneralSettingsForm />
        <Toaster />
      </>,
    );

    const nameInput = await screen.findByLabelText(/Nom de la boutique/);
    fireEvent.change(nameInput, { target: { value: "Lajouzi Store" } });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(screen.getByText("Paramètres enregistrés.")).toBeInTheDocument());
    expect(receivedContentType).toContain("application/json");
    expect(receivedBody).toMatchObject({ store_name: "Lajouzi Store" });
  });

  it("mappe une erreur 400 sur le champ timezone", async () => {
    server.use(http.get(proxyUrl("admin/settings/general"), () => HttpResponse.json(SETTINGS)));
    server.use(
      http.patch(proxyUrl("admin/settings/general"), () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", { timezone: ["Fuseau horaire inconnu."] }),
          { status: 400 },
        ),
      ),
    );
    renderWithProviders(<GeneralSettingsForm />);

    const nameInput = await screen.findByLabelText(/Nom de la boutique/);
    fireEvent.change(nameInput, { target: { value: "Lajouzi Store" } });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    expect(await screen.findByText("Fuseau horaire inconnu.")).toBeInTheDocument();
  });
});
