import { fireEvent, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { DeliverySettingsForm } from "@/features/settings/components/delivery-settings-form";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";

const SETTINGS = {
  home_delivery_fee: "600.00",
  stopdesk_fee: "400.00",
  free_delivery_from: "10000.00",
  home_delivery_days: "2-4",
  stopdesk_delivery_days: "2-3",
  excluded_wilayas: [1, 33],
  updated_at: "2026-09-01T10:00:00Z",
  updated_by: "admin@demo.app",
};

const WILAYAS = [
  { code: 1, name: "Adrar", name_ar: "", is_delivered: false },
  { code: 16, name: "Alger", name_ar: "", is_delivered: true },
  { code: 33, name: "Illizi", name_ar: "", is_delivered: false },
];

function mockGets(settings: Record<string, unknown> = SETTINGS) {
  server.use(
    http.get(proxyUrl("admin/settings/delivery"), () => HttpResponse.json(settings)),
    http.get(proxyUrl("admin/geo/wilayas"), () =>
      HttpResponse.json({ data: WILAYAS, meta: { page: 1, limit: 3, total: 3 } }),
    ),
  );
}

function renderForm() {
  return renderWithProviders(
    <>
      <DeliverySettingsForm />
      <Toaster />
    </>,
  );
}

describe("DeliverySettingsForm", () => {
  it("affiche un skeleton pendant le chargement", () => {
    server.use(http.get(proxyUrl("admin/settings/delivery"), () => new Promise(() => {})));
    server.use(http.get(proxyUrl("admin/geo/wilayas"), () => new Promise(() => {})));
    const { container } = renderForm();
    expect(container.querySelectorAll('[data-slot="skeleton"]').length).toBeGreaterThan(0);
  });

  it("affiche l'erreur puis recharge au clic sur Réessayer", async () => {
    let fail = true;
    server.use(
      http.get(proxyUrl("admin/settings/delivery"), () =>
        fail
          ? HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })
          : HttpResponse.json(SETTINGS),
      ),
      http.get(proxyUrl("admin/geo/wilayas"), () =>
        HttpResponse.json({ data: WILAYAS, meta: { page: 1, limit: 3, total: 3 } }),
      ),
    );
    renderForm();

    expect(
      await screen.findByText("Impossible de charger les paramètres de livraison."),
    ).toBeInTheDocument();
    fail = false;
    fireEvent.click(screen.getByRole("button", { name: "Réessayer" }));
    expect(await screen.findByLabelText(/Livraison à domicile \(DA\)/)).toHaveValue("600");
  });

  it("préremplit les champs (montants sans .00) et les chips des wilayas exclues", async () => {
    mockGets();
    renderForm();

    expect(await screen.findByLabelText(/Livraison à domicile \(DA\)/)).toHaveValue("600");
    expect(screen.getByLabelText(/Retrait en stop-desk \(DA\)/)).toHaveValue("400");
    expect(screen.getByLabelText(/Livraison offerte à partir de/)).toHaveValue("10000");
    expect(screen.getByLabelText(/Délai de livraison à domicile/)).toHaveValue("2-4");
    expect(screen.getByLabelText(/Délai de retrait en stop-desk/)).toHaveValue("2-3");
    expect(
      screen.getByRole("button", { name: "Retirer Adrar des wilayas exclues" }),
    ).toBeInTheDocument();
    expect(
      screen.getByRole("button", { name: "Retirer Illizi des wilayas exclues" }),
    ).toBeInTheDocument();
  });

  it("résumé : prix, délais, nombre de wilayas exclues et dernière mise à jour", async () => {
    mockGets();
    renderForm();
    await screen.findByLabelText(/Livraison à domicile \(DA\)/);

    expect(screen.getByText("Résumé des tarifs")).toBeInTheDocument();
    expect(screen.getByText("Wilayas exclues")).toBeInTheDocument();
    expect(screen.getByText("2")).toBeInTheDocument();
    expect(screen.getByText(/600,00.*DZD · 2-4 j/)).toBeInTheDocument();
    expect(screen.getByText(/400,00.*DZD · 2-3 j/)).toBeInTheDocument();
    expect(screen.getByText(/10\s?000,00.*DZD/)).toBeInTheDocument();
    expect(screen.getByText(/par admin@demo\.app/)).toBeInTheDocument();
  });

  it("résumé : « Jamais » si le seuil est vide, mise à jour sans auteur", async () => {
    mockGets({ ...SETTINGS, free_delivery_from: null, updated_by: null });
    renderForm();
    await screen.findByLabelText(/Livraison à domicile \(DA\)/);
    expect(screen.getByText("Jamais")).toBeInTheDocument();
    expect(screen.queryByText(/par admin@demo\.app/)).not.toBeInTheDocument();
    expect(screen.getByText(/Dernière mise à jour :/)).toBeInTheDocument();
  });

  it("aucune wilaya exclue : message dédié", async () => {
    mockGets({ ...SETTINGS, excluded_wilayas: [] });
    renderForm();
    expect(await screen.findByText("Toutes les wilayas sont livrées.")).toBeInTheDocument();
  });

  it("Enregistrer est désactivé tant que rien n'a changé", async () => {
    mockGets();
    renderForm();
    await screen.findByLabelText(/Livraison à domicile \(DA\)/);
    expect(screen.getByRole("button", { name: "Enregistrer" })).toBeDisabled();

    fireEvent.change(screen.getByLabelText(/Livraison à domicile \(DA\)/), {
      target: { value: "700" },
    });
    await waitFor(() => expect(screen.getByRole("button", { name: "Enregistrer" })).toBeEnabled());
  });

  it("le résumé suit la saisie en direct", async () => {
    mockGets();
    renderForm();
    fireEvent.change(await screen.findByLabelText(/Livraison à domicile \(DA\)/), {
      target: { value: "750" },
    });
    await waitFor(() => expect(screen.getByText(/750,00.*DZD · 2-4 j/)).toBeInTheDocument());
  });

  it("retirer une chip exclut la wilaya du payload PATCH (JSON)", async () => {
    mockGets();
    let body: Record<string, unknown> | null = null;
    let contentType: string | null = null;
    server.use(
      http.patch(proxyUrl("admin/settings/delivery"), async ({ request }) => {
        contentType = request.headers.get("content-type");
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json({ ...SETTINGS, excluded_wilayas: [33] });
      }),
    );
    renderForm();

    fireEvent.click(
      await screen.findByRole("button", { name: "Retirer Adrar des wilayas exclues" }),
    );
    expect(
      screen.queryByRole("button", { name: "Retirer Adrar des wilayas exclues" }),
    ).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    await waitFor(() =>
      expect(screen.getByText("Paramètres de livraison enregistrés.")).toBeInTheDocument(),
    );
    expect(contentType).toContain("application/json");
    expect(body).toMatchObject({
      home_delivery_fee: "600",
      stopdesk_fee: "400",
      free_delivery_from: "10000",
      home_delivery_days: "2-4",
      stopdesk_delivery_days: "2-3",
      excluded_wilayas: [33],
    });
    // Après enregistrement, le formulaire est de nouveau « propre ».
    await waitFor(() => expect(screen.getByRole("button", { name: "Enregistrer" })).toBeDisabled());
  });

  it("envoie free_delivery_from: null quand le champ est vidé", async () => {
    mockGets();
    let body: Record<string, unknown> | null = null;
    server.use(
      http.patch(proxyUrl("admin/settings/delivery"), async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json({ ...SETTINGS, free_delivery_from: null });
      }),
    );
    renderForm();

    fireEvent.change(await screen.findByLabelText(/Livraison offerte à partir de/), {
      target: { value: "" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(body).not.toBeNull());
    expect(body).toMatchObject({ free_delivery_from: null });
  });

  it("normalise la virgule décimale avant l'envoi", async () => {
    mockGets();
    let body: Record<string, unknown> | null = null;
    server.use(
      http.patch(proxyUrl("admin/settings/delivery"), async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(SETTINGS);
      }),
    );
    renderForm();
    fireEvent.change(await screen.findByLabelText(/Livraison à domicile \(DA\)/), {
      target: { value: "650,50" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));
    await waitFor(() => expect(body).not.toBeNull());
    expect(body).toMatchObject({ home_delivery_fee: "650.50" });
  });

  it("validation locale : délai invalide bloque l'envoi", async () => {
    mockGets();
    let called = false;
    server.use(
      http.patch(proxyUrl("admin/settings/delivery"), () => {
        called = true;
        return HttpResponse.json(SETTINGS);
      }),
    );
    renderForm();

    fireEvent.change(await screen.findByLabelText(/Délai de livraison à domicile/), {
      target: { value: "4-2" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    expect(await screen.findByText(/Format attendu : « 2-4 » ou « 3 »/)).toBeInTheDocument();
    expect(called).toBe(false);
  });

  it("validation locale : montant vide", async () => {
    mockGets();
    renderForm();
    fireEvent.change(await screen.findByLabelText(/Retrait en stop-desk \(DA\)/), {
      target: { value: "" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));
    expect(await screen.findByText("Ce champ est obligatoire.")).toBeInTheDocument();
  });

  it("mappe les erreurs 400 de l'API sur les champs", async () => {
    mockGets();
    server.use(
      http.patch(proxyUrl("admin/settings/delivery"), () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", {
            stopdesk_fee: ["Le tarif serveur est refusé."],
            home_delivery_days: ["Intervalle de jours invalide."],
          }),
          { status: 400 },
        ),
      ),
    );
    renderForm();

    fireEvent.change(await screen.findByLabelText(/Retrait en stop-desk \(DA\)/), {
      target: { value: "500" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));

    expect(await screen.findByText("Le tarif serveur est refusé.")).toBeInTheDocument();
    expect(screen.getByText("Intervalle de jours invalide.")).toBeInTheDocument();
  });

  it("erreur non mappable : toast d'erreur", async () => {
    mockGets();
    server.use(
      http.patch(proxyUrl("admin/settings/delivery"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Le serveur a planté."), { status: 500 }),
      ),
    );
    renderForm();
    fireEvent.change(await screen.findByLabelText(/Livraison à domicile \(DA\)/), {
      target: { value: "700" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));
    expect(await screen.findByText("Le serveur a planté.")).toBeInTheDocument();
  });

  it("le sélecteur liste seulement les wilayas non exclues", async () => {
    mockGets();
    renderForm();
    const trigger = await screen.findByRole("combobox", { name: "Ajouter une wilaya" });
    fireEvent.keyDown(trigger, { key: "Enter" });
    const options = await screen.findAllByRole("option");
    expect(options).toHaveLength(1);
    expect(options[0]).toHaveTextContent("16 — Alger");
  });

  it("ajouter une wilaya crée une chip et l'envoie triée dans le payload", async () => {
    mockGets();
    let body: Record<string, unknown> | null = null;
    server.use(
      http.patch(proxyUrl("admin/settings/delivery"), async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json({ ...SETTINGS, excluded_wilayas: [1, 16, 33] });
      }),
    );
    renderForm();
    const trigger = await screen.findByRole("combobox", { name: "Ajouter une wilaya" });
    fireEvent.keyDown(trigger, { key: "Enter" });
    fireEvent.click(await screen.findByRole("option", { name: /Alger/ }));

    expect(
      await screen.findByRole("button", { name: "Retirer Alger des wilayas exclues" }),
    ).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));
    await waitFor(() => expect(body).not.toBeNull());
    expect(body).toMatchObject({ excluded_wilayas: [1, 16, 33] });
  });
});
