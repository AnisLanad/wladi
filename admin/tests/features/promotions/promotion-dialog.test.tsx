import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";
import { describe, expect, it, vi } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { PromotionDialog } from "@/features/promotions/components/promotion-dialog";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { mockProducts, promotionRow } from "./fixtures";

function renderDialog(id?: number) {
  const onClose = vi.fn();
  renderWithProviders(
    <>
      <PromotionDialog id={id} onClose={onClose} />
      <Toaster />
    </>,
  );
  return onClose;
}

const submit = () => fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

async function fill(label: RegExp | string, value: string) {
  const user = userEvent.setup();
  const input = screen.getByLabelText(label);
  await user.clear(input);
  if (value) await user.type(input, value);
}

async function fillBasics() {
  await fill(/^Nom/, "Soldes d'été");
  await fill(/^Pourcentage/, "20");
  fireEvent.change(screen.getByLabelText(/^Début/), { target: { value: "2026-10-01T10:00" } });
  fireEvent.change(screen.getByLabelText(/^Fin/), { target: { value: "2026-10-10T10:00" } });
}

async function pickProduct(name: string) {
  const list = await screen.findByRole("list", { name: "Résultats de la recherche" });
  fireEvent.click(await within(list).findByRole("checkbox", { name: new RegExp(name) }));
}

describe("PromotionDialog (création)", () => {
  it("valeurs par défaut et liste de produits proposés", async () => {
    mockProducts();
    renderDialog();
    expect(screen.getByText("Nouvelle promotion produit")).toBeInTheDocument();
    expect(screen.getByRole("switch", { name: "Active" })).toBeChecked();
    const list = await screen.findByRole("list", { name: "Résultats de la recherche" });
    expect(await within(list).findByText("Tee coton")).toBeInTheDocument();
    expect(within(list).getByText(/prix barré/)).toBeInTheDocument();
    expect(screen.getByText("Aucun produit sélectionné")).toBeInTheDocument();
  });

  it("champs invalides : messages, dont « au moins un produit »", async () => {
    mockProducts();
    renderDialog();
    submit();
    expect(await screen.findByText("Choisissez au moins un produit.")).toBeInTheDocument();
    expect(screen.getAllByText("Ce champ est obligatoire.").length).toBeGreaterThanOrEqual(2);
  });

  it("le sélecteur recherche dans le catalogue (?q=) et affiche « aucun résultat »", async () => {
    const requests = mockProducts();
    renderDialog();
    fireEvent.change(await screen.findByPlaceholderText("Rechercher un produit"), {
      target: { value: "zzz" },
    });
    expect(await screen.findByText("Aucun produit trouvé.")).toBeInTheDocument();
    expect(requests.some((url) => url.searchParams.get("q") === "zzz")).toBe(true);
  });

  it("sélection de produits : compteur, puces, retrait, aperçu des prix", async () => {
    mockProducts();
    renderDialog();
    await fillBasics();
    await pickProduct("Tee coton");
    await pickProduct("Sac cuir");
    expect(await screen.findByText("2 produits sélectionnés")).toBeInTheDocument();
    const selected = screen.getByRole("list", { name: "Produits sélectionnés" });
    expect(within(selected).getByText("Tee coton")).toBeInTheDocument();
    const preview = screen.getByRole("list", { name: "Aperçu des prix" });
    // 1000 -> 800 (20 %).
    expect(within(preview).getByText(/800/)).toBeInTheDocument();
    fireEvent.click(within(selected).getByRole("button", { name: "Retirer Tee coton" }));
    expect(await screen.findByText("1 produit sélectionné")).toBeInTheDocument();
    expect(within(screen.getByRole("list", { name: "Produits sélectionnés" })).queryByText("Tee coton")).toBeNull();
  });

  it("envoie le payload (POST /admin/promotions), toast et fermeture", async () => {
    mockProducts();
    let body: Record<string, unknown> = {};
    server.use(
      http.post(proxyUrl("admin/promotions"), async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(promotionRow({ id: 9 }), { status: 201 });
      }),
    );
    const onClose = renderDialog();
    await fillBasics();
    await pickProduct("Tee coton");
    await pickProduct("Sac cuir");
    submit();
    await waitFor(() => expect(onClose).toHaveBeenCalled());
    expect(body).toEqual({
      name: "Soldes d'été",
      description: "",
      discount_type: "percent",
      value: "20",
      starts_at: new Date("2026-10-01T10:00").toISOString(),
      ends_at: new Date("2026-10-10T10:00").toISOString(),
      is_active: true,
      product_ids: ["p1", "p2"],
    });
    expect(await screen.findByText("Promotion enregistrée.")).toBeInTheDocument();
  });

  it("type « Montant fixe » : champ montant", async () => {
    mockProducts();
    renderDialog();
    fireEvent.click(screen.getByRole("combobox", { name: /Type de remise/ }));
    fireEvent.click(await screen.findByRole("option", { name: "Montant fixe" }));
    expect(screen.getByLabelText(/^Montant \(DZD\)/)).toBeInTheDocument();
    expect(screen.queryByLabelText(/^Pourcentage/)).toBeNull();
  });

  it("pourcentage ≥ 100 refusé côté formulaire", async () => {
    mockProducts();
    renderDialog();
    await fillBasics();
    await fill(/^Pourcentage/, "100");
    await pickProduct("Tee coton");
    submit();
    expect(await screen.findByText("Pourcentage entre 0 et 100.")).toBeInTheDocument();
  });

  it("422 PROMOTION_OVERLAP : message + produits en conflit sur le champ produits", async () => {
    mockProducts();
    server.use(
      http.post(proxyUrl("admin/promotions"), () =>
        HttpResponse.json(
          apiError("PROMOTION_OVERLAP", "Certains produits sont déjà dans une promotion.", {
            products: [
              { product_id: "p1", product: "Tee coton", promotion_id: 2, promotion: "Old" },
              { product_id: "p2", product: "Sac cuir", promotion_id: 2, promotion: "Old" },
            ],
          }),
          { status: 422 },
        ),
      ),
    );
    const onClose = renderDialog();
    await fillBasics();
    await pickProduct("Tee coton");
    submit();
    expect(
      await screen.findByText(
        "Certains produits sont déjà dans une promotion. Tee coton, Sac cuir",
      ),
    ).toBeInTheDocument();
    expect(onClose).not.toHaveBeenCalled();
    expect(screen.getByRole("dialog")).toBeInTheDocument();
  });

  it("422 PROMOTION_EXCEEDS_PRICE : même affichage sur le champ produits", async () => {
    mockProducts();
    server.use(
      http.post(proxyUrl("admin/promotions"), () =>
        HttpResponse.json(
          apiError("PROMOTION_EXCEEDS_PRICE", "La remise dépasse le prix.", {
            products: [{ product_id: "p1", product: "Tee coton", price: "1000.00" }],
          }),
          { status: 422 },
        ),
      ),
    );
    renderDialog();
    await fillBasics();
    await pickProduct("Tee coton");
    submit();
    expect(await screen.findByText("La remise dépasse le prix. Tee coton")).toBeInTheDocument();
  });

  it("400 VALIDATION_ERROR : details mappés sur les champs", async () => {
    mockProducts();
    server.use(
      http.post(proxyUrl("admin/promotions"), () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Données invalides.", {
            ends_at: ["Doit être après le début (serveur)."],
          }),
          { status: 400 },
        ),
      ),
    );
    renderDialog();
    await fillBasics();
    await pickProduct("Tee coton");
    submit();
    expect(await screen.findByText("Doit être après le début (serveur).")).toBeInTheDocument();
  });

  it("erreur inattendue : toast générique", async () => {
    mockProducts();
    server.use(
      http.post(proxyUrl("admin/promotions"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur serveur."), { status: 500 }),
      ),
    );
    const onClose = renderDialog();
    await fillBasics();
    await pickProduct("Tee coton");
    submit();
    expect(await screen.findByText("Erreur serveur.")).toBeInTheDocument();
    expect(onClose).not.toHaveBeenCalled();
  });
});

