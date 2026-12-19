import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { SettingsTabs, SETTINGS_TABS } from "@/features/settings/components/settings-tabs";
import { TryOnSettingsPanel } from "@/features/tryon/components/tryon-settings";
import type { TryOnSettings, TryOnStats } from "@/features/tryon/types";

import { apiError, proxyUrl, server } from "../../msw/server";
import { navigationState } from "../../setup";
import { renderWithProviders } from "../../utils";

const SETTINGS: TryOnSettings = {
  enabled: true,
  daily_user_limit: 5,
  daily_budget_usd: "1.00",
  configured: true,
  available: true,
  model: "black-forest-labs/flux-3-1-image",
  fallback_model: "meta/muse-image-2",
  estimated_cost_usd: "0.0120",
  worker_alive: true,
  worker_seen_at: "2026-09-28T11:59:30Z",
};

const PERIOD = {
  requests: 10,
  cache_hits: 4,
  cache_hit_rate: 0.4,
  users: 3,
  generations: 6,
  failures: 1,
  cost_usd: "0.0720",
  avg_latency_ms: 8500,
};

const STATS: TryOnStats = {
  today: PERIOD,
  last_30_days: { ...PERIOD, requests: 100, generations: 60, avg_latency_ms: null },
  spent_today_usd: "0.0720",
  daily_budget_usd: "1.00",
  in_progress: 2,
  credits: { total_credits: 10, total_usage: 7.5, remaining: 2.5 },
  recent: [
    {
      id: "r1",
      image_url: "https://cdn.example.com/r1.webp",
      mannequin: "6-9",
      items: [
        { name: "T-shirt rayé", slot: "top" },
        { name: "Jean slim", slot: "bottom" },
      ],
      model: "black-forest-labs/flux-3-1-image",
      cost_usd: "0.0120",
      latency_ms: 8000,
      hit_count: 3,
      completed_at: "2026-09-28T10:00:00Z",
    },
  ],
};

/** Section « Images signalées » : liste vide par défaut (couverte dans tryon-reports.test.tsx). */
const NO_REPORTS = {
  data: [],
  meta: { page: 1, limit: 20, total: 0, counts: { open: 0, handled: 0, all: 0 } },
};

function useServer(settings: Partial<TryOnSettings> = {}, stats: TryOnStats = STATS) {
  server.use(
    http.get(proxyUrl("admin/tryon/settings"), () => HttpResponse.json({ ...SETTINGS, ...settings })),
    http.get(proxyUrl("admin/tryon/stats"), () => HttpResponse.json(stats)),
    http.get(proxyUrl("admin/tryon/reports"), () => HttpResponse.json(NO_REPORTS)),
  );
}

function renderPanel() {
  return renderWithProviders(
    <>
      <TryOnSettingsPanel />
      <Toaster />
    </>,
  );
}

