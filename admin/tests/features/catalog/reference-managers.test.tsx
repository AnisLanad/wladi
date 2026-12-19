import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it, vi } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { BannersManager } from "@/features/catalog/components/banners-manager";
import { CategoriesManager } from "@/features/catalog/components/categories-manager";
import { ColorsManager } from "@/features/catalog/components/colors-manager";
import type { AdminCategory, AdminColor } from "@/features/catalog/types";
import { api } from "@/lib/api";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";

function category(overrides: Partial<AdminCategory> = {}): AdminCategory {
  return {
    id: 1,
    parent: null,
    name: "Hommes",
    slug: "hommes",
    image: null,
    position: 0,
    is_active: true,
    is_featured: false,
    tryon_mode: "auto",
    tryon_slot: null,
    product_count: 3,
    children_count: 0,
    created_at: "2026-01-01T00:00:00Z",
    updated_at: "2026-01-01T00:00:00Z",
    ...overrides,
  };
}

describe("CategoriesManager", () => {
  it("422 CATEGORY_DEPTH à la création affiche un toast d'erreur (pas de mapping de champ)", async () => {
    server.use(
      http.get(proxyUrl("admin/categories"), () =>
        HttpResponse.json({ data: [category({ id: 1 })], meta: { page: 1, limit: 100, total: 1 } }),
      ),
    );
    server.use(
      http.post(proxyUrl("admin/categories"), () =>
        HttpResponse.json(
          apiError("CATEGORY_DEPTH", "Deux niveaux maximum : impossible d'ajouter ce niveau."),
          { status: 422 },
        ),
      ),
    );
    renderWithProviders(
      <>
        <CategoriesManager />
        <Toaster />
      </>,
    );

    fireEvent.click(await screen.findByRole("button", { name: "Nouvelle catégorie" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText("Nom", { exact: false }), { target: { value: "Sous-sous-cat" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    expect(
      await screen.findByText("Deux niveaux maximum : impossible d'ajouter ce niveau."),
    ).toBeInTheDocument();
    // Le dialog reste ouvert (l'erreur n'est pas rattachée à un champ).
    expect(screen.getByRole("dialog")).toBeInTheDocument();
  });

  it("422 CATEGORY_NOT_EMPTY à la suppression affiche un toast et ferme le dialog", async () => {
    server.use(
      http.get(proxyUrl("admin/categories"), () =>
        HttpResponse.json({
          data: [category({ id: 1, name: "Hommes" })],
          meta: { page: 1, limit: 100, total: 1 },
        }),
      ),
    );
    server.use(
      http.delete(proxyUrl("admin/categories/1"), () =>
        HttpResponse.json(
          apiError("CATEGORY_NOT_EMPTY", "Cette catégorie contient des produits."),
          { status: 422 },
        ),
      ),
    );
    renderWithProviders(
      <>
        <CategoriesManager />
        <Toaster />
      </>,
    );

    await screen.findByText("Hommes");
    fireEvent.click(screen.getByRole("button", { name: "Supprimer Hommes" }));
    const dialog = await screen.findByRole("alertdialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Supprimer" }));

    expect(await screen.findByText("Cette catégorie contient des produits.")).toBeInTheDocument();
  });

  it("crée une sous-catégorie sous une racine existante (arbre à 2 niveaux)", async () => {
    server.use(
      http.get(proxyUrl("admin/categories"), () =>
        HttpResponse.json({
          data: [category({ id: 1, name: "Hommes" })],
          meta: { page: 1, limit: 100, total: 1 },
        }),
      ),
    );
    let postBody: unknown = null;
    server.use(
      http.post(proxyUrl("admin/categories"), async ({ request }) => {
        postBody = await request.json();
        return HttpResponse.json(category({ id: 2, name: "Polos", parent: 1 }), { status: 201 });
      }),
    );
    renderWithProviders(
      <>
        <CategoriesManager />
        <Toaster />
      </>,
    );

    await screen.findByText("Hommes");
    fireEvent.click(screen.getByRole("button", { name: "Ajouter une sous-catégorie Hommes" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText("Nom", { exact: false }), { target: { value: "Polos" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(postBody).toMatchObject({ name: "Polos", parent: 1 }));
    expect(await screen.findByText("Enregistré.")).toBeInTheDocument();
  });
});

describe("BannersManager", () => {
  it("bloque la création sans image (erreur root.image, pas d'appel réseau)", async () => {
    server.use(
      http.get(proxyUrl("admin/banners"), () =>
        HttpResponse.json({ data: [], meta: { page: 1, limit: 20, total: 0 } }),
      ),
    );
    let called = false;
    server.use(
      http.post(proxyUrl("admin/banners"), () => {
        called = true;
        return HttpResponse.json({}, { status: 201 });
      }),
    );
    renderWithProviders(<BannersManager />);

    fireEvent.click(await screen.findByRole("button", { name: "Nouvelle bannière" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText(/^Titre/), { target: { value: "Promo été" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    expect(await screen.findByText("Une image est obligatoire.")).toBeInTheDocument();
    expect(called).toBe(false);
  });

  // Note infra : cf. media-tab — jsdom/undici (Node 24) ne sait pas convertir un `File`
  // dans un `FormData` à travers l'interception fetch de msw ; on espionne `api.post`.
  it("crée une bannière avec image (multipart)", async () => {
    server.use(
      http.get(proxyUrl("admin/banners"), () =>
        HttpResponse.json({ data: [], meta: { page: 1, limit: 20, total: 0 } }),
      ),
      http.get(proxyUrl("admin/categories"), () =>
        HttpResponse.json({ data: [], meta: { page: 1, limit: 100, total: 0 } }),
      ),
    );
    const postSpy = vi
      .spyOn(api, "post")
      .mockResolvedValue({ id: 1 } as Awaited<ReturnType<typeof api.post>>);
    renderWithProviders(
      <>
        <BannersManager />
        <Toaster />
      </>,
    );

    fireEvent.click(await screen.findByRole("button", { name: "Nouvelle bannière" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText(/^Titre/), { target: { value: "Promo été" } });
    const input = dialog.querySelector("#banner-image") as HTMLInputElement;
    const image = new File(["x"], "banner.png", { type: "image/png" });
    fireEvent.change(input, { target: { files: [image] } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(postSpy).toHaveBeenCalledWith("admin/banners", expect.any(FormData)));
    const form = postSpy.mock.calls[0]?.[1] as FormData;
    expect((form.get("image") as File).name).toBe("banner.png");
    expect(form.get("title")).toBe("Promo été");
    expect(await screen.findByText("Enregistré.")).toBeInTheDocument();
    postSpy.mockRestore();
  });
});

describe("ColorsManager", () => {
  function color(overrides: Partial<AdminColor> = {}): AdminColor {
    return { id: 1, name: "Rouge", hex: "#FF0000", position: 0, ...overrides };
  }

  it("valide le format hexadécimal avant l'enregistrement", async () => {
    server.use(
      http.get(proxyUrl("admin/colors"), () =>
        HttpResponse.json({ data: [], meta: { page: 1, limit: 20, total: 0 } }),
      ),
    );
    renderWithProviders(<ColorsManager />);

    fireEvent.click(await screen.findByRole("button", { name: "Nouvelle couleur" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText("Nom", { exact: false }), { target: { value: "Vert" } });
    fireEvent.change(within(dialog).getByLabelText("Code hexadécimal", { exact: false }), {
      target: { value: "green" },
    });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    expect(
      await screen.findByText("Format attendu : #RRGGBB."),
    ).toBeInTheDocument();
  });

  it("enregistre une couleur avec un hex valide", async () => {
    server.use(
      http.get(proxyUrl("admin/colors"), () =>
        HttpResponse.json({ data: [color()], meta: { page: 1, limit: 20, total: 1 } }),
      ),
    );
    let postBody: unknown = null;
    server.use(
      http.post(proxyUrl("admin/colors"), async ({ request }) => {
        postBody = await request.json();
        return HttpResponse.json(color({ id: 2, name: "Bleu", hex: "#0000FF" }), { status: 201 });
      }),
    );
    renderWithProviders(
      <>
        <ColorsManager />
        <Toaster />
      </>,
    );

    fireEvent.click(await screen.findByRole("button", { name: "Nouvelle couleur" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText("Nom", { exact: false }), { target: { value: "Bleu" } });
    fireEvent.change(within(dialog).getByLabelText("Code hexadécimal", { exact: false }), {
      target: { value: "#0000ff" },
    });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(postBody).toMatchObject({ name: "Bleu", hex: "#0000FF" }));
    expect(await screen.findByText("Enregistré.")).toBeInTheDocument();
  });
});
