import { fireEvent, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";
import { describe, expect, it, vi } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { ProductEditor } from "@/features/catalog/components/product-editor";
import { api } from "@/lib/api";
import type { AdminProduct } from "@/features/catalog/types";

import { apiError, proxyUrl, server } from "../../msw/server";
import { navigationState } from "../../setup";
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
    stock: 5,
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
    images: [],
    attributes: [],
    variants: [{ id: 1, options: { size: "M" }, sku: "SKU-M", price: null, stock: 5, sold_count: 0 }],
    completion: {
      percent: 80,
      items: {
        title: true,
        category: true,
        description: true,
        main_image: false,
        variants: true,
        stock: true,
      },
      missing: ["main_image"],
    },
    is_low_stock: false,
    tryon_mode: "auto",
    tryon_image: null,
    tryon_slot: null,
    tryon_suggested_slot: null,
    ...overrides,
  };
}

function mockRefs() {
  server.use(
    http.get(proxyUrl("admin/brands"), () =>
      HttpResponse.json({ data: [], meta: { page: 1, limit: 100, total: 0 } }),
    ),
    http.get(proxyUrl("admin/colors"), () =>
      HttpResponse.json({ data: [], meta: { page: 1, limit: 100, total: 0 } }),
    ),
    http.get(proxyUrl("admin/categories"), () =>
      HttpResponse.json({ data: [], meta: { page: 1, limit: 100, total: 0 } }),
    ),
  );
}

describe("VariantsTab (via ProductEditor, ?tab=variants)", () => {
  it("409 SKU_TAKEN affiche le toast dédié et garde l'onglet variantes", async () => {
    navigationState.searchParams = new URLSearchParams("tab=variants");
    mockRefs();
    const current = product();
    server.use(http.get(proxyUrl("admin/products/p1"), () => HttpResponse.json(current)));
    server.use(
      http.put(proxyUrl("admin/products/p1/variants"), () =>
        HttpResponse.json(apiError("SKU_TAKEN", "SKU déjà pris."), { status: 409 }),
      ),
    );
    renderWithProviders(
      <>
        <ProductEditor productId="p1" />
        <Toaster />
      </>,
    );

    const skuInput = await screen.findByLabelText("SKU 1");
    fireEvent.change(skuInput, { target: { value: "SKU-DUPLICATE" } });
    fireEvent.click(screen.getByRole("tab", { name: "Information" }));

    expect(
      await screen.findByText("Un SKU est déjà utilisé par un autre produit ou variante."),
    ).toBeInTheDocument();
    expect(screen.getByRole("tab", { name: "Variantes & stock" })).toHaveAttribute(
      "aria-selected",
      "true",
    );
  });

  it("ajoute une variante et enregistre par PUT au changement d'onglet", async () => {
    navigationState.searchParams = new URLSearchParams("tab=variants");
    mockRefs();
    const current = product({ variants: [] });
    server.use(http.get(proxyUrl("admin/products/p1"), () => HttpResponse.json(current)));
    let putBody: unknown = null;
    server.use(
      http.put(proxyUrl("admin/products/p1/variants"), async ({ request }) => {
        putBody = await request.json();
        return HttpResponse.json({ data: [] });
      }),
    );
    renderWithProviders(<ProductEditor productId="p1" />);

    await screen.findByText("Aucune variante. Un produit publié doit avoir au moins une variante.");
    fireEvent.click(screen.getByRole("button", { name: "Ajouter une variante" }));
    fireEvent.change(screen.getByLabelText("Taille / option 1"), { target: { value: "L" } });
    fireEvent.change(screen.getByLabelText("Stock 1"), { target: { value: "3" } });

    fireEvent.click(screen.getByRole("tab", { name: "Information" }));

    await waitFor(() =>
      expect(putBody).toMatchObject([{ options: { size: "L" }, stock: 3 }]),
    );
  });
});

