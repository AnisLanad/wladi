import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { FcmCard, SmsCard } from "@/features/settings/components/messaging-integrations";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";

const FCM = proxyUrl("admin/settings/integrations/fcm");
const SMS = proxyUrl("admin/settings/integrations/sms");

const BASE = {
  is_connected: false,
  connected_at: null,
  connected_by: null,
  last_checked_at: null,
  last_error: "",
};

const FCM_OFF = {
  ...BASE,
  provider: "fcm",
  name: "Firebase Cloud Messaging",
  project_id: "",
  client_email: "",
  devices_count: 0,
};
const FCM_ON = {
  ...FCM_OFF,
  is_connected: true,
  project_id: "lajouzi-prod",
  client_email: "push@lajouzi-prod.iam.gserviceaccount.com",
  devices_count: 1250,
  connected_at: "2026-09-01T10:00:00Z",
  connected_by: "admin@demo.app",
};

const PROVIDERS = [
  { code: "twilio", name: "Twilio", fields: ["account_sid", "auth_token", "sender"] },
];
const SMS_OFF = {
  ...BASE,
  provider: "sms",
  name: "",
  sms_provider: "",
  credentials: {},
  providers: PROVIDERS,
};
const SMS_ON = {
  ...SMS_OFF,
  is_connected: true,
  name: "Twilio",
  sms_provider: "twilio",
  credentials: { account_sid: "AC123", auth_token: "••••••••cret", sender: "Ecom" },
  connected_at: "2026-09-01T10:00:00Z",
  connected_by: "admin@demo.app",
};

const SERVICE_ACCOUNT = JSON.stringify({
  type: "service_account",
  project_id: "lajouzi-prod",
  private_key: "-----BEGIN PRIVATE KEY-----\nabc\n-----END PRIVATE KEY-----\n",
  client_email: "push@lajouzi-prod.iam.gserviceaccount.com",
});

function render(ui: React.ReactNode) {
  return renderWithProviders(
    <>
      {ui}
      <Toaster />
    </>,
  );
}

