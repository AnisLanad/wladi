import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { CustomerList } from "@/features/customers/components/customer-list";

import { navigationState, routerMock } from "../../setup";
import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { customerRow, mockCustomerList } from "./fixtures";

describe("CustomerList", () => {
  it("colonnes et ligne client", async () => {
    mockCustomerList([
      customerRow(),
      customerRow({
        id: "c2",
        email: "old@example.com",
        full_name: "",
        phone: "",
        status: "inactive",
        is_active: false,
        orders_count: 0,
        total_spent: "0.00",
        last_order_at: null,
      }),
    ]);
    renderWithProviders(<CustomerList />);
    await screen.findByText("Sara Benali");
    const table = screen.getByRole("table");
    for (const header of ["Client", "Téléphone", "Commandes", "Total dépensé", "Dernière commande", "Inscription", "Statut"]) {
      expect(within(table).getByRole("columnheader", { name: new RegExp(header) })).toBeInTheDocument();
    }
    expect(within(table).getByText("sara@example.com")).toBeInTheDocument();
    expect(within(table).getByText("+213555111222")).toBeInTheDocument();
    expect(within(table).getByText("4")).toBeInTheDocument();
    expect(within(table).getByText(/12\s500/)).toBeInTheDocument();
    expect(within(table).getByText("Actif")).toBeInTheDocument();
    expect(within(table).getByText("Désactivé")).toBeInTheDocument();
    // client sans nom / téléphone / commande : tirets
    expect(within(table).getAllByText("—").length).toBeGreaterThanOrEqual(3);
  });

  it("statut « Supprimé »", async () => {
    mockCustomerList([customerRow({ status: "deleted", is_active: false })]);
    renderWithProviders(<CustomerList />);
    expect(await screen.findByText("Supprimé")).toBeInTheDocument();
  });

  it("onglets avec compteurs (pas de compteur sur « Tous »)", async () => {
    mockCustomerList();
    renderWithProviders(<CustomerList />);
    const tablist = await screen.findByRole("tablist", { name: "Filtrer les clients" });
    await waitFor(() =>
      expect(within(tablist).getByRole("tab", { name: /Actifs-\(3\)/ })).toBeInTheDocument(),
    );
    expect(within(tablist).getByRole("tab", { name: /Désactivés-\(2\)/ })).toBeInTheDocument();
    expect(within(tablist).getByRole("tab", { name: "Tous" })).toHaveAttribute("aria-selected", "true");
  });

  it("changer d'onglet pousse ?tab=", async () => {
    mockCustomerList();
    renderWithProviders(<CustomerList />);
    fireEvent.click(await screen.findByRole("tab", { name: /Désactivés/ }));
    await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
    expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("tab=inactive");
  });

  it("lit tab / q / sort depuis l'URL et les envoie à l'API", async () => {
    navigationState.searchParams = new URLSearchParams("tab=active&q=sara&sort=-total_spent");
    const requests = mockCustomerList();
    renderWithProviders(<CustomerList />);
    await waitFor(() => expect(requests.length).toBeGreaterThan(0));
    const params = requests.at(-1)!.searchParams;
    expect(params.get("tab")).toBe("active");
    expect(params.get("q")).toBe("sara");
    expect(params.get("sort")).toBe("-total_spent");
  });

  it("tri par défaut -created_at", async () => {
    const requests = mockCustomerList();
    renderWithProviders(<CustomerList />);
    await waitFor(() => expect(requests.length).toBeGreaterThan(0));
    expect(requests[0]!.searchParams.get("sort")).toBe("-created_at");
  });

  it("recherche : met à jour ?q=", async () => {
    mockCustomerList();
    renderWithProviders(<CustomerList />);
    fireEvent.change(await screen.findByPlaceholderText("Rechercher un client (nom, email, téléphone)"), {
      target: { value: "karim" },
    });
    await waitFor(() => expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("q=karim"));
  });

  it("clic sur une ligne → fiche client", async () => {
    mockCustomerList();
    renderWithProviders(<CustomerList />);
    fireEvent.click((await screen.findByText("Sara Benali")).closest("tr")!);
    expect(routerMock.push).toHaveBeenCalledWith("/customers/c1");
  });

  it("état vide", async () => {
    mockCustomerList([], {});
    renderWithProviders(<CustomerList />);
    expect(await screen.findByText("Aucun client trouvé.")).toBeInTheDocument();
  });

  it("erreur : bouton Réessayer", async () => {
    server.use(
      http.get(proxyUrl("admin/users"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "x"), { status: 500 }),
      ),
    );
    renderWithProviders(<CustomerList />);
    expect(await screen.findByRole("button", { name: "Réessayer" })).toBeInTheDocument();
  });
});
