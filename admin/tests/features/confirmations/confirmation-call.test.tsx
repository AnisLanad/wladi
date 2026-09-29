import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { ConfirmationCall } from "@/features/confirmations/components/confirmation-call";

import { navigationState, routerMock } from "../../setup";
import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { mockWilayas } from "../orders/fixtures";
import { attempt, confirmationDetail } from "./fixtures";

function mockDetail(overrides: Parameters<typeof confirmationDetail>[0] = {}) {
  mockWilayas();
  server.use(
    http.get(proxyUrl("admin/confirmations/o1"), () =>
      HttpResponse.json(confirmationDetail(overrides)),
    ),
    http.delete(proxyUrl("admin/confirmations/o1"), () => new HttpResponse(null, { status: 204 })),
    http.get(proxyUrl("admin/geo/communes"), () =>
      HttpResponse.json({
        data: [{ id: 1, name: "Alger Centre", name_ar: "", wilaya: 16 }],
        meta: { page: 1, limit: 1, total: 1 },
      }),
    ),
  );
}

function mockSave(response: object = confirmationDetail({ status: "confirmed" }), status = 200) {
  const bodies: Record<string, unknown>[] = [];
  server.use(
    http.post(proxyUrl("admin/confirmations/o1/result"), async ({ request }) => {
      bodies.push((await request.json()) as Record<string, unknown>);
      return HttpResponse.json(response, { status });
    }),
  );
  return bodies;
}

function renderCall() {
  return renderWithProviders(
    <>
      <ConfirmationCall orderId="o1" />
      <Toaster />
    </>,
  );
}

const choose = (name: string) => fireEvent.click(screen.getByRole("radio", { name }));

