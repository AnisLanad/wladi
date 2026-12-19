import { act, fireEvent, renderHook, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { PaymentSettingsForm } from "@/features/settings/components/payment-settings-form";
import {
  settingsKeys,
  usePaymentSettings,
  useUpdatePaymentSettings,
} from "@/features/settings/hooks";
import type { PaymentSettings } from "@/features/orders/types";

import { apiError, proxyUrl, server } from "../../msw/server";
import { createTestQueryClient, Providers, renderWithProviders } from "../../utils";

const SETTINGS: PaymentSettings = {
  cod_enabled: true,
  bank_transfer_enabled: true,
  bank_name: "CPA",
  ccp_account: "0012345",
  rib: "00799999",
  account_holder: "SARL Lajouzi",
  receipt_validation_hours: 24,
  updated_at: "2026-09-01T10:00:00Z",
  updated_by: "admin@demo.app",
};

function mockGet(settings: PaymentSettings = SETTINGS) {
  server.use(http.get(proxyUrl("admin/settings/payment"), () => HttpResponse.json(settings)));
}

function renderForm() {
  return renderWithProviders(
    <>
      <PaymentSettingsForm />
      <Toaster />
    </>,
  );
}

describe("PaymentSettingsForm", () => {
  it("skeleton pendant le chargement", () => {
    server.use(http.get(proxyUrl("admin/settings/payment"), () => new Promise(() => {})));
    const { container } = renderForm();
    expect(container.querySelectorAll('[data-slot="skeleton"]').length).toBeGreaterThan(0);
  });

  it("erreur de chargement puis « Réessayer »", async () => {
    let fail = true;
    server.use(
      http.get(proxyUrl("admin/settings/payment"), () =>
        fail
          ? HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })
          : HttpResponse.json(SETTINGS),
      ),
    );
    renderForm();
    expect(
      await screen.findByText("Impossible de charger les paramètres de paiement."),
    ).toBeInTheDocument();
    fail = false;
    fireEvent.click(screen.getByRole("button", { name: "Réessayer" }));
    expect(await screen.findByLabelText(/Délai de validation des reçus/)).toHaveValue("24");
  });

  it("préremplit les toggles, coordonnées et délai ; aperçu client", async () => {
    mockGet();
    renderForm();
    expect(await screen.findByLabelText(/Délai de validation des reçus/)).toHaveValue("24");
    expect(screen.getByRole("switch", { name: "Paiement à la livraison" })).toBeChecked();
    expect(
      screen.getByRole("switch", { name: "Paiement par reçu (virement / CCP)" }),
    ).toBeChecked();
    expect(screen.getByLabelText("Banque")).toHaveValue("CPA");
    expect(screen.getByLabelText("Compte CCP")).toHaveValue("0012345");
    expect(screen.getByLabelText("RIB / numéro de compte")).toHaveValue("00799999");
    expect(screen.getByLabelText("Titulaire")).toHaveValue("SARL Lajouzi");
    expect(screen.getByText("Validation sous 24 h")).toBeInTheDocument();
    expect(screen.getByText(/Dernière mise à jour : .* par admin@demo.app/)).toBeInTheDocument();
  });

  it("« Enregistrer » désactivé tant que rien n'a changé", async () => {
    mockGet();
    renderForm();
    await screen.findByLabelText("Banque");
    expect(screen.getByRole("button", { name: "Enregistrer" })).toBeDisabled();
    fireEvent.change(screen.getByLabelText("Banque"), { target: { value: "BNA" } });
    await waitFor(() => expect(screen.getByRole("button", { name: "Enregistrer" })).toBeEnabled());
  });

  it("l'aperçu suit la saisie", async () => {
    mockGet();
    renderForm();
    fireEvent.change(await screen.findByLabelText("Banque"), { target: { value: "BNA" } });
    fireEvent.change(screen.getByLabelText(/Délai de validation des reçus/), {
      target: { value: "48" },
    });
    expect(await screen.findByText("Validation sous 48 h")).toBeInTheDocument();
    expect(screen.getAllByText("BNA").length).toBeGreaterThan(0);
  });

  it("désactiver les deux moyens : erreur, aucun PATCH", async () => {
    mockGet();
    let patched = 0;
    server.use(
      http.patch(proxyUrl("admin/settings/payment"), () => {
        patched++;
        return HttpResponse.json(SETTINGS);
      }),
    );
    renderForm();
    fireEvent.click(await screen.findByRole("switch", { name: "Paiement à la livraison" }));
    fireEvent.click(screen.getByRole("switch", { name: "Paiement par reçu (virement / CCP)" }));
    expect(await screen.findByText("Modes actifs")).toBeInTheDocument();
    expect(screen.getByText("Aucun moyen de paiement actif.")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));
    expect(
      await screen.findByText("Au moins un moyen de paiement doit rester actif."),
    ).toBeInTheDocument();
    expect(patched).toBe(0);
  });

  it("délai invalide : message d'erreur, aucun PATCH", async () => {
    mockGet();
    let patched = 0;
    server.use(
      http.patch(proxyUrl("admin/settings/payment"), () => {
        patched++;
        return HttpResponse.json(SETTINGS);
      }),
    );
    renderForm();
    fireEvent.change(await screen.findByLabelText(/Délai de validation des reçus/), {
      target: { value: "721" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));
    expect(await screen.findByText("Nombre d'heures entre 1 et 720.")).toBeInTheDocument();
    expect(patched).toBe(0);
  });

  it("enregistrement : PATCH avec des heures numériques, toast, formulaire remis à zéro", async () => {
    mockGet();
    let body: Record<string, unknown> = {};
    server.use(
      http.patch(proxyUrl("admin/settings/payment"), async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json({ ...SETTINGS, ...body, updated_by: "moi@demo.app" });
      }),
    );
    renderForm();
    fireEvent.change(await screen.findByLabelText(/Délai de validation des reçus/), {
      target: { value: "48" },
    });
    fireEvent.click(screen.getByRole("switch", { name: "Paiement à la livraison" }));
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));
    expect(await screen.findByText("Paramètres de paiement enregistrés.")).toBeInTheDocument();
    expect(body.receipt_validation_hours).toBe(48);
    expect(typeof body.receipt_validation_hours).toBe("number");
    expect(body.cod_enabled).toBe(false);
    expect(body.bank_transfer_enabled).toBe(true);
    expect(body.bank_name).toBe("CPA");
    await waitFor(() => expect(screen.getByRole("button", { name: "Enregistrer" })).toBeDisabled());
    expect(screen.getByText(/par moi@demo.app/)).toBeInTheDocument();
  });

  it("erreur 400 de l'API : message mappé sur le champ", async () => {
    mockGet();
    server.use(
      http.patch(proxyUrl("admin/settings/payment"), () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", {
            receipt_validation_hours: [
              "Assurez-vous que cette valeur est inférieure ou égale à 720.",
            ],
          }),
          { status: 400 },
        ),
      ),
    );
    renderForm();
    fireEvent.change(await screen.findByLabelText("Banque"), { target: { value: "BNA" } });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));
    expect(
      await screen.findByText("Assurez-vous que cette valeur est inférieure ou égale à 720."),
    ).toBeInTheDocument();
  });

  it("erreur 422 NO_PAYMENT_METHOD : toast avec le message de l'API", async () => {
    mockGet();
    server.use(
      http.patch(proxyUrl("admin/settings/payment"), () =>
        HttpResponse.json(apiError("NO_PAYMENT_METHOD", "Au moins un moyen doit rester actif."), {
          status: 422,
        }),
      ),
    );
    renderForm();
    fireEvent.change(await screen.findByLabelText("Banque"), { target: { value: "BNA" } });
    fireEvent.click(screen.getByRole("button", { name: "Enregistrer" }));
    expect(await screen.findByText("Au moins un moyen doit rester actif.")).toBeInTheDocument();
  });
});

