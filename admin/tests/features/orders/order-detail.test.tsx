import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { OrderDetail } from "@/features/orders/components/order-detail";
import type { AdminOrder } from "@/features/orders/types";
import { Toaster } from "@/components/ui/sonner";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { actions, order, receipt, TIMELINE } from "./fixtures";

function mockOrder(data: AdminOrder) {
  server.use(http.get(proxyUrl("admin/orders/o1"), () => HttpResponse.json(data)));
}

function renderDetail() {
  return renderWithProviders(
    <>
      <OrderDetail orderId="o1" />
      <Toaster />
    </>,
  );
}

describe("OrderDetail", () => {
  it("chargement : skeleton", () => {
    server.use(http.get(proxyUrl("admin/orders/o1"), () => new Promise(() => {})));
    const { container } = renderDetail();
    expect(container.querySelectorAll('[data-slot="skeleton"]').length).toBeGreaterThan(0);
  });

  it("erreur : message puis « Réessayer »", async () => {
    let fail = true;
    server.use(
      http.get(proxyUrl("admin/orders/o1"), () =>
        fail
          ? HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })
          : HttpResponse.json(order()),
      ),
    );
    renderDetail();
    expect(await screen.findByText("Impossible de charger la commande.")).toBeInTheDocument();
    fail = false;
    fireEvent.click(screen.getByRole("button", { name: "Réessayer" }));
    expect(await screen.findAllByText(/CMD-2026-000001/)).not.toHaveLength(0);
  });

  it("affiche client, détails, produits et totaux", async () => {
    mockOrder(order({ tracking_number: "YAL-77", notes: "Sonner deux fois" }));
    renderDetail();
    expect(await screen.findByText("Informations client")).toBeInTheDocument();
    expect(screen.getByText("Amine Benali")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "+213550123456" })).toHaveAttribute(
      "href",
      "tel:+213550123456",
    );
    expect(screen.getByText(/3 commande\(s\), 1 livrée\(s\), 0 annulée\(s\)/)).toBeInTheDocument();
    expect(screen.getByText("12 rue Didouche, Alger Centre, Alger, 16000")).toBeInTheDocument();
    expect(screen.getByText("YAL-77")).toBeInTheDocument();
    expect(screen.getByText("Sonner deux fois")).toBeInTheDocument();
    expect(screen.getByText("T-shirt")).toBeInTheDocument();
    expect(screen.getByText("×2")).toBeInTheDocument();
    expect(screen.getByText(/2\s?600,00 DZD/)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: /Exporter le bon/ })).toHaveAttribute(
      "href",
      expect.stringContaining("admin/orders/o1/receipt.pdf"),
    );
  });

  it("remise affichée seulement si > 0", async () => {
    mockOrder(order({ discount: "150.00", discount_label: "Back to school" }));
    renderDetail();
    expect(await screen.findByText("Remise (Back to school)")).toBeInTheDocument();
  });

  it("commande reçue : « Confirmer » et « Annuler » seulement", async () => {
    mockOrder(order());
    renderDetail();
    expect(await screen.findByRole("button", { name: "Confirmer la commande" })).toBeEnabled();
    expect(screen.getByRole("button", { name: "Annuler la commande" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Passer en préparation" })).toBeNull();
    expect(screen.queryByRole("button", { name: /Expédier/ })).toBeNull();
  });

  it("confirmer appelle POST /confirm, met à jour l'écran et affiche un toast", async () => {
    let called = 0;
    mockOrder(order());
    server.use(
      http.post(proxyUrl("admin/orders/o1/confirm"), () => {
        called++;
        return HttpResponse.json(
          order({
            status: "confirmed",
            actions: actions({ confirm: false, next_statuses: ["preparing"] }),
          }),
        );
      }),
    );
    renderDetail();
    fireEvent.click(await screen.findByRole("button", { name: "Confirmer la commande" }));
    expect(await screen.findByText("Commande confirmée.")).toBeInTheDocument();
    expect(called).toBe(1);
    expect(await screen.findByRole("button", { name: "Passer en préparation" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Confirmer la commande" })).toBeNull();
  });

  it("échec de l'action : toast d'erreur avec le message de l'API", async () => {
    mockOrder(order());
    server.use(
      http.post(proxyUrl("admin/orders/o1/confirm"), () =>
        HttpResponse.json(apiError("INVALID_TRANSITION", "Transition impossible."), {
          status: 422,
        }),
      ),
    );
    renderDetail();
    fireEvent.click(await screen.findByRole("button", { name: "Confirmer la commande" }));
    expect(await screen.findByText("Transition impossible.")).toBeInTheDocument();
  });

  it("annulation : le motif est obligatoire (aucun appel sans motif)", async () => {
    let called = 0;
    mockOrder(order());
    server.use(
      http.post(proxyUrl("admin/orders/o1/cancel"), () => {
        called++;
        return HttpResponse.json(order({ status: "cancelled" }));
      }),
    );
    renderDetail();
    fireEvent.click(await screen.findByRole("button", { name: "Annuler la commande" }));
    const dialog = await screen.findByRole("dialog");
    expect(within(dialog).getByText("Annuler la commande CMD-2026-000001 ?")).toBeInTheDocument();
    fireEvent.click(within(dialog).getByRole("button", { name: "Annuler la commande" }));
    expect(await within(dialog).findByText("Ce champ est obligatoire.")).toBeInTheDocument();
    expect(called).toBe(0);
  });

  it("annulation avec motif : POST /cancel {reason}, dialogue fermé, statut Annulée", async () => {
    let body: unknown;
    mockOrder(order());
    server.use(
      http.post(proxyUrl("admin/orders/o1/cancel"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(
          order({
            status: "cancelled",
            cancelled_by: "admin",
            cancel_note: "Client injoignable",
            actions: actions({ confirm: false, cancel: false, next_statuses: [] }),
            timeline: [
              TIMELINE[0],
              { status: "cancelled", label: "Annulée", at: "2026-09-28T09:00:00Z", done: true },
            ],
          }),
        );
      }),
    );
    renderDetail();
    fireEvent.click(await screen.findByRole("button", { name: "Annuler la commande" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText(/Motif de l'annulation/), {
      target: { value: "Client injoignable" },
    });
    fireEvent.click(within(dialog).getByRole("button", { name: "Annuler la commande" }));
    await waitFor(() => expect(body).toEqual({ reason: "Client injoignable" }));
    expect(await screen.findByText("Commande annulée.")).toBeInTheDocument();
    await waitFor(() => expect(screen.queryByRole("dialog")).toBeNull());
    expect(await screen.findByText(/Annulée par l'équipe/)).toBeInTheDocument();
    expect(screen.getByText(/Client injoignable/)).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Annuler la commande" })).toBeNull();
  });

  it("échec de l'annulation : le dialogue reste ouvert", async () => {
    mockOrder(order());
    server.use(
      http.post(proxyUrl("admin/orders/o1/cancel"), () =>
        HttpResponse.json(apiError("ORDER_NOT_CANCELLABLE", "Trop tard."), { status: 422 }),
      ),
    );
    renderDetail();
    fireEvent.click(await screen.findByRole("button", { name: "Annuler la commande" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText(/Motif de l'annulation/), {
      target: { value: "x" },
    });
    fireEvent.click(within(dialog).getByRole("button", { name: "Annuler la commande" }));
    expect(await screen.findByText("Trop tard.")).toBeInTheDocument();
    expect(screen.getByRole("dialog")).toBeInTheDocument();
  });

  it("paiement bloqué : avertissement, lien vers les validations, préparation désactivée", async () => {
    mockOrder(
      order({
        status: "confirmed",
        payment_method: "bank_transfer",
        payment_status: "pending",
        actions: actions({
          confirm: false,
          next_statuses: ["preparing"],
          payment_blocked: true,
        }),
      }),
    );
    renderDetail();
    expect(
      await screen.findByText(/Le reçu de paiement doit être approuvé avant la préparation/),
    ).toBeInTheDocument();
    expect(screen.getAllByRole("link", { name: "Voir les validations" })[0]).toHaveAttribute(
      "href",
      "/validations?tab=to_confirm",
    );
    expect(screen.getByRole("button", { name: "Passer en préparation" })).toBeDisabled();
    expect(screen.getByText("Le client n'a pas encore envoyé de reçu.")).toBeInTheDocument();
  });

  it("préparation : POST /status {status: preparing}", async () => {
    let body: unknown;
    mockOrder(
      order({
        status: "confirmed",
        actions: actions({ confirm: false, next_statuses: ["preparing"] }),
      }),
    );
    server.use(
      http.post(proxyUrl("admin/orders/o1/status"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(order({ status: "preparing" }));
      }),
    );
    renderDetail();
    fireEvent.click(await screen.findByRole("button", { name: "Passer en préparation" }));
    await waitFor(() => expect(body).toEqual({ status: "preparing", note: "" }));
    expect(await screen.findByText("Statut mis à jour.")).toBeInTheDocument();
  });

  it("expédition : champ de suivi facultatif, POST /ship", async () => {
    const bodies: unknown[] = [];
    mockOrder(
      order({
        status: "preparing",
        actions: actions({ confirm: false, next_statuses: ["shipped"], can_ship: true }),
      }),
    );
    server.use(
      http.post(proxyUrl("admin/orders/o1/ship"), async ({ request }) => {
        bodies.push(await request.json());
        return HttpResponse.json(order({ status: "shipped", tracking_number: "YAL-9" }));
      }),
    );
    renderDetail();
    fireEvent.click(await screen.findByRole("button", { name: /Expédier via Yalidine/ }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText(/Numéro de suivi/), {
      target: { value: "  YAL-9 " },
    });
    fireEvent.click(within(dialog).getByRole("button", { name: "Expédier" }));
    await waitFor(() => expect(bodies).toEqual([{ tracking_number: "YAL-9" }]));
    expect(await screen.findByText("Commande expédiée.")).toBeInTheDocument();
  });

  it("expédition sans numéro : tracking_number vide envoyé (colis via Yalidine)", async () => {
    let body: unknown;
    mockOrder(
      order({
        status: "preparing",
        actions: actions({ confirm: false, next_statuses: ["shipped"], can_ship: true }),
      }),
    );
    server.use(
      http.post(proxyUrl("admin/orders/o1/ship"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(
          apiError("INTEGRATION_NOT_CONFIGURED", "Yalidine n'est pas connecté."),
          { status: 422 },
        );
      }),
    );
    renderDetail();
    fireEvent.click(await screen.findByRole("button", { name: /Expédier via Yalidine/ }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Expédier" }));
    await waitFor(() => expect(body).toEqual({ tracking_number: "" }));
    expect(await screen.findByText("Yalidine n'est pas connecté.")).toBeInTheDocument();
    expect(screen.getByRole("dialog")).toBeInTheDocument();
  });

  it("expédiée : « en cours de livraison » et « livrée » proposés (pas de confirmation ni expédition)", async () => {
    mockOrder(
      order({
        status: "shipped",
        actions: actions({
          confirm: false,
          cancel: false,
          next_statuses: ["out_for_delivery", "delivered"],
        }),
      }),
    );
    renderDetail();
    expect(
      await screen.findByRole("button", { name: "Marquer en cours de livraison" }),
    ).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Marquer comme livrée" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Annuler la commande" })).toBeNull();
  });

  it("statut sans action : message « Aucune action disponible »", async () => {
    mockOrder(
      order({
        status: "delivered",
        actions: actions({ confirm: false, cancel: false, next_statuses: [] }),
      }),
    );
    renderDetail();
    expect(
      await screen.findByText("Aucune action disponible pour ce statut."),
    ).toBeInTheDocument();
  });

  it("timeline : étapes futures « En attente », étape atteinte horodatée", async () => {
    mockOrder(order());
    renderDetail();
    await screen.findByText("Progression");
    expect(screen.getAllByText("En attente")).toHaveLength(5);
    expect(screen.getByText("Commande reçue")).toBeInTheDocument();
    expect(screen.getByText("Confirmée par téléphone")).toBeInTheDocument();
    expect(screen.getByText("Expédiée via Yalidine")).toBeInTheDocument();
  });

  it("timeline d'une commande annulée : étapes atteintes + « Annulée »", async () => {
    mockOrder(
      order({
        status: "cancelled",
        cancelled_by: "customer",
        cancel_reason_label: "J'ai changé d'avis",
        actions: actions({ confirm: false, cancel: false, next_statuses: [] }),
        timeline: [
          TIMELINE[0],
          { status: "cancelled", label: "Annulée", at: "2026-09-28T09:00:00Z", done: true },
        ],
      }),
    );
    renderDetail();
    expect(await screen.findByText(/Annulée par le client — J'ai changé d'avis/)).toBeInTheDocument();
    expect(screen.queryAllByText("En attente")).toHaveLength(0);
  });

  it("commande par reçu : panneau paiement, reçu en attente, lien vers les validations", async () => {
    mockOrder(
      order({
        payment_method: "bank_transfer",
        payment_status: "receipt_submitted",
        receipt: receipt(),
        receipts: [receipt()],
      }),
    );
    renderDetail();
    expect(await screen.findByText("Paiement par reçu")).toBeInTheDocument();
    expect(screen.getByText(/Reçu envoyé le/)).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Voir le reçu" })).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Voir les validations" })).toHaveAttribute(
      "href",
      "/validations?tab=to_confirm",
    );
  });

  it("« Voir le reçu » ouvre la visionneuse avec le fichier du proxy", async () => {
    mockOrder(
      order({
        payment_method: "bank_transfer",
        payment_status: "receipt_submitted",
        receipt: receipt(),
      }),
    );
    renderDetail();
    fireEvent.click(await screen.findByRole("button", { name: "Voir le reçu" }));
    const dialog = await screen.findByRole("dialog");
    const image = within(dialog).getByRole("img");
    expect(image).toHaveAttribute("src", expect.stringContaining("admin/receipts/7/file"));
  });

  it("reçu rejeté : motif affiché", async () => {
    mockOrder(
      order({
        payment_method: "bank_transfer",
        payment_status: "rejected",
        receipt: receipt({ status: "rejected", rejection_reason: "Illisible" }),
      }),
    );
    renderDetail();
    expect(await screen.findByText("Motif du rejet : Illisible")).toBeInTheDocument();
  });

  it("pas de panneau paiement pour un COD", async () => {
    mockOrder(order());
    renderDetail();
    await screen.findByText("Progression");
    expect(screen.queryByText("Paiement par reçu")).toBeNull();
  });
});
