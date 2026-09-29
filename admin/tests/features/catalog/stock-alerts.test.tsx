import { renderHook, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { StockAlertsBanner } from "@/features/catalog/components/stock-alerts";
import { useStockAlerts } from "@/features/catalog/hooks";
import type { StockAlerts } from "@/features/catalog/types";

import { apiError, proxyUrl, server } from "../../msw/server";
import { createTestQueryClient, Providers, renderWithProviders } from "../../utils";

const product = (id: string, name: string, stock: number) => ({
  id,
  name,
  stock,
  status: "published",
});

function mockAlerts(alerts: StockAlerts) {
  server.use(http.get(proxyUrl("admin/stock-alerts"), () => HttpResponse.json(alerts)));
}

const EMPTY = { count: 0, products: [] };

describe("StockAlertsBanner", () => {
  it("ne rend rien tant que la requête charge", () => {
    server.use(http.get(proxyUrl("admin/stock-alerts"), () => new Promise(() => {})));
    const { container } = renderWithProviders(<StockAlertsBanner />);
    expect(container).toBeEmptyDOMElement();
  });

  it("ne rend rien sans alerte", async () => {
    mockAlerts({ threshold: 5, out_of_stock: EMPTY, low_stock: EMPTY });
    const { container } = renderWithProviders(<StockAlertsBanner />);
    await waitFor(() => expect(container).toBeEmptyDOMElement());
    await new Promise((resolve) => setTimeout(resolve, 30));
    expect(container).toBeEmptyDOMElement();
  });

  it("ne rend rien en cas d'erreur API", async () => {
    server.use(
      http.get(proxyUrl("admin/stock-alerts"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
    );
    const { container } = renderWithProviders(<StockAlertsBanner />);
    await new Promise((resolve) => setTimeout(resolve, 30));
    expect(container).toBeEmptyDOMElement();
  });

  it("ruptures : pluriel, noms et lien vers le catalogue filtré", async () => {
    mockAlerts({
      threshold: 5,
      out_of_stock: {
        count: 2,
        products: [product("p1", "Nespresso Vertuo", 0), product("p2", "Dior Sauvage", 0)],
      },
      low_stock: EMPTY,
    });
    renderWithProviders(<StockAlertsBanner />);
    const link = await screen.findByRole("link", {
      name: /2 produits en rupture : Nespresso Vertuo, Dior Sauvage/,
    });
    expect(link).toHaveAttribute("href", "/catalogue?stock_status=out_of_stock");
    expect(screen.queryByText(/seuil critique/)).not.toBeInTheDocument();
  });

  it("une seule rupture : singulier", async () => {
    mockAlerts({
      threshold: 5,
      out_of_stock: { count: 1, products: [product("p1", "Tee", 0)] },
      low_stock: EMPTY,
    });
    renderWithProviders(<StockAlertsBanner />);
    expect(await screen.findByText("1 produit en rupture : Tee")).toBeInTheDocument();
  });

  it("stock critique : seuil, noms et lien de tri par stock", async () => {
    mockAlerts({
      threshold: 8,
      out_of_stock: EMPTY,
      low_stock: { count: 1, products: [product("p3", "Jean slim", 2)] },
    });
    renderWithProviders(<StockAlertsBanner />);
    const link = await screen.findByRole("link", {
      name: "1 produit sous le seuil critique (8 unités) : Jean slim",
    });
    expect(link).toHaveAttribute("href", "/catalogue?sort=stock");
    expect(screen.queryByText(/en rupture/)).not.toBeInTheDocument();
  });

  it("plus de produits que listés : « et N autre(s) »", async () => {
    mockAlerts({
      threshold: 5,
      out_of_stock: {
        count: 7,
        products: ["A", "B", "C", "D", "E"].map((n, i) => product(`p${i}`, n, 0)),
      },
      low_stock: EMPTY,
    });
    renderWithProviders(<StockAlertsBanner />);
    expect(
      await screen.findByText("7 produits en rupture : A, B, C, D, E et 2 autre(s)"),
    ).toBeInTheDocument();
  });

  it("ruptures et stocks critiques affichés ensemble", async () => {
    mockAlerts({
      threshold: 5,
      out_of_stock: { count: 1, products: [product("p1", "Tee", 0)] },
      low_stock: { count: 1, products: [product("p2", "Jean", 3)] },
    });
    renderWithProviders(<StockAlertsBanner />);
    expect(await screen.findAllByRole("link")).toHaveLength(2);
  });
});

describe("useStockAlerts", () => {
  it("GET admin/stock-alerts", async () => {
    mockAlerts({ threshold: 5, out_of_stock: EMPTY, low_stock: EMPTY });
    const queryClient = createTestQueryClient();
    const { result } = renderHook(() => useStockAlerts(), {
      wrapper: ({ children }) => <Providers queryClient={queryClient}>{children}</Providers>,
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(result.current.data?.threshold).toBe(5);
  });
});
