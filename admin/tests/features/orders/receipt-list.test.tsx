import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { ReceiptActions, ReceiptList } from "@/features/orders/components/receipt-list";
import { Toaster } from "@/components/ui/sonner";

import { navigationState, routerMock } from "../../setup";
import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { mockWilayas, orderRow, receiptRow } from "./fixtures";

const COUNTS = { all: 3, to_confirm: 1, confirmed: 1, rejected: 1 };

function mockList(rows = [receiptRow()]) {
  mockWilayas();
  const requests: URL[] = [];
  server.use(
    http.get(proxyUrl("admin/receipts"), ({ request }) => {
      requests.push(new URL(request.url));
      return HttpResponse.json({
        data: rows,
        meta: { page: 1, limit: 20, total: rows.length, counts: COUNTS },
      });
    }),
  );
  return requests;
}

function renderList() {
  return renderWithProviders(
    <>
      <ReceiptList />
      <Toaster />
    </>,
  );
}

describe("ReceiptList", () => {
  it("lignes : commande (lien), client, wilaya, total, « Voir le reçu », actions", async () => {
    mockList();
    renderList();
    const link = await screen.findByRole("link", { name: "#CMD-2026-000001" });
    expect(link).toHaveAttribute("href", "/orders/o1");
    expect(screen.getByText("Amine Benali")).toBeInTheDocument();
    expect(screen.getByText("Alger")).toBeInTheDocument();
    expect(screen.getByText(/2\s?600,00 DZD/)).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Voir le reçu" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Approuver" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Rejeter" })).toBeInTheDocument();
  });

  it("onglets avec compteurs et paramètres envoyés à l'API", async () => {
    navigationState.searchParams = new URLSearchParams("tab=to_confirm");
    const requests = mockList();
    renderList();
    const tablist = await screen.findByRole("tablist", { name: "Statut des reçus" });
    await waitFor(() =>
      expect(within(tablist).getByRole("tab", { name: /À valider-\(1\)/ })).toHaveAttribute(
        "aria-selected",
        "true",
      ),
    );
    expect(within(tablist).getByRole("tab", { name: /Approuvés-\(1\)/ })).toBeInTheDocument();
    expect(within(tablist).getByRole("tab", { name: /Rejetés-\(1\)/ })).toBeInTheDocument();
    expect(requests.at(-1)!.searchParams.get("tab")).toBe("to_confirm");
    expect(requests.at(-1)!.searchParams.get("sort")).toBe("-submitted_at");
  });

  it("changer d'onglet met à jour l'URL", async () => {
    mockList();
    renderList();
    fireEvent.click(await screen.findByRole("tab", { name: /Rejetés/ }));
    await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
    expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("tab=rejected");
  });

  it("« Voir le reçu » ouvre la visionneuse (image via le proxy)", async () => {
    mockList();
    renderList();
    fireEvent.click(await screen.findByRole("button", { name: "Voir le reçu" }));
    const dialog = await screen.findByRole("dialog");
    expect(within(dialog).getByText("Reçu de la commande #CMD-2026-000001")).toBeInTheDocument();
    expect(within(dialog).getByRole("img")).toHaveAttribute(
      "src",
      expect.stringContaining("admin/receipts/7/file"),
    );
    expect(within(dialog).getByRole("link", { name: /Ouvrir dans un onglet/ })).toHaveAttribute(
      "target",
      "_blank",
    );
  });

  it("reçu PDF : affiché dans un iframe", async () => {
    mockList([receiptRow({ content_type: "application/pdf" })]);
    renderList();
    fireEvent.click(await screen.findByRole("button", { name: "Voir le reçu" }));
    const dialog = await screen.findByRole("dialog");
    expect(within(dialog).queryByRole("img")).toBeNull();
    expect(dialog.querySelector("iframe")).toHaveAttribute(
      "src",
      expect.stringContaining("admin/receipts/7/file"),
    );
  });

  it("état vide et erreur avec « Réessayer »", async () => {
    mockWilayas();
    let fail = true;
    server.use(
      http.get(proxyUrl("admin/receipts"), () =>
        fail
          ? HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })
          : HttpResponse.json({ data: [], meta: { page: 1, limit: 20, total: 0, counts: COUNTS } }),
      ),
    );
    renderList();
    const retry = await screen.findByRole("button", { name: "Réessayer" });
    fail = false;
    fireEvent.click(retry);
    expect(await screen.findByText("Aucun reçu")).toBeInTheDocument();
  });

  it("le filtre « paiement » est masqué (Validations = reçus uniquement)", async () => {
    mockList();
    renderList();
    await screen.findByRole("link", { name: "#CMD-2026-000001" });
    fireEvent.click(screen.getByRole("button", { name: /Filtrer/ }));
    expect(await screen.findByLabelText("Wilaya")).toBeInTheDocument();
    expect(screen.queryByLabelText("Paiement")).toBeNull();
  });
});