describe("ConfirmationCall : rendu", () => {
  it("skeleton pendant le chargement", () => {
    server.use(http.get(proxyUrl("admin/confirmations/o1"), () => new Promise(() => {})));
    const { container } = renderCall();
    expect(container.querySelectorAll('[data-slot="skeleton"]').length).toBeGreaterThan(0);
  });

  it("erreur de chargement puis « Réessayer »", async () => {
    let fail = true;
    server.use(
      http.get(proxyUrl("admin/confirmations/o1"), () =>
        fail
          ? HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })
          : HttpResponse.json(confirmationDetail()),
      ),
    );
    renderCall();
    expect(await screen.findByText("Impossible de charger la commande.")).toBeInTheDocument();
    fail = false;
    fireEvent.click(screen.getByRole("button", { name: "Réessayer" }));
    expect(await screen.findByText("Amine Benali")).toBeInTheDocument();
  });

  it("carte commande : client, téléphone, total, wilaya, adresse, articles", async () => {
    mockDetail();
    renderCall();
    expect(await screen.findByText("Amine Benali")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "+213550123456" })).toHaveAttribute(
      "href",
      "tel:+213550123456",
    );
    expect(screen.getAllByText(/2\s?600,00 DZD/).length).toBeGreaterThan(0);
    expect(screen.getByText("12 rue Didouche, Alger Centre, 16000")).toBeInTheDocument();
    expect(screen.getByText("2 × T-shirt · M · Noir")).toBeInTheDocument();
    expect(screen.getByText("Alger")).toBeInTheDocument();
  });

  it("historique client : compteurs et badge fiable", async () => {
    mockDetail({
      customer: {
        id: "u1",
        email: "a@b.dz",
        name: "Amine",
        phone: "+2135",
        orders: 5,
        delivered: 4,
        cancelled: 0,
      },
    });
    renderCall();
    expect(await screen.findByText("Historique client")).toBeInTheDocument();
    expect(screen.getByText("✓ Bon historique — client fiable")).toBeInTheDocument();
    expect(screen.getByText("5")).toBeInTheDocument();
    expect(screen.getByText("4")).toBeInTheDocument();
  });

  it("historique client : avertissement quand les annulations dominent", async () => {
    mockDetail({
      customer: {
        id: "u1",
        email: "a@b.dz",
        name: "Amine",
        phone: "+2135",
        orders: 4,
        delivered: 1,
        cancelled: 3,
      },
    });
    renderCall();
    expect(await screen.findByText("⚠ Beaucoup d'annulations")).toBeInTheDocument();
  });

  it("appels précédents : résultat, admin, rappel et notes", async () => {
    mockDetail({
      attempts: [
        attempt({
          id: 2,
          result: "callback_requested",
          callback_at: "2026-09-30T09:20:00Z",
          notes: "Après 17h",
        }),
        attempt({ id: 1, result: "unreachable" }),
      ],
    });
    renderCall();
    expect(await screen.findByText("2 appels")).toBeInTheDocument();
    const list = screen.getByText("2 appels").closest("section")!;
    expect(within(list).getByText("Rappel demandé")).toBeInTheDocument();
    expect(within(list).getByText("Injoignable")).toBeInTheDocument();
    expect(within(list).getByText("Après 17h")).toBeInTheDocument();
    expect(within(list).getByText(/Rappel le/)).toBeInTheDocument();
  });

  it("verrou d'un autre admin : alerte", async () => {
    mockDetail({ locked_by: "autre@lajouzi.dz" });
    renderCall();
    expect(await screen.findByRole("alert")).toHaveTextContent(
      "Cette commande est ouverte par autre@lajouzi.dz.",
    );
  });

  it("6 résultats sous forme de radios, bouton désactivé tant que rien n'est choisi", async () => {
    mockDetail();
    renderCall();
    await screen.findByText("Amine Benali");
    const group = screen.getByRole("radiogroup", { name: "Résultat de l'appel" });
    expect(within(group).getAllByRole("radio")).toHaveLength(6);
    expect(screen.getByRole("button", { name: /Enregistrer/ })).toBeDisabled();
    choose("Confirmée par le client");
    expect(screen.getByRole("radio", { name: "Confirmée par le client" })).toHaveAttribute(
      "aria-checked",
      "true",
    );
    expect(screen.getByRole("button", { name: /Enregistrer/ })).toBeEnabled();
  });

  it("commande déjà traitée : pas de formulaire, lien vers la commande", async () => {
    mockDetail({ status: "confirmed", confirmation_status: "confirmed" });
    renderCall();
    expect(await screen.findByText(/Cette commande a déjà été traitée/)).toBeInTheDocument();
    expect(screen.queryByRole("radiogroup")).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Voir la commande" })).toHaveAttribute(
      "href",
      "/orders/o1",
    );
    expect(screen.queryByRole("button", { name: /Commande suivante/ })).not.toBeInTheDocument();
  });
});

describe("ConfirmationCall : champs conditionnels", () => {
  it("date de rappel visible uniquement pour « Rappel demandé »", async () => {
    mockDetail();
    renderCall();
    await screen.findByText("Amine Benali");
    expect(screen.queryByLabelText(/Date et heure du rappel/)).not.toBeInTheDocument();
    choose("Rappel demandé");
    expect(screen.getByLabelText(/Date et heure du rappel/)).toBeInTheDocument();
    choose("Injoignable");
    expect(screen.queryByLabelText(/Date et heure du rappel/)).not.toBeInTheDocument();
  });

  it("injoignable : indication du nombre de tentatives", async () => {
    mockDetail({ confirmation_attempts: 1 });
    renderCall();
    await screen.findByText("Amine Benali");
    choose("Injoignable");
    expect(
      screen.getByText("Tentative 2 sur 3 : la commande est annulée au-delà."),
    ).toBeInTheDocument();
    choose("Mauvais numéro");
    expect(screen.getByText(/Tentative 2 sur 3/)).toBeInTheDocument();
  });

  it("formulaire d'adresse prérempli avec l'adresse de la commande", async () => {
    mockDetail();
    renderCall();
    await screen.findByText("Amine Benali");
    expect(screen.queryByLabelText("Prénom")).not.toBeInTheDocument();
    choose("Changement d'adresse demandé");
    expect(screen.getByLabelText("Prénom")).toHaveValue("Amine");
    expect(screen.getByLabelText("Nom")).toHaveValue("Benali");
    expect(screen.getByLabelText("Téléphone")).toHaveValue("+213550123456");
    expect(screen.getByLabelText("Adresse")).toHaveValue("12 rue Didouche");
    expect(screen.getByLabelText("Code postal")).toHaveValue("16000");
    expect(screen.getByRole("checkbox")).toBeChecked();
    expect(
      screen.getByText("Les frais de livraison sont recalculés selon la nouvelle wilaya."),
    ).toBeInTheDocument();
  });
});

