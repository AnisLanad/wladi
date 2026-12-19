import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it, vi } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { TryOnReports } from "@/features/tryon/components/tryon-reports";
import { tryOnKeys } from "@/features/tryon/hooks";
import type { TryOnReport, TryOnReportTab } from "@/features/tryon/types";
import ar from "@/messages/ar.json";
import en from "@/messages/en.json";
import fr from "@/messages/fr.json";

import { apiError, proxyUrl, server } from "../../msw/server";
import { navigationState, routerMock } from "../../setup";
import { renderWithProviders } from "../../utils";

function report(overrides: Partial<TryOnReport> = {}): TryOnReport {
  return {
    id: 7,
    status: "open",
    reason: "distorted",
    reason_label: "Déformée ou ratée",
    comment: "Le visage est déformé.",
    customer: { id: "u1", name: "Amira Kaci", email: "amira@example.com" },
    render: {
      id: "r1",
      image_url: "https://cdn.example.com/r1.webp",
      mannequin: "6-9",
      items: [
        { name: "T-shirt rayé", slot: "top" },
        { name: "Jean slim", slot: "bottom" },
      ],
    },
    created_at: "2026-09-27T10:00:00Z",
    resolved_at: null,
    resolved_by: null,
    ...overrides,
  };
}

const COUNTS: Record<TryOnReportTab, number> = { open: 2, handled: 5, all: 7 };

/** Liste admin ; renvoie les requêtes reçues (pour vérifier les paramètres). */
function mockReports(rows: TryOnReport[] = [report()], counts = COUNTS) {
  const requests: URL[] = [];
  server.use(
    http.get(proxyUrl("admin/tryon/reports"), ({ request }) => {
      requests.push(new URL(request.url));
      return HttpResponse.json({
        data: rows,
        meta: { page: 1, limit: 20, total: rows.length, counts },
      });
    }),
    http.get(proxyUrl("admin/tryon/stats"), () => HttpResponse.json({})),
  );
  return requests;
}

function renderReports() {
  return renderWithProviders(
    <>
      <TryOnReports />
      <Toaster />
    </>,
  );
}

async function openDialog(button = "Examiner") {
  fireEvent.click(await screen.findByRole("button", { name: button }));
  return screen.findByRole("dialog");
}

