import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { IntegrationsSettings } from "@/features/settings/components/integrations-settings";
import { SmtpCard } from "@/features/settings/components/messaging-integrations";
import { smtpCredentialsSchema } from "@/features/settings/schemas";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";

const SMTP = proxyUrl("admin/settings/integrations/smtp");

const OFF = {
  provider: "smtp",
  name: "Email (SMTP)",
  is_connected: false,
  connected_at: null,
  connected_by: null,
  last_checked_at: null,
  last_error: "",
  credentials: {
    host: "",
    port: "",
    encryption: "",
    username: "",
    password: "",
    from_email: "",
    from_name: "",
  },
};
const ON = {
  ...OFF,
  is_connected: true,
  connected_at: "2026-09-01T10:00:00Z",
  connected_by: "admin@demo.app",
  credentials: {
    host: "smtp-relay.brevo.com",
    port: 587,
    encryption: "tls",
    username: "shop-user",
    password: "••••••••cret",
    from_email: "no-reply@shop.dz",
    from_name: "Boutique",
  },
};

function render(ui: React.ReactNode) {
  return renderWithProviders(
    <>
      {ui}
      <Toaster />
    </>,
  );
}

function fillRequired() {
  fireEvent.change(screen.getByLabelText(/Serveur SMTP/), {
    target: { value: "smtp-relay.brevo.com" },
  });
  fireEvent.change(screen.getByLabelText(/Adresse d'expédition/), {
    target: { value: "no-reply@shop.dz" },
  });
}

describe("smtpCredentialsSchema", () => {
  const valid = {
    host: "smtp.x.dz",
    port: "587",
    encryption: "tls",
    username: "",
    password: "",
    from_email: "a@b.dz",
    from_name: "",
  };
  const first = (values: unknown) => {
    const r = smtpCredentialsSchema.safeParse(values);
    const out: Record<string, string> = {};
    if (!r.success) for (const i of r.error.issues) out[i.path.join(".")] ??= i.message;
    return out;
  };

  it("valide et convertit le port en nombre", () => {
    const r = smtpCredentialsSchema.safeParse(valid);
    expect(r.success).toBe(true);
    if (r.success) expect(r.data.port).toBe(587);
  });

  it("port : bornes 1 et 65535", () => {
    expect(smtpCredentialsSchema.safeParse({ ...valid, port: "1" }).success).toBe(true);
    expect(smtpCredentialsSchema.safeParse({ ...valid, port: "65535" }).success).toBe(true);
    for (const port of ["0", "65536", "abc", "", "12.5", "-1", "123456"]) {
      expect(first({ ...valid, port }).port).toBe("integer");
    }
  });

  it("serveur et expéditeur requis, email valide", () => {
    expect(first({ ...valid, host: "  " }).host).toBe("required");
    expect(first({ ...valid, from_email: "" }).from_email).toBe("required");
    expect(first({ ...valid, from_email: "pas-un-email" }).from_email).toBe("email");
  });

  it("chiffrement : enum", () => {
    expect(smtpCredentialsSchema.safeParse({ ...valid, encryption: "ssl" }).success).toBe(true);
    expect(smtpCredentialsSchema.safeParse({ ...valid, encryption: "none" }).success).toBe(true);
    expect(smtpCredentialsSchema.safeParse({ ...valid, encryption: "x" }).success).toBe(false);
  });

  it("mot de passe requis si identifiant rempli", () => {
    expect(first({ ...valid, username: "u", password: "" }).password).toBe("required");
    expect(
      smtpCredentialsSchema.safeParse({ ...valid, username: "u", password: "p" }).success,
    ).toBe(true);
    expect(smtpCredentialsSchema.safeParse({ ...valid, username: "", password: "" }).success).toBe(
      true,
    );
  });

  it("longueurs maximales", () => {
    expect(first({ ...valid, host: "x".repeat(256) }).host).toBe("tooLong");
    expect(first({ ...valid, from_name: "x".repeat(101) }).from_name).toBe("tooLong");
    expect(first({ ...valid, password: "x".repeat(501) }).password).toBe("tooLong");
  });
});