describe("MediaTab (via ProductEditor, ?tab=media)", () => {
  it("rejette un fichier trop volumineux côté client sans appeler l'API", async () => {
    navigationState.searchParams = new URLSearchParams("tab=media");
    mockRefs();
    const current = product();
    server.use(http.get(proxyUrl("admin/products/p1"), () => HttpResponse.json(current)));
    let uploadCalled = false;
    server.use(
      http.post(proxyUrl("admin/products/p1/images"), () => {
        uploadCalled = true;
        return HttpResponse.json({ data: [] }, { status: 201 });
      }),
    );
    renderWithProviders(
      <>
        <ProductEditor productId="p1" />
        <Toaster />
      </>,
    );

    await screen.findByText("parcourez vos fichiers");
    // Le champ fichier n'a pas de label direct (bouton "parcourez vos fichiers") ; on le cible par id.
    const input = document.getElementById("product-images") as HTMLInputElement;
    const bigFile = new File([new Uint8Array(6 * 1024 * 1024)], "big.png", {
      type: "image/png",
    });
    await userEvent.upload(input, bigFile);

    expect(
      await screen.findByText("big.png : L'image ne doit pas dépasser 5 Mo."),
    ).toBeInTheDocument();
    expect(uploadCalled).toBe(false);
  });

  it("rejette un type de fichier non supporté côté client", async () => {
    navigationState.searchParams = new URLSearchParams("tab=media");
    mockRefs();
    const current = product();
    server.use(http.get(proxyUrl("admin/products/p1"), () => HttpResponse.json(current)));
    renderWithProviders(
      <>
        <ProductEditor productId="p1" />
        <Toaster />
      </>,
    );

    await screen.findByText("parcourez vos fichiers");
    const input = document.getElementById("product-images") as HTMLInputElement;
    const pdf = new File([new Uint8Array(10)], "doc.pdf", { type: "application/pdf" });
    // userEvent.upload filtre selon l'attribut `accept` ; un renommage d'extension ou un
    // glisser-déposer peut contourner ce filtre navigateur, d'où la validation cliente en défense.
    fireEvent.change(input, { target: { files: [pdf] } });

    expect(
      await screen.findByText("doc.pdf : Format non pris en charge (PNG, JPEG ou WebP)."),
    ).toBeInTheDocument();
  });

  // Note infra : jsdom/undici (Node 24) ne sait pas convertir un `File` glissé dans un
  // `FormData` lors de l'interception fetch de msw (`makeCompatFormData` lève une exception),
  // pour n'importe quelle méthode HTTP — reproduit avec un appel `api.post` direct hors React.
  // On vérifie donc la construction de la requête (FormData, champ répété "images") en espionnant
  // `api.post`, plutôt qu'en laissant la requête réelle transiter par msw.
  it("envoie une image acceptée en FormData avec le champ répété 'images'", async () => {
    navigationState.searchParams = new URLSearchParams("tab=media");
    mockRefs();
    const current = product();
    server.use(http.get(proxyUrl("admin/products/p1"), () => HttpResponse.json(current)));
    const postSpy = vi
      .spyOn(api, "post")
      .mockResolvedValue({ data: [] } as Awaited<ReturnType<typeof api.post>>);
    renderWithProviders(
      <>
        <ProductEditor productId="p1" />
        <Toaster />
      </>,
    );

    await screen.findByText("parcourez vos fichiers");
    const input = document.getElementById("product-images") as HTMLInputElement;
    const image = new File([new Uint8Array(10)], "ok.png", { type: "image/png" });
    await userEvent.upload(input, image);

    await waitFor(() => expect(postSpy).toHaveBeenCalledWith("admin/products/p1/images", expect.any(FormData)));
    const form = postSpy.mock.calls[0]?.[1] as FormData;
    const files = form.getAll("images");
    expect(files).toHaveLength(1);
    expect((files[0] as File).name).toBe("ok.png");
    expect(await screen.findByText("1 image ajoutée.")).toBeInTheDocument();
    postSpy.mockRestore();
  });
});
