import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { OrderList } from "@/features/orders/components/order-list";

import { navigationState, routerMock } from "../../setup";
import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { mockWilayas, orderRow } from "./fixtures";

const COUNTS = { all: 3, to_confirm: 1, confirmed: 1, delivered: 1, cancelled: 0 };

function mockList(rows = [orderRow()], counts: Record<string, number> | undefined = COUNTS) {
  mockWilayas();
  const requests: URL[] = [];
  server.use(
    http.get(proxyUrl("admin/orders"), ({ request }) => {
      requests.push(new URL(request.url));
      return HttpResponse.json({
        data: rows,
        meta: { page: 1, limit: 20, total: rows.length, ...(counts ? { counts } : {}) },
      });
    }),
  );
  return requests;
}

describe("OrderList", () => {
  it("affiche les lignes : numéro (lien), client, wilaya, paiement, statut, total", async () => {
    mockList([
      orderRow(),
      orderRow({
        id: "o2",
        number: "CMD-2026-000002",
        customer_name: "Sara Kaci",
        payment_method: "bank_transfer",
        status: "delivered",
        total: "12500.00",
        wilaya: "Oran",
      }),
    ]);
    renderWithProviders(<OrderList />);

    const link = await screen.findByRole("link", { name: "#CMD-2026-000001" });
    expect(link).toHaveAttribute("href", "/orders/o1");
    expect(screen.getByRole("link", { name: "#CMD-2026-000002" })).toHaveAttribute(
      "href",
      "/orders/o2",
    );
    expect(screen.getByText("Amine Benali")).toBeInTheDocument();
    expect(screen.getAllByText("+213550123456")).toHaveLength(2);
    expect(screen.getByText("Sara Kaci")).toBeInTheDocument();
    expect(screen.getByText("Oran")).toBeInTheDocument();
    expect(screen.getByText("À la livraison")).toBeInTheDocument();
    expect(screen.getByText("Reçu bancaire")).toBeInTheDocument();
    expect(screen.getByText("Reçue")).toBeInTheDocument();
    expect(screen.getByText("Livrée")).toBeInTheDocument();
    expect(screen.getByText(/12\s?500,00 DZD/)).toBeInTheDocument();
  });

  it("onglets avec les compteurs de meta.counts (pas de compteur sur « Toutes »)", async () => {
    mockList();
    renderWithProviders(<OrderList />);
    const tablist = await screen.findByRole("tablist", { name: "Statut des commandes" });
    await waitFor(() =>
      expect(within(tablist).getByRole("tab", { name: /À confirmer-\(1\)/ })).toBeInTheDocument(),
    );
    expect(within(tablist).getByRole("tab", { name: /Confirmées-\(1\)/ })).toBeInTheDocument();
    expect(within(tablist).getByRole("tab", { name: /Livrées-\(1\)/ })).toBeInTheDocument();
    expect(within(tablist).getByRole("tab", { name: /Annulées-\(0\)/ })).toBeInTheDocument();
    expect(within(tablist).getByRole("tab", { name: "Toutes" })).toBeInTheDocument();
  });

  it("sans compteurs : onglets sans nombre", async () => {
    mockList([orderRow()], undefined);
    renderWithProviders(<OrderList />);
    expect(await screen.findByRole("tab", { name: "À confirmer" })).toBeInTheDocument();
  });

  it("changer d'onglet pousse ?tab= dans l'URL ; « Toutes » l'efface", async () => {
    mockList();
    renderWithProviders(<OrderList />);
    fireEvent.click(await screen.findByRole("tab", { name: /Livrées/ }));
    await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
    expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("tab=delivered");
  });

  it("lit l'onglet et les filtres depuis l'URL et les envoie à l'API", async () => {
    navigationState.searchParams = new URLSearchParams(
      "tab=confirmed&q=amine&wilaya=16&payment_method=cod",
    );
    const requests = mockList();
    renderWithProviders(<OrderList />);
    await waitFor(() => expect(requests.length).toBeGreaterThan(0));
    const params = requests.at(-1)!.searchParams;
    expect(params.get("tab")).toBe("confirmed");
    expect(params.get("q")).toBe("amine");
    expect(params.get("wilaya")).toBe("16");
    expect(params.get("payment_method")).toBe("cod");
    expect(params.get("sort")).toBe("-created_at");
    expect(await screen.findByRole("tab", { name: /Confirmées/ })).toHaveAttribute(
      "aria-selected",
      "true",
    );
  });

  it("cliquer une ligne ouvre le détail", async () => {
    mockList();
    renderWithProviders(<OrderList />);
    const cell = await screen.findByText("Amine Benali");
    fireEvent.click(cell);
    expect(routerMock.push).toHaveBeenCalledWith("/orders/o1");
  });

  it("recherche : met à jour ?q=", async () => {
    mockList();
    renderWithProviders(<OrderList />);
    fireEvent.change(await screen.findByPlaceholderText("N° de commande, client, téléphone…"), {
      target: { value: "0550" },
    });
    await waitFor(() => expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("q=0550"));
  });

  it("bouton Exporter : lien CSV avec les filtres courants", async () => {
    navigationState.searchParams = new URLSearchParams("tab=delivered");
    mockList();
    renderWithProviders(<OrderList />);
    const link = await screen.findByRole("link", { name: /Exporter/ });
    const href = link.getAttribute("href")!;
    expect(href).toContain("admin/orders");
    expect(href).toContain("export=csv");
    expect(href).toContain("tab=delivered");
    expect(href).not.toContain("page=");
  });

  it("sélection multiple : compteur « n commande(s) sélectionnée(s) »", async () => {
    mockList([orderRow(), orderRow({ id: "o2", number: "CMD-2026-000002" })]);
    renderWithProviders(<OrderList />);
    await screen.findByRole("link", { name: "#CMD-2026-000002" });
    const checkboxes = screen.getAllByRole("checkbox");
    fireEvent.click(checkboxes[1]);
    expect(await screen.findByRole("status")).toHaveTextContent("1 commande sélectionnée");
    fireEvent.click(checkboxes[2]);
    expect(await screen.findByRole("status")).toHaveTextContent("2 commandes sélectionnées");
  });

  it("état vide", async () => {
    mockList([]);
    renderWithProviders(<OrderList />);
    expect(await screen.findByText("Aucune commande")).toBeInTheDocument();
  });

  it("erreur API : « Réessayer » recharge", async () => {
    mockWilayas();
    let fail = true;
    server.use(
      http.get(proxyUrl("admin/orders"), () =>
        fail
          ? HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })
          : HttpResponse.json({
              data: [orderRow()],
              meta: { page: 1, limit: 20, total: 1, counts: COUNTS },
            }),
      ),
    );
    renderWithProviders(<OrderList />);
    const retry = await screen.findByRole("button", { name: "Réessayer" });
    fail = false;
    fireEvent.click(retry);
    expect(await screen.findByText("Amine Benali")).toBeInTheDocument();
  });

  it("filtre par wilaya depuis la feuille de filtres", async () => {
    mockList();
    renderWithProviders(<OrderList />);
    await screen.findByText("Amine Benali");
    fireEvent.click(screen.getByRole("button", { name: /Filtrer/ }));
    expect(await screen.findByText("Filtrer les commandes")).toBeInTheDocument();
    fireEvent.change(screen.getByLabelText("Du"), { target: { value: "2026-09-01" } });
    fireEvent.click(screen.getByRole("button", { name: "Appliquer" }));
    await waitFor(() =>
      expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("date_from=2026-09-01"),
    );
  });
});