describe("TryOnReports : liste", () => {
  it("par défaut : onglet « À traiter » (tab=open), tri -created_at, compteurs dans les onglets", async () => {
    const requests = mockReports();
    renderReports();
    await waitFor(() => expect(requests.length).toBeGreaterThan(0));
    expect(requests[0].searchParams.get("tab")).toBe("open");
    expect(requests[0].searchParams.get("sort")).toBe("-created_at");

    const tablist = await screen.findByRole("tablist", { name: "Filtrer les signalements" });
    await waitFor(() =>
      expect(within(tablist).getByRole("tab", { name: "À traiter-(2)" })).toBeInTheDocument(),
    );
    expect(within(tablist).getByRole("tab", { name: "À traiter-(2)" })).toHaveAttribute(
      "aria-selected",
      "true",
    );
    expect(within(tablist).getByRole("tab", { name: "Traités-(5)" })).toHaveAttribute(
      "aria-selected",
      "false",
    );
    expect(within(tablist).getByRole("tab", { name: "Tous-(7)" })).toBeInTheDocument();
  });

  it("onglets sans compteur tant que la liste n'est pas chargée", () => {
    server.use(http.get(proxyUrl("admin/tryon/reports"), () => new Promise(() => {})));
    renderReports();
    expect(screen.getByRole("tab", { name: "À traiter" })).toBeInTheDocument();
    expect(screen.getByRole("tab", { name: "Traités" })).toBeInTheDocument();
    expect(screen.getByRole("tab", { name: "Tous" })).toBeInTheDocument();
  });

  it.each([
    ["handled", "Traités"],
    ["all", "Tous"],
  ])("?tab=%s : l'API reçoit tab=%s et l'onglet est sélectionné", async (tab, label) => {
    navigationState.searchParams = new URLSearchParams(`tab=${tab}`);
    const requests = mockReports();
    renderReports();
    await waitFor(() => expect(requests.length).toBeGreaterThan(0));
    expect(requests.at(-1)!.searchParams.get("tab")).toBe(tab);
    expect(await screen.findByRole("tab", { name: new RegExp(`^${label}`) })).toHaveAttribute(
      "aria-selected",
      "true",
    );
  });

  it("changer d'onglet pousse ?tab= ; « À traiter » l'efface (valeur par défaut)", async () => {
    navigationState.searchParams = new URLSearchParams("tab=all");
    mockReports();
    renderReports();

    fireEvent.click(await screen.findByRole("tab", { name: /^Traités/ }));
    await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
    expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("tab=handled");

    fireEvent.click(screen.getByRole("tab", { name: /^Tous/ }));
    await waitFor(() => expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("tab=all"));

    fireEvent.click(screen.getByRole("tab", { name: /^À traiter/ }));
    await waitFor(() =>
      expect(routerMock.replace.mock.calls.at(-1)?.[0]).not.toContain("tab="),
    );
  });

  it("recherche et tri de l'URL transmis à l'API", async () => {
    navigationState.searchParams = new URLSearchParams("q=amira&sort=reason&page=2");
    const requests = mockReports();
    renderReports();
    await waitFor(() => expect(requests.length).toBeGreaterThan(0));
    const params = requests.at(-1)!.searchParams;
    expect(params.get("q")).toBe("amira");
    expect(params.get("sort")).toBe("reason");
    expect(params.get("page")).toBe("2");
    expect(params.get("tab")).toBe("open");
  });

  it("saisie dans la recherche : met à jour ?q=", async () => {
    mockReports();
    renderReports();
    fireEvent.change(await screen.findByPlaceholderText("Rechercher un client ou un commentaire"), {
      target: { value: "kaci" },
    });
    await waitFor(() => expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("q=kaci"));
  });

  it("clic sur l'en-tête « Motif » : tri poussé dans l'URL ; « Date » et « Statut » triables", async () => {
    mockReports();
    renderReports();
    await screen.findByText("Amira Kaci");
    const table = screen.getByRole("table");
    fireEvent.click(within(table).getByRole("button", { name: /Motif/ }));
    await waitFor(() => expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("sort=reason"));
    fireEvent.click(within(table).getByRole("button", { name: /Statut/ }));
    await waitFor(() => expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("sort=status"));
    expect(within(table).getByRole("button", { name: /Date/ })).toBeInTheDocument();
    // « Image », « Client » et actions : non triables.
    expect(within(table).queryByRole("button", { name: /Client/ })).toBeNull();
    expect(within(table).queryByRole("button", { name: /Image/ })).toBeNull();
  });

  it("export CSV : lien vers admin/tryon/reports avec les filtres courants, sans pagination", async () => {
    navigationState.searchParams = new URLSearchParams("tab=handled&q=amira&page=3");
    mockReports();
    renderReports();
    const link = await screen.findByRole("link", { name: /Exporter/ });
    const href = new URL(link.getAttribute("href")!, "http://localhost:3000");
    expect(href.pathname).toBe("/api/proxy/admin/tryon/reports");
    expect(href.searchParams.get("export")).toBe("csv");
    expect(href.searchParams.get("tab")).toBe("handled");
    expect(href.searchParams.get("q")).toBe("amira");
    expect(href.searchParams.has("page")).toBe(false);
    expect(href.searchParams.has("limit")).toBe(false);
  });

  it("export CSV : onglet par défaut = tab=open", async () => {
    mockReports();
    renderReports();
    const link = await screen.findByRole("link", { name: /Exporter/ });
    expect(link.getAttribute("href")).toContain("admin/tryon/reports?");
    expect(link.getAttribute("href")).toContain("tab=open");
  });

  it("chargement : squelette", () => {
    server.use(http.get(proxyUrl("admin/tryon/reports"), () => new Promise(() => {})));
    renderReports();
    expect(screen.getAllByTestId("data-table-skeleton").length).toBeGreaterThan(0);
    expect(screen.queryByText("Aucun signalement à traiter.")).toBeNull();
  });

  it("vide sur l'onglet « À traiter » : « Aucun signalement à traiter. »", async () => {
    mockReports([]);
    renderReports();
    expect(await screen.findByText("Aucun signalement à traiter.")).toBeInTheDocument();
  });

  it.each(["handled", "all"])("vide sur l'onglet %s : « Aucun signalement. »", async (tab) => {
    navigationState.searchParams = new URLSearchParams(`tab=${tab}`);
    mockReports([]);
    renderReports();
    expect(await screen.findByText("Aucun signalement.")).toBeInTheDocument();
    expect(screen.queryByText("Aucun signalement à traiter.")).toBeNull();
  });

  it("erreur : message puis nouvelle tentative", async () => {
    let calls = 0;
    server.use(
      http.get(proxyUrl("admin/tryon/reports"), () => {
        calls += 1;
        return calls === 1
          ? HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })
          : HttpResponse.json({
              data: [report()],
              meta: { page: 1, limit: 20, total: 1, counts: COUNTS },
            });
      }),
    );
    renderReports();
    expect(await screen.findByText("Impossible de charger les données.")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Réessayer" }));
    expect(await screen.findByText("Amira Kaci")).toBeInTheDocument();
    expect(calls).toBe(2);
  });

  it("ligne : image, articles, motif traduit, commentaire, client, date, statut, action", async () => {
    mockReports([report()]);
    renderReports();
    await screen.findByText("Amira Kaci");
    const table = screen.getByRole("table");
    for (const header of ["Image", "Motif", "Client", "Date", "Statut"]) {
      expect(
        within(table).getByRole("columnheader", { name: new RegExp(header) }),
      ).toBeInTheDocument();
    }
    const row = within(table).getAllByRole("row")[1];
    const image = within(row).getByAltText("T-shirt rayé · Jean slim");
    expect(image.getAttribute("src")).toContain("cdn.example.com/r1.webp");
    expect(within(row).getByText("T-shirt rayé · Jean slim")).toBeInTheDocument();
    expect(within(row).getByText("Déformée ou ratée")).toBeInTheDocument();
    expect(within(row).getByText("Le visage est déformé.")).toBeInTheDocument();
    expect(within(row).getByText("Amira Kaci")).toBeInTheDocument();
    expect(within(row).getByText("amira@example.com")).toBeInTheDocument();
    expect(within(row).getByText(/27 sept/)).toBeInTheDocument();
    expect(within(row).getByText("À traiter")).toBeInTheDocument();
    expect(within(row).getByRole("button", { name: "Examiner" })).toBeInTheDocument();
    expect(within(row).queryByRole("button", { name: "Voir" })).toBeNull();
  });

  it("motifs traduits et statuts traités ; « Voir » pour un signalement traité", async () => {
    mockReports([
      report({ id: 1, reason: "inappropriate", comment: "", status: "kept" }),
      report({ id: 2, reason: "inaccurate", status: "withdrawn" }),
      report({ id: 3, reason: "other" }),
    ]);
    renderReports();
    await screen.findAllByText("Amira Kaci");
    const table = screen.getByRole("table");
    expect(within(table).getByText("Choquante ou inappropriée")).toBeInTheDocument();
    expect(within(table).getByText("Ne ressemble pas aux articles")).toBeInTheDocument();
    expect(within(table).getByText("Autre problème")).toBeInTheDocument();
    expect(within(table).getByText("Image gardée")).toBeInTheDocument();
    expect(within(table).getByText("Image retirée")).toBeInTheDocument();
    expect(within(table).getAllByRole("button", { name: "Voir" })).toHaveLength(2);
    expect(within(table).getAllByRole("button", { name: "Examiner" })).toHaveLength(1);
  });

  it("image retirée : pictogramme « Image retirée », aucune <img>", async () => {
    mockReports([
      report({
        status: "withdrawn",
        render: { ...report().render, image_url: null },
      }),
    ]);
    renderReports();
    await screen.findByText("Amira Kaci");
    const row = within(screen.getByRole("table")).getAllByRole("row")[1];
    expect(within(row).getByRole("img", { name: "Image retirée" })).toBeInTheDocument();
    expect(row.querySelector("img")).toBeNull();
  });
});