describe("TryOnSettingsPanel", () => {
  it("affiche un squelette pendant le chargement", () => {
    server.use(http.get(proxyUrl("admin/tryon/settings"), () => new Promise(() => {})));
    const { container } = renderPanel();
    expect(container.querySelectorAll('[data-slot="skeleton"]').length).toBeGreaterThan(0);
  });

  it("erreur de chargement : message et nouvelle tentative", async () => {
    let calls = 0;
    server.use(
      http.get(proxyUrl("admin/tryon/settings"), () => {
        calls += 1;
        return calls === 1
          ? HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })
          : HttpResponse.json(SETTINGS);
      }),
      http.get(proxyUrl("admin/tryon/stats"), () => HttpResponse.json(STATS)),
      http.get(proxyUrl("admin/tryon/reports"), () => HttpResponse.json(NO_REPORTS)),
    );
    renderPanel();

    expect(
      await screen.findByText("Impossible de charger les paramètres de l'essayage IA."),
    ).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Réessayer" }));
    expect(await screen.findByLabelText("Essais par client et par jour")).toBeInTheDocument();
  });

  it("affiche les valeurs chargées et l'état du service", async () => {
    useServer();
    renderPanel();

    expect(await screen.findByLabelText("Essais par client et par jour")).toHaveValue("5");
    expect(screen.getByLabelText("Plafond de dépense par jour (USD)")).toHaveValue("1.00");
    expect(screen.getByRole("switch", { name: "Activer l'essayage virtuel" })).toBeChecked();
    expect(screen.getByText("Disponible")).toBeInTheDocument();
    expect(screen.getByText("Configurée")).toBeInTheDocument();
    expect(screen.getByText("Actif")).toBeInTheDocument();
    expect(screen.getByText("black-forest-labs/flux-3-1-image")).toBeInTheDocument();
    expect(screen.getByText("meta/muse-image-2")).toBeInTheDocument();
    // Capacité estimée : 1.00 / 0.012 = 83 rendus par jour.
    expect(screen.getByText(/≈ 83 nouveaux rendus par jour/)).toBeInTheDocument();
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
  });

  it("alerte quand la clé OpenRouter est absente", async () => {
    useServer({ configured: false, available: false });
    renderPanel();
    expect(await screen.findByText(/Clé OpenRouter absente/)).toBeInTheDocument();
    expect(screen.getByText("Absente")).toBeInTheDocument();
    expect(screen.getByText("Indisponible")).toBeInTheDocument();
  });

  it("alerte quand le worker est arrêté (fonction activée et configurée)", async () => {
    useServer({ worker_alive: false });
    renderPanel();
    expect(await screen.findByText(/Le worker d'essayage ne répond pas/)).toBeInTheDocument();
    expect(screen.getByText("Ne répond pas")).toBeInTheDocument();
  });

  it("pas d'alerte worker si la fonction est désactivée", async () => {
    useServer({ worker_alive: false, enabled: false, available: false });
    renderPanel();
    await screen.findByLabelText("Essais par client et par jour");
    expect(screen.queryByText(/Le worker d'essayage ne répond pas/)).not.toBeInTheDocument();
  });

  it("le bouton Enregistrer est désactivé tant que rien n'a changé", async () => {
    useServer();
    renderPanel();
    await screen.findByLabelText("Essais par client et par jour");
    expect(screen.getByRole("button", { name: "Enregistrer" })).toBeDisabled();

    fireEvent.change(screen.getByLabelText("Essais par client et par jour"), {
      target: { value: "8" },
    });
    await waitFor(() => expect(screen.getByRole("button", { name: "Enregistrer" })).toBeEnabled());
  });

  it("envoie un PATCH avec des nombres (limite) et la virgule convertie (budget)", async () => {
    useServer();
    let body: unknown = null;
    server.use(
      http.patch(proxyUrl("admin/tryon/settings"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json({ ...SETTINGS, daily_user_limit: 10, daily_budget_usd: "2.50" });
      }),
    );
    renderPanel();

    fireEvent.change(await screen.findByLabelText("Essais par client et par jour"), {
      target: { value: "10" },
    });
    fireEvent.change(screen.getByLabelText("Plafond de dépense par jour (USD)"), {
      target: { value: "2,5" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    expect(await screen.findByText("Paramètres de l'essayage IA enregistrés.")).toBeInTheDocument();
    expect(body).toEqual({ enabled: true, daily_user_limit: 10, daily_budget_usd: "2.5" });
    // Formulaire resynchronisé sur la réponse : de nouveau « non modifié ».
    await waitFor(() => expect(screen.getByLabelText("Plafond de dépense par jour (USD)")).toHaveValue("2.50"));
    expect(screen.getByRole("button", { name: "Enregistrer" })).toBeDisabled();
  });

  it("désactive la fonction via l'interrupteur", async () => {
    useServer();
    let body: Record<string, unknown> = {};
    server.use(
      http.patch(proxyUrl("admin/tryon/settings"), async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json({ ...SETTINGS, enabled: false, available: false });
      }),
    );
    renderPanel();

    fireEvent.click(await screen.findByRole("switch", { name: "Activer l'essayage virtuel" }));
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(body.enabled).toBe(false));
    expect(await screen.findByText("Indisponible")).toBeInTheDocument();
  });

  it("valeurs invalides : erreurs de validation, aucun appel réseau", async () => {
    useServer();
    let called = false;
    server.use(
      http.patch(proxyUrl("admin/tryon/settings"), () => {
        called = true;
        return HttpResponse.json(SETTINGS);
      }),
    );
    renderPanel();

    fireEvent.change(await screen.findByLabelText("Essais par client et par jour"), {
      target: { value: "0" },
    });
    fireEvent.change(screen.getByLabelText("Plafond de dépense par jour (USD)"), {
      target: { value: "5000" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    expect(await screen.findByText("Nombre entier entre 1 et 100.")).toBeInTheDocument();
    expect(screen.getByText(/Montant entre 0,01 et 1000 \$/)).toBeInTheDocument();
    expect(called).toBe(false);
  });

  it("mappe les erreurs 400 `details` sur les champs", async () => {
    useServer();
    server.use(
      http.patch(proxyUrl("admin/tryon/settings"), () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", {
            daily_user_limit: ["Limite refusée par le serveur."],
            daily_budget_usd: ["Budget refusé par le serveur."],
          }),
          { status: 400 },
        ),
      ),
    );
    renderPanel();

    fireEvent.change(await screen.findByLabelText("Essais par client et par jour"), {
      target: { value: "7" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    expect(await screen.findByText("Limite refusée par le serveur.")).toBeInTheDocument();
    expect(screen.getByText("Budget refusé par le serveur.")).toBeInTheDocument();
  });

  it("erreur serveur (500) : toast d'erreur", async () => {
    useServer();
    server.use(
      http.patch(proxyUrl("admin/tryon/settings"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Panne interne."), { status: 500 }),
      ),
    );
    renderPanel();

    fireEvent.change(await screen.findByLabelText("Essais par client et par jour"), {
      target: { value: "7" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    expect(await screen.findByText("Panne interne.")).toBeInTheDocument();
  });

  it("KPI, tableau d'activité et derniers rendus", async () => {
    useServer();
    renderPanel();

    expect(await screen.findByText("Rendus aujourd'hui")).toBeInTheDocument();
    expect(screen.getByText("Servis depuis le cache")).toBeInTheDocument();
    expect(screen.getByText("40 %")).toBeInTheDocument();
    expect(screen.getByText("Dépense du jour")).toBeInTheDocument();
    expect(screen.getByText("Crédit OpenRouter")).toBeInTheDocument();
    // Crédit restant = 10 - 7,5.
    expect(screen.getByText(/^2[.,]50?\s\$$/)).toBeInTheDocument();
    expect(screen.getByText("2 rendus en cours.")).toBeInTheDocument();

    const table = screen.getByRole("columnheader", { name: "Aujourd'hui" }).closest("table")!;
    const requests = within(table).getByRole("row", { name: /Demandes/ });
    expect(within(requests).getAllByRole("cell").map((c) => c.textContent)).toEqual(["10", "100"]);
    const latency = within(table).getByRole("row", { name: /Durée moyenne/ });
    const cells = within(latency).getAllByRole("cell").map((c) => c.textContent);
    expect(cells[0]).toMatch(/8,5 s|8\.5 s/);
    expect(cells[1]).toBe("—");

    expect(screen.getByText("T-shirt rayé (Haut) · Jean slim (Bas)")).toBeInTheDocument();
    expect(screen.getByText(/Mannequin 6-9/)).toBeInTheDocument();
    expect(screen.getByText(/vu 3 fois/)).toBeInTheDocument();
    expect(screen.getByAltText("T-shirt rayé, Jean slim")).toBeInTheDocument();
  });

  it("activité vide : crédit inconnu et aucun rendu", async () => {
    useServer({}, { ...STATS, credits: null, recent: [], in_progress: 0 });
    renderPanel();
    expect(await screen.findByText("Aucun rendu pour l'instant.")).toBeInTheDocument();
    expect(screen.queryByText(/rendus? en cours/)).not.toBeInTheDocument();
    const kpi = screen.getByText("Crédit OpenRouter").closest("section");
    expect(kpi).toHaveTextContent("—");
  });

  it("erreur des statistiques : message dédié, réglages toujours affichés", async () => {
    server.use(
      http.get(proxyUrl("admin/tryon/settings"), () => HttpResponse.json(SETTINGS)),
      http.get(proxyUrl("admin/tryon/stats"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
      http.get(proxyUrl("admin/tryon/reports"), () => HttpResponse.json(NO_REPORTS)),
    );
    renderPanel();
    expect(
      await screen.findByText("Impossible de charger l'activité de l'essayage IA."),
    ).toBeInTheDocument();
    expect(screen.getByLabelText("Essais par client et par jour")).toBeInTheDocument();
  });
});

describe("TryOnSettingsPanel : images signalées", () => {
  it("affiche la section « Images signalées » (liste lue via admin/tryon/reports)", async () => {
    useServer();
    renderPanel();
    expect(await screen.findByText("Images signalées")).toBeInTheDocument();
    expect(await screen.findByText("Aucun signalement à traiter.")).toBeInTheDocument();
  });

  it("une erreur des signalements n'empêche pas l'affichage des réglages", async () => {
    useServer();
    server.use(
      http.get(proxyUrl("admin/tryon/reports"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
    );
    renderPanel();
    expect(await screen.findByLabelText("Essais par client et par jour")).toBeInTheDocument();
    expect(await screen.findByText("Impossible de charger les données.")).toBeInTheDocument();
  });
});

describe("Onglet « Essayage IA » des paramètres", () => {
  it("est déclaré parmi les onglets", () => {
    expect(SETTINGS_TABS).toContain("tryon");
  });

  it("pointe vers /settings/tryon et marque l'onglet actif", () => {
    navigationState.pathname = "/settings/tryon";
    renderWithProviders(<SettingsTabs />);
    const tab = screen.getByRole("link", { name: "Essayage IA" });
    expect(tab).toHaveAttribute("href", "/settings/tryon");
    expect(tab).toHaveAttribute("aria-current", "page");
    expect(screen.getByRole("link", { name: "Général" })).not.toHaveAttribute("aria-current");
  });
});