describe("FcmCard - non connecté", () => {
  it("affiche le formulaire du compte de service", async () => {
    server.use(http.get(FCM, () => HttpResponse.json(FCM_OFF)));
    render(<FcmCard />);
    expect(await screen.findByText("Non connecté")).toBeInTheDocument();
    expect(screen.getByLabelText(/Compte de service \(JSON\)/)).toHaveValue("");
    expect(screen.getByRole("button", { name: "Connecter" })).toBeInTheDocument();
  });

  it("skeleton pendant le chargement", () => {
    server.use(http.get(FCM, () => new Promise(() => {})));
    const { container } = render(<FcmCard />);
    expect(container.querySelectorAll('[data-slot="skeleton"]').length).toBeGreaterThan(0);
  });

  it("erreur de chargement avec Réessayer", async () => {
    server.use(
      http.get(FCM, () => HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })),
    );
    render(<FcmCard />);
    expect(await screen.findByText("Impossible de charger l'intégration.")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Réessayer" })).toBeInTheDocument();
  });

  it("champ vide : erreur de validation, aucun appel", async () => {
    server.use(http.get(FCM, () => HttpResponse.json(FCM_OFF)));
    let called = false;
    server.use(
      http.patch(FCM, () => {
        called = true;
        return HttpResponse.json(FCM_ON);
      }),
    );
    render(<FcmCard />);
    await screen.findByText("Non connecté");
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findByText("Ce champ est obligatoire.")).toBeInTheDocument();
    expect(called).toBe(false);
  });

  it("JSON invalide : message dédié, aucun appel", async () => {
    server.use(http.get(FCM, () => HttpResponse.json(FCM_OFF)));
    let called = false;
    server.use(
      http.patch(FCM, () => {
        called = true;
        return HttpResponse.json(FCM_ON);
      }),
    );
    render(<FcmCard />);
    fireEvent.change(await screen.findByLabelText(/Compte de service \(JSON\)/), {
      target: { value: "{ pas du json" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findByText(/JSON de compte de service invalide/)).toBeInTheDocument();
    expect(called).toBe(false);
  });

  it("connexion : PATCH du JSON texte, toast et bascule en « Connecté »", async () => {
    let connected = false;
    let body: unknown = null;
    server.use(
      http.get(FCM, () => HttpResponse.json(connected ? FCM_ON : FCM_OFF)),
      http.patch(FCM, async ({ request }) => {
        body = await request.json();
        connected = true;
        return HttpResponse.json(FCM_ON);
      }),
    );
    render(<FcmCard />);
    fireEvent.change(await screen.findByLabelText(/Compte de service \(JSON\)/), {
      target: { value: SERVICE_ACCOUNT },
    });
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findByText("Firebase est connecté.")).toBeInTheDocument();
    expect(body).toEqual({ service_account: SERVICE_ACCOUNT });
    expect(await screen.findByDisplayValue("lajouzi-prod")).toHaveAttribute("readonly");
    expect(screen.queryByLabelText(/Compte de service \(JSON\)/)).not.toBeInTheDocument();
  });

  it("import d'un fichier JSON remplit le champ", async () => {
    server.use(http.get(FCM, () => HttpResponse.json(FCM_OFF)));
    render(<FcmCard />);
    await screen.findByText("Non connecté");
    const input = screen.getByLabelText("Importer le fichier JSON", { selector: "input" });
    const file = new File([SERVICE_ACCOUNT], "sa.json", { type: "application/json" });
    Object.defineProperty(file, "text", { value: () => Promise.resolve(SERVICE_ACCOUNT) });
    fireEvent.change(input, { target: { files: [file] } });
    await waitFor(() =>
      expect(screen.getByLabelText(/Compte de service \(JSON\)/)).toHaveValue(SERVICE_ACCOUNT),
    );
  });

  it("identifiants refusés (422) : toast d'erreur, reste non connecté", async () => {
    server.use(
      http.get(FCM, () => HttpResponse.json(FCM_OFF)),
      http.patch(FCM, () =>
        HttpResponse.json(apiError("INVALID_CREDENTIALS", "Identifiants Firebase refusés."), {
          status: 422,
        }),
      ),
    );
    render(<FcmCard />);
    fireEvent.change(await screen.findByLabelText(/Compte de service \(JSON\)/), {
      target: { value: SERVICE_ACCOUNT },
    });
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findByText("Identifiants Firebase refusés.")).toBeInTheDocument();
    expect(screen.getByText("Non connecté")).toBeInTheDocument();
  });

  it("erreur 400 de l'API mappée sur le champ", async () => {
    server.use(
      http.get(FCM, () => HttpResponse.json(FCM_OFF)),
      http.patch(FCM, () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", {
            service_account: ["La clé privée du compte de service est illisible."],
          }),
          { status: 400 },
        ),
      ),
    );
    render(<FcmCard />);
    fireEvent.change(await screen.findByLabelText(/Compte de service \(JSON\)/), {
      target: { value: SERVICE_ACCOUNT },
    });
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(
      await screen.findByText("La clé privée du compte de service est illisible."),
    ).toBeInTheDocument();
  });

  it("Firebase injoignable (502) : message du serveur", async () => {
    server.use(
      http.get(FCM, () => HttpResponse.json(FCM_OFF)),
      http.patch(FCM, () =>
        HttpResponse.json(apiError("INTEGRATION_UNAVAILABLE", "Firebase ne répond pas."), {
          status: 502,
        }),
      ),
    );
    render(<FcmCard />);
    fireEvent.change(await screen.findByLabelText(/Compte de service \(JSON\)/), {
      target: { value: SERVICE_ACCOUNT },
    });
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findByText("Firebase ne répond pas.")).toBeInTheDocument();
  });
});