describe("TryOnReports : dialogue de décision", () => {
  it("détails : motif, commentaire, client (mailto), articles + mannequin, date, statut", async () => {
    mockReports();
    renderReports();
    const dialog = await openDialog();

    expect(within(dialog).getByRole("heading", { name: "Déformée ou ratée" })).toBeInTheDocument();
    expect(within(dialog).getByText(/27 sept/)).toBeInTheDocument();
    expect(within(dialog).getByText("À traiter")).toBeInTheDocument();
    expect(within(dialog).getByText("Commentaire")).toBeInTheDocument();
    expect(within(dialog).getByText("Le visage est déformé.")).toBeInTheDocument();
    expect(within(dialog).getByText("Amira Kaci")).toBeInTheDocument();
    expect(within(dialog).getByRole("link", { name: "amira@example.com" })).toHaveAttribute(
      "href",
      "mailto:amira@example.com",
    );
    expect(
      within(dialog).getByText("T-shirt rayé · Jean slim (mannequin 6-9 ans)"),
    ).toBeInTheDocument();
    expect(within(dialog).getByAltText("T-shirt rayé · Jean slim")).toBeInTheDocument();
    expect(within(dialog).queryByText("Traité")).toBeNull();
    expect(within(dialog).getByText(/Retirer l'image la supprime définitivement/)).toBeInTheDocument();
    expect(within(dialog).getByRole("button", { name: "Garder l'image" })).toBeEnabled();
    expect(within(dialog).getByRole("button", { name: "Retirer l'image" })).toBeEnabled();
  });

  it("sans commentaire : « Aucun commentaire. »", async () => {
    mockReports([report({ comment: "" })]);
    renderReports();
    const dialog = await openDialog();
    expect(within(dialog).getByText("Aucun commentaire.")).toBeInTheDocument();
  });

  it("signalement traité : date et auteur du traitement, aucun bouton de décision", async () => {
    mockReports([
      report({
        status: "withdrawn",
        resolved_at: "2026-09-28T09:00:00Z",
        resolved_by: "admin@demo.app",
        render: { ...report().render, image_url: null },
      }),
    ]);
    renderReports();
    const dialog = await openDialog("Voir");

    expect(within(dialog).getByText("Traité")).toBeInTheDocument();
    expect(within(dialog).getByText(/28 sept.*par admin@demo\.app/)).toBeInTheDocument();
    expect(within(dialog).getByRole("img", { name: "Image retirée" })).toBeInTheDocument();
    expect(within(dialog).queryByRole("button", { name: "Garder l'image" })).toBeNull();
    expect(within(dialog).queryByRole("button", { name: "Retirer l'image" })).toBeNull();
    expect(within(dialog).queryByText(/Retirer l'image la supprime/)).toBeNull();
  });

  it("traité sans auteur : « — » à la place", async () => {
    mockReports([
      report({ status: "kept", resolved_at: "2026-09-28T09:00:00Z", resolved_by: null }),
    ]);
    renderReports();
    const dialog = await openDialog("Voir");
    expect(within(dialog).getByText(/par —/)).toBeInTheDocument();
  });

  it("« Garder l'image » : PATCH {status:'kept'}, toast, fermeture, liste et stats relues", async () => {
    const requests = mockReports();
    let handled = false;
    let body: unknown = null;
    let patchedUrl = "";
    server.use(
      http.patch(proxyUrl("admin/tryon/reports/7"), async ({ request }) => {
        body = await request.json();
        patchedUrl = request.url;
        handled = true;
        return HttpResponse.json(report({ status: "kept", resolved_at: "2026-09-28T09:00:00Z" }));
      }),
    );
    const { queryClient } = renderReports();
    const invalidate = vi.spyOn(queryClient, "invalidateQueries");
    // Cache de statistiques existant (monté ailleurs dans le panneau) : doit être invalidé.
    queryClient.setQueryData(tryOnKeys.stats(), {});
    await screen.findByText("Amira Kaci");
    const before = requests.length;

    const dialog = await openDialog();
    fireEvent.click(within(dialog).getByRole("button", { name: "Garder l'image" }));

    expect(await screen.findByText("Image gardée, signalement traité.")).toBeInTheDocument();
    expect(body).toEqual({ status: "kept" });
    expect(patchedUrl).toContain("/admin/tryon/reports/7");
    expect(handled).toBe(true);
    await waitFor(() => expect(screen.queryByRole("dialog")).toBeNull());
    await waitFor(() => expect(requests.length).toBeGreaterThan(before));
    expect(invalidate).toHaveBeenCalledWith({ queryKey: tryOnKeys.reports() });
    expect(invalidate).toHaveBeenCalledWith({ queryKey: tryOnKeys.stats() });
    // Statistiques (derniers rendus) marquées périmées : relues par le panneau, qui les observe.
    await waitFor(() => expect(queryClient.getQueryState(tryOnKeys.stats())?.isInvalidated).toBe(true));
  });

  it("« Retirer l'image » : PATCH {status:'withdrawn'}, toast et fermeture", async () => {
    mockReports();
    let body: unknown = null;
    server.use(
      http.patch(proxyUrl("admin/tryon/reports/7"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(report({ status: "withdrawn" }));
      }),
    );
    renderReports();
    const dialog = await openDialog();
    fireEvent.click(within(dialog).getByRole("button", { name: "Retirer l'image" }));

    expect(await screen.findByText("Image retirée, signalement traité.")).toBeInTheDocument();
    expect(body).toEqual({ status: "withdrawn" });
    await waitFor(() => expect(screen.queryByRole("dialog")).toBeNull());
  });

  it("la liste relue reflète la décision (le signalement quitte l'onglet « À traiter »)", async () => {
    let rows = [report()];
    server.use(
      http.get(proxyUrl("admin/tryon/reports"), () =>
        HttpResponse.json({
          data: rows,
          meta: { page: 1, limit: 20, total: rows.length, counts: COUNTS },
        }),
      ),
      http.get(proxyUrl("admin/tryon/stats"), () => HttpResponse.json({})),
      http.patch(proxyUrl("admin/tryon/reports/7"), () => {
        rows = [];
        return HttpResponse.json(report({ status: "kept" }));
      }),
    );
    renderReports();
    const dialog = await openDialog();
    fireEvent.click(within(dialog).getByRole("button", { name: "Garder l'image" }));
    expect(await screen.findByText("Aucun signalement à traiter.")).toBeInTheDocument();
  });

  it("erreur API (409 TRYON_REPORT_RESOLVED) : toast d'erreur, dialogue toujours ouvert", async () => {
    mockReports();
    server.use(
      http.patch(proxyUrl("admin/tryon/reports/7"), () =>
        HttpResponse.json(
          apiError("TRYON_REPORT_RESOLVED", "Ce signalement a déjà été traité."),
          { status: 409 },
        ),
      ),
    );
    renderReports();
    const dialog = await openDialog();
    fireEvent.click(within(dialog).getByRole("button", { name: "Retirer l'image" }));

    expect(await screen.findByText("Ce signalement a déjà été traité.")).toBeInTheDocument();
    expect(screen.getByRole("dialog")).toBeInTheDocument();
    expect(screen.queryByText("Image retirée, signalement traité.")).toBeNull();
    // Les boutons redeviennent disponibles pour une nouvelle tentative.
    await waitFor(() =>
      expect(within(screen.getByRole("dialog")).getByRole("button", { name: "Garder l'image" })).toBeEnabled(),
    );
  });

  it("erreur réseau sans message API : message générique d'enregistrement", async () => {
    mockReports();
    server.use(http.patch(proxyUrl("admin/tryon/reports/7"), () => HttpResponse.error()));
    renderReports();
    const dialog = await openDialog();
    fireEvent.click(within(dialog).getByRole("button", { name: "Garder l'image" }));
    expect(await screen.findByText(/L'enregistrement a échoué|Impossible/)).toBeInTheDocument();
    expect(screen.getByRole("dialog")).toBeInTheDocument();
  });

  it("boutons désactivés pendant l'envoi", async () => {
    mockReports();
    let release: () => void = () => {};
    const gate = new Promise<void>((resolve) => {
      release = resolve;
    });
    server.use(
      http.patch(proxyUrl("admin/tryon/reports/7"), async () => {
        await gate;
        return HttpResponse.json(report({ status: "kept" }));
      }),
    );
    renderReports();
    const dialog = await openDialog();
    fireEvent.click(within(dialog).getByRole("button", { name: "Garder l'image" }));

    await waitFor(() =>
      expect(within(dialog).getByRole("button", { name: "Garder l'image" })).toBeDisabled(),
    );
    expect(within(dialog).getByRole("button", { name: "Retirer l'image" })).toBeDisabled();

    release();
    await waitFor(() => expect(screen.queryByRole("dialog")).toBeNull());
  });

  it("fermer le dialogue (Échap) sans décider : aucun appel PATCH", async () => {
    mockReports();
    let patched = false;
    server.use(
      http.patch(proxyUrl("admin/tryon/reports/7"), () => {
        patched = true;
        return HttpResponse.json(report());
      }),
    );
    renderReports();
    const dialog = await openDialog();
    fireEvent.keyDown(dialog, { key: "Escape" });
    await waitFor(() => expect(screen.queryByRole("dialog")).toBeNull());
    expect(patched).toBe(false);
  });
});

function keys(value: unknown, prefix = ""): string[] {
  if (value === null || typeof value !== "object") return [prefix];
  return Object.entries(value).flatMap(([key, child]) =>
    keys(child, prefix ? `${prefix}.${key}` : key),
  );
}

describe("i18n settings.tryon.reports", () => {
  const reference = keys(fr.settings.tryon.reports).sort();

  it.each([
    ["en", en],
    ["ar", ar],
  ])("mêmes clés en fr et %s", (_name, messages) => {
    expect(keys(messages.settings.tryon.reports).sort()).toEqual(reference);
  });

  it.each([
    ["fr", fr],
    ["en", en],
    ["ar", ar],
  ])("%s : aucune valeur vide, placeholders ICU conservés", (_name, messages) => {
    const reports = messages.settings.tryon.reports as Record<string, unknown>;
    const flat = keys(reports).map((key) =>
      key.split(".").reduce<unknown>((acc, part) => (acc as Record<string, unknown>)[part], reports),
    );
    for (const value of flat) expect(String(value).trim()).not.toBe("");
    const meta = messages.settings.tryon.reports.itemsMeta;
    expect(meta).toContain("{items}");
    expect(meta).toContain("{mannequin}");
    const resolved = messages.settings.tryon.reports.resolvedMeta;
    expect(resolved).toContain("{date}");
    expect(resolved).toContain("{admin}");
  });

  it("un motif et un statut traduits pour chaque valeur de l'API", () => {
    for (const messages of [fr, en, ar]) {
      const reports = messages.settings.tryon.reports;
      expect(Object.keys(reports.reasons).sort()).toEqual(
        ["distorted", "inaccurate", "inappropriate", "other"],
      );
      expect(Object.keys(reports.status).sort()).toEqual(["kept", "open", "withdrawn"]);
      expect(Object.keys(reports.tabs).sort()).toEqual(["all", "handled", "open"]);
    }
  });
});
