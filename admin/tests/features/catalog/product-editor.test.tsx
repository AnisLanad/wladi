import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { ProductEditor } from "@/features/catalog/components/product-editor";
import type { AdminProduct } from "@/features/catalog/types";

import { apiError, proxyUrl, server } from "../../msw/server";
import { routerMock } from "../../setup";
import { renderWithProviders } from "../../utils";

function product(overrides: Partial<AdminProduct> = {}): AdminProduct {
  return {
    id: "p1",
    slug: "produit-1",
    name: "Produit 1",
    sku: "SKU-1",
    category: { id: 1, name: "Polos", parent: null },
    brand: null,
    thumbnail: null,
    price: "3500.00",
    compare_at_price: null,
    stock: 0,
    stock_status: "in_stock",
    status: "draft",
    is_scheduled: false,
    planned_launch_at: null,
    sold_count: 0,
    created_at: "2026-01-01T00:00:00Z",
    updated_at: "2026-01-01T00:00:00Z",
    description: "Une description.",
    allow_backorder: false,
    backorder_lead_time: null,
    video_url: "",
    fit: "",
    season: "",
    age_ranges: [],
    audience: "unisex",
    rating_avg: "0.00",
    rating_count: 0,
    published_at: null,
    images: [{ id: 1, image: "/img.jpg", thumbnail: "/img-thumb.jpg", position: 0 }],
    attributes: [],
    variants: [
      { id: 1, options: { size: "M" }, sku: "SKU-M", price: null, stock: 5, sold_count: 0 },
    ],
    completion: {
      percent: 100,
      items: {
        title: true,
        category: true,
        description: true,
        main_image: true,
        variants: true,
        stock: true,
      },
      missing: [],
    },
    is_low_stock: false,
    tryon_mode: "auto",
    tryon_image: null,
    tryon_slot: null,
    tryon_suggested_slot: null,
    ...overrides,
  };
}

function mockBrandsAndColors() {
  server.use(
    http.get(proxyUrl("admin/brands"), () =>
      HttpResponse.json({ data: [], meta: { page: 1, limit: 100, total: 0 } }),
    ),
    http.get(proxyUrl("admin/colors"), () =>
      HttpResponse.json({ data: [], meta: { page: 1, limit: 100, total: 0 } }),
    ),
    http.get(proxyUrl("admin/categories"), () =>
      HttpResponse.json({
        data: [
          {
            id: 1,
            parent: null,
            name: "Polos",
            slug: "polos",
            image: null,
            position: 0,
            is_active: true,
            is_featured: false,
            tryon_mode: "auto",
            tryon_slot: null,
            product_count: 0,
            children_count: 0,
            created_at: "",
            updated_at: "",
          },
        ],
        meta: { page: 1, limit: 100, total: 1 },
      }),
    ),
  );
}

