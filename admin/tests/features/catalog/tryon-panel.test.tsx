import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { CategoriesManager } from "@/features/catalog/components/categories-manager";
import { TryOnPanel } from "@/features/catalog/components/tryon-panel";
import type { AdminCategory, AdminProduct } from "@/features/catalog/types";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";

const IMAGES = [
  { id: 11, image: "https://cdn.example.com/a.jpg", thumbnail: null, position: 0 },
  { id: 12, image: "https://cdn.example.com/b.jpg", thumbnail: null, position: 1 },
  { id: 13, image: "https://cdn.example.com/c.jpg", thumbnail: null, position: 2 },
];

function product(overrides: Partial<AdminProduct> = {}): AdminProduct {
  return {
    id: "p1",
    slug: "produit-1",
    name: "T-shirt",
    images: IMAGES,
    tryon_mode: "auto",
    tryon_image: null,
    tryon_slot: "top",
    tryon_suggested_slot: "top",
    ...overrides,
  } as AdminProduct;
}

function renderPanel(p: AdminProduct) {
  return renderWithProviders(
    <>
      <TryOnPanel product={p} />
      <Toaster />
    </>,
  );
}

function capturePatch(response: Partial<AdminProduct> = {}) {
  const captured: { body: unknown } = { body: null };
  server.use(
    http.patch(proxyUrl("admin/products/p1"), async ({ request }) => {
      captured.body = await request.json();
      return HttpResponse.json(product(response));
    }),
  );
  return captured;
}

