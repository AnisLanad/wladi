import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { ImageSearchSettingsPanel } from "@/features/image-search/components/image-search-settings";
import type {
  ImageSearchIndexStatus,
  ImageSearchPeriodStats,
  ImageSearchSettings,
  ImageSearchStats,
} from "@/features/image-search/types";
import { SettingsTabs, SETTINGS_TABS } from "@/features/settings/components/settings-tabs";

import { apiError, proxyUrl, server } from "../../msw/server";
import { navigationState } from "../../setup";
import { renderWithProviders } from "../../utils";

const SETTINGS: ImageSearchSettings = {
  enabled: true,
  daily_user_limit: 20,
  daily_search_limit: 1000,
  configured: true,
  available: true,
  models: ["google/gemini-embedding-2", "openai/text-embedding-3-small"],
  indexed_at: null,
  searches_today: 120,
  estimated_cost_usd: "0.000100",
};

const TODAY: ImageSearchPeriodStats = {
  searches: 20,
  paid: 12,
  cache_hits: 6,
  approximate: 5,
  no_match: 3,
  failed: 2,
  users: 4,
  cost_usd: 0.002,
  index_cost_usd: 0.0004,
  avg_latency_ms: 1500,
};

const INDEX: ImageSearchIndexStatus[] = [
  { model: "google/gemini-embedding-2", total: 200, indexed: 150, pending: 40, failed: 10 },
  { model: "openai/text-embedding-3-small", total: 0, indexed: 0, pending: 0, failed: 0 },
];

const STATS: ImageSearchStats = {
  today: TODAY,
  last_30_days: { ...TODAY, searches: 500, users: 40, avg_latency_ms: null },
  index: INDEX,
  credits: { total_credits: 10, total_usage: 5, remaining: 5 },
};

function useServer(settings: Partial<ImageSearchSettings> = {}, stats: ImageSearchStats = STATS) {
  server.use(
    http.get(proxyUrl("admin/image-search/settings"), () =>
      HttpResponse.json({ ...SETTINGS, ...settings }),
    ),
    http.get(proxyUrl("admin/image-search/stats"), () => HttpResponse.json(stats)),
  );
}

function renderPanel() {
  return renderWithProviders(
    <>
      <ImageSearchSettingsPanel />
      <Toaster />
    </>,
  );
}

const USER_LIMIT = "Recherches par client et par jour";
const DAILY_LIMIT = "Plafond de recherches par jour (tous clients)";