describe("ConfirmationCall : enregistrement", () => {
  it("confirmé : POST {result, notes, version}, toast de succès", async () => {
    mockDetail();
    const bodies = mockSave();
    renderCall();
    await screen.findByText("Amine Benali");
    choose("Confirmée par le client");
    fireEvent.change(screen.getByLabelText("Notes (facultatif)"), {
      target: { value: "RAS" },
    });
    fireEvent.click(screen.getByRole("button", { name: /Enregistrer/ }));
    expect(await screen.findByText("Commande CMD-2026-000001 confirmée.")).toBeInTheDocument();
    expect(bodies).toEqual([
      { result: "confirmed", notes: "RAS", version: "2026-09-27T10:00:00Z" },
    ]);
    // hors mode file : pas de navigation
    expect(routerMock.replace).not.toHaveBeenCalled();
    expect(routerMock.push).not.toHaveBeenCalled();
  });

  it("annulée par le client : toast dédié", async () => {
    mockDetail();
    mockSave(confirmationDetail({ status: "cancelled" }));
    renderCall();
    await screen.findByText("Amine Benali");
    choose("Annulée par le client");
    fireEvent.click(screen.getByRole("button", { name: /Enregistrer/ }));
    expect(await screen.findByText("Commande CMD-2026-000001 annulée.")).toBeInTheDocument();
  });

  it("rappel demandé sans date : erreur, aucun POST", async () => {
    mockDetail();
    const bodies = mockSave();
    renderCall();
    await screen.findByText("Amine Benali");
    choose("Rappel demandé");
    fireEvent.click(screen.getByRole("button", { name: /Enregistrer/ }));
    expect(await screen.findByText("Ce champ est obligatoire.")).toBeInTheDocument();
    expect(bodies).toHaveLength(0);
  });

  it("rappel demandé avec date passée : « La date doit être dans le futur. »", async () => {
    mockDetail();
    const bodies = mockSave();
    renderCall();
    await screen.findByText("Amine Benali");
    choose("Rappel demandé");
    fireEvent.change(screen.getByLabelText(/Date et heure du rappel/), {
      target: { value: "2020-01-01T10:00" },
    });
    fireEvent.click(screen.getByRole("button", { name: /Enregistrer/ }));
    expect(await screen.findByText("La date doit être dans le futur.")).toBeInTheDocument();
    expect(bodies).toHaveLength(0);
  });

  it("rappel demandé avec date future : callback_at envoyé en ISO", async () => {
    mockDetail();
    const bodies = mockSave(confirmationDetail());
    renderCall();
    await screen.findByText("Amine Benali");
    choose("Rappel demandé");
    fireEvent.change(screen.getByLabelText(/Date et heure du rappel/), {
      target: { value: "2099-01-01T10:00" },
    });
    fireEvent.click(screen.getByRole("button", { name: /Enregistrer/ }));
    expect(await screen.findByText("Rappel planifié (CMD-2026-000001).")).toBeInTheDocument();
    expect(bodies[0].result).toBe("callback_requested");
    expect(bodies[0].callback_at).toBe(new Date("2099-01-01T10:00").toISOString());
  });

  it("changement d'adresse : payload address + confirm_after_update", async () => {
    mockDetail();
    const bodies = mockSave();
    renderCall();
    await screen.findByText("Amine Benali");
    choose("Changement d'adresse demandé");
    fireEvent.change(screen.getByLabelText("Adresse"), { target: { value: "5 rue Neuve" } });
    fireEvent.click(screen.getByRole("checkbox"));
    fireEvent.click(screen.getByRole("button", { name: /Enregistrer/ }));
    expect(await screen.findByText("Adresse mise à jour (CMD-2026-000001).")).toBeInTheDocument();
    expect(bodies[0]).toMatchObject({
      result: "address_change_requested",
      confirm_after_update: false,
      address: {
        first_name: "Amine",
        last_name: "Benali",
        phone: "+213550123456",
        wilaya_code: 16,
        commune_id: 1,
        street: "5 rue Neuve",
        postcode: "16000",
      },
    });
  });

  it("changement d'adresse : champs obligatoires vides, aucun POST", async () => {
    mockDetail();
    const bodies = mockSave();
    renderCall();
    await screen.findByText("Amine Benali");
    choose("Changement d'adresse demandé");
    fireEvent.change(screen.getByLabelText("Prénom"), { target: { value: "" } });
    fireEvent.change(screen.getByLabelText("Téléphone"), { target: { value: "12" } });
    fireEvent.click(screen.getByRole("button", { name: /Enregistrer/ }));
    expect(await screen.findByText("Ce champ est obligatoire.")).toBeInTheDocument();
    expect(screen.getByText("Numéro de téléphone invalide.")).toBeInTheDocument();
    expect(bodies).toHaveLength(0);
  });

  it("erreur 400 de l'API : message mappé sur le champ", async () => {
    mockDetail();
    server.use(
      http.post(proxyUrl("admin/confirmations/o1/result"), () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", {
            notes: ["Assurez-vous que ce champ comporte 500 caractères maximum."],
          }),
          { status: 400 },
        ),
      ),
    );
    renderCall();
    await screen.findByText("Amine Benali");
    choose("Confirmée par le client");
    fireEvent.click(screen.getByRole("button", { name: /Enregistrer/ }));
    expect(
      await screen.findByText("Assurez-vous que ce champ comporte 500 caractères maximum."),
    ).toBeInTheDocument();
  });

  it("409 : toast avec le message de l'API, pas de navigation", async () => {
    navigationState.searchParams = new URLSearchParams("queue=1");
    mockDetail();
    server.use(
      http.post(proxyUrl("admin/confirmations/o1/result"), () =>
        HttpResponse.json(apiError("CONFIRMATION_LOCKED", "Traitée par admin2@lajouzi.dz."), {
          status: 409,
        }),
      ),
    );
    renderCall();
    await screen.findByText("Amine Benali");
    choose("Confirmée par le client");
    fireEvent.click(screen.getByRole("button", { name: /Enregistrer et passer au suivant/ }));
    expect(await screen.findByText("Traitée par admin2@lajouzi.dz.")).toBeInTheDocument();
    expect(routerMock.replace).not.toHaveBeenCalled();
  });

  it("erreur serveur inattendue : toast générique", async () => {
    mockDetail();
    server.use(
      http.post(proxyUrl("admin/confirmations/o1/result"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Panne."), { status: 500 }),
      ),
    );
    renderCall();
    await screen.findByText("Amine Benali");
    choose("Injoignable");
    fireEvent.click(screen.getByRole("button", { name: /Enregistrer/ }));
    expect(await screen.findByText("Panne.")).toBeInTheDocument();
  });
});

