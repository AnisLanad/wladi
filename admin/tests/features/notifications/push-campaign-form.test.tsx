import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { PushCampaignForm } from "@/features/notifications/components/push-campaign-form";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { campaign, ESTIMATE, mockReferences } from "./fixtures";

const COUNT = proxyUrl("admin/campaigns/audience-count");
const CAMPAIGNS = proxyUrl("admin/campaigns");

function mockEstimate(estimate = ESTIMATE, onRequest?: (url: URL) => void) {
  server.use(
    http.get(COUNT, ({ request }) => {
      onRequest?.(new URL(request.url));
      return HttpResponse.json(estimate);
    }),
  );
}

function renderForm() {
  mockReferences();
  return renderWithProviders(
    <>
      <PushCampaignForm />
      <Toaster />
    </>,
  );
}

function fillContent(title = "Soldes", body = "Jusqu'à -50 %") {
  fireEvent.change(screen.getByLabelText(/Titre \(/), { target: { value: title } });
  fireEvent.change(screen.getByLabelText(/Message \(/), { target: { value: body } });
}

describe("PushCampaignForm - audience", () => {
  it("affiche l'estimation et le nombre d'appareils", async () => {
    mockEstimate();
    renderForm();
    expect(await screen.findByText(/Estimation : 42 utilisateurs/)).toBeInTheDocument();
    expect(
      await screen.findByText("30 appareils enregistrés pour ce segment."),
    ).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Tous les utilisateurs" })).toHaveAttribute(
      "aria-pressed",
      "true",
    );
  });

  it("changer de segment relance l'estimation et bascule aria-pressed", async () => {
    const audiences: (string | null)[] = [];
    mockEstimate(ESTIMATE, (url) => audiences.push(url.searchParams.get("audience")));
    renderForm();
    await screen.findByText(/Estimation : 42 utilisateurs/);

    mockEstimate({ recipients: 7, devices: 3, push_enabled: true }, (url) =>
      audiences.push(url.searchParams.get("audience")),
    );
    fireEvent.click(screen.getByRole("button", { name: "Actifs (30 j)" }));
    expect(await screen.findByText(/Estimation : 7 utilisateurs/)).toBeInTheDocument();
    expect(audiences).toContain("active_30d");
    expect(screen.getByRole("button", { name: "Actifs (30 j)" })).toHaveAttribute(
      "aria-pressed",
      "true",
    );
    expect(screen.getByRole("button", { name: "Tous les utilisateurs" })).toHaveAttribute(
      "aria-pressed",
      "false",
    );
  });

  it("avertit quand Firebase n'est pas connecté", async () => {
    mockEstimate({ recipients: 5, devices: 0, push_enabled: false });
    renderForm();
    expect(await screen.findByRole("status")).toHaveTextContent("Firebase n'est pas connecté");
    expect(screen.getByRole("link", { name: "Connecter Firebase" })).toHaveAttribute(
      "href",
      "/settings/integrations",
    );
  });

  it("pas d'avertissement quand Firebase est connecté", async () => {
    mockEstimate();
    renderForm();
    await screen.findByText(/Estimation : 42 utilisateurs/);
    expect(screen.queryByRole("status")).not.toBeInTheDocument();
  });

  it("par région : pas d'estimation tant qu'aucune wilaya n'est choisie", async () => {
    let calls = 0;
    mockEstimate(ESTIMATE, () => (calls += 1));
    renderForm();
    await screen.findByText(/Estimation : 42 utilisateurs/);
    const before = calls;
    fireEvent.click(screen.getByRole("button", { name: "Par région" }));
    expect(await screen.findByRole("combobox", { name: "Ajouter une wilaya" })).toBeInTheDocument();
    expect(screen.getByText("Estimation : —")).toBeInTheDocument();
    expect(calls).toBe(before);
  });

  it("par région : ajouter puis retirer une wilaya", async () => {
    const wilayas: (string | null)[] = [];
    mockEstimate(ESTIMATE, (url) => wilayas.push(url.searchParams.get("wilayas")));
    renderForm();
    await screen.findByText(/Estimation : 42 utilisateurs/);
    fireEvent.click(screen.getByRole("button", { name: "Par région" }));

    const user = userEvent.setup();
    await user.click(await screen.findByRole("combobox", { name: "Ajouter une wilaya" }));
    await user.click(await screen.findByRole("option", { name: /Alger/ }));

    const chip = await screen.findByRole("button", { name: "Retirer Alger" });
    await waitFor(() => expect(wilayas).toContain("16"));
    await user.click(chip);
    expect(screen.queryByRole("button", { name: "Retirer Alger" })).not.toBeInTheDocument();
  });

  it("par intérêt : catégories racines cliquables, estimation avec categories", async () => {
    const categories: (string | null)[] = [];
    mockEstimate(ESTIMATE, (url) => categories.push(url.searchParams.get("categories")));
    renderForm();
    await screen.findByText(/Estimation : 42 utilisateurs/);
    fireEvent.click(screen.getByRole("button", { name: "Par intérêt catégorie" }));

    const homme = await screen.findByRole("button", { name: "Homme" });
    expect(screen.queryByRole("button", { name: "Chaussures" })).not.toBeInTheDocument();
    fireEvent.click(homme);
    expect(homme).toHaveAttribute("aria-pressed", "true");
    await waitFor(() => expect(categories).toContain("3"));
  });
});

describe("PushCampaignForm - contenu et aperçu", () => {
  it("compteurs de caractères et aperçu en direct", async () => {
    mockEstimate();
    renderForm();
    expect(screen.getByLabelText(/Titre \(0\/65 caractères\)/)).toBeInTheDocument();
    expect(screen.getByLabelText(/Message \(0\/178 caractères\)/)).toBeInTheDocument();
    fillContent("Flash", "Offre limitée");
    expect(screen.getByLabelText(/Titre \(5\/65 caractères\)/)).toBeInTheDocument();
    expect(screen.getByLabelText(/Message \(13\/178 caractères\)/)).toBeInTheDocument();
    const preview = screen.getByLabelText("Aperçu", { selector: "div" });
    expect(within(preview).getByText("Flash")).toBeInTheDocument();
    expect(within(preview).getByText("Offre limitée")).toBeInTheDocument();
    expect(await screen.findByText("Ecom · maintenant")).toBeInTheDocument();
  });

  it("le résumé reflète segment et mode d'envoi", async () => {
    mockEstimate();
    renderForm();
    await screen.findByText(/Estimation : 42 utilisateurs/);
    expect(screen.getByText("Immédiat")).toBeInTheDocument();
    expect(screen.getByText("Segment").nextElementSibling).toHaveTextContent(
      "Tous les utilisateurs",
    );
    fireEvent.click(screen.getByRole("button", { name: "Programmer l'envoi" }));
    expect(screen.getByText("Programmé")).toBeInTheDocument();
  });
});

describe("PushCampaignForm - validation", () => {
  it("titre et message vides : erreurs, aucun dialogue, aucun appel", async () => {
    mockEstimate();
    let created = false;
    server.use(
      http.post(CAMPAIGNS, () => {
        created = true;
        return HttpResponse.json(campaign(), { status: 201 });
      }),
    );
    renderForm();
    fireEvent.click(screen.getByRole("button", { name: "Envoyer la notification" }));
    expect(await screen.findAllByText("Ce champ est obligatoire.")).toHaveLength(2);
    expect(screen.queryByRole("alertdialog")).not.toBeInTheDocument();
    expect(created).toBe(false);
  });

  it("par région sans wilaya : erreur affichée", async () => {
    mockEstimate();
    renderForm();
    fireEvent.click(screen.getByRole("button", { name: "Par région" }));
    fillContent();
    fireEvent.click(screen.getByRole("button", { name: "Envoyer la notification" }));
    expect(await screen.findByRole("alert")).toHaveTextContent(/wilaya/i);
  });

  it("programmation sans date : erreur sur le champ date", async () => {
    mockEstimate();
    renderForm();
    fireEvent.click(screen.getByRole("button", { name: "Programmer l'envoi" }));
    fillContent();
    fireEvent.click(screen.getByRole("button", { name: "Programmer la notification" }));
    expect(await screen.findByLabelText(/Date et heure d'envoi/)).toHaveAttribute(
      "aria-invalid",
      "true",
    );
  });
});

describe("PushCampaignForm - envoi", () => {
  it("confirmation puis création + envoi et toast de résultat", async () => {
    mockEstimate();
    const calls: string[] = [];
    let body: Record<string, unknown> | null = null;
    server.use(
      http.post(CAMPAIGNS, async ({ request }) => {
        calls.push("create");
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(campaign({ id: 5, status: "draft" }), { status: 201 });
      }),
      http.post(proxyUrl("admin/campaigns/5/send"), () => {
        calls.push("send");
        return HttpResponse.json(
          campaign({ id: 5, status: "sent", recipients_count: 42, pushed_count: 30 }),
        );
      }),
    );
    renderForm();
    await screen.findByText(/Estimation : 42 utilisateurs/);
    fillContent("Flash", "Offre limitée");
    fireEvent.click(screen.getByRole("button", { name: "Envoyer la notification" }));

    const dialog = await screen.findByRole("alertdialog");
    expect(within(dialog).getByText("Envoyer la notification ?")).toBeInTheDocument();
    expect(dialog).toHaveTextContent("Tous les utilisateurs");
    expect(calls).toEqual([]);
    fireEvent.click(within(dialog).getByRole("button", { name: "Oui" }));

    expect(
      await screen.findByText("Notification envoyée à 42 utilisateurs (30 push remis)."),
    ).toBeInTheDocument();
    expect(calls).toEqual(["create", "send"]);
    expect(body).toMatchObject({
      title: "Flash",
      body: "Offre limitée",
      audience: "all",
      language: "all",
      scheduled_at: null,
    });
    // Le formulaire est remis à zéro.
    await waitFor(() => expect(screen.getByLabelText(/Titre \(0\/65/)).toHaveValue(""));
  });

  it("annuler la confirmation n'envoie rien", async () => {
    mockEstimate();
    let created = false;
    server.use(
      http.post(CAMPAIGNS, () => {
        created = true;
        return HttpResponse.json(campaign(), { status: 201 });
      }),
    );
    renderForm();
    fillContent();
    fireEvent.click(screen.getByRole("button", { name: "Envoyer la notification" }));
    const dialog = await screen.findByRole("alertdialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Annuler" }));
    await waitFor(() => expect(screen.queryByRole("alertdialog")).not.toBeInTheDocument());
    expect(created).toBe(false);
    expect(screen.getByLabelText(/Titre \(/)).toHaveValue("Soldes");
  });

  it("envoi programmé : POST avec scheduled_at, pas de /send, toast « programmée »", async () => {
    mockEstimate();
    const calls: string[] = [];
    let body: Record<string, unknown> | null = null;
    server.use(
      http.post(CAMPAIGNS, async ({ request }) => {
        calls.push("create");
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(
          campaign({ id: 6, status: "scheduled", scheduled_at: "2030-01-01T09:00:00Z" }),
          { status: 201 },
        );
      }),
      http.post(proxyUrl("admin/campaigns/6/send"), () => {
        calls.push("send");
        return HttpResponse.json(campaign());
      }),
    );
    renderForm();
    fireEvent.click(screen.getByRole("button", { name: "Programmer l'envoi" }));
    fillContent();
    fireEvent.change(screen.getByLabelText(/Date et heure d'envoi/), {
      target: { value: "2030-01-01T10:00" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Programmer la notification" }));
    const dialog = await screen.findByRole("alertdialog");
    expect(within(dialog).getByText("Programmer la notification ?")).toBeInTheDocument();
    fireEvent.click(within(dialog).getByRole("button", { name: "Oui" }));

    expect(await screen.findByText(/Notification programmée le/)).toBeInTheDocument();
    expect(calls).toEqual(["create"]);
    expect(typeof body!.scheduled_at).toBe("string");
    expect(new Date(body!.scheduled_at as string).getFullYear()).toBe(2030);
  });

  it("erreur 400 : mappée sur le champ, dialogue fermé", async () => {
    mockEstimate();
    server.use(
      http.post(CAMPAIGNS, () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", { title: ["Titre refusé par l'API."] }),
          { status: 400 },
        ),
      ),
    );
    renderForm();
    fillContent();
    fireEvent.click(screen.getByRole("button", { name: "Envoyer la notification" }));
    fireEvent.click(await screen.findByRole("button", { name: "Oui" }));
    expect(await screen.findByText("Titre refusé par l'API.")).toBeInTheDocument();
    expect(screen.queryByRole("alertdialog")).not.toBeInTheDocument();
  });

  it("erreur serveur : toast d'erreur, contenu conservé", async () => {
    mockEstimate();
    server.use(
      http.post(CAMPAIGNS, () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Panne serveur."), { status: 500 }),
      ),
    );
    renderForm();
    fillContent();
    fireEvent.click(screen.getByRole("button", { name: "Envoyer la notification" }));
    fireEvent.click(await screen.findByRole("button", { name: "Oui" }));
    expect(await screen.findByText("Panne serveur.")).toBeInTheDocument();
    expect(screen.getByLabelText(/Titre \(/)).toHaveValue("Soldes");
  });
});
