import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { CampaignHistory } from "@/features/notifications/components/campaign-history";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { campaign } from "./fixtures";

const URL_LIST = proxyUrl("admin/campaigns");
const COUNTS = { draft: 0, scheduled: 1, sent: 1, cancelled: 0 };

function mockList(rows = [campaign(), campaign({ id: 2, title: "À venir", status: "scheduled", scheduled_at: "2030-01-01T09:00:00Z", sent_at: null, recipients_count: 0, pushed_count: 0 })], total = rows.length) {
  server.use(
    http.get(URL_LIST, () =>
      HttpResponse.json({ data: rows, meta: { page: 1, limit: 5, total, counts: COUNTS } }),
    ),
  );
}

function renderHistory() {
  return renderWithProviders(
    <>
      <CampaignHistory />
      <Toaster />
    </>,
  );
}

describe("CampaignHistory", () => {
  it("liste les campagnes avec statut, audience et destinataires / push", async () => {
    mockList();
    renderHistory();
    expect(await screen.findByText("Soldes d'été")).toBeInTheDocument();
    expect(screen.getByText("Envoyée")).toBeInTheDocument();
    expect(screen.getByText("Programmée")).toBeInTheDocument();
    expect(screen.getAllByText("Tous les utilisateurs")).toHaveLength(2);
    expect(screen.getByText("120 · 100 push")).toBeInTheDocument();
  });

  it("état vide", async () => {
    mockList([]);
    renderHistory();
    expect(await screen.findByText("Aucune campagne pour le moment.")).toBeInTheDocument();
  });

  it("erreur : bouton Réessayer relance la requête", async () => {
    let fail = true;
    server.use(
      http.get(URL_LIST, () =>
        fail
          ? HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })
          : HttpResponse.json({ data: [campaign()], meta: { page: 1, limit: 5, total: 1, counts: COUNTS } }),
      ),
    );
    renderHistory();
    const retry = await screen.findByRole("button", { name: "Réessayer" });
    fail = false;
    fireEvent.click(retry);
    expect(await screen.findByText("Soldes d'été")).toBeInTheDocument();
  });

  it("le bouton d'annulation n'existe que pour les campagnes programmées", async () => {
    mockList();
    renderHistory();
    await screen.findByText("À venir");
    expect(screen.getAllByRole("button", { name: "Annuler l'envoi" })).toHaveLength(1);
  });

  it("annuler : confirmation puis POST cancel et toast", async () => {
    mockList();
    let cancelled = false;
    server.use(
      http.post(proxyUrl("admin/campaigns/2/cancel"), () => {
        cancelled = true;
        return HttpResponse.json(campaign({ id: 2, status: "cancelled" }));
      }),
    );
    renderHistory();
    await screen.findByText("À venir");
    fireEvent.click(screen.getByRole("button", { name: "Annuler l'envoi" }));
    const dialog = await screen.findByRole("alertdialog");
    expect(dialog).toHaveTextContent("La campagne « À venir » ne sera pas envoyée.");
    expect(cancelled).toBe(false);
    fireEvent.click(within(dialog).getByRole("button", { name: "Annuler l'envoi" }));
    expect(await screen.findByText("Envoi annulé.")).toBeInTheDocument();
    expect(cancelled).toBe(true);
  });

  it("fermer la confirmation (Retour) n'annule rien", async () => {
    mockList();
    let cancelled = false;
    server.use(
      http.post(proxyUrl("admin/campaigns/2/cancel"), () => {
        cancelled = true;
        return HttpResponse.json(campaign());
      }),
    );
    renderHistory();
    await screen.findByText("À venir");
    fireEvent.click(screen.getByRole("button", { name: "Annuler l'envoi" }));
    const dialog = await screen.findByRole("alertdialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Retour" }));
    await waitFor(() => expect(screen.queryByRole("alertdialog")).not.toBeInTheDocument());
    expect(cancelled).toBe(false);
  });

  it("annulation refusée (409) : toast d'erreur", async () => {
    mockList();
    server.use(
      http.post(proxyUrl("admin/campaigns/2/cancel"), () =>
        HttpResponse.json(apiError("CAMPAIGN_NOT_EDITABLE", "Déjà envoyée ou annulée."), {
          status: 409,
        }),
      ),
    );
    renderHistory();
    await screen.findByText("À venir");
    fireEvent.click(screen.getByRole("button", { name: "Annuler l'envoi" }));
    const dialog = await screen.findByRole("alertdialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Annuler l'envoi" }));
    expect(await screen.findByText("Déjà envoyée ou annulée.")).toBeInTheDocument();
  });

  it("pagination affichée seulement au-delà de 5 campagnes", async () => {
    mockList([campaign()], 12);
    renderHistory();
    await screen.findByText("Soldes d'été");
    expect(screen.getByRole("button", { name: /suivant|next|page suivante/i })).toBeInTheDocument();
  });
});
