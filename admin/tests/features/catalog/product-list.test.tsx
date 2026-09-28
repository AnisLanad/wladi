import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { ProductList } from "@/features/catalog/components/product-list";
import type { AdminProductRow } from "@/features/catalog/types";

import { navigationState, routerMock } from "../../setup";
import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";

function row(overrides: Partial<AdminProductRow>): AdminProductRow {
  return {
    id: "p1",
    slug: "produit-1",
    name: "Produit 1",
    sku: "SKU-1",
    category: { id: 1, name: "Polos" },
    brand: { id: 1, name: "Nike" },
    thumbnail: null,
    price: "3500.00",
    compare_at_price: null,
    stock: 10,
    stock_status: "in_stock",
    status: "published",
    is_scheduled: false,
    planned_launch_at: null,
    sold_count: 5,
    created_at: "2026-01-01T00:00:00Z",
    updated_at: "2026-01-01T00:00:00Z",
    ...overrides,
  };
}

const COUNTS = { all: 3, published: 1, out_of_stock: 1, drafts: 1, archived: 0 };

function mockList(rows: AdminProductRow[] = [row({})]) {
  server.use(
    http.get(proxyUrl("admin/products"), () =>
      HttpResponse.json({ data: rows, meta: { page: 1, limit: 20, total: rows.length, counts: COUNTS } }),
    ),
  );
  server.use(
    http.get(proxyUrl("admin/brands"), () =>
      HttpResponse.json({ data: [{ id: 1, name: "Nike" }], meta: { page: 1, limit: 100, total: 1 } }),
    ),
  );
}

describe("ProductList", () => {
  it("affiche les onglets avec les compteurs de meta.counts", async () => {
    mockList();
    renderWithProviders(<ProductList />);

    const tablist = await screen.findByRole("tablist", { name: "Filtrer par statut" });
    await waitFor(() =>
      expect(within(tablist).getByRole("tab", { name: /Publiés-\(1\)/ })).toBeInTheDocument(),
    );
    expect(within(tablist).getByRole("tab", { name: /En rupture-\(1\)/ })).toBeInTheDocument();
    expect(within(tablist).getByRole("tab", { name: /Brouillons-\(1\)/ })).toBeInTheDocument();
    expect(within(tablist).getByRole("tab", { name: /Archivés-\(0\)/ })).toBeInTheDocument();
    // L'onglet "Tous" n'affiche pas de compteur.
    expect(within(tablist).getByRole("tab", { name: "Tous" })).toBeInTheDocument();
  });

  it("change d'onglet en poussant le filtre tab dans l'URL", async () => {
    mockList();
    renderWithProviders(<ProductList />);

    await screen.findByRole("tab", { name: /Publiés/ });
    fireEvent.click(screen.getByRole("tab", { name: /Publiés/ }));

    await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
    const lastUrl = routerMock.replace.mock.calls.at(-1)?.[0] as string;
    expect(lastUrl).toContain("tab=published");
  });

  it("la recherche met à jour l'URL (?q=) et redémarre à la page 1", async () => {
    mockList();
    renderWithProviders(<ProductList />);

    const search = await screen.findByPlaceholderText("Rechercher dans le tableau de bord");
    fireEvent.change(search, { target: { value: "polo" } });

    await waitFor(() => {
      const lastUrl = routerMock.replace.mock.calls.at(-1)?.[0] as string;
      expect(lastUrl).toContain("q=polo");
    });
  });

  it("le tri met à jour l'URL (?sort=)", async () => {
    mockList();
    const user = userEvent.setup();
    renderWithProviders(<ProductList />);

    await user.click(await screen.findByRole("button", { name: "Trier" }));
    await user.click(await screen.findByRole("menuitemradio", { name: "Prix croissant" }));

    await waitFor(() => {
      const lastUrl = routerMock.replace.mock.calls.at(-1)?.[0] as string;
      expect(lastUrl).toContain("sort=price");
    });
  });

  it("lit tab/q/sort depuis l'URL initiale", async () => {
    navigationState.searchParams = new URLSearchParams("tab=drafts&q=chemise&sort=-price");
    mockList([row({ status: "draft" })]);
    renderWithProviders(<ProductList />);

    const tablist = await screen.findByRole("tablist", { name: "Filtrer par statut" });
    expect(within(tablist).getByRole("tab", { name: /Brouillons/ })).toHaveAttribute(
      "aria-selected",
      "true",
    );
    expect(screen.getByPlaceholderText("Rechercher dans le tableau de bord")).toHaveValue(
      "chemise",
    );
  });

  it("supprime un produit via le dialog de confirmation (DELETE)", async () => {
    mockList([row({ id: "p1", name: "Produit à supprimer" })]);
    let deleteCalled = false;
    server.use(
      http.delete(proxyUrl("admin/products/p1"), () => {
        deleteCalled = true;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    renderWithProviders(
      <>
        <ProductList />
        <Toaster />
      </>,
    );

    await screen.findByText("Produit à supprimer");
    fireEvent.click(screen.getByRole("button", { name: "Supprimer Produit à supprimer" }));

    const dialog = await screen.findByRole("alertdialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Supprimer" }));

    await waitFor(() => expect(deleteCalled).toBe(true));
    expect(await screen.findByText("Produit supprimé.")).toBeInTheDocument();
  });

  it("action groupée : sélectionner puis publier, affiche les échecs en toast", async () => {
    mockList([row({ id: "p1", name: "Produit A" }), row({ id: "p2", name: "Produit B" })]);
    server.use(
      http.post(proxyUrl("admin/products/bulk"), async ({ request }) => {
        const body = (await request.json()) as { ids: string[]; action: string };
        expect(body.action).toBe("publish");
        return HttpResponse.json({ done: ["p1"], failed: { p2: "Produit incomplet." } });
      }),
    );
    renderWithProviders(
      <>
        <ProductList />
        <Toaster />
      </>,
    );

    await screen.findByText("Produit A");
    const checkboxes = screen.getAllByRole("checkbox", { name: "Sélectionner la ligne" });
    fireEvent.click(checkboxes[0]);
    fireEvent.click(checkboxes[1]);

    fireEvent.click(screen.getByRole("button", { name: "Publier" }));

    expect(await screen.findByText("1 produit traité.")).toBeInTheDocument();
    expect(await screen.findByText("Produit B : Produit incomplet.")).toBeInTheDocument();
  });

  it("affiche un toast d'erreur si la suppression échoue", async () => {
    mockList([row({ id: "p1", name: "Produit X" })]);
    server.use(
      http.delete(proxyUrl("admin/products/p1"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur serveur."), { status: 500 }),
      ),
    );
    renderWithProviders(
      <>
        <ProductList />
        <Toaster />
      </>,
    );

    await screen.findByText("Produit X");
    fireEvent.click(screen.getByRole("button", { name: "Supprimer Produit X" }));
    const dialog = await screen.findByRole("alertdialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Supprimer" }));

    expect(await screen.findByText("Erreur serveur.")).toBeInTheDocument();
  });
});