describe("ConfirmationCall : mode file d'appels (?queue=1)", () => {
  function queue(search = "queue=1") {
    navigationState.searchParams = new URLSearchParams(search);
  }

  it("affiche le badge, « Enregistrer et passer au suivant » et « Passer »", async () => {
    queue();
    mockDetail();
    renderCall();
    await screen.findByText("Amine Benali");
    expect(screen.getByText("File d'appels")).toBeInTheDocument();
    expect(
      screen.getByRole("button", { name: /Enregistrer et passer au suivant/ }),
    ).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Passer" })).toBeInTheDocument();
  });

  it("hors file : pas de bouton « Passer »", async () => {
    mockDetail();
    renderCall();
    await screen.findByText("Amine Benali");
    expect(screen.queryByRole("button", { name: "Passer" })).not.toBeInTheDocument();
  });

  it("enregistrer puis passer à la commande suivante (URL remplacée)", async () => {
    queue();
    mockDetail();
    mockSave();
    server.use(
      http.get(proxyUrl("admin/confirmations/next"), () =>
        HttpResponse.json({ order: confirmationDetail({ id: "o2" }), remaining: 1 }),
      ),
    );
    renderCall();
    await screen.findByText("Amine Benali");
    choose("Confirmée par le client");
    fireEvent.click(screen.getByRole("button", { name: /Enregistrer et passer au suivant/ }));
    await waitFor(() =>
      expect(routerMock.replace).toHaveBeenCalledWith("/confirmations/o2?queue=1"),
    );
  });

  it("file terminée : toast et retour à la liste", async () => {
    queue();
    mockDetail();
    mockSave();
    server.use(
      http.get(proxyUrl("admin/confirmations/next"), () =>
        HttpResponse.json({ order: null, remaining: 0 }),
      ),
    );
    renderCall();
    await screen.findByText("Amine Benali");
    choose("Injoignable");
    fireEvent.click(screen.getByRole("button", { name: /Enregistrer et passer au suivant/ }));
    expect(
      await screen.findByText("File d'appels terminée : aucune autre commande à appeler."),
    ).toBeInTheDocument();
    expect(routerMock.push).toHaveBeenCalledWith("/confirmations");
  });

  it("« Passer » libère le verrou, exclut la commande et conserve les ignorées", async () => {
    queue("queue=1&skip=old1");
    mockDetail();
    let released = 0;
    let exclude: string | null = null;
    server.use(
      http.delete(proxyUrl("admin/confirmations/o1"), () => {
        released++;
        return new HttpResponse(null, { status: 204 });
      }),
      http.get(proxyUrl("admin/confirmations/next"), ({ request }) => {
        exclude = new URL(request.url).searchParams.get("exclude");
        return HttpResponse.json({ order: confirmationDetail({ id: "o3" }), remaining: 2 });
      }),
    );
    renderCall();
    await screen.findByText("Amine Benali");
    fireEvent.click(screen.getByRole("button", { name: "Passer" }));
    await waitFor(() =>
      expect(routerMock.replace).toHaveBeenCalledWith("/confirmations/o3?queue=1&skip=old1%2Co1"),
    );
    expect(exclude).toBe("old1,o1");
    expect(released).toBe(1);
  });

  it("« Passer » : erreur de chargement de la suivante", async () => {
    queue();
    mockDetail();
    server.use(
      http.get(proxyUrl("admin/confirmations/next"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "File indisponible."), { status: 500 }),
      ),
    );
    renderCall();
    await screen.findByText("Amine Benali");
    fireEvent.click(screen.getByRole("button", { name: "Passer" }));
    expect(await screen.findByText("File indisponible.")).toBeInTheDocument();
  });

  it("commande déjà traitée en mode file : « Commande suivante »", async () => {
    queue();
    mockDetail({ status: "cancelled" });
    server.use(
      http.get(proxyUrl("admin/confirmations/next"), () =>
        HttpResponse.json({ order: confirmationDetail({ id: "o4" }), remaining: 1 }),
      ),
    );
    renderCall();
    fireEvent.click(await screen.findByRole("button", { name: /Commande suivante/ }));
    await waitFor(() =>
      expect(routerMock.replace).toHaveBeenCalledWith("/confirmations/o4?queue=1"),
    );
  });
});

describe("ConfirmationCall : verrou", () => {
  it("quitter la fiche via le fil d'Ariane libère le verrou d'une commande reçue", async () => {
    mockDetail();
    let released = 0;
    server.use(
      http.delete(proxyUrl("admin/confirmations/o1"), () => {
        released++;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    renderCall();
    await screen.findByText("Amine Benali");
    fireEvent.click(screen.getByRole("link", { name: "Confirmations" }));
    await waitFor(() => expect(released).toBe(1));
  });

  it("commande déjà traitée : aucun verrou à libérer", async () => {
    mockDetail({ status: "confirmed" });
    let released = 0;
    server.use(
      http.delete(proxyUrl("admin/confirmations/o1"), () => {
        released++;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    renderCall();
    await screen.findByText(/déjà été traitée/);
    fireEvent.click(screen.getByRole("link", { name: "Confirmations" }));
    await new Promise((resolve) => setTimeout(resolve, 50));
    expect(released).toBe(0);
  });
});