describe("ProductEditor — édition d'un produit existant", () => {
  it("quitter un onglet modifié déclenche un PATCH puis affiche 'Modifications enregistrées.'", async () => {
    mockBrandsAndColors();
    const current = product();
    server.use(http.get(proxyUrl("admin/products/p1"), () => HttpResponse.json(current)));
    let patchBody: unknown = null;
    server.use(
      http.patch(proxyUrl("admin/products/p1"), async ({ request }) => {
        patchBody = await request.json();
        return HttpResponse.json({ ...current, name: "Nouveau nom" });
      }),
    );
    renderWithProviders(
      <>
        <ProductEditor productId="p1" />
        <Toaster />
      </>,
    );

    const nameInput = await screen.findByLabelText(/Titre du produit/);
    fireEvent.change(nameInput, { target: { value: "Nouveau nom" } });

    fireEvent.click(screen.getByRole("tab", { name: "Médias" }));

    await waitFor(() => expect(patchBody).toMatchObject({ name: "Nouveau nom" }));
    expect(await screen.findByText("Modifications enregistrées.")).toBeInTheDocument();
  });

  it("un échec de sauvegarde (400) garde l'onglet et affiche l'erreur de champ", async () => {
    mockBrandsAndColors();
    const current = product();
    server.use(http.get(proxyUrl("admin/products/p1"), () => HttpResponse.json(current)));
    server.use(
      http.patch(proxyUrl("admin/products/p1"), () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", {
            compare_at_price: ["Doit être supérieur au prix."],
          }),
          { status: 400 },
        ),
      ),
    );
    renderWithProviders(<ProductEditor productId="p1" />);

    const nameInput = await screen.findByLabelText(/Titre du produit/);
    fireEvent.change(nameInput, { target: { value: "Autre nom" } });
    fireEvent.click(screen.getByRole("tab", { name: "Médias" }));

    expect(await screen.findByText("Doit être supérieur au prix.")).toBeInTheDocument();
    // L'onglet reste sur Information (la navigation est bloquée par l'échec).
    expect(screen.getByRole("tab", { name: "Information" })).toHaveAttribute(
      "aria-selected",
      "true",
    );
  });

  it("Publier est désactivé sous 100% de complétion, activé à 100%", async () => {
    mockBrandsAndColors();
    const incomplete = product({
      completion: {
        percent: 60,
        items: {
          title: true,
          category: true,
          description: false,
          main_image: false,
          variants: true,
          stock: true,
        },
        missing: ["description", "main_image"],
      },
    });
    server.use(http.get(proxyUrl("admin/products/p1"), () => HttpResponse.json(incomplete)));
    renderWithProviders(<ProductEditor productId="p1" />);

    await screen.findByText("60%");
    expect(screen.getByRole("button", { name: "Publier" })).toBeDisabled();
    expect(screen.getByText("Complétez la fiche (100 %) pour publier.")).toBeInTheDocument();
  });

  it("Publier à 100% appelle POST publish et affiche 'Produit publié.'", async () => {
    mockBrandsAndColors();
    const complete = product();
    server.use(http.get(proxyUrl("admin/products/p1"), () => HttpResponse.json(complete)));
    let published = false;
    server.use(
      http.post(proxyUrl("admin/products/p1/publish"), () => {
        published = true;
        return HttpResponse.json({ ...complete, status: "published" });
      }),
    );
    renderWithProviders(
      <>
        <ProductEditor productId="p1" />
        <Toaster />
      </>,
    );

    await screen.findByText("100%");
    fireEvent.click(screen.getByRole("button", { name: "Publier" }));

    await waitFor(() => expect(published).toBe(true));
    expect(await screen.findByText("Produit publié.")).toBeInTheDocument();
  });

  it("422 PRODUCT_INCOMPLETE à la publication affiche un toast d'erreur", async () => {
    mockBrandsAndColors();
    const complete = product();
    server.use(http.get(proxyUrl("admin/products/p1"), () => HttpResponse.json(complete)));
    server.use(
      http.post(proxyUrl("admin/products/p1/publish"), () =>
        HttpResponse.json(apiError("PRODUCT_INCOMPLETE", "Produit incomplet."), { status: 422 }),
      ),
    );
    renderWithProviders(
      <>
        <ProductEditor productId="p1" />
        <Toaster />
      </>,
    );

    await screen.findByText("100%");
    fireEvent.click(screen.getByRole("button", { name: "Publier" }));

    expect(await screen.findByText("Produit incomplet.")).toBeInTheDocument();
  });
});

describe("ProductEditor — création d'un produit", () => {
  it("le premier enregistrement POST puis redirige vers /catalogue/<id>?tab=media", async () => {
    mockBrandsAndColors();
    const created = product({ id: "new-id", name: "Produit neuf" });
    let postBody: unknown = null;
    server.use(
      http.post(proxyUrl("admin/products"), async ({ request }) => {
        postBody = await request.json();
        return HttpResponse.json(created, { status: 201 });
      }),
    );
    renderWithProviders(<ProductEditor />);

    const nameInput = await screen.findByLabelText(/Titre du produit/);
    fireEvent.change(nameInput, { target: { value: "Produit neuf" } });
    fireEvent.click(screen.getByRole("tab", { name: "Médias" }));

    await waitFor(() => expect(postBody).toMatchObject({ name: "Produit neuf" }));
    await waitFor(() =>
      expect(routerMock.replace).toHaveBeenCalledWith("/catalogue/new-id?tab=media"),
    );
  });
});