describe("usePaymentSettings / useUpdatePaymentSettings", () => {
  it("clé de cache", () => {
    expect(settingsKeys.payment()).toEqual(["settings", "payment"]);
  });

  it("charge les paramètres", async () => {
    mockGet();
    const queryClient = createTestQueryClient();
    const { result } = renderHook(() => usePaymentSettings(), {
      wrapper: ({ children }) => <Providers queryClient={queryClient}>{children}</Providers>,
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(result.current.data?.bank_name).toBe("CPA");
  });

  it("la mise à jour remplace le cache par la réponse du serveur", async () => {
    server.use(
      http.patch(proxyUrl("admin/settings/payment"), () =>
        HttpResponse.json({ ...SETTINGS, receipt_validation_hours: 72 }),
      ),
    );
    const queryClient = createTestQueryClient();
    queryClient.setQueryData(settingsKeys.payment(), SETTINGS);
    const { result } = renderHook(() => useUpdatePaymentSettings(), {
      wrapper: ({ children }) => <Providers queryClient={queryClient}>{children}</Providers>,
    });
    await act(async () => {
      await result.current.mutateAsync({
        cod_enabled: true,
        bank_transfer_enabled: true,
        bank_name: "CPA",
        ccp_account: "",
        rib: "",
        account_holder: "",
        receipt_validation_hours: 72,
      });
    });
    expect(
      queryClient.getQueryData<PaymentSettings>(settingsKeys.payment())?.receipt_validation_hours,
    ).toBe(72);
  });
});