describe("ImageSearchSettingsPanel : réglages", () => {
  it("affiche un squelette pendant le chargement", () => {
    server.use(http.get(proxyUrl("admin/image-search/settings"), () => new Promise(() => {})));
    const { container } = renderPanel();
    expect(container.querySelectorAll('[data-slot="skeleton"]').length).toBeGreaterThan(0);
  });

  it("erreur de chargement : message et nouvelle tentative", async () => {
    let calls = 0;
    server.use(
      http.get(proxyUrl("admin/image-search/settings"), () => {
        calls += 1;
        return calls === 1
          ? HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })
          : HttpResponse.json(SETTINGS);
      }),
      http.get(proxyUrl("admin/image-search/stats"), () => HttpResponse.json(STATS)),
    );
    renderPanel();

    expect(
      await screen.findByText("Impossible de charger les paramètres de la recherche par image."),
    ).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Réessayer" }));
    expect(await screen.findByLabelText(USER_LIMIT)).toBeInTheDocument();
    expect(calls).toBe(2);
  });

  it("affiche les valeurs initiales et l'état du service", async () => {
    useServer();
    renderPanel();

    expect(await screen.findByLabelText(USER_LIMIT)).toHaveValue("20");
    expect(screen.getByLabelText(DAILY_LIMIT)).toHaveValue("1000");
    expect(screen.getByRole("switch", { name: "Activer la recherche par image" })).toBeChecked();
    expect(screen.getByText("Disponible")).toBeInTheDocument();
    expect(screen.getByText("Configurée")).toBeInTheDocument();
    expect(screen.getByText(/^120\s\/\s1\s?000$/)).toBeInTheDocument();
    expect(
      screen.getByText("google/gemini-embedding-2", { selector: "span[title]" }),
    ).toBeInTheDocument();
    expect(
      screen.getByText("openai/text-embedding-3-small", { selector: "span[title]" }),
    ).toBeInTheDocument();
    expect(screen.getByText("Dernière indexation").nextElementSibling).toHaveTextContent("—");
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
    expect(screen.queryByRole("status")).not.toBeInTheDocument();
  });

  it("affiche la date de dernière indexation", async () => {
    useServer({ indexed_at: "2026-09-28T11:59:30Z" });
    renderPanel();
    await screen.findByLabelText(USER_LIMIT);
    const value = screen.getByText("Dernière indexation").nextElementSibling;
    expect(value?.textContent).not.toBe("—");
    expect(value?.textContent).toMatch(/2026/);
  });

  it("modèle de secours absent : tiret", async () => {
    useServer({ models: ["only/model"] });
    renderPanel();
    await screen.findByLabelText(USER_LIMIT);
    expect(screen.getByText("Modèle de secours").nextElementSibling).toHaveTextContent("—");
  });

  it("alerte quand la clé OpenRouter est absente", async () => {
    useServer({ configured: false, available: false });
    renderPanel();
    expect(await screen.findByRole("alert")).toHaveTextContent(/Clé OpenRouter absente/);
    expect(screen.getByText("Absente")).toBeInTheDocument();
    expect(screen.getByText("Indisponible")).toBeInTheDocument();
  });

  it("bandeau d'indexation quand activée, configurée mais pas encore disponible", async () => {
    useServer({ available: false });
    renderPanel();
    expect(await screen.findByRole("status")).toHaveTextContent(/Catalogue en cours d'indexation/);
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
  });

  it("pas de bandeau d'indexation si la fonction est désactivée", async () => {
    useServer({ enabled: false, available: false });
    renderPanel();
    await screen.findByLabelText(USER_LIMIT);
    expect(screen.queryByRole("status")).not.toBeInTheDocument();
  });

  it("indique la dépense maximale (limite × coût moyen renvoyé par l'API) et la met à jour", async () => {
    useServer();
    renderPanel();
    expect(await screen.findByText(/Dépense maximale ≈ 0,1 \$ par jour/)).toBeInTheDocument();

    fireEvent.change(screen.getByLabelText(DAILY_LIMIT), { target: { value: "5000" } });
    expect(await screen.findByText(/Dépense maximale ≈ 0,5 \$ par jour/)).toBeInTheDocument();

    fireEvent.change(screen.getByLabelText(DAILY_LIMIT), { target: { value: "abc" } });
    expect(
      await screen.findByText("Au-delà, les recherches sont refusées jusqu'au lendemain."),
    ).toBeInTheDocument();
  });

  it("la dépense maximale suit le coût observé ; coût inconnu : indication générique", async () => {
    useServer({ estimated_cost_usd: "0.000250" });
    const { unmount } = renderPanel();
    expect(await screen.findByText(/Dépense maximale ≈ 0,25 \$ par jour/)).toBeInTheDocument();
    unmount();

    useServer({ estimated_cost_usd: "0" });
    renderPanel();
    expect(
      await screen.findByText("Au-delà, les recherches sont refusées jusqu'au lendemain."),
    ).toBeInTheDocument();
  });

  it("le bouton Enregistrer est désactivé tant que rien n'a changé", async () => {
    useServer();
    renderPanel();
    await screen.findByLabelText(USER_LIMIT);
    expect(screen.getByRole("button", { name: "Enregistrer" })).toBeDisabled();

    fireEvent.change(screen.getByLabelText(USER_LIMIT), { target: { value: "8" } });
    await waitFor(() => expect(screen.getByRole("button", { name: "Enregistrer" })).toBeEnabled());
  });

  it("envoie un PATCH avec des nombres, toast de succès et formulaire réinitialisé", async () => {
    useServer();
    let body: unknown = null;
    server.use(
      http.patch(proxyUrl("admin/image-search/settings"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json({
          ...SETTINGS,
          daily_user_limit: 10,
          daily_search_limit: 2500,
        });
      }),
    );
    renderPanel();

    fireEvent.change(await screen.findByLabelText(USER_LIMIT), { target: { value: "10" } });
    fireEvent.change(screen.getByLabelText(DAILY_LIMIT), { target: { value: " 2500 " } });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    expect(
      await screen.findByText("Paramètres de la recherche par image enregistrés."),
    ).toBeInTheDocument();
    expect(body).toEqual({ enabled: true, daily_user_limit: 10, daily_search_limit: 2500 });
    await waitFor(() => expect(screen.getByLabelText(DAILY_LIMIT)).toHaveValue("2500"));
    expect(screen.getByLabelText(USER_LIMIT)).toHaveValue("10");
    await waitFor(() => expect(screen.getByRole("button", { name: "Enregistrer" })).toBeDisabled());
  });

  it("désactive la fonction via l'interrupteur", async () => {
    useServer();
    let body: Record<string, unknown> = {};
    server.use(
      http.patch(proxyUrl("admin/image-search/settings"), async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json({ ...SETTINGS, enabled: false, available: false });
      }),
    );
    renderPanel();

    fireEvent.click(await screen.findByRole("switch", { name: "Activer la recherche par image" }));
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(body.enabled).toBe(false));
    expect(await screen.findByText("Indisponible")).toBeInTheDocument();
  });

  it("valeurs invalides : messages traduits, aucun appel réseau", async () => {
    useServer();
    let called = false;
    server.use(
      http.patch(proxyUrl("admin/image-search/settings"), () => {
        called = true;
        return HttpResponse.json(SETTINGS);
      }),
    );
    renderPanel();

    fireEvent.change(await screen.findByLabelText(USER_LIMIT), { target: { value: "0" } });
    fireEvent.change(screen.getByLabelText(DAILY_LIMIT), { target: { value: "100001" } });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    expect(await screen.findByText("Nombre entier entre 1 et 500.")).toBeInTheDocument();
    expect(screen.getByText("Nombre entier entre 1 et 100 000.")).toBeInTheDocument();
    expect(called).toBe(false);
  });

  it("mappe les erreurs 400 `details` sur les champs", async () => {
    useServer();
    server.use(
      http.patch(proxyUrl("admin/image-search/settings"), () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", {
            daily_user_limit: ["Limite refusée par le serveur."],
            daily_search_limit: ["Plafond refusé par le serveur."],
          }),
          { status: 400 },
        ),
      ),
    );
    renderPanel();

    fireEvent.change(await screen.findByLabelText(USER_LIMIT), { target: { value: "7" } });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    expect(await screen.findByText("Limite refusée par le serveur.")).toBeInTheDocument();
    expect(screen.getByText("Plafond refusé par le serveur.")).toBeInTheDocument();
  });

  it("erreur serveur (500) : toast d'erreur", async () => {
    useServer();
    server.use(
      http.patch(proxyUrl("admin/image-search/settings"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Panne interne."), { status: 500 }),
      ),
    );
    renderPanel();

    fireEvent.change(await screen.findByLabelText(USER_LIMIT), { target: { value: "7" } });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    expect(await screen.findByText("Panne interne.")).toBeInTheDocument();
  });
});

