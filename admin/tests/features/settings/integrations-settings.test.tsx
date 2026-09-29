import { fireEvent, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { IntegrationsSettings } from "@/features/settings/components/integrations-settings";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";

const YAL = proxyUrl("admin/settings/integrations/yalidine");
const YAL_TEST = proxyUrl("admin/settings/integrations/yalidine/test");

const DISCONNECTED = {
  provider: "yalidine",
  name: "Yalidine Express",
  is_connected: false,
  api_id: "",
  api_token_masked: "",
  connected_at: null,
  connected_by: null,
  last_checked_at: null,
  last_error: "",
  stats: null,
};

const CONNECTED = {
  ...DISCONNECTED,
  is_connected: true,
  api_id: "ID-123",
  api_token_masked: "••••••••9876",
  connected_at: "2026-09-01T10:00:00Z",
  connected_by: "admin@lajouzi.dz",
  stats: { shipments: 42, delivered: 30, returned: 3 },
};

function renderIntegrations() {
  return renderWithProviders(
    <>
      <IntegrationsSettings />
      <Toaster />
    </>,
  );
}

describe("IntegrationsSettings - non connecté", () => {
  it("affiche le statut, le formulaire et la section « autres intégrations »", async () => {
    server.use(http.get(YAL, () => HttpResponse.json(DISCONNECTED)));
    renderIntegrations();

    expect(await screen.findByText("Non connecté")).toBeInTheDocument();
    expect(screen.getByLabelText(/Identifiant API/)).toHaveValue("");
    expect(screen.getByLabelText(/Jeton API/)).toHaveAttribute("type", "password");
    expect(screen.getByRole("button", { name: "Connecter" })).toBeInTheDocument();
    expect(screen.getByText("Autres intégrations")).toBeInTheDocument();
  });

  it("skeleton pendant le chargement", () => {
    server.use(http.get(YAL, () => new Promise(() => {})));
    const { container } = renderIntegrations();
    expect(container.querySelectorAll('[data-slot="skeleton"]').length).toBeGreaterThan(0);
  });

  it("erreur de chargement avec Réessayer", async () => {
    server.use(
      http.get(YAL, () => HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })),
    );
    renderIntegrations();
    // Les cartes FCM / SMS (Module 10), sans réponse simulée ici, sont aussi en erreur.
    expect(
      (await screen.findAllByText("Impossible de charger l'intégration."))[0],
    ).toBeInTheDocument();
    expect(screen.getAllByRole("button", { name: "Réessayer" }).length).toBeGreaterThan(0);
  });

  it("champs vides : erreurs de validation, aucun appel", async () => {
    server.use(http.get(YAL, () => HttpResponse.json(DISCONNECTED)));
    let called = false;
    server.use(
      http.patch(YAL, () => {
        called = true;
        return HttpResponse.json(CONNECTED);
      }),
    );
    renderIntegrations();
    await screen.findByText("Non connecté");
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findAllByText("Ce champ est obligatoire.")).toHaveLength(2);
    expect(called).toBe(false);
  });

  it("connexion : PATCH des identifiants, toast et bascule en « Connecté »", async () => {
    server.use(http.get(YAL, () => HttpResponse.json(DISCONNECTED)));
    let body: unknown = null;
    server.use(
      http.patch(YAL, async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(CONNECTED);
      }),
    );
    renderIntegrations();

    fireEvent.change(await screen.findByLabelText(/Identifiant API/), {
      target: { value: "ID-123" },
    });
    fireEvent.change(screen.getByLabelText(/Jeton API/), {
      target: { value: "TOKEN-SECRET-9876" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));

    await waitFor(() => expect(screen.getByText("Yalidine est connecté.")).toBeInTheDocument());
    expect(body).toEqual({ api_id: "ID-123", api_token: "TOKEN-SECRET-9876" });
    expect(await screen.findByText("Connecté")).toBeInTheDocument();
    expect(screen.getByDisplayValue("••••••••9876")).toBeInTheDocument();
  });

  it("identifiants refusés (422) : toast d'erreur, reste non connecté", async () => {
    server.use(
      http.get(YAL, () => HttpResponse.json(DISCONNECTED)),
      http.patch(YAL, () =>
        HttpResponse.json(apiError("INVALID_CREDENTIALS", "Identifiants Yalidine refusés."), {
          status: 422,
        }),
      ),
    );
    renderIntegrations();
    fireEvent.change(await screen.findByLabelText(/Identifiant API/), { target: { value: "x" } });
    fireEvent.change(screen.getByLabelText(/Jeton API/), { target: { value: "y" } });
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));

    expect(await screen.findByText("Identifiants Yalidine refusés.")).toBeInTheDocument();
    expect(screen.getByText("Non connecté")).toBeInTheDocument();
  });

  it("Yalidine injoignable (502) : message du serveur affiché", async () => {
    server.use(
      http.get(YAL, () => HttpResponse.json(DISCONNECTED)),
      http.patch(YAL, () =>
        HttpResponse.json(apiError("CARRIER_UNAVAILABLE", "Yalidine ne répond pas."), {
          status: 502,
        }),
      ),
    );
    renderIntegrations();
    fireEvent.change(await screen.findByLabelText(/Identifiant API/), { target: { value: "x" } });
    fireEvent.change(screen.getByLabelText(/Jeton API/), { target: { value: "y" } });
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findByText("Yalidine ne répond pas.")).toBeInTheDocument();
  });

  it("erreurs 400 mappées sur les champs", async () => {
    server.use(
      http.get(YAL, () => HttpResponse.json(DISCONNECTED)),
      http.patch(YAL, () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", { api_token: ["Jeton trop long côté API."] }),
          { status: 400 },
        ),
      ),
    );
    renderIntegrations();
    fireEvent.change(await screen.findByLabelText(/Identifiant API/), { target: { value: "x" } });
    fireEvent.change(screen.getByLabelText(/Jeton API/), { target: { value: "y" } });
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findByText("Jeton trop long côté API.")).toBeInTheDocument();
  });

  it("affiche la dernière erreur enregistrée", async () => {
    server.use(
      http.get(YAL, () =>
        HttpResponse.json({ ...DISCONNECTED, last_error: "Erreur Yalidine (500)." }),
      ),
    );
    renderIntegrations();
    expect(await screen.findByRole("alert")).toHaveTextContent(
      "Dernière erreur : Erreur Yalidine (500).",
    );
  });
});