describe("ReceiptActions", () => {
  function renderActions(receipt = receiptRow()) {
    return renderWithProviders(
      <>
        <ReceiptActions receipt={receipt} />
        <Toaster />
      </>,
    );
  }

  it("approbation en un clic : POST /approve puis toast", async () => {
    let called = 0;
    server.use(
      http.post(proxyUrl("admin/receipts/7/approve"), () => {
        called++;
        return HttpResponse.json(receiptRow({ status: "approved" }));
      }),
    );
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Approuver" }));
    expect(
      await screen.findByText("Reçu de la commande CMD-2026-000001 approuvé."),
    ).toBeInTheDocument();
    expect(called).toBe(1);
  });

  it("échec de l'approbation : toast d'erreur avec le message API (409)", async () => {
    server.use(
      http.post(proxyUrl("admin/receipts/7/approve"), () =>
        HttpResponse.json(apiError("RECEIPT_ALREADY_PROCESSED", "Ce reçu a déjà été traité."), {
          status: 409,
        }),
      ),
    );
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Approuver" }));
    expect(await screen.findByText("Ce reçu a déjà été traité.")).toBeInTheDocument();
  });

  it("rejet inline : le champ de motif apparaît, boutons Annuler / Confirmer", async () => {
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Rejeter" }));
    expect(screen.getByLabelText("Motif du rejet")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Confirmer" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Annuler" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Approuver" })).toBeNull();
  });

  it("rejet sans motif : erreur, aucun appel API", async () => {
    let called = 0;
    server.use(
      http.post(proxyUrl("admin/receipts/7/reject"), () => {
        called++;
        return HttpResponse.json(receiptRow({ status: "rejected" }));
      }),
    );
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Rejeter" }));
    fireEvent.click(screen.getByRole("button", { name: "Confirmer" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("Le motif du rejet est obligatoire.");
    fireEvent.change(screen.getByLabelText("Motif du rejet"), { target: { value: "   " } });
    fireEvent.click(screen.getByRole("button", { name: "Confirmer" }));
    expect(called).toBe(0);
  });

  it("l'erreur disparaît dès que l'on tape", async () => {
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Rejeter" }));
    fireEvent.click(screen.getByRole("button", { name: "Confirmer" }));
    await screen.findByRole("alert");
    fireEvent.change(screen.getByLabelText("Motif du rejet"), { target: { value: "F" } });
    expect(screen.queryByRole("alert")).toBeNull();
  });

  it("rejet avec motif : POST /reject {reason} (rogné), toast, retour aux boutons", async () => {
    let body: unknown;
    server.use(
      http.post(proxyUrl("admin/receipts/7/reject"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(receiptRow({ status: "rejected" }));
      }),
    );
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Rejeter" }));
    fireEvent.change(screen.getByLabelText("Motif du rejet"), {
      target: { value: "  Montant incorrect  " },
    });
    fireEvent.click(screen.getByRole("button", { name: "Confirmer" }));
    await waitFor(() => expect(body).toEqual({ reason: "Montant incorrect" }));
    expect(
      await screen.findByText("Reçu de la commande CMD-2026-000001 rejeté."),
    ).toBeInTheDocument();
    expect(await screen.findByRole("button", { name: "Rejeter" })).toBeInTheDocument();
  });

  it("rejet : la touche Entrée valide", async () => {
    let body: unknown;
    server.use(
      http.post(proxyUrl("admin/receipts/7/reject"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(receiptRow({ status: "rejected" }));
      }),
    );
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Rejeter" }));
    const input = screen.getByLabelText("Motif du rejet");
    fireEvent.change(input, { target: { value: "Flou" } });
    fireEvent.keyDown(input, { key: "Enter" });
    await waitFor(() => expect(body).toEqual({ reason: "Flou" }));
  });

  it("annuler le rejet réinitialise le champ", async () => {
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Rejeter" }));
    fireEvent.change(screen.getByLabelText("Motif du rejet"), { target: { value: "Flou" } });
    fireEvent.click(screen.getByRole("button", { name: "Annuler" }));
    fireEvent.click(screen.getByRole("button", { name: "Rejeter" }));
    expect(screen.getByLabelText("Motif du rejet")).toHaveValue("");
  });

  it("échec du rejet : toast d'erreur, le champ reste ouvert", async () => {
    server.use(
      http.post(proxyUrl("admin/receipts/7/reject"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur serveur."), { status: 500 }),
      ),
    );
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Rejeter" }));
    fireEvent.change(screen.getByLabelText("Motif du rejet"), { target: { value: "Flou" } });
    fireEvent.click(screen.getByRole("button", { name: "Confirmer" }));
    expect(await screen.findByText("Erreur serveur.")).toBeInTheDocument();
    expect(screen.getByLabelText("Motif du rejet")).toBeInTheDocument();
  });

  it("reçu traité : statut affiché, pas de boutons ; motif de rejet visible", () => {
    renderActions(receiptRow({ status: "rejected", rejection_reason: "Illisible" }));
    expect(screen.getByText("Rejeté")).toBeInTheDocument();
    expect(screen.getByText("Illisible")).toBeInTheDocument();
    expect(screen.queryByRole("button")).toBeNull();
  });

  it("reçu approuvé : badge « Approuvé »", () => {
    renderActions(receiptRow({ status: "approved" }));
    expect(screen.getByText("Approuvé")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Approuver" })).toBeNull();
  });
});

describe("statuts de commande (badges)", () => {
  it("OrderStatusBadge / PaymentStatusBadge / ReceiptStatusBadge affichent les libellés", async () => {
    const { OrderStatusBadge, PaymentStatusBadge, ReceiptStatusBadge } = await import(
      "@/features/orders/components/order-status-badge"
    );
    renderWithProviders(
      <>
        <OrderStatusBadge status="out_for_delivery" />
        <PaymentStatusBadge status="receipt_submitted" />
        <ReceiptStatusBadge status="pending" />
      </>,
    );
    expect(screen.getByText("En cours de livraison")).toBeInTheDocument();
    expect(screen.getByText("Reçu à valider")).toBeInTheDocument();
    expect(screen.getByText("À valider")).toBeInTheDocument();
    expect(orderRow().status).toBe("received");
  });
});