describe("TryOnPanel", () => {
  it("badge « Essayable : Haut » quand le produit a un type", () => {
    renderPanel(product());
    expect(screen.getByText("Essayable : Haut")).toBeInTheDocument();
    expect(screen.getByText("Détection automatique : Haut.")).toBeInTheDocument();
  });

  it("badge « Non essayable » et astuce sans détection", () => {
    renderPanel(product({ tryon_slot: null, tryon_suggested_slot: null }));
    expect(screen.getByText("Non essayable")).toBeInTheDocument();
    expect(
      screen.getByText("Aucun type détecté automatiquement (nom ou catégorie)."),
    ).toBeInTheDocument();
    expect(screen.getByRole("combobox")).toHaveTextContent("Automatique");
  });

  it("le mode automatique affiche le type détecté", () => {
    renderPanel(product({ tryon_suggested_slot: "shoes", tryon_slot: "shoes" }));
    expect(screen.getByRole("combobox")).toHaveTextContent("Automatique (Chaussures)");
  });

  it("choisir un type envoie PATCH tryon_mode et confirme", async () => {
    const captured = capturePatch({ tryon_mode: "bottom", tryon_slot: "bottom" });
    renderPanel(product());

    fireEvent.click(screen.getByRole("combobox"));
    fireEvent.click(await screen.findByRole("option", { name: "Bas" }));

    await waitFor(() => expect(captured.body).toEqual({ tryon_mode: "bottom" }));
    expect(await screen.findByText("Essayage virtuel mis à jour.")).toBeInTheDocument();
  });

  it("« Jamais essayable » envoie tryon_mode none", async () => {
    const captured = capturePatch({ tryon_mode: "none", tryon_slot: null });
    renderPanel(product());

    fireEvent.click(screen.getByRole("combobox"));
    fireEvent.click(await screen.findByRole("option", { name: "Jamais essayable" }));

    await waitFor(() => expect(captured.body).toEqual({ tryon_mode: "none" }));
  });

  it("échec du PATCH : toast d'erreur", async () => {
    server.use(
      http.patch(proxyUrl("admin/products/p1"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Panne."), { status: 500 }),
      ),
    );
    renderPanel(product());

    fireEvent.click(screen.getByRole("combobox"));
    fireEvent.click(await screen.findByRole("option", { name: "Haut" }));

    expect(await screen.findByText("Panne.")).toBeInTheDocument();
  });

  it("photos : l'image principale est cochée par défaut", () => {
    renderPanel(product());
    const radios = screen.getAllByRole("radio");
    expect(radios).toHaveLength(3);
    expect(radios.map((r) => r.getAttribute("aria-checked"))).toEqual(["true", "false", "false"]);
  });

  it("photos : la photo choisie (tryon_image) est cochée", () => {
    renderPanel(product({ tryon_image: 12 }));
    const radios = screen.getAllByRole("radio");
    expect(radios.map((r) => r.getAttribute("aria-checked"))).toEqual(["false", "true", "false"]);
  });

  it("choisir une autre photo envoie PATCH tryon_image avec son id", async () => {
    const captured = capturePatch({ tryon_image: 13 });
    renderPanel(product());

    fireEvent.click(screen.getByRole("radio", { name: "Utiliser l'image 3 pour l'essayage" }));

    await waitFor(() => expect(captured.body).toEqual({ tryon_image: 13 }));
  });

  it("choisir la 1re image envoie tryon_image null (suit l'image principale)", async () => {
    const captured = capturePatch({ tryon_image: null });
    renderPanel(product({ tryon_image: 12 }));

    fireEvent.click(screen.getByRole("radio", { name: "Utiliser l'image 1 pour l'essayage" }));

    await waitFor(() => expect(captured.body).toEqual({ tryon_image: null }));
  });

  it("cliquer la photo déjà active n'envoie rien", async () => {
    let called = false;
    server.use(
      http.patch(proxyUrl("admin/products/p1"), () => {
        called = true;
        return HttpResponse.json(product());
      }),
    );
    renderPanel(product());

    fireEvent.click(screen.getByRole("radio", { name: "Utiliser l'image 1 pour l'essayage" }));
    await new Promise((resolve) => setTimeout(resolve, 20));
    expect(called).toBe(false);
  });

  it("sans image : message et aucun choix de photo", () => {
    renderPanel(product({ images: [], tryon_slot: null }));
    expect(screen.getByText("Ajoutez une image pour rendre l'article essayable.")).toBeInTheDocument();
    expect(screen.queryAllByRole("radio")).toHaveLength(0);
  });

  it("mode « jamais » : le choix de photo est masqué", () => {
    renderPanel(product({ tryon_mode: "none", tryon_slot: null }));
    expect(screen.queryAllByRole("radio")).toHaveLength(0);
    expect(screen.getByText("Non essayable")).toBeInTheDocument();
  });
});

function category(overrides: Partial<AdminCategory> = {}): AdminCategory {
  return {
    id: 1,
    parent: null,
    name: "Jeans",
    slug: "jeans",
    image: null,
    position: 0,
    is_active: true,
    is_featured: false,
    tryon_mode: "auto",
    tryon_slot: "bottom",
    product_count: 3,
    children_count: 0,
    created_at: "2026-01-01T00:00:00Z",
    updated_at: "2026-01-01T00:00:00Z",
    ...overrides,
  };
}

function mockCategories(rows: AdminCategory[]) {
  server.use(
    http.get(proxyUrl("admin/categories"), () =>
      HttpResponse.json({ data: rows, meta: { page: 1, limit: 100, total: rows.length } }),
    ),
  );
}

describe("CategoriesManager — essayage virtuel", () => {
  it("colonne « Essayage » : type de la catégorie ou tiret", async () => {
    mockCategories([
      category({ id: 1, name: "Jeans", tryon_slot: "bottom" }),
      category({ id: 2, name: "Écharpes", slug: "echarpes", tryon_slot: null }),
    ]);
    renderWithProviders(<CategoriesManager />);

    await screen.findByText("Jeans");
    expect(screen.getByRole("columnheader", { name: "Essayage" })).toBeInTheDocument();
    const jeans = screen.getByRole("row", { name: /Jeans/ });
    expect(within(jeans).getByText("Bas")).toBeInTheDocument();
    const scarves = screen.getByRole("row", { name: /Écharpes/ });
    expect(within(scarves).getByText("—", { selector: "span" })).toBeInTheDocument();
  });

  it("le dialogue envoie tryon_mode à la création (auto par défaut)", async () => {
    mockCategories([]);
    let body: Record<string, unknown> = {};
    server.use(
      http.post(proxyUrl("admin/categories"), async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(category({ id: 9, name: "Nouveau" }), { status: 201 });
      }),
    );
    renderWithProviders(
      <>
        <CategoriesManager />
        <Toaster />
      </>,
    );

    fireEvent.click(await screen.findByRole("button", { name: /Nouvelle catégorie/ }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText("Nom", { exact: false }), {
      target: { value: "Nouveau" },
    });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(body).toMatchObject({ name: "Nouveau", tryon_mode: "auto" }));
  });

  it("modifier le type de pièce envoie le nouveau tryon_mode", async () => {
    mockCategories([category({ id: 1, name: "Jeans", tryon_mode: "auto", tryon_slot: "bottom" })]);
    let body: Record<string, unknown> = {};
    server.use(
      http.patch(proxyUrl("admin/categories/1"), async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(category({ tryon_mode: "none", tryon_slot: null }));
      }),
    );
    renderWithProviders(
      <>
        <CategoriesManager />
        <Toaster />
      </>,
    );

    await screen.findByText("Jeans");
    fireEvent.click(screen.getByRole("button", { name: /Modifier Jeans/ }));
    const dialog = await screen.findByRole("dialog");
    // Astuce de détection affichée en mode automatique.
    expect(within(dialog).getByText("Détection automatique : Bas.")).toBeInTheDocument();
    fireEvent.click(within(dialog).getByRole("combobox", { name: "Type de pièce" }));
    fireEvent.click(await screen.findByRole("option", { name: "Jamais essayable" }));
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(body).toMatchObject({ tryon_mode: "none" }));
  });
});