describe("IntegrationsSettings - connecté", () => {
  it("affiche identifiant, jeton masqué (lecture seule) et statistiques", async () => {
    server.use(http.get(YAL, () => HttpResponse.json(CONNECTED)));
    renderIntegrations();

    expect(await screen.findByText("Connecté")).toBeInTheDocument();
    const id = screen.getByDisplayValue("ID-123");
    expect(id).toHaveAttribute("readonly");
    const token = screen.getByDisplayValue("••••••••9876");
    expect(token).toHaveAttribute("readonly");
    expect(screen.queryByRole("button", { name: "Connecter" })).not.toBeInTheDocument();
    expect(screen.getByText("Colis ce mois-ci")).toBeInTheDocument();
    expect(screen.getByText("42")).toBeInTheDocument();
    expect(screen.getByText("30")).toBeInTheDocument();
    expect(screen.getByText("3")).toBeInTheDocument();
    expect(screen.getByText(/Statistiques du mois en cours/)).toBeInTheDocument();
    expect(screen.getByText(/connecté le .* par admin@lajouzi\.dz/)).toBeInTheDocument();
  });

  it("stats nulles : tirets et mention « indisponibles »", async () => {
    server.use(http.get(YAL, () => HttpResponse.json({ ...CONNECTED, stats: null })));
    renderIntegrations();
    expect(await screen.findByText(/Statistiques Yalidine indisponibles/)).toBeInTheDocument();
    expect(screen.getAllByText("—")).toHaveLength(3);
  });

  it("Tester la connexion : POST /test puis toast de succès", async () => {
    server.use(http.get(YAL, () => HttpResponse.json(CONNECTED)));
    let called = false;
    server.use(
      http.post(YAL_TEST, () => {
        called = true;
        return HttpResponse.json({ ok: true, message: "Connexion à Yalidine réussie." });
      }),
    );
    renderIntegrations();
    fireEvent.click(await screen.findByRole("button", { name: "Tester la connexion" }));
    await waitFor(() => expect(called).toBe(true));
    expect(await screen.findByText("Connexion à Yalidine réussie.")).toBeInTheDocument();
  });

  it("Tester la connexion : échec 422 affiché en toast", async () => {
    server.use(
      http.get(YAL, () => HttpResponse.json(CONNECTED)),
      http.post(YAL_TEST, () =>
        HttpResponse.json(apiError("INVALID_CREDENTIALS", "Identifiants Yalidine refusés."), {
          status: 422,
        }),
      ),
    );
    renderIntegrations();
    fireEvent.click(await screen.findByRole("button", { name: "Tester la connexion" }));
    expect(await screen.findByText("Identifiants Yalidine refusés.")).toBeInTheDocument();
  });

  it("le test invalide le cache : la dernière erreur enregistrée apparaît", async () => {
    let lastError = "";
    server.use(
      http.get(YAL, () => HttpResponse.json({ ...CONNECTED, last_error: lastError })),
      http.post(YAL_TEST, () => {
        lastError = "Erreur Yalidine (503).";
        return HttpResponse.json(apiError("CARRIER_UNAVAILABLE", "Yalidine ne répond pas."), {
          status: 502,
        });
      }),
    );
    renderIntegrations();
    fireEvent.click(await screen.findByRole("button", { name: "Tester la connexion" }));
    expect(
      await screen.findByText(/Dernière erreur : Erreur Yalidine \(503\)\./),
    ).toBeInTheDocument();
  });

  it("Déconnecter : dialogue de confirmation puis DELETE", async () => {
    let connected = true;
    let deleted = false;
    server.use(
      http.get(YAL, () => HttpResponse.json(connected ? CONNECTED : DISCONNECTED)),
      http.delete(YAL, () => {
        deleted = true;
        connected = false;
        return HttpResponse.json(DISCONNECTED);
      }),
    );
    renderIntegrations();

    fireEvent.click(await screen.findByRole("button", { name: "Déconnecter" }));
    const dialog = await screen.findByRole("alertdialog");
    expect(dialog).toHaveTextContent("Déconnecter Yalidine ?");
    expect(deleted).toBe(false);
    fireEvent.click(screen.getAllByRole("button", { name: "Déconnecter" }).at(-1)!);

    await waitFor(() => expect(deleted).toBe(true));
    await waitFor(() => expect(screen.getByText("Yalidine est déconnecté.")).toBeInTheDocument());
    expect(await screen.findByText("Non connecté")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Connecter" })).toBeInTheDocument();
  });

  it("Déconnecter annulé : aucun DELETE", async () => {
    let deleted = false;
    server.use(
      http.get(YAL, () => HttpResponse.json(CONNECTED)),
      http.delete(YAL, () => {
        deleted = true;
        return HttpResponse.json(DISCONNECTED);
      }),
    );
    renderIntegrations();
    fireEvent.click(await screen.findByRole("button", { name: "Déconnecter" }));
    await screen.findByRole("alertdialog");
    fireEvent.click(screen.getByRole("button", { name: "Annuler" }));
    await waitFor(() => expect(screen.queryByRole("alertdialog")).not.toBeInTheDocument());
    expect(deleted).toBe(false);
    expect(screen.getByText("Connecté")).toBeInTheDocument();
  });
});
