import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";
import { describe, expect, it, vi } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { CouponDialog } from "@/features/promotions/components/coupon-dialog";
import type { AdminCoupon } from "@/features/promotions/types";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { couponDetail, couponRow } from "./fixtures";

function renderDialog(coupon?: AdminCoupon) {
  const onClose = vi.fn();
  renderWithProviders(
    <>
      <CouponDialog coupon={coupon} onClose={onClose} />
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

describe("CouponDialog (création)", () => {
  it("valeurs par défaut : pourcentage, actif, non public, 1 utilisation par client", () => {
    renderDialog();
    expect(screen.getByText("Nouveau code promo")).toBeInTheDocument();
    expect(screen.getByLabelText(/^Utilisations max par client/)).toHaveValue("1");
    expect(screen.getByLabelText(/^Pourcentage/)).toBeInTheDocument();
    expect(screen.getByRole("switch", { name: "Actif" })).toBeChecked();
    expect(
      screen.getByRole("switch", { name: /Afficher dans l'écran « Offres »/ }),
    ).not.toBeChecked();
  });

  it("champs invalides : messages de validation, aucun appel API", async () => {
    let called = false;
    server.use(
      http.post(proxyUrl("admin/coupons"), () => {
        called = true;
        return HttpResponse.json(couponDetail(), { status: 201 });
      }),
    );
    renderDialog();
    submit();
    expect(
      await screen.findByText("3 à 40 caractères : lettres, chiffres, - ou _."),
    ).toBeInTheDocument();
    expect(screen.getByText("Ce champ est obligatoire.")).toBeInTheDocument();
    expect(screen.getByText("Pourcentage entre 0 et 100.")).toBeInTheDocument();
    expect(called).toBe(false);
  });

  it("envoie le payload normalisé (POST /admin/coupons), toast et fermeture", async () => {
    let body: Record<string, unknown> = {};
    server.use(
      http.post(proxyUrl("admin/coupons"), async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(couponDetail({ id: 9, code: "ETE25" }), { status: 201 });
      }),
    );
    const onClose = renderDialog();
    await fill(/^Code/, "ete25");
    await fill(/^Nom affiché/, "Été");
    await fill(/^Pourcentage/, "25");
    await fill(/^Remise maximale/, "800,50");
    await fill(/^Montant minimum/, "2000");
    await fill(/^Utilisations max \(total\)/, "50");
    submit();
    await waitFor(() => expect(onClose).toHaveBeenCalled());
    expect(body).toEqual({
      code: "ETE25",
      name: "Été",
      description: "",
      type: "percent",
      value: "25",
      max_discount: "800.50",
      min_order_amount: "2000",
      max_uses: 50,
      max_uses_per_user: 1,
      starts_at: null,
      ends_at: null,
      is_active: true,
      is_public: false,
    });
    expect(await screen.findByText("Code promo enregistré.")).toBeInTheDocument();
  });

  it("type « Livraison offerte » : plus de champ valeur ni plafond, valeur envoyée à 0", async () => {
    let body: Record<string, unknown> = {};
    server.use(
      http.post(proxyUrl("admin/coupons"), async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(couponDetail(), { status: 201 });
      }),
    );
    const onClose = renderDialog();
    fireEvent.click(screen.getByRole("combobox", { name: /Type de remise/ }));
    fireEvent.click(await screen.findByRole("option", { name: "Livraison offerte" }));
    expect(screen.queryByLabelText(/^Pourcentage/)).toBeNull();
    expect(screen.queryByLabelText(/^Remise maximale/)).toBeNull();
    expect(
      screen.getByText("La remise est égale aux frais de livraison de la commande."),
    ).toBeInTheDocument();
    await fill(/^Code/, "SHIP");
    await fill(/^Nom affiché/, "Livraison offerte");
    submit();
    await waitFor(() => expect(onClose).toHaveBeenCalled());
    expect(body).toMatchObject({ type: "free_shipping", value: "0", max_discount: null });
  });

  it("type « Montant fixe » : champ montant, pas de plafond", async () => {
    renderDialog();
    fireEvent.click(screen.getByRole("combobox", { name: /Type de remise/ }));
    fireEvent.click(await screen.findByRole("option", { name: "Montant fixe" }));
    expect(screen.getByLabelText(/^Montant \(DZD\)/)).toBeInTheDocument();
    expect(screen.queryByLabelText(/^Remise maximale/)).toBeNull();
  });

  it("dates : fin avant le début refusée", async () => {
    renderDialog();
    await fill(/^Code/, "ETE25");
    await fill(/^Nom affiché/, "Été");
    await fill(/^Pourcentage/, "25");
    fireEvent.change(screen.getByLabelText(/^Début/), { target: { value: "2026-10-05T10:00" } });
    fireEvent.change(screen.getByLabelText(/^Fin/), { target: { value: "2026-10-01T10:00" } });
    submit();
    expect(await screen.findByText("La fin doit être postérieure au début.")).toBeInTheDocument();
  });

  it("400 VALIDATION_ERROR : les details sont mappés sur les champs", async () => {
    server.use(
      http.post(proxyUrl("admin/coupons"), () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Données invalides.", {
            code: ["3 à 40 caractères côté serveur."],
            name: ["Nom refusé par le serveur."],
          }),
          { status: 400 },
        ),
      ),
    );
    const onClose = renderDialog();
    await fill(/^Code/, "ETE25");
    await fill(/^Nom affiché/, "Été");
    await fill(/^Pourcentage/, "25");
    submit();
    expect(await screen.findByText("3 à 40 caractères côté serveur.")).toBeInTheDocument();
    expect(screen.getByText("Nom refusé par le serveur.")).toBeInTheDocument();
    expect(onClose).not.toHaveBeenCalled();
  });

  it("409 COUPON_CODE_TAKEN : toast avec le message de l'API, dialog conservé", async () => {
    server.use(
      http.post(proxyUrl("admin/coupons"), () =>
        HttpResponse.json(apiError("COUPON_CODE_TAKEN", "Ce code existe déjà."), { status: 409 }),
      ),
    );
    const onClose = renderDialog();
    await fill(/^Code/, "ETE25");
    await fill(/^Nom affiché/, "Été");
    await fill(/^Pourcentage/, "25");
    submit();
    expect(await screen.findByText("Ce code existe déjà.")).toBeInTheDocument();
    expect(onClose).not.toHaveBeenCalled();
    expect(screen.getByRole("dialog")).toBeInTheDocument();
  });

  it("« Annuler » ferme sans appel", () => {
    const onClose = renderDialog();
    fireEvent.click(within(screen.getByRole("dialog")).getByRole("button", { name: "Annuler" }));
    expect(onClose).toHaveBeenCalled();
  });
});

