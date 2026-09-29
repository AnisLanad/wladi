import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { RevenueChart } from "@/features/dashboard/components/revenue-chart";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { statsData } from "./fixtures";

const RANGE = { from: "2026-09-01", to: "2026-09-07" };

describe("RevenueChart", () => {
  it("une barre par jour + total de la période", async () => {
    server.use(http.get(proxyUrl("admin/stats"), () => HttpResponse.json(statsData(7))));
    renderWithProviders(<RevenueChart range={RANGE} />);

    await waitFor(() => expect(screen.getAllByTestId("chart-bar")).toHaveLength(7));
    // 100+200+...+700 = 2800
    expect(screen.getByText(/Total de la période : .*2\s?800/)).toBeInTheDocument();
  });

  it("30 jours → 30 barres", async () => {
    server.use(http.get(proxyUrl("admin/stats"), () => HttpResponse.json(statsData(30))));
    renderWithProviders(<RevenueChart range={RANGE} />);
    await waitFor(() => expect(screen.getAllByTestId("chart-bar")).toHaveLength(30));
  });

  it("bascule CA / Transactions", async () => {
    server.use(http.get(proxyUrl("admin/stats"), () => HttpResponse.json(statsData(7))));
    renderWithProviders(<RevenueChart range={RANGE} />);
    await screen.findByText(/Total de la période : .*2\s?800/);

    const revenue = screen.getByRole("radio", { name: "CA encaissé" });
    const transactions = screen.getByRole("radio", { name: "Transactions" });
    expect(revenue).toHaveAttribute("aria-checked", "true");
    fireEvent.click(transactions);
    expect(transactions).toHaveAttribute("aria-checked", "true");
    expect(revenue).toHaveAttribute("aria-checked", "false");
    // 300+600+...+2100 = 8400
    expect(screen.getByText(/Total de la période : .*8\s?400/)).toBeInTheDocument();
  });

  it("tableau sr-only avec une ligne par jour", async () => {
    server.use(http.get(proxyUrl("admin/stats"), () => HttpResponse.json(statsData(3))));
    renderWithProviders(<RevenueChart range={RANGE} />);
    const table = await screen.findByRole("table");
    expect(table).toHaveClass("sr-only");
    expect(within(table).getAllByRole("row")).toHaveLength(4); // en-tête + 3 jours
    expect(within(table).getByRole("columnheader", { name: "Commandes" })).toBeInTheDocument();
  });

  it("infobulle au survol d'une barre", async () => {
    server.use(http.get(proxyUrl("admin/stats"), () => HttpResponse.json(statsData(3))));
    renderWithProviders(<RevenueChart range={RANGE} />);
    const bars = await screen.findAllByTestId("chart-bar");
    fireEvent.mouseEnter(bars[2]!);
    const tooltip = screen.getByRole("tooltip");
    expect(within(tooltip).getByText("2 commandes")).toBeInTheDocument();
    expect(within(tooltip).getByText(/300/)).toBeInTheDocument();
  });

  it("aucune période : pas d'appel API (état de chargement)", () => {
    renderWithProviders(<RevenueChart range={undefined} />);
    expect(screen.queryAllByTestId("chart-bar")).toHaveLength(0);
  });

  it("erreur API → état d'erreur avec Réessayer", async () => {
    server.use(
      http.get(proxyUrl("admin/stats"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "x"), { status: 500 }),
      ),
    );
    renderWithProviders(<RevenueChart range={RANGE} />);
    expect(await screen.findByRole("button", { name: "Réessayer" })).toBeInTheDocument();
  });

  it("jours sans ventes : barres de hauteur 0", async () => {
    const empty = statsData(4);
    empty.revenue_by_day = empty.revenue_by_day.map((d) => ({ ...d, revenue: "0.00", orders: 0 }));
    server.use(http.get(proxyUrl("admin/stats"), () => HttpResponse.json(empty)));
    renderWithProviders(<RevenueChart range={RANGE} />);
    const bars = await screen.findAllByTestId("chart-bar");
    for (const bar of bars) expect((bar.firstElementChild as HTMLElement).style.height).toBe("0%");
  });
});