describe("SmtpCard - non connecté", () => {
  it("formulaire : port 587 et STARTTLS par défaut", async () => {
    server.use(http.get(SMTP, () => HttpResponse.json(OFF)));
    render(<SmtpCard />);
    expect(await screen.findByText("Non connecté")).toBeInTheDocument();
    expect(screen.getByLabelText(/^Port/)).toHaveValue("587");
    expect(screen.getByRole("combobox", { name: /Chiffrement/ })).toHaveTextContent("STARTTLS");
    expect(screen.getByLabelText(/Mot de passe/)).toHaveAttribute("type", "password");
  });

  it("skeleton puis erreur de chargement", async () => {
    server.use(http.get(SMTP, () => new Promise(() => {})));
    const { container } = render(<SmtpCard />);
    expect(container.querySelectorAll('[data-slot="skeleton"]').length).toBeGreaterThan(0);
  });

  it("erreur de chargement avec Réessayer", async () => {
    server.use(
      http.get(SMTP, () => HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })),
    );
    render(<SmtpCard />);
    expect(await screen.findByText("Impossible de charger l'intégration.")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Réessayer" })).toBeInTheDocument();
  });

  it("champs requis vides : erreurs, aucun appel", async () => {
    server.use(http.get(SMTP, () => HttpResponse.json(OFF)));
    let called = false;
    server.use(
      http.patch(SMTP, () => {
        called = true;
        return HttpResponse.json(ON);
      }),
    );
    render(<SmtpCard />);
    await screen.findByText("Non connecté");
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findAllByText("Ce champ est obligatoire.")).toHaveLength(2);
    expect(called).toBe(false);
  });

  it("identifiant sans mot de passe : erreur sur le mot de passe", async () => {
    server.use(http.get(SMTP, () => HttpResponse.json(OFF)));
    let called = false;
    server.use(
      http.patch(SMTP, () => {
        called = true;
        return HttpResponse.json(ON);
      }),
    );
    render(<SmtpCard />);
    await screen.findByText("Non connecté");
    fillRequired();
    fireEvent.change(screen.getByLabelText(/^Identifiant/), { target: { value: "user" } });
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findByText("Ce champ est obligatoire.")).toBeInTheDocument();
    expect(called).toBe(false);
  });

  it("email d'expédition invalide : aucun appel", async () => {
    server.use(http.get(SMTP, () => HttpResponse.json(OFF)));
    let called = false;
    server.use(
      http.patch(SMTP, () => {
        called = true;
        return HttpResponse.json(ON);
      }),
    );
    render(<SmtpCard />);
    await screen.findByText("Non connecté");
    fillRequired();
    fireEvent.change(screen.getByLabelText(/Adresse d'expédition/), { target: { value: "nope" } });
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    await waitFor(() =>
      expect(screen.getByLabelText(/Adresse d'expédition/)).toHaveAttribute("aria-invalid", "true"),
    );
    expect(called).toBe(false);
  });

  it("connexion : PATCH avec port numérique, toast, bascule connecté", async () => {
    let connected = false;
    let payload: unknown = null;
    server.use(
      http.get(SMTP, () => HttpResponse.json(connected ? ON : OFF)),
      http.patch(SMTP, async ({ request }) => {
        payload = await request.json();
        connected = true;
        return HttpResponse.json(ON);
      }),
    );
    render(<SmtpCard />);
    await screen.findByText("Non connecté");
    fillRequired();
    fireEvent.change(screen.getByLabelText(/^Identifiant/), { target: { value: "shop-user" } });
    fireEvent.change(screen.getByLabelText(/Mot de passe/), { target: { value: "secret" } });
    fireEvent.change(screen.getByLabelText(/Nom d'expéditeur/), { target: { value: "Boutique" } });
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findByText("Le serveur email est connecté.")).toBeInTheDocument();
    expect(payload).toEqual({
      host: "smtp-relay.brevo.com",
      port: 587,
      encryption: "tls",
      username: "shop-user",
      password: "secret",
      from_email: "no-reply@shop.dz",
      from_name: "Boutique",
    });
    expect(await screen.findByDisplayValue("smtp-relay.brevo.com:587")).toHaveAttribute("readonly");
    expect(screen.queryByDisplayValue("secret")).not.toBeInTheDocument();
  });

  it("erreurs 400 VALIDATION_ERROR mappées sur les champs", async () => {
    server.use(
      http.get(SMTP, () => HttpResponse.json(OFF)),
      http.patch(SMTP, () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", {
            from_email: ["Adresse refusée par le serveur."],
          }),
          { status: 400 },
        ),
      ),
    );
    render(<SmtpCard />);
    await screen.findByText("Non connecté");
    fillRequired();
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findByText("Adresse refusée par le serveur.")).toBeInTheDocument();
  });

  it("identifiants refusés (422) : toast, reste non connecté", async () => {
    server.use(
      http.get(SMTP, () => HttpResponse.json(OFF)),
      http.patch(SMTP, () =>
        HttpResponse.json(
          apiError("INVALID_CREDENTIALS", "Identifiant ou mot de passe SMTP refusé."),
          {
            status: 422,
          },
        ),
      ),
    );
    render(<SmtpCard />);
    await screen.findByText("Non connecté");
    fillRequired();
    fireEvent.click(screen.getByRole("button", { name: "Connecter" }));
    expect(await screen.findByText("Identifiant ou mot de passe SMTP refusé.")).toBeInTheDocument();
    expect(screen.getByText("Non connecté")).toBeInTheDocument();
  });
});