describe("CouponDialog (modification)", () => {
  it("préremplit les champs et envoie un PATCH", async () => {
    let method = "";
    let body: Record<string, unknown> = {};
    server.use(
      http.patch(proxyUrl("admin/coupons/1"), async ({ request }) => {
        method = request.method;
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(couponDetail());
      }),
    );
    const onClose = renderDialog(couponRow({ max_uses: null, max_uses_per_user: null }));
    expect(screen.getByText("Modifier le code promo")).toBeInTheDocument();
    expect(screen.getByLabelText(/^Code/)).toHaveValue("BACK2SCHOOL");
    expect(screen.getByLabelText(/^Pourcentage/)).toHaveValue("10.00");
    expect(screen.getByLabelText(/^Montant minimum/)).toHaveValue("3000.00");
    expect(screen.getByLabelText(/^Utilisations max \(total\)/)).toHaveValue("");
    expect(screen.getByLabelText(/^Utilisations max par client/)).toHaveValue("");
    await fill(/^Nom affiché/, "Rentrée");
    submit();
    await waitFor(() => expect(onClose).toHaveBeenCalled());
    expect(method).toBe("PATCH");
    expect(body).toMatchObject({
      code: "BACK2SCHOOL",
      name: "Rentrée",
      max_uses: null,
      max_uses_per_user: null,
    });
  });

  it("422 COUPON_USED (renommage d'un code utilisé) : toast", async () => {
    server.use(
      http.patch(proxyUrl("admin/coupons/1"), () =>
        HttpResponse.json(apiError("COUPON_USED", "Ce code a déjà été utilisé."), { status: 422 }),
      ),
    );
    renderDialog(couponRow());
    await fill(/^Code/, "NEWCODE");
    submit();
    expect(await screen.findByText("Ce code a déjà été utilisé.")).toBeInTheDocument();
  });
});
