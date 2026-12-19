import { QueryClientProvider } from "@tanstack/react-query";
import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { NextIntlClientProvider } from "next-intl";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { TooltipProvider } from "@/components/ui/tooltip";
import ar from "@/messages/ar.json";
import en from "@/messages/en.json";
import { CustomerDetail } from "@/features/customers/components/customer-detail";

import { apiError, proxyUrl, server } from "../../msw/server";
import { createTestQueryClient, renderWithProviders } from "../../utils";
import { customerDetail, mockCustomerDetail, orderRow } from "./fixtures";

function renderDetail() {
  return renderWithProviders(
    <>
      <CustomerDetail customerId="c1" />
      <Toaster />
    </>,
  );
}

describe("CustomerDetail", () => {
  it("statistiques, informations et adresses", async () => {
    mockCustomerDetail();
    renderDetail();
    await screen.findByText("Statistiques");

    const value = (label: string) =>
      screen.getAllByText(label, { selector: "dt" })[0]!.nextElementSibling!.textContent;
    expect(value("Commandes")).toBe("4");
    expect(value("Livrées")).toBe("2");
    expect(value("Annulées")).toBe("1");
    expect(value("En cours")).toBe("1");
    expect(value("Total dépensé")).toMatch(/12\s500/);
    expect(value("Panier moyen")).toMatch(/4\s166/);
    expect(screen.getAllByText(/12\s500/).length).toBeGreaterThan(0);
    expect(screen.getByText(/4\s166/)).toBeInTheDocument();
    expect(screen.getByText("Sessions actives")).toBeInTheDocument();

    expect(screen.getByText("12 rue Didouche")).toBeInTheDocument();
    expect(screen.getByText(/16000 Alger Centre, Alger/)).toBeInTheDocument();
    expect(screen.getByText("Par défaut")).toBeInTheDocument();
  });

  it("aucune adresse : message", async () => {
    mockCustomerDetail(customerDetail({ addresses: [] }));
    renderDetail();
    expect(await screen.findByText("Aucune adresse enregistrée.")).toBeInTheDocument();
  });

  it("historique des commandes du client", async () => {
    mockCustomerDetail(customerDetail(), [orderRow(), orderRow({ id: "o2", number: "LJ-0101" })]);
    renderDetail();
    expect(await screen.findByText("#LJ-0100")).toBeInTheDocument();
    expect(screen.getByText("#LJ-0101")).toBeInTheDocument();
  });

  it("historique vide", async () => {
    mockCustomerDetail(customerDetail(), []);
    renderDetail();
    expect(await screen.findByText("Ce client n'a passé aucune commande.")).toBeInTheDocument();
  });

  it("erreur de chargement", async () => {
    server.use(
      http.get(proxyUrl("admin/users/c1"), () =>
        HttpResponse.json(apiError("NOT_FOUND", "x"), { status: 404 }),
      ),
    );
    renderDetail();
    expect(await screen.findByText("Impossible de charger ce client.")).toBeInTheDocument();
  });

  it("désactivation avec motif → POST deactivate {reason}", async () => {
    mockCustomerDetail();
    let body: unknown = null;
    server.use(
      http.post(proxyUrl("admin/users/c1/deactivate"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(customerDetail({ is_active: false, status: "inactive" }));
      }),
    );
    renderDetail();
    fireEvent.click(await screen.findByRole("button", { name: "Désactiver le compte" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText(/Motif/), { target: { value: "Fraude" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Désactiver le compte" }));

    await waitFor(() => expect(body).toEqual({ reason: "Fraude" }));
    expect(await screen.findByText("Compte désactivé.")).toBeInTheDocument();
    // le bouton devient « Réactiver »
    expect(await screen.findByRole("button", { name: "Réactiver le compte" })).toBeInTheDocument();
  });

  it("désactivation sans motif : reason vide envoyé", async () => {
    mockCustomerDetail();
    let body: unknown = null;
    server.use(
      http.post(proxyUrl("admin/users/c1/deactivate"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(customerDetail({ is_active: false, status: "inactive" }));
      }),
    );
    renderDetail();
    fireEvent.click(await screen.findByRole("button", { name: "Désactiver le compte" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Désactiver le compte" }));
    await waitFor(() => expect(body).toEqual({ reason: "" }));
  });

  it("motif trop long : erreur affichée, aucun appel", async () => {
    mockCustomerDetail();
    let called = false;
    server.use(
      http.post(proxyUrl("admin/users/c1/deactivate"), () => {
        called = true;
        return HttpResponse.json(customerDetail());
      }),
    );
    renderDetail();
    fireEvent.click(await screen.findByRole("button", { name: "Désactiver le compte" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText(/Motif/), {
      target: { value: "x".repeat(301) },
    });
    fireEvent.click(within(dialog).getByRole("button", { name: "Désactiver le compte" }));
    await waitFor(() =>
      expect(within(dialog).getByLabelText(/Motif/)).toHaveAttribute("aria-invalid", "true"),
    );
    expect(called).toBe(false);
  });

  it("annuler la désactivation n'appelle pas l'API", async () => {
    mockCustomerDetail();
    let called = false;
    server.use(
      http.post(proxyUrl("admin/users/c1/deactivate"), () => {
        called = true;
        return HttpResponse.json(customerDetail());
      }),
    );
    renderDetail();
    fireEvent.click(await screen.findByRole("button", { name: "Désactiver le compte" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Annuler" }));
    await waitFor(() => expect(screen.queryByRole("dialog")).toBeNull());
    expect(called).toBe(false);
  });

  it("erreur API à la désactivation : toast d'erreur", async () => {
    mockCustomerDetail();
    server.use(
      http.post(proxyUrl("admin/users/c1/deactivate"), () =>
        HttpResponse.json(apiError("ACCOUNT_DELETED", "Ce compte a été supprimé."), {
          status: 422,
        }),
      ),
    );
    renderDetail();
    fireEvent.click(await screen.findByRole("button", { name: "Désactiver le compte" }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Désactiver le compte" }));
    expect(await screen.findByText("Ce compte a été supprimé.")).toBeInTheDocument();
  });

  it("compte désactivé : réactivation via ConfirmDialog (POST activate)", async () => {
    mockCustomerDetail(customerDetail({ is_active: false, status: "inactive" }));
    let called = false;
    server.use(
      http.post(proxyUrl("admin/users/c1/activate"), () => {
        called = true;
        return HttpResponse.json(customerDetail());
      }),
    );
    renderDetail();
    expect(screen.queryByRole("button", { name: "Désactiver le compte" })).toBeNull();
    fireEvent.click(await screen.findByRole("button", { name: "Réactiver le compte" }));
    const dialog = await screen.findByRole("alertdialog");
    expect(within(dialog).getByText("Réactiver ce compte client ?")).toBeInTheDocument();
    fireEvent.click(within(dialog).getByRole("button", { name: "Réactiver le compte" }));
    await waitFor(() => expect(called).toBe(true));
    expect(await screen.findByText("Compte réactivé.")).toBeInTheDocument();
    expect(await screen.findByRole("button", { name: "Désactiver le compte" })).toBeInTheDocument();
  });

  it("compte supprimé : aucun bouton d'activation", async () => {
    mockCustomerDetail(customerDetail({ status: "deleted", is_active: false }));
    renderDetail();
    await screen.findByText("Statistiques");
    expect(screen.queryByRole("button", { name: "Désactiver le compte" })).toBeNull();
    expect(screen.queryByRole("button", { name: "Réactiver le compte" })).toBeNull();
    expect(screen.getAllByText("Supprimé").length).toBeGreaterThan(0);
  });
});

describe("CustomerDetail — enfants et centres d'intérêt (Module 14)", () => {
  it("liste les enfants (prénom ou « Enfant n ») et les centres d'intérêt", async () => {
    mockCustomerDetail(
      customerDetail({
        children: [
          { id: "k1", first_name: "Lina", gender: "girl", age_range: "3-5" },
          { id: "k2", first_name: "", gender: "boy", age_range: "10-13" },
        ],
        interests: [
          { slug: "music", name: "Musique", name_en: "Music", name_ar: "موسيقى" },
          { slug: "books", name: "Livres", name_en: "Books", name_ar: "كتب" },
        ],
      }),
    );
    renderDetail();

    expect(await screen.findByText("Enfants")).toBeInTheDocument();
    expect(screen.getByText("Lina")).toBeInTheDocument();
    expect(screen.getByText(/Fille · 3-5 ans/)).toBeInTheDocument();
    expect(screen.getByText("Enfant 2")).toBeInTheDocument();
    expect(screen.getByText(/Garçon · 10-13 ans/)).toBeInTheDocument();
    expect(screen.getByText("Centres d'intérêt")).toBeInTheDocument();
    expect(screen.getByText("Musique")).toBeInTheDocument();
    expect(screen.getByText("Livres")).toBeInTheDocument();
    expect(screen.queryByText("Aucun enfant renseigné.")).toBeNull();
    expect(screen.queryByText("Aucun centre d'intérêt choisi.")).toBeNull();
  });

  it("sans enfant ni centre d'intérêt : messages vides", async () => {
    mockCustomerDetail(customerDetail({ children: [], interests: [] }));
    renderDetail();
    expect(await screen.findByText("Aucun enfant renseigné.")).toBeInTheDocument();
    expect(screen.getByText("Aucun centre d'intérêt choisi.")).toBeInTheDocument();
  });

  it("champs absents de l'API (ancienne version) : messages vides, pas de plantage", async () => {
    mockCustomerDetail(customerDetail());
    renderDetail();
    expect(await screen.findByText("Aucun enfant renseigné.")).toBeInTheDocument();
    expect(screen.getByText("Aucun centre d'intérêt choisi.")).toBeInTheDocument();
  });

  it("nom du centre d'intérêt localisé (EN, AR) avec repli sur le français", async () => {
    const interests = [
      { slug: "music", name: "Musique", name_en: "Music", name_ar: "موسيقى" },
      { slug: "books", name: "Livres", name_en: "", name_ar: "" },
    ];
    for (const [locale, messages, expected] of [
      ["en", en, "Music"],
      ["ar", ar, "موسيقى"],
    ] as const) {
      mockCustomerDetail(customerDetail({ interests }));
      const { unmount } = render(
        <NextIntlClientProvider locale={locale} messages={messages} timeZone="Africa/Algiers">
          <QueryClientProvider client={createTestQueryClient()}>
            <TooltipProvider>
              <CustomerDetail customerId="c1" />
            </TooltipProvider>
          </QueryClientProvider>
        </NextIntlClientProvider>,
      );
      expect(await screen.findByText(expected)).toBeInTheDocument();
      expect(screen.getByText("Livres")).toBeInTheDocument();
      unmount();
    }
  });
});
