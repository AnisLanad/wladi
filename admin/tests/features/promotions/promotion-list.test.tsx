import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { PromotionList } from "@/features/promotions/components/promotion-list";

import { navigationState, routerMock } from "../../setup";
import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { mockProducts, mockPromotionList, promotionRow } from "./fixtures";

function renderList() {
  return renderWithProviders(
    <>
      <PromotionList />
      <Toaster />
    </>,
  );
}

describe("PromotionList", () => {
  it("colonnes et lignes : nom + description, remise, produits, période, statut", async () => {
    mockPromotionList([
      promotionRow(),
      promotionRow({
        id: 4,
        name: "Déstockage",
        description: "",
        discount_type: "fixed",
        value: "500.00",
        label: "-500.00 DZD",
        product_count: 1,
        is_applied: false,
        status: "scheduled",
      }),
    ]);
    renderList();
    await screen.findByText("Summer sale");
    const table = screen.getByRole("table");
    for (const header of ["Promotion", "Remise", "Produits", "Période", "Statut"]) {
      expect(within(table).getByRole("columnheader", { name: new RegExp(header) })).toBeInTheDocument();
    }
    expect(within(table).getByText("30% OFF on selected items")).toBeInTheDocument();
    expect(within(table).getByText("-30%")).toBeInTheDocument();
    expect(within(table).getByText("2 produits")).toBeInTheDocument();
    expect(within(table).getByText("1 produit")).toBeInTheDocument();
    expect(within(table).getByText("Actif")).toBeInTheDocument();
    expect(within(table).getByText("Planifié")).toBeInTheDocument();
    // « Prix remisés en ligne » uniquement pour la promotion appliquée.
    expect(within(table).getAllByText("Prix remisés en ligne")).toHaveLength(1);
  });

  it("onglets avec compteurs", async () => {
    mockPromotionList();
    renderList();
    const tablist = await screen.findByRole("tablist", { name: "Filtrer par statut" });
    await waitFor(() =>
      expect(within(tablist).getByRole("tab", { name: /Actifs-\(1\)/ })).toBeInTheDocument(),
    );
    expect(within(tablist).getByRole("tab", { name: /Planifiés-\(1\)/ })).toBeInTheDocument();
  });

  it("lit tab, q et tri depuis l'URL ; tri par défaut -starts_at", async () => {
    const defaults = mockPromotionList();
    renderList();
    await waitFor(() => expect(defaults.length).toBeGreaterThan(0));
    expect(defaults[0].searchParams.get("sort")).toBe("-starts_at");
  });

  it("paramètres d'URL transmis à l'API", async () => {
    navigationState.searchParams = new URLSearchParams("tab=scheduled&q=ete&sort=name");
    const requests = mockPromotionList();
    renderList();
    await waitFor(() => expect(requests.length).toBeGreaterThan(0));
    const params = requests.at(-1)!.searchParams;
    expect(params.get("tab")).toBe("scheduled");
    expect(params.get("q")).toBe("ete");
    expect(params.get("sort")).toBe("name");
  });

  it("changer d'onglet pousse ?tab=", async () => {
    mockPromotionList();
    renderList();
    fireEvent.click(await screen.findByRole("tab", { name: /Terminés/ }));
    await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
    expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("tab=expired");
  });

  it("état vide et erreur", async () => {
    mockPromotionList([]);
    renderList();
    expect(await screen.findByText("Aucune promotion")).toBeInTheDocument();
  });

  it("erreur de chargement : Réessayer", async () => {
    server.use(
      http.get(proxyUrl("admin/promotions"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
    );
    renderList();
    expect(await screen.findByRole("button", { name: "Réessayer" })).toBeInTheDocument();
  });

  it("suppression : confirmation, DELETE puis toast", async () => {
    mockPromotionList();
    let deleted = false;
    server.use(
      http.delete(proxyUrl("admin/promotions/3"), () => {
        deleted = true;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    renderList();
    fireEvent.click(await screen.findByRole("button", { name: "Supprimer Summer sale" }));
    const dialog = await screen.findByRole("alertdialog");
    expect(within(dialog).getByText("Supprimer la promotion « Summer sale » ?")).toBeInTheDocument();
    fireEvent.click(within(dialog).getByRole("button", { name: "Supprimer" }));
    await waitFor(() => expect(deleted).toBe(true));
    expect(
      await screen.findByText("Promotion supprimée : les prix d'origine sont rétablis."),
    ).toBeInTheDocument();
  });

  it("suppression en échec : toast avec le message de l'API", async () => {
    mockPromotionList();
    server.use(
      http.delete(proxyUrl("admin/promotions/3"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur serveur."), { status: 500 }),
      ),
    );
    renderList();
    fireEvent.click(await screen.findByRole("button", { name: "Supprimer Summer sale" }));
    const dialog = await screen.findByRole("alertdialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Supprimer" }));
    expect(await screen.findByText("Erreur serveur.")).toBeInTheDocument();
  });

  it("« Nouvelle promotion » ouvre le dialog de création", async () => {
    mockPromotionList();
    mockProducts();
    renderList();
    fireEvent.click(await screen.findByRole("button", { name: /Nouvelle promotion/ }));
    const dialog = await screen.findByRole("dialog");
    expect(within(dialog).getByText("Nouvelle promotion produit")).toBeInTheDocument();
  });

  it("« Modifier » charge le détail puis préremplit le dialog", async () => {
    mockPromotionList();
    mockProducts();
    server.use(
      http.get(proxyUrl("admin/promotions/3"), () =>
        HttpResponse.json(
          promotionRow({
            products: [
              {
                id: "p1",
                name: "Tee coton",
                slug: "tee",
                sku: null,
                status: "published",
                thumbnail: null,
                original_price: "1000.00",
                promo_price: "700.00",
                stock: 5,
              },
            ],
          }),
        ),
      ),
    );
    renderList();
    fireEvent.click(await screen.findByRole("button", { name: "Modifier Summer sale" }));
    // Le dialog de chargement est remplacé par le formulaire : ne pas garder de référence.
    expect(await screen.findByDisplayValue("Summer sale")).toBeInTheDocument();
    const dialog = screen.getByRole("dialog");
    expect(
      within(within(dialog).getByRole("list", { name: "Produits sélectionnés" })).getByText(
        "Tee coton",
      ),
    ).toBeInTheDocument();
    expect(within(dialog).getByText("1 produit sélectionné")).toBeInTheDocument();
  });
});