describe("FcmCard - connecté", () => {
  it("affiche projet, compte, appareils ; jamais de clé privée", async () => {
    server.use(http.get(FCM, () => HttpResponse.json(FCM_ON)));
    const { container } = render(<FcmCard />);
    expect(await screen.findByText("Connecté")).toBeInTheDocument();
    expect(screen.getByDisplayValue("lajouzi-prod")).toHaveAttribute("readonly");
    expect(screen.getByDisplayValue("push@lajouzi-prod.iam.gserviceaccount.com")).toHaveAttribute(
      "readonly",
    );
    expect(screen.getByText(/1.250 appareils enregistrés/)).toBeInTheDocument();
    expect(screen.getByText(/Connecté le .* par admin@demo\.app/)).toBeInTheDocument();
    expect(container.textContent).not.toContain("PRIVATE KEY");
    expect(screen.queryByRole("button", { name: "Connecter" })).not.toBeInTheDocument();
  });

  it("Tester : POST /test puis toast", async () => {
    server.use(http.get(FCM, () => HttpResponse.json(FCM_ON)));
    let called = false;
    server.use(
      http.post(`${FCM}/test`, () => {
        called = true;
        return HttpResponse.json({ ok: true, ...FCM_ON });
      }),
    );
    render(<FcmCard />);
    fireEvent.click(await screen.findByRole("button", { name: "Tester la connexion" }));
    expect(
      await screen.findByText("Connexion à Firebase Cloud Messaging réussie."),
    ).toBeInTheDocument();
    expect(called).toBe(true);
  });

  it("Tester : échec 422 en toast", async () => {
    server.use(
      http.get(FCM, () => HttpResponse.json(FCM_ON)),
      http.post(`${FCM}/test`, () =>
        HttpResponse.json(apiError("INVALID_CREDENTIALS", "Identifiants Firebase refusés."), {
          status: 422,
        }),
      ),
    );
    render(<FcmCard />);
    fireEvent.click(await screen.findByRole("button", { name: "Tester la connexion" }));
    expect(await screen.findByText("Identifiants Firebase refusés.")).toBeInTheDocument();
  });

  it("Déconnecter : confirmation puis DELETE", async () => {
    let connected = true;
    let deleted = false;
    server.use(
      http.get(FCM, () => HttpResponse.json(connected ? FCM_ON : FCM_OFF)),
      http.delete(FCM, () => {
        deleted = true;
        connected = false;
        return HttpResponse.json(FCM_OFF);
      }),
    );
    render(<FcmCard />);
    fireEvent.click(await screen.findByRole("button", { name: "Déconnecter" }));
    const dialog = await screen.findByRole("alertdialog");
    expect(dialog).toHaveTextContent("Les notifications push ne seront plus envoyées");
    expect(deleted).toBe(false);
    fireEvent.click(within(dialog).getByRole("button", { name: "Déconnecter" }));
    expect(await screen.findByText("Firebase Cloud Messaging est déconnecté.")).toBeInTheDocument();
    expect(deleted).toBe(true);
    expect(await screen.findByText("Non connecté")).toBeInTheDocument();
  });

  it("Déconnecter : Annuler ne supprime rien", async () => {
    server.use(http.get(FCM, () => HttpResponse.json(FCM_ON)));
    let deleted = false;
    server.use(
      http.delete(FCM, () => {
        deleted = true;
        return HttpResponse.json(FCM_OFF);
      }),
    );
    render(<FcmCard />);
    fireEvent.click(await screen.findByRole("button", { name: "Déconnecter" }));
    const dialog = await screen.findByRole("alertdialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Annuler" }));
    await waitFor(() => expect(screen.queryByRole("alertdialog")).not.toBeInTheDocument());
    expect(deleted).toBe(false);
  });

  it("affiche la dernière erreur enregistrée", async () => {
    server.use(
      http.get(FCM, () => HttpResponse.json({ ...FCM_ON, last_error: "Compte refusé (401)." })),
    );
    render(<FcmCard />);
    expect(await screen.findByRole("alert")).toHaveTextContent(
      "Dernière erreur : Compte refusé (401).",
    );
  });
});

