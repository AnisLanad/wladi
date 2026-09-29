import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { DashboardOverview } from "@/features/dashboard/components/dashboard-overview";

import { navigationState, routerMock } from "../../setup";
import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { dashboardData, mockDashboard, orderRow, statsData } from "./fixtures";

function kpi(label: string) {
  return screen.getByRole("heading", { name: label }).closest("section")!;
}

describe("DashboardOverview", () => {
  it("rend les 4 KPI avec valeurs et unités", async () => {
    mockDashboard();
    renderWithProviders(<DashboardOverview />);

    const revenue = await waitFor(() => kpi("Chiffre d'affaires"));
    expect(within(revenue).getByText(/12\s345,00/)).toBeInTheDocument();
    expect(within(revenue).getAllByText("DZD").length).toBeGreaterThan(0);
    expect(within(kpi("Commandes du jour")).getByText("8")).toBeInTheDocument();
    const rate = kpi("Taux de confirmation");
    expect(within(rate).getByText(/72,5/)).toBeInTheDocument();
    expect(within(rate).getByText("%")).toBeInTheDocument();
    expect(within(kpi("Total des transactions")).getByText(/50\s000,00/)).toBeInTheDocument();
  });

  it("delta : « pts » pour le taux, % ailleurs, libellés de comparaison", async () => {
    mockDashboard();
    renderWithProviders(<DashboardOverview />);
    await screen.findByRole("heading", { name: "Chiffre d'affaires" });

    expect(within(kpi("Taux de confirmation")).getByText(/2[.,]5\s+pts/)).toBeInTheDocument();
    expect(within(kpi("Taux de confirmation")).getByText("vs semaine précédente")).toBeInTheDocument();
    expect(within(kpi("Chiffre d'affaires")).getByText(/23[.,]5%/)).toBeInTheDocument();
    expect(within(kpi("Commandes du jour")).getByText("vs hier")).toBeInTheDocument();
    expect(within(kpi("Commandes du jour")).getByText(/60%/)).toBeInTheDocument();
    expect(within(kpi("Total des transactions")).getByText(/3[.,]6%/)).toBeInTheDocument();
  });

  it("delta masqué quand il est null", async () => {
    const data = dashboardData();
    data.kpis.revenue.delta = null;
    data.kpis.orders_today.delta = null;
    mockDashboard(data);
    renderWithProviders(<DashboardOverview />);
    await screen.findByRole("heading", { name: "Chiffre d'affaires" });

    expect(within(kpi("Chiffre d'affaires")).queryByText("vs semaine précédente")).toBeNull();
    expect(within(kpi("Commandes du jour")).queryByText("vs hier")).toBeNull();
    expect(within(kpi("Total des transactions")).getByText("vs semaine précédente")).toBeInTheDocument();
  });

  it("taux de confirmation : delta masqué quand rien reçu ni période précédente", async () => {
    const data = dashboardData();
    data.kpis.confirmation_rate = { value: 0, previous: 0, delta: 0, confirmed: 0, received: 0 };
    mockDashboard(data);
    renderWithProviders(<DashboardOverview />);
    await screen.findByRole("heading", { name: "Chiffre d'affaires" });

    expect(within(kpi("Taux de confirmation")).queryByText(/pts/)).toBeNull();
  });

  it("libellé de comparaison selon la période de l'URL", async () => {
    navigationState.searchParams = new URLSearchParams("period=month");
    const urls = mockDashboard();
    renderWithProviders(<DashboardOverview />);
    await screen.findByRole("heading", { name: "Chiffre d'affaires" });

    expect(urls[0]!.searchParams.get("period")).toBe("month");
    expect(within(kpi("Chiffre d'affaires")).getByText("vs 30 jours précédents")).toBeInTheDocument();
  });

  it("commandes récentes + lien « Voir tout » vers /orders", async () => {
    mockDashboard();
    renderWithProviders(<DashboardOverview />);

    expect(await screen.findByText("#LJ-0001")).toBeInTheDocument();
    expect(screen.getByText("#LJ-0002")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Voir tout" })).toHaveAttribute("href", "/orders");
    expect(screen.getByText("À domicile")).toBeInTheDocument();
    expect(screen.getByText("Stop-desk")).toBeInTheDocument();
    expect(screen.getAllByText("Alger").length).toBeGreaterThan(0);
  });

  it("clic sur une commande → navigation vers le détail", async () => {
    mockDashboard();
    renderWithProviders(<DashboardOverview />);
    const cell = await screen.findByText("LJ-0002", { exact: false });
    fireEvent.click(cell.closest("tr")!);
    expect(routerMock.push).toHaveBeenCalledWith("/orders/o2");
  });

  it("commandes récentes vides", async () => {
    mockDashboard(dashboardData({ recent_orders: [] }));
    renderWithProviders(<DashboardOverview />);
    expect(await screen.findByText("Aucune commande pour le moment.")).toBeInTheDocument();
  });

  it("alertes : liens, compteurs, retard et noms de produits", async () => {
    mockDashboard();
    renderWithProviders(<DashboardOverview />);

    const confirm = (await screen.findByText("3 commandes à confirmer")).closest("a")!;
    expect(confirm).toHaveAttribute("href", "/confirmations?tab=waiting");
    expect(within(confirm).getByText("Délai dépassé · Action requise")).toBeInTheDocument();

    const receipts = screen.getByText("2 reçus en attente").closest("a")!;
    expect(receipts).toHaveAttribute("href", "/validations?tab=to_confirm");
    expect(within(receipts).getByText("Validation manuelle requise")).toBeInTheDocument();

    const stock = screen.getByText("2 produits en rupture de stock").closest("a")!;
    expect(stock).toHaveAttribute("href", "/catalogue?stock_status=out_of_stock");
    expect(within(stock).getByText("T-shirt Noir, Casquette")).toBeInTheDocument();
    expect(screen.queryByText(/stock faible/)).toBeNull();
  });

  it("alerte à confirmer sans retard : total + délai ; reçus en retard ; stock faible ; « et N autre(s) »", async () => {
    const data = dashboardData();
    data.pending_alerts = {
      orders_to_confirm: { count: 1, overdue: 0, deadline_hours: 12 },
      receipts_pending: { count: 3, overdue: 2, deadline_hours: 24 },
      products_out_of_stock: {
        count: 7,
        products: [{ id: "p1", name: "Solo", stock: 0, status: "published" }],
      },
      products_low_stock: { count: 4, threshold: 5 },
    };
    mockDashboard(data);
    renderWithProviders(<DashboardOverview />);

    const confirm = (await screen.findByText("1 commande à confirmer")).closest("a")!;
    expect(within(confirm).getByText("À appeler dans les 12 h")).toBeInTheDocument();
    expect(screen.getByText(/2 en retard/)).toBeInTheDocument();
    expect(screen.getByText(/Solo et 6 autre\(s\)/)).toBeInTheDocument();
    const low = screen.getByText("4 produits en stock faible").closest("a")!;
    expect(within(low).getByText("5 unités ou moins")).toBeInTheDocument();
  });

  it("message « aucune alerte » quand tout est à zéro", async () => {
    mockDashboard(
      dashboardData({
        pending_alerts: {
          orders_to_confirm: { count: 0, overdue: 0, deadline_hours: 24 },
          receipts_pending: { count: 0, overdue: 0, deadline_hours: 24 },
          products_out_of_stock: { count: 0, products: [] },
          products_low_stock: { count: 0, threshold: 5 },
        },
      }),
    );
    renderWithProviders(<DashboardOverview />);

    expect(await screen.findByText("Aucune alerte : tout est à jour.")).toBeInTheDocument();
    expect(screen.queryByText(/commande.* à confirmer/)).toBeNull();
  });

  it("état de chargement puis erreur avec « Réessayer »", async () => {
    let calls = 0;
    server.use(
      http.get(proxyUrl("admin/dashboard"), () => {
        calls += 1;
        return HttpResponse.json(apiError("SERVER_ERROR", "Boom"), { status: 500 });
      }),
    );
    renderWithProviders(<DashboardOverview />);

    const retry = await screen.findByRole("button", { name: "Réessayer" });
    expect(screen.queryByRole("heading", { name: "Chiffre d'affaires" })).toBeNull();
    const before = calls;
    fireEvent.click(retry);
    await waitFor(() => expect(calls).toBeGreaterThan(before));
  });

  it("clic sur « 30 derniers jours » met l'URL à jour", async () => {
    mockDashboard();
    renderWithProviders(<DashboardOverview />);
    await screen.findByRole("heading", { name: "Chiffre d'affaires" });

    fireEvent.click(screen.getByRole("radio", { name: "30 derniers jours" }));
    expect(routerMock.replace).toHaveBeenCalledWith("/dashboard?period=month", { scroll: false });
    fireEvent.click(screen.getByRole("radio", { name: "7 derniers jours" }));
    expect(routerMock.replace).toHaveBeenLastCalledWith("/dashboard", { scroll: false });
  });

  it("le graphique reçoit la période renvoyée par l'API", async () => {
    mockDashboard(dashboardData({ recent_orders: [orderRow()] }));
    let statsUrl: URL | null = null;
    server.use(
      http.get(proxyUrl("admin/stats"), ({ request }) => {
        statsUrl = new URL(request.url);
        return HttpResponse.json(statsData());
      }),
    );
    renderWithProviders(<DashboardOverview />);
    await waitFor(() => expect(statsUrl).not.toBeNull());
    expect(statsUrl!.searchParams.get("from")).toBe("2026-09-22");
    expect(statsUrl!.searchParams.get("to")).toBe("2026-09-28");
  });
});
