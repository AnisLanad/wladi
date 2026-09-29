import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { CouponList } from "@/features/promotions/components/coupon-list";

import { navigationState, routerMock } from "../../setup";
import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { couponDetail, couponRow, mockCouponList } from "./fixtures";

function renderList() {
  return renderWithProviders(
    <>
      <CouponList />
      <Toaster />
    </>,
  );
}

describe("CouponList", () => {
  it("colonnes et lignes : code + nom, type, avantage, minimum, période, utilisations, statut", async () => {
    mockCouponList([
      couponRow(),
      couponRow({
        id: 2,
        code: "LIVRAISON",
        name: "Livraison offerte",
        type: "free_shipping",
        value: "0.00",
        min_order_amount: null,
        max_uses: null,
        uses: 3,
        discount_total: "1800.00",
        starts_at: null,
        ends_at: null,
        is_public: false,
        status: "inactive",
        is_active: false,
      }),
    ]);
    renderList();
    await screen.findByText("BACK2SCHOOL");
    const table = screen.getByRole("table");
    for (const header of ["Code", "Type", "Avantage", "Période", "Utilisations", "Statut"]) {
      expect(within(table).getByRole("columnheader", { name: new RegExp(header) })).toBeInTheDocument();
    }
    expect(within(table).getByText("Back to school")).toBeInTheDocument();
    expect(within(table).getByText("Pourcentage")).toBeInTheDocument();
    expect(within(table).getByText(/10,00 %|10 %/)).toBeInTheDocument();
    expect(within(table).getByText(/Dès .*3\s?000/)).toBeInTheDocument();
    expect(within(table).getByText("12 / 100")).toBeInTheDocument();
    expect(within(table).getByText("Actif")).toBeInTheDocument();
    expect(within(table).getByText("Affiché dans l'app")).toBeInTheDocument();
    expect(within(table).getByText("Sans limite de date")).toBeInTheDocument();
    expect(within(table).getByText("Désactivé")).toBeInTheDocument();
    expect(within(table).getAllByText("Livraison offerte").length).toBeGreaterThanOrEqual(2);
  });

  it("onglets avec compteurs (pas de compteur sur « Tous »)", async () => {
    mockCouponList();
    renderList();
    const tablist = await screen.findByRole("tablist", { name: "Filtrer par statut" });
    await waitFor(() =>
      expect(within(tablist).getByRole("tab", { name: /Actifs-\(1\)/ })).toBeInTheDocument(),
    );
    expect(within(tablist).getByRole("tab", { name: /Planifiés-\(1\)/ })).toBeInTheDocument();
    expect(within(tablist).getByRole("tab", { name: /Terminés-\(1\)/ })).toBeInTheDocument();
    expect(within(tablist).getByRole("tab", { name: /Désactivés-\(1\)/ })).toBeInTheDocument();
    expect(within(tablist).getByRole("tab", { name: "Tous" })).toHaveAttribute(
      "aria-selected",
      "true",
    );
  });

  it("lit tab, type, q et tri depuis l'URL et les envoie à l'API", async () => {
    navigationState.searchParams = new URLSearchParams("tab=active&type=fixed&q=back&sort=-uses");
    const requests = mockCouponList();
    renderList();
    await waitFor(() => expect(requests.length).toBeGreaterThan(0));
    const params = requests.at(-1)!.searchParams;
    expect(params.get("tab")).toBe("active");
    expect(params.get("type")).toBe("fixed");
    expect(params.get("q")).toBe("back");
    expect(params.get("sort")).toBe("-uses");
    expect(await screen.findByRole("tab", { name: /Actifs/ })).toHaveAttribute(
      "aria-selected",
      "true",
    );
  });

  it("tri par défaut : -created_at", async () => {
    const requests = mockCouponList();
    renderList();
    await waitFor(() => expect(requests.length).toBeGreaterThan(0));
    expect(requests[0].searchParams.get("sort")).toBe("-created_at");
  });

  it("changer d'onglet pousse ?tab= ; « Tous » l'efface", async () => {
    navigationState.searchParams = new URLSearchParams("tab=active");
    mockCouponList();
    renderList();
    fireEvent.click(await screen.findByRole("tab", { name: /Terminés/ }));
    await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
    expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("tab=expired");
    fireEvent.click(screen.getByRole("tab", { name: "Tous" }));
    await waitFor(() =>
      expect(routerMock.replace.mock.calls.at(-1)?.[0]).not.toContain("tab="),
    );
  });

  it("recherche : met à jour ?q=", async () => {
    mockCouponList();
    renderList();
    fireEvent.change(await screen.findByPlaceholderText("Rechercher un code ou un nom"), {
      target: { value: "ete" },
    });
    await waitFor(() => expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("q=ete"));
  });

  it("filtre de type : pousse ?type=", async () => {
    mockCouponList();
    renderList();
    fireEvent.click(await screen.findByRole("combobox", { name: "Filtrer par type" }));
    fireEvent.click(await screen.findByRole("option", { name: "Montant fixe" }));
    await waitFor(() => expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("type=fixed"));
  });

  it("état vide", async () => {
    mockCouponList([]);
    renderList();
    expect(await screen.findByText("Aucun code promo")).toBeInTheDocument();
  });

  it("erreur de chargement : bouton Réessayer", async () => {
    server.use(
      http.get(proxyUrl("admin/coupons"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
    );
    renderList();
    expect(await screen.findByRole("button", { name: "Réessayer" })).toBeInTheDocument();
  });

  it("clic sur les utilisations : ouvre les statistiques du code", async () => {
    mockCouponList();
    server.use(http.get(proxyUrl("admin/coupons/1"), () => HttpResponse.json(couponDetail())));
    renderList();
    fireEvent.click(await screen.findByRole("button", { name: "Statistiques du code BACK2SCHOOL" }));
    const dialog = await screen.findByRole("dialog");
    expect(await within(dialog).findByText("CMD-2026-000042")).toBeInTheDocument();
    expect(within(dialog).getByText("Utilisations")).toBeInTheDocument();
    expect(within(dialog).getByText("Clients")).toBeInTheDocument();
    expect(within(dialog).getByText("9")).toBeInTheDocument();
    expect(within(dialog).getByText("12 / 100")).toBeInTheDocument();
    expect(within(dialog).getByText(/2 commandes annulées/)).toBeInTheDocument();
    expect(within(dialog).getByRole("link", { name: "CMD-2026-000042" })).toHaveAttribute(
      "href",
      "/orders/o1",
    );
    expect(within(dialog).getByText("Amira Kaci")).toBeInTheDocument();
  });

  it("statistiques sans utilisation : message dédié", async () => {
    mockCouponList();
    server.use(
      http.get(proxyUrl("admin/coupons/1"), () =>
        HttpResponse.json(
          couponDetail({
            recent_redemptions: [],
            stats: {
              uses: 0,
              customers: 0,
              discount_total: "0.00",
              revenue: "0.00",
              cancelled: 0,
              remaining: null,
            },
          }),
        ),
      ),
    );
    renderList();
    fireEvent.click(await screen.findByRole("button", { name: "Statistiques du code BACK2SCHOOL" }));
    expect(await screen.findByText("Ce code n'a pas encore été utilisé.")).toBeInTheDocument();
  });

  it("statistiques : erreur de chargement", async () => {
    mockCouponList();
    server.use(
      http.get(proxyUrl("admin/coupons/1"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 }),
      ),
    );
    renderList();
    fireEvent.click(await screen.findByRole("button", { name: "Statistiques du code BACK2SCHOOL" }));
    expect(await screen.findByText("Impossible de charger les statistiques.")).toBeInTheDocument();
  });

  it("suppression : confirmation puis DELETE et toast", async () => {
    mockCouponList();
    let deleted = false;
    server.use(
      http.delete(proxyUrl("admin/coupons/1"), () => {
        deleted = true;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    renderList();
    fireEvent.click(await screen.findByRole("button", { name: "Supprimer BACK2SCHOOL" }));
    const dialog = await screen.findByRole("alertdialog");
    expect(within(dialog).getByText("Supprimer le code BACK2SCHOOL ?")).toBeInTheDocument();
    fireEvent.click(within(dialog).getByRole("button", { name: "Supprimer" }));
    await waitFor(() => expect(deleted).toBe(true));
    expect(await screen.findByText("Code promo supprimé.")).toBeInTheDocument();
  });

  it("suppression annulée : aucun appel", async () => {
    mockCouponList();
    let deleted = false;
    server.use(
      http.delete(proxyUrl("admin/coupons/1"), () => {
        deleted = true;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    renderList();
    fireEvent.click(await screen.findByRole("button", { name: "Supprimer BACK2SCHOOL" }));
    const dialog = await screen.findByRole("alertdialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Annuler" }));
    await waitFor(() => expect(screen.queryByRole("alertdialog")).toBeNull());
    expect(deleted).toBe(false);
  });

  it("suppression refusée (422 COUPON_USED) : message de l'API en toast", async () => {
    mockCouponList();
    server.use(
      http.delete(proxyUrl("admin/coupons/1"), () =>
        HttpResponse.json(
          apiError("COUPON_USED", "Ce code a déjà été utilisé : désactivez-le plutôt."),
          { status: 422 },
        ),
      ),
    );
    renderList();
    fireEvent.click(await screen.findByRole("button", { name: "Supprimer BACK2SCHOOL" }));
    const dialog = await screen.findByRole("alertdialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Supprimer" }));
    expect(
      await screen.findByText("Ce code a déjà été utilisé : désactivez-le plutôt."),
    ).toBeInTheDocument();
  });

  it("« Modifier » ouvre le dialog prérempli ; « Nouveau code » un dialog vide", async () => {
    mockCouponList();
    renderList();
    fireEvent.click(await screen.findByRole("button", { name: "Modifier BACK2SCHOOL" }));
    let dialog = await screen.findByRole("dialog");
    expect(within(dialog).getByText("Modifier le code promo")).toBeInTheDocument();
    expect(within(dialog).getByLabelText(/^Code/)).toHaveValue("BACK2SCHOOL");
    fireEvent.click(within(dialog).getByRole("button", { name: "Annuler" }));
    await waitFor(() => expect(screen.queryByRole("dialog")).toBeNull());
    fireEvent.click(screen.getByRole("button", { name: /Nouveau code/ }));
    dialog = await screen.findByRole("dialog");
    expect(within(dialog).getByText("Nouveau code promo")).toBeInTheDocument();
    expect(within(dialog).getByLabelText(/^Code/)).toHaveValue("");
  });
});