describe("SmsCard", () => {
  it("non connecté : fournisseur présélectionné et champs vides", async () => {
    server.use(http.get(SMS, () => HttpResponse.json(SMS_OFF)));
    render(<SmsCard />);
    expect(await screen.findByText("Non connecté")).toBeInTheDocument();
    expect(screen.getByRole("combobox", { name: /Fournisseur/ })).toHaveTextContent("Twilio");
    expect(screen.getByLabelText(/Jeton d'authentification/)).toHaveAttribute("type", "password");
    expect(screen.getByLabelText(/Expéditeur/)).toHaveValue("");
  });

  it("champs vides : 3 erreurs, aucun appel", async () => {
    server.use(http.get(SMS, () => HttpResponse.json(SMS_OFF)));
    let called = false;
    server.use(
      http.patch(SMS, () => {
        called = true;
        return HttpResponse.json(SMS_ON);
      }),
    );
    render(<SmsCard />);
    await screen.findByText("Non connecté");
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findAllByText("Ce champ est obligatoire.")).toHaveLength(3);
    expect(called).toBe(false);
  });

  it("connexion : PATCH complet, toast, jeton masqué en lecture seule", async () => {
    let connected = false;
    let body: unknown = null;
    server.use(
      http.get(SMS, () => HttpResponse.json(connected ? SMS_ON : SMS_OFF)),
      http.patch(SMS, async ({ request }) => {
        body = await request.json();
        connected = true;
        return HttpResponse.json(SMS_ON);
      }),
    );
    render(<SmsCard />);
    fireEvent.change(await screen.findByLabelText(/Expéditeur/), { target: { value: "Ecom" } });
    fireEvent.change(screen.getByLabelText(/Identifiant du compte/), {
      target: { value: "AC123" },
    });
    fireEvent.change(screen.getByLabelText(/Jeton d'authentification/), {
      target: { value: "secret-token" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findByText("Le fournisseur SMS est connecté.")).toBeInTheDocument();
    expect(body).toEqual({
      provider: "twilio",
      account_sid: "AC123",
      auth_token: "secret-token",
      sender: "Ecom",
    });
    expect(await screen.findByDisplayValue("••••••••cret")).toHaveAttribute("readonly");
    expect(screen.queryByDisplayValue("secret-token")).not.toBeInTheDocument();
  });

  it("erreurs 400 mappées sur les champs", async () => {
    server.use(
      http.get(SMS, () => HttpResponse.json(SMS_OFF)),
      http.patch(SMS, () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", { sender: ["Expéditeur non autorisé."] }),
          { status: 400 },
        ),
      ),
    );
    render(<SmsCard />);
    fireEvent.change(await screen.findByLabelText(/Expéditeur/), { target: { value: "X" } });
    fireEvent.change(screen.getByLabelText(/Identifiant du compte/), { target: { value: "AC" } });
    fireEvent.change(screen.getByLabelText(/Jeton d'authentification/), { target: { value: "t" } });
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findByText("Expéditeur non autorisé.")).toBeInTheDocument();
  });

  it("identifiants refusés (422) : toast", async () => {
    server.use(
      http.get(SMS, () => HttpResponse.json(SMS_OFF)),
      http.patch(SMS, () =>
        HttpResponse.json(apiError("INVALID_CREDENTIALS", "Identifiants Twilio refusés."), {
          status: 422,
        }),
      ),
    );
    render(<SmsCard />);
    fireEvent.change(await screen.findByLabelText(/Expéditeur/), { target: { value: "X" } });
    fireEvent.change(screen.getByLabelText(/Identifiant du compte/), { target: { value: "AC" } });
    fireEvent.change(screen.getByLabelText(/Jeton d'authentification/), { target: { value: "t" } });
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findByText("Identifiants Twilio refusés.")).toBeInTheDocument();
  });

  it("connecté : fournisseur, expéditeur et jeton masqué ; Tester / Déconnecter", async () => {
    let connected = true;
    let tested = false;
    server.use(
      http.get(SMS, () => HttpResponse.json(connected ? SMS_ON : SMS_OFF)),
      http.post(`${SMS}/test`, () => {
        tested = true;
        return HttpResponse.json({ ok: true, ...SMS_ON });
      }),
      http.delete(SMS, () => {
        connected = false;
        return HttpResponse.json(SMS_OFF);
      }),
    );
    render(<SmsCard />);
    expect(await screen.findByDisplayValue("Twilio")).toHaveAttribute("readonly");
    expect(screen.getByDisplayValue("Ecom")).toHaveAttribute("readonly");
    expect(screen.getByDisplayValue("••••••••cret")).toHaveAttribute("readonly");

    fireEvent.click(screen.getByRole("button", { name: "Tester la connexion" }));
    expect(await screen.findByText("Connexion à Twilio réussie.")).toBeInTheDocument();
    expect(tested).toBe(true);

    fireEvent.click(screen.getByRole("button", { name: "Déconnecter" }));
    const dialog = await screen.findByRole("alertdialog");
    expect(dialog).toHaveTextContent("Les SMS transactionnels ne seront plus envoyés");
    fireEvent.click(within(dialog).getByRole("button", { name: "Déconnecter" }));
    expect(await screen.findByText("Twilio est déconnecté.")).toBeInTheDocument();
    expect(await screen.findByText("Non connecté")).toBeInTheDocument();
  });

  it("erreur de chargement", async () => {
    server.use(
      http.get(SMS, () => HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })),
    );
    render(<SmsCard />);
    expect(await screen.findByText("Impossible de charger l'intégration.")).toBeInTheDocument();
  });
});