describe("PromotionDialog (modification)", () => {
  const detail = promotionRow({
    starts_at: "2026-10-01T10:00:00Z",
    ends_at: "2026-10-10T10:00:00Z",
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
  });

  it("squelette pendant le chargement puis formulaire prérempli", async () => {
    mockProducts();
    server.use(http.get(proxyUrl("admin/promotions/3"), () => HttpResponse.json(detail)));
    renderDialog(3);
    expect(screen.getByText("Modifier la promotion")).toBeInTheDocument();
    expect(await screen.findByDisplayValue("Summer sale")).toBeInTheDocument();
    expect(screen.getByLabelText(/^Pourcentage/)).toHaveValue("30.00");
    const selected = screen.getByRole("list", { name: "Produits sélectionnés" });
    expect(within(selected).getByText("Tee coton")).toBeInTheDocument();
  });

  it("PATCH /admin/promotions/<id> avec les produits d'origine", async () => {
    mockProducts();
    let method = "";
    let body: Record<string, unknown> = {};
    server.use(
      http.get(proxyUrl("admin/promotions/3"), () => HttpResponse.json(detail)),
      http.patch(proxyUrl("admin/promotions/3"), async ({ request }) => {
        method = request.method;
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(detail);
      }),
    );
    const onClose = renderDialog(3);
    await screen.findByDisplayValue("Summer sale");
    await fill(/^Pourcentage/, "40");
    submit();
    await waitFor(() => expect(onClose).toHaveBeenCalled());
    expect(method).toBe("PATCH");
    expect(body).toMatchObject({ value: "40", product_ids: ["p1"], name: "Summer sale" });
  });
});