describe("ProductEditor — âges et public (Module 14)", () => {
  it("affiche les tranches du produit (aria-pressed) et le public", async () => {
    mockBrandsAndColors();
    server.use(
      http.get(proxyUrl("admin/products/p1"), () =>
        HttpResponse.json(product({ age_ranges: ["3-5", "10-13"], audience: "girl" })),
      ),
    );
    renderWithProviders(<ProductEditor productId="p1" />);
    await screen.findByLabelText(/Titre du produit/);

    const group = screen.getByRole("group", { name: "Tranches d'âge" });
    const pressed = (label: string) =>
      within(group).getByRole("button", { name: label }).getAttribute("aria-pressed");
    expect(pressed("0-2 ans")).toBe("false");
    expect(pressed("3-5 ans")).toBe("true");
    expect(pressed("6-9 ans")).toBe("false");
    expect(pressed("10-13 ans")).toBe("true");
    expect(pressed("14-18 ans")).toBe("false");
    expect(screen.getByRole("combobox", { name: "Public" })).toHaveTextContent("Fille");
  });

  it("basculer des tranches puis changer d'onglet envoie age_ranges ordonné dans le PATCH", async () => {
    mockBrandsAndColors();
    const current = product({ age_ranges: ["10-13"] });
    server.use(http.get(proxyUrl("admin/products/p1"), () => HttpResponse.json(current)));
    let patchBody: Record<string, unknown> | null = null;
    server.use(
      http.patch(proxyUrl("admin/products/p1"), async ({ request }) => {
        patchBody = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(current);
      }),
    );
    renderWithProviders(<ProductEditor productId="p1" />);
    await screen.findByLabelText(/Titre du produit/);

    const group = screen.getByRole("group", { name: "Tranches d'âge" });
    fireEvent.click(within(group).getByRole("button", { name: "6-9 ans" }));
    fireEvent.click(within(group).getByRole("button", { name: "0-2 ans" }));
    expect(within(group).getByRole("button", { name: "6-9 ans" })).toHaveAttribute(
      "aria-pressed",
      "true",
    );
    // Désélection
    fireEvent.click(within(group).getByRole("button", { name: "10-13 ans" }));
    expect(within(group).getByRole("button", { name: "10-13 ans" })).toHaveAttribute(
      "aria-pressed",
      "false",
    );
    fireEvent.click(within(group).getByRole("button", { name: "10-13 ans" }));

    fireEvent.click(screen.getByRole("tab", { name: "Médias" }));

    await waitFor(() => expect(patchBody).not.toBeNull());
    expect(patchBody).toMatchObject({ age_ranges: ["0-2", "6-9", "10-13"], audience: "unisex" });
  });

  it("changer le public envoie audience dans le PATCH", async () => {
    mockBrandsAndColors();
    const current = product();
    server.use(http.get(proxyUrl("admin/products/p1"), () => HttpResponse.json(current)));
    let patchBody: Record<string, unknown> | null = null;
    server.use(
      http.patch(proxyUrl("admin/products/p1"), async ({ request }) => {
        patchBody = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(current);
      }),
    );
    renderWithProviders(<ProductEditor productId="p1" />);
    await screen.findByLabelText(/Titre du produit/);

    expect(screen.getByRole("combobox", { name: "Public" })).toHaveTextContent("Mixte");
    fireEvent.click(screen.getByRole("combobox", { name: "Public" }));
    fireEvent.click(await screen.findByRole("option", { name: "Garçon" }));
    fireEvent.click(screen.getByRole("tab", { name: "Médias" }));

    await waitFor(() => expect(patchBody).not.toBeNull());
    expect(patchBody).toMatchObject({ audience: "boy", age_ranges: [] });
  });

  it("une erreur 400 sur age_ranges garde l'onglet", async () => {
    mockBrandsAndColors();
    const current = product();
    server.use(http.get(proxyUrl("admin/products/p1"), () => HttpResponse.json(current)));
    server.use(
      http.patch(proxyUrl("admin/products/p1"), () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", { age_ranges: ["Choix invalide."] }),
          {
            status: 400,
          },
        ),
      ),
    );
    renderWithProviders(<ProductEditor productId="p1" />);
    await screen.findByLabelText(/Titre du produit/);
    const group = screen.getByRole("group", { name: "Tranches d'âge" });
    fireEvent.click(within(group).getByRole("button", { name: "3-5 ans" }));
    fireEvent.click(screen.getByRole("tab", { name: "Médias" }));

    await waitFor(() =>
      expect(screen.getByRole("tab", { name: "Information" })).toHaveAttribute(
        "aria-selected",
        "true",
      ),
    );
  });
});
