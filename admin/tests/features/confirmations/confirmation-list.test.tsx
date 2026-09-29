import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { ConfirmationList } from "@/features/confirmations/components/confirmation-list";

import { navigationState, routerMock } from "../../setup";
import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { mockWilayas } from "../orders/fixtures";
import { confirmationDetail, confirmationRow } from "./fixtures";

const COUNTS = { all: 6, waiting: 3, confirmed: 2, cancelled: 1, reminders: 4 };

function mockList(
  rows = [confirmationRow()],
  meta: Record<string, unknown> = { counts: COUNTS, reminders_due: 0, treated_session: 0 },
) {
  mockWilayas();
  const requests: URL[] = [];
  server.use(
    http.get(proxyUrl("admin/confirmations"), ({ request }) => {
      requests.push(new URL(request.url));
      return HttpResponse.json({
        data: rows,
        meta: { page: 1, limit: 20, total: rows.length, ...meta },
      });
    }),
  );
  return requests;
}

function renderList() {
  return renderWithProviders(
    <>
      <ConfirmationList />
      <Toaster />
    </>,
  );
}

describe("ConfirmationList", () => {
  it("4 KPI alimentés par meta.counts", async () => {
    mockList();
    renderList();
    await screen.findByText("Amine Benali");
    for (const value of ["3", "2", "1", "4"]) {
      expect(screen.getByText(value), value).toBeInTheDocument();
    }
  });

  it("KPI « — » tant que les compteurs sont absents", async () => {
    mockList([confirmationRow()], {});
    renderList();
    await screen.findByText("Amine Benali");
    expect(screen.getAllByText("—").length).toBeGreaterThanOrEqual(4);
  });

  it("colonnes : numéro (lien), client, téléphone tel:, wilaya, total, statut, Appeler", async () => {
    mockList([
      confirmationRow(),
      confirmationRow({
        id: "o2",
        number: "CMD-2026-000002",
        customer_name: "Sara Kaci",
        customer_phone: "+213661000000",
        wilaya: "Oran",
        total: "12500.00",
        confirmation_status: "confirmed",
        status: "confirmed",
      }),
    ]);
    renderList();
    expect(await screen.findByRole("link", { name: "#CMD-2026-000001" })).toHaveAttribute(
      "href",
      "/confirmations/o1",
    );
    expect(screen.getByRole("link", { name: "+213550123456" })).toHaveAttribute(
      "href",
      "tel:+213550123456",
    );
    expect(screen.getByText("Sara Kaci")).toBeInTheDocument();
    expect(screen.getByText("Oran")).toBeInTheDocument();
    expect(screen.getByText(/12\s?500,00 DZD/)).toBeInTheDocument();
    // « Appeler » seulement pour les commandes encore reçues
    expect(screen.getAllByRole("button", { name: /Appeler/ })).toHaveLength(1);
  });

  it("statut Rappel : date du rappel ; tentatives affichées sauf confirmée", async () => {
    mockList([
      confirmationRow({
        confirmation_status: "reminder",
        next_callback_at: "2026-09-30T09:20:00Z",
        confirmation_attempts: 2,
      }),
      confirmationRow({
        id: "o2",
        number: "CMD-2026-000002",
        confirmation_status: "confirmed",
        status: "confirmed",
        confirmation_attempts: 1,
      }),
    ]);
    renderList();
    await screen.findByText("Rappel");
    expect(screen.getByText("2 tentatives")).toBeInTheDocument();
    expect(screen.queryByText("1 tentative")).not.toBeInTheDocument();
    expect(screen.getByText(/30 sept/)).toBeInTheDocument();
  });

  it("commande verrouillée : titre du bouton Appeler", async () => {
    mockList([confirmationRow({ locked_by: "autre@lajouzi.dz" })]);
    renderList();
    expect(await screen.findByRole("button", { name: /Appeler/ })).toHaveAttribute(
      "title",
      "En cours de traitement par autre@lajouzi.dz",
    );
  });

  it("onglets avec compteurs (« Toutes » sans compteur)", async () => {
    mockList();
    renderList();
    const tablist = await screen.findByRole("tablist", { name: "Filtrer les confirmations" });
    await waitFor(() =>
      expect(within(tablist).getByRole("tab", { name: /En attente-\(3\)/ })).toBeInTheDocument(),
    );
    expect(within(tablist).getByRole("tab", { name: /Rappels-\(4\)/ })).toBeInTheDocument();
    expect(within(tablist).getByRole("tab", { name: /Confirmées-\(2\)/ })).toBeInTheDocument();
    expect(within(tablist).getByRole("tab", { name: /Annulées-\(1\)/ })).toBeInTheDocument();
    expect(within(tablist).getByRole("tab", { name: "Toutes" })).toBeInTheDocument();
  });

  it("changer d'onglet pousse ?tab=", async () => {
    mockList();
    renderList();
    fireEvent.click(await screen.findByRole("tab", { name: /Rappels/ }));
    await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
    expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("tab=reminders");
  });

  it("lit tab / q depuis l'URL et les envoie à l'API (tri par défaut vide)", async () => {
    navigationState.searchParams = new URLSearchParams("tab=waiting&q=amine");
    const requests = mockList();
    renderList();
    await waitFor(() => expect(requests.length).toBeGreaterThan(0));
    const params = requests.at(-1)!.searchParams;
    expect(params.get("tab")).toBe("waiting");
    expect(params.get("q")).toBe("amine");
    expect(params.has("sort")).toBe(false);
  });

  it("« Traitées aujourd'hui - (n) » depuis meta.treated_session", async () => {
    mockList([confirmationRow()], { counts: COUNTS, treated_session: 7 });
    renderList();
    expect(await screen.findByText("Traitées aujourd'hui - (7)")).toBeInTheDocument();
  });

  it("bandeau des rappels échus (pluriel)", async () => {
    mockList([confirmationRow()], { counts: COUNTS, reminders_due: 2 });
    renderList();
    expect(await screen.findByText("2 rappels à effectuer maintenant.")).toBeInTheDocument();
  });

  it("pas de bandeau sans rappel échu", async () => {
    mockList();
    renderList();
    await screen.findByText("Amine Benali");
    expect(screen.queryByText(/rappel.* à effectuer/)).not.toBeInTheDocument();
  });

  it("bouton Exporter : lien CSV avec les filtres courants", async () => {
    navigationState.searchParams = new URLSearchParams("tab=waiting");
    mockList();
    renderList();
    const href = (await screen.findByRole("link", { name: /Exporter/ })).getAttribute("href")!;
    expect(href).toContain("admin/confirmations");
    expect(href).toContain("export=csv");
    expect(href).toContain("tab=waiting");
    expect(href).not.toContain("page=");
  });

  it("clic sur une ligne reçue : fiche d'appel ; sinon fiche commande", async () => {
    mockList([
      confirmationRow(),
      confirmationRow({ id: "o2", customer_name: "Sara Kaci", status: "confirmed" }),
    ]);
    renderList();
    fireEvent.click(await screen.findByText("Amine Benali"));
    expect(routerMock.push).toHaveBeenCalledWith("/confirmations/o1");
    fireEvent.click(screen.getByText("Sara Kaci"));
    expect(routerMock.push).toHaveBeenCalledWith("/orders/o2");
  });

  it("bouton Appeler ouvre la fiche", async () => {
    mockList();
    renderList();
    fireEvent.click(await screen.findByRole("button", { name: /Appeler/ }));
    expect(routerMock.push).toHaveBeenCalledWith("/confirmations/o1");
  });

  it("état vide", async () => {
    mockList([]);
    renderList();
    expect(await screen.findByText("Aucune commande dans cet onglet.")).toBeInTheDocument();
  });

  it("erreur API : « Réessayer » recharge", async () => {
    mockWilayas();
    let fail = true;
    server.use(
      http.get(proxyUrl("admin/confirmations"), () =>
        fail
          ? HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })
          : HttpResponse.json({
              data: [confirmationRow()],
              meta: { page: 1, limit: 20, total: 1, counts: COUNTS },
            }),
      ),
    );
    renderList();
    const retry = await screen.findByRole("button", { name: "Réessayer" });
    fail = false;
    fireEvent.click(retry);
    expect(await screen.findByText("Amine Benali")).toBeInTheDocument();
  });

  describe("Lancer la file d'appels", () => {
    it("navigue vers la première commande en mode file", async () => {
      mockList();
      server.use(
        http.get(proxyUrl("admin/confirmations/next"), () =>
          HttpResponse.json({ order: confirmationDetail({ id: "o5" }), remaining: 3 }),
        ),
      );
      renderList();
      await screen.findByText("Amine Benali");
      fireEvent.click(screen.getByRole("button", { name: /Lancer la file d'appels/ }));
      await waitFor(() =>
        expect(routerMock.push).toHaveBeenCalledWith("/confirmations/o5?queue=1"),
      );
    });

    it("file vide : toast, pas de navigation", async () => {
      mockList();
      server.use(
        http.get(proxyUrl("admin/confirmations/next"), () =>
          HttpResponse.json({ order: null, remaining: 0 }),
        ),
      );
      renderList();
      await screen.findByText("Amine Benali");
      fireEvent.click(screen.getByRole("button", { name: /Lancer la file d'appels/ }));
      expect(
        await screen.findByText("Aucune commande à appeler pour le moment."),
      ).toBeInTheDocument();
      expect(routerMock.push).not.toHaveBeenCalled();
    });

    it("erreur API : toast d'erreur", async () => {
      mockList();
      server.use(
        http.get(proxyUrl("admin/confirmations/next"), () =>
          HttpResponse.json(apiError("SERVER_ERROR", "Panne serveur."), { status: 500 }),
        ),
      );
      renderList();
      await screen.findByText("Amine Benali");
      fireEvent.click(screen.getByRole("button", { name: /Lancer la file d'appels/ }));
      expect(await screen.findByText("Panne serveur.")).toBeInTheDocument();
      expect(routerMock.push).not.toHaveBeenCalled();
    });
  });
});