describe("SmtpCard - connecté", () => {
  it("affiche serveur:port, identifiant et expéditeur ; mot de passe jamais affiché", async () => {
    server.use(http.get(SMTP, () => HttpResponse.json(ON)));
    render(<SmtpCard />);
    expect(await screen.findByText("Connecté")).toBeInTheDocument();
    expect(screen.getByDisplayValue("smtp-relay.brevo.com:587")).toHaveAttribute("readonly");
    expect(screen.getByDisplayValue("shop-user")).toHaveAttribute("readonly");
    expect(screen.getByDisplayValue("Boutique <no-reply@shop.dz>")).toHaveAttribute("readonly");
    expect(screen.queryByDisplayValue("••••••••cret")).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Connecter" })).not.toBeInTheDocument();
  });

  it("expéditeur sans nom : adresse seule", async () => {
    server.use(
      http.get(SMTP, () =>
        HttpResponse.json({ ...ON, credentials: { ...ON.credentials, from_name: "" } }),
      ),
    );
    render(<SmtpCard />);
    expect(await screen.findByDisplayValue("no-reply@shop.dz")).toBeInTheDocument();
  });

  it("Tester : POST /test puis toast testSent", async () => {
    server.use(http.get(SMTP, () => HttpResponse.json(ON)));
    let called = false;
    server.use(
      http.post(`${SMTP}/test`, () => {
        called = true;
        return HttpResponse.json({ ok: true, sent_to: "admin@demo.app", ...ON });
      }),
    );
    render(<SmtpCard />);
    fireEvent.click(await screen.findByRole("button", { name: "Tester la connexion" }));
    expect(
      await screen.findByText("Connexion réussie : un email de test vous a été envoyé."),
    ).toBeInTheDocument();
    expect(called).toBe(true);
  });

  it("Tester : échec 422 en toast", async () => {
    server.use(
      http.get(SMTP, () => HttpResponse.json(ON)),
      http.post(`${SMTP}/test`, () =>
        HttpResponse.json(apiError("SMTP_ERROR", "Connexion SMTP réussie mais l'envoi a échoué."), {
          status: 422,
        }),
      ),
    );
    render(<SmtpCard />);
    fireEvent.click(await screen.findByRole("button", { name: "Tester la connexion" }));
    expect(
      await screen.findByText("Connexion SMTP réussie mais l'envoi a échoué."),
    ).toBeInTheDocument();
  });

  it("Déconnecter : confirmation puis DELETE", async () => {
    let connected = true;
    let deleted = false;
    server.use(
      http.get(SMTP, () => HttpResponse.json(connected ? ON : OFF)),
      http.delete(SMTP, () => {
        deleted = true;
        connected = false;
        return HttpResponse.json(OFF);
      }),
    );
    render(<SmtpCard />);
    fireEvent.click(await screen.findByRole("button", { name: "Déconnecter" }));
    const dialog = await screen.findByRole("alertdialog");
    expect(dialog).toHaveTextContent("Les emails (codes de vérification, commandes)");
    expect(deleted).toBe(false);
    fireEvent.click(within(dialog).getByRole("button", { name: "Déconnecter" }));
    expect(await screen.findByText("Email (SMTP) est déconnecté.")).toBeInTheDocument();
    expect(deleted).toBe(true);
    expect(await screen.findByText("Non connecté")).toBeInTheDocument();
  });

  it("Déconnecter : Annuler ne supprime rien", async () => {
    server.use(http.get(SMTP, () => HttpResponse.json(ON)));
    let deleted = false;
    server.use(
      http.delete(SMTP, () => {
        deleted = true;
        return HttpResponse.json(OFF);
      }),
    );
    render(<SmtpCard />);
    fireEvent.click(await screen.findByRole("button", { name: "Déconnecter" }));
    const dialog = await screen.findByRole("alertdialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Annuler" }));
    await waitFor(() => expect(screen.queryByRole("alertdialog")).not.toBeInTheDocument());
    expect(deleted).toBe(false);
  });
});

describe("IntegrationsSettings - ordre des cartes", () => {
  it("Firebase, puis Email (SMTP), puis SMS", async () => {
    server.use(
      http.get(SMTP, () => HttpResponse.json(OFF)),
      http.get(proxyUrl("admin/settings/integrations/fcm"), () =>
        HttpResponse.json({
          ...OFF,
          provider: "fcm",
          name: "Firebase Cloud Messaging",
          project_id: "",
          client_email: "",
          devices_count: 0,
        }),
      ),
      http.get(proxyUrl("admin/settings/integrations/sms"), () =>
        HttpResponse.json({
          ...OFF,
          provider: "sms",
          name: "",
          sms_provider: "",
          credentials: {},
          providers: [],
        }),
      ),
    );
    const { container } = render(<IntegrationsSettings />);
    await screen.findByText("Serveur SMTP");
    const text = container.textContent ?? "";
    const fcm = text.indexOf("Firebase Cloud Messaging");
    const smtpPos = text.indexOf("Email (SMTP)");
    const sms = text.indexOf("Fournisseur SMS (optionnel)");
    expect(fcm).toBeGreaterThanOrEqual(0);
    expect(smtpPos).toBeGreaterThan(fcm);
    expect(sms).toBeGreaterThan(smtpPos);
  });
});