describe("ImageSearchSettingsPanel : activité", () => {
  it("KPI du jour et tableau des périodes", async () => {
    useServer();
    renderPanel();

    const searches = (await screen.findByText("Recherches aujourd'hui")).closest("section");
    expect(searches).toHaveTextContent("20");

    // (20 - 2 - 3 - 5) / (20 - 2) = 10 / 18 = 55,6 % -> 56 %.
    expect(screen.getByText("Articles ressemblants trouvés").closest("section")).toHaveTextContent(
      "56 %",
    );
    // Coût du jour = 0,0020 + 0,0004.
    expect(screen.getByText("Coût du jour").closest("section")).toHaveTextContent(/0,0024\s\$/);
    const credits = screen.getByText("Crédit OpenRouter").closest("section");
    expect(credits).toHaveTextContent(/5\s\$/);
    expect(credits?.querySelector(".text-highlight")).not.toBeNull();

    const table = screen.getByRole("table");
    expect(within(table).getAllByRole("row")).toHaveLength(11); // en-tête + 10 lignes
    const cells = (name: RegExp) =>
      within(within(table).getByRole("row", { name }))
        .getAllByRole("cell")
        .map((c) => c.textContent);
    expect(cells(/^Recherches\b/)).toEqual(["20", "500"]);
    expect(cells(/Clients/)).toEqual(["4", "40"]);
    expect(cells(/Coût des recherches/)).toEqual([
      expect.stringMatching(/^0,002\s\$$/),
      expect.stringMatching(/^0,002\s\$$/),
    ]);
    const latency = cells(/Durée moyenne/);
    expect(latency[0]).toMatch(/^1,5\ss$/);
    expect(latency[1]).toBe("—");
  });

  it("aucune recherche : taux « — »", async () => {
    const empty = { ...TODAY, searches: 0, failed: 0, no_match: 0, approximate: 0 };
    useServer({}, { ...STATS, today: empty });
    renderPanel();
    const card = (await screen.findByText("Articles ressemblants trouvés")).closest("section");
    expect(card).toHaveTextContent("—");
  });

  it("uniquement des échecs : taux « — » (pas de division par zéro)", async () => {
    const failedOnly = { ...TODAY, searches: 3, failed: 3, no_match: 0, approximate: 0 };
    useServer({}, { ...STATS, today: failedOnly });
    renderPanel();
    const card = (await screen.findByText("Articles ressemblants trouvés")).closest("section");
    expect(card).toHaveTextContent("—");
    expect(card).not.toHaveTextContent("NaN");
  });

  it("crédit inconnu : « — »", async () => {
    useServer({}, { ...STATS, credits: null });
    renderPanel();
    const card = (await screen.findByText("Crédit OpenRouter")).closest("section");
    expect(card).toHaveTextContent("—");
  });

  it("crédit sous 2 $ : ton erreur, sinon non", async () => {
    useServer({}, { ...STATS, credits: { total_credits: 10, total_usage: 8.5, remaining: 1.5 } });
    const { unmount } = renderPanel();
    const low = (await screen.findByText("Crédit OpenRouter")).closest("section");
    expect(low).toHaveTextContent(/1,5\s\$/);
    expect(low?.querySelector(".text-error")).not.toBeNull();
    unmount();

    useServer();
    renderPanel();
    const ok = (await screen.findByText("Crédit OpenRouter")).closest("section");
    expect(ok?.querySelector(".text-error")).toBeNull();
  });

  it("erreur des statistiques : message dédié, réglages toujours affichés", async () => {
    server.use(
      http.get(proxyUrl("admin/image-search/settings"), () => HttpResponse.json(SETTINGS)),
      http.get(proxyUrl("admin/image-search/stats"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
    );
    renderPanel();
    expect(
      await screen.findByText("Impossible de charger l'activité de la recherche par image."),
    ).toBeInTheDocument();
    expect(screen.getByLabelText(USER_LIMIT)).toBeInTheDocument();
  });
});

describe("ImageSearchSettingsPanel : index du catalogue", () => {
  it("une ligne par modèle avec barre de progression et compteurs", async () => {
    useServer();
    renderPanel();

    const bars = await screen.findAllByRole("progressbar");
    expect(bars).toHaveLength(2);
    expect(bars[0]).toHaveAttribute("aria-label", "Indexation google/gemini-embedding-2");
    expect(bars[0]).toHaveAttribute("aria-valuenow", "75");
    expect(bars[1]).toHaveAttribute("aria-valuenow", "0"); // total 0
    expect(
      screen.getByText(/150 \/ 200 photos indexées · 40 en attente · 10 en échec/),
    ).toBeInTheDocument();
  });

  it("pourcentage arrondi à l'inférieur", async () => {
    useServer(
      {},
      { ...STATS, index: [{ model: "m", total: 3, indexed: 2, pending: 1, failed: 0 }] },
    );
    renderPanel();
    expect(await screen.findByRole("progressbar")).toHaveAttribute("aria-valuenow", "66");
  });

  it("aucun modèle : message vide", async () => {
    useServer({}, { ...STATS, index: [] });
    renderPanel();
    expect(await screen.findByText("Aucun modèle configuré.")).toBeInTheDocument();
    expect(screen.queryByRole("progressbar")).not.toBeInTheDocument();
  });

  it("« Réessayer les échecs » désactivé sans échec", async () => {
    useServer(
      {},
      { ...STATS, index: [{ model: "m", total: 5, indexed: 5, pending: 0, failed: 0 }] },
    );
    renderPanel();
    expect(await screen.findByRole("button", { name: "Réessayer les échecs" })).toBeDisabled();
  });

  it("« Réessayer les échecs » : POST failed_only true + toast", async () => {
    useServer();
    let body: unknown = null;
    server.use(
      http.post(proxyUrl("admin/image-search/reindex"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json({ reset: 10, index: INDEX });
      }),
    );
    renderPanel();

    fireEvent.click(await screen.findByRole("button", { name: "Réessayer 10 échecs" }));
    expect(await screen.findByText("10 photos remises en file.")).toBeInTheDocument();
    expect(body).toEqual({ failed_only: true });
  });

  it("« Tout réindexer » : annuler n'appelle rien", async () => {
    useServer();
    let called = false;
    server.use(
      http.post(proxyUrl("admin/image-search/reindex"), () => {
        called = true;
        return HttpResponse.json({ reset: 0, index: INDEX });
      }),
    );
    renderPanel();

    fireEvent.click(await screen.findByRole("button", { name: "Tout réindexer" }));
    const dialog = await screen.findByRole("alertdialog");
    expect(within(dialog).getByText("Réindexer tout le catalogue ?")).toBeInTheDocument();
    fireEvent.click(within(dialog).getByRole("button", { name: "Annuler" }));

    await waitFor(() => expect(screen.queryByRole("alertdialog")).not.toBeInTheDocument());
    expect(called).toBe(false);
  });

  it("« Tout réindexer » : confirmer → POST failed_only false, toast, progression mise à jour", async () => {
    useServer();
    let body: unknown = null;
    server.use(
      http.post(proxyUrl("admin/image-search/reindex"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json({
          reset: 200,
          index: [
            { model: "google/gemini-embedding-2", total: 200, indexed: 0, pending: 200, failed: 0 },
            INDEX[1],
          ],
        });
      }),
    );
    renderPanel();

    fireEvent.click(await screen.findByRole("button", { name: "Tout réindexer" }));
    const dialog = await screen.findByRole("alertdialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Tout réindexer" }));

    expect(await screen.findByText("200 photos seront réindexées.")).toBeInTheDocument();
    expect(body).toEqual({ failed_only: false });
    await waitFor(() =>
      expect(screen.getAllByRole("progressbar")[0]).toHaveAttribute("aria-valuenow", "0"),
    );
    expect(
      screen.getByText(/0 \/ 200 photos indexées · 200 en attente · 0 en échec/),
    ).toBeInTheDocument();
    // Plus d'échec : le bouton de reprise est désactivé.
    expect(screen.getByRole("button", { name: "Réessayer les échecs" })).toBeDisabled();
  });

  it("erreur de réindexation : toast d'erreur", async () => {
    useServer();
    server.use(
      http.post(proxyUrl("admin/image-search/reindex"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Réindexation impossible."), { status: 500 }),
      ),
    );
    renderPanel();

    fireEvent.click(await screen.findByRole("button", { name: "Réessayer 10 échecs" }));
    expect(await screen.findByText("Réindexation impossible.")).toBeInTheDocument();
  });

  it("invalide les réglages après réindexation", async () => {
    let settingsCalls = 0;
    server.use(
      http.get(proxyUrl("admin/image-search/settings"), () => {
        settingsCalls += 1;
        return HttpResponse.json(SETTINGS);
      }),
      http.get(proxyUrl("admin/image-search/stats"), () => HttpResponse.json(STATS)),
      http.post(proxyUrl("admin/image-search/reindex"), () =>
        HttpResponse.json({ reset: 10, index: INDEX }),
      ),
    );
    renderPanel();
    fireEvent.click(await screen.findByRole("button", { name: "Réessayer 10 échecs" }));
    await waitFor(() => expect(settingsCalls).toBeGreaterThanOrEqual(2));
  });
});

describe("Onglet « Recherche par image » des paramètres", () => {
  it("est déclaré parmi les onglets", () => {
    expect(SETTINGS_TABS).toContain("image-search");
  });

  it("pointe vers /settings/image-search et marque l'onglet actif", () => {
    navigationState.pathname = "/settings/image-search";
    renderWithProviders(<SettingsTabs />);
    const tab = screen.getByRole("link", { name: "Recherche par image" });
    expect(tab).toHaveAttribute("href", "/settings/image-search");
    expect(tab).toHaveAttribute("aria-current", "page");
    expect(screen.getByRole("link", { name: "Général" })).not.toHaveAttribute("aria-current");
  });
});
