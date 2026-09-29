import { act, fireEvent, renderHook, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { WorkflowSettingsForm } from "@/features/settings/components/workflow-settings-form";
import {
  settingsKeys,
  useUpdateWorkflowSettings,
  useWorkflowSettings,
} from "@/features/settings/hooks";
import type { WorkflowSettings } from "@/features/settings/types";

import { apiError, proxyUrl, server } from "../../msw/server";
import { createTestQueryClient, Providers, renderWithProviders } from "../../utils";

const SETTINGS: WorkflowSettings = {
  auto_confirmation: false,
  callback_delay_minutes: 30,
  max_attempts_before_cancellation: 3,
  confirmation_deadline_hours: 24,
  auto_cancel_hours_without_restock: 48,
  critical_stock_threshold: 5,
  auto_unpublish_out_of_stock: false,
  updated_at: "2026-09-01T10:00:00Z",
  updated_by: "admin@lajouzi.dz",
};

function mockGet(settings: WorkflowSettings = SETTINGS) {
  server.use(http.get(proxyUrl("admin/settings/workflow"), () => HttpResponse.json(settings)));
}

function renderForm() {
  return renderWithProviders(
    <>
      <WorkflowSettingsForm />
      <Toaster />
    </>,
  );
}

const save = () => screen.getByRole("button", { name: "Enregistrer" });

describe("WorkflowSettingsForm", () => {
  it("skeleton pendant le chargement", () => {
    server.use(http.get(proxyUrl("admin/settings/workflow"), () => new Promise(() => {})));
    const { container } = renderForm();
    expect(container.querySelectorAll('[data-slot="skeleton"]').length).toBeGreaterThan(0);
  });

  it("erreur de chargement puis « Réessayer »", async () => {
    let fail = true;
    server.use(
      http.get(proxyUrl("admin/settings/workflow"), () =>
        fail
          ? HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })
          : HttpResponse.json(SETTINGS),
      ),
    );
    renderForm();
    expect(
      await screen.findByText("Impossible de charger les paramètres du workflow."),
    ).toBeInTheDocument();
    fail = false;
    fireEvent.click(screen.getByRole("button", { name: "Réessayer" }));
    expect(await screen.findByLabelText(/Délai avant rappel/)).toHaveValue("30");
  });

  it("préremplit champs et interrupteurs ; résumé et dernière mise à jour", async () => {
    mockGet();
    renderForm();
    expect(await screen.findByLabelText(/Délai avant rappel/)).toHaveValue("30");
    expect(screen.getByLabelText(/Tentatives max avant annulation/)).toHaveValue("3");
    expect(screen.getByLabelText(/Délai de confirmation/)).toHaveValue("24");
    expect(screen.getByLabelText(/Seuil d'alerte de stock/)).toHaveValue("5");
    expect(screen.getByLabelText(/Annulation auto si stock non réapprovisionné/)).toHaveValue("48");
    expect(screen.getByRole("switch", { name: "Confirmation automatique" })).not.toBeChecked();
    expect(
      screen.getByRole("switch", { name: "Dépublication automatique en cas de rupture totale" }),
    ).not.toBeChecked();
    expect(screen.getByText("Chaque commande est confirmée par téléphone.")).toBeInTheDocument();
    expect(
      screen.getByText("Annulation après 3 appel(s) sans réponse, rappel toutes les 30 min."),
    ).toBeInTheDocument();
    expect(screen.getByText("Les produits en rupture restent publiés.")).toBeInTheDocument();
    expect(screen.getByText(/Dernière mise à jour : .* par admin@lajouzi.dz/)).toBeInTheDocument();
  });

  it("dernière mise à jour sans auteur", async () => {
    mockGet({ ...SETTINGS, updated_by: null });
    renderForm();
    expect(await screen.findByText(/^Dernière mise à jour : /)).not.toHaveTextContent("par ");
  });

  it("« Enregistrer » désactivé tant que rien n'a changé", async () => {
    mockGet();
    renderForm();
    await screen.findByLabelText(/Délai avant rappel/);
    expect(save()).toBeDisabled();
    fireEvent.change(screen.getByLabelText(/Délai avant rappel/), { target: { value: "45" } });
    await waitFor(() => expect(save()).toBeEnabled());
  });

  it("le résumé suit la saisie et les interrupteurs", async () => {
    mockGet();
    renderForm();
    fireEvent.change(await screen.findByLabelText(/Tentatives max avant annulation/), {
      target: { value: "5" },
    });
    fireEvent.change(screen.getByLabelText(/Délai avant rappel/), { target: { value: "15" } });
    fireEvent.click(screen.getByRole("switch", { name: "Confirmation automatique" }));
    fireEvent.click(
      screen.getByRole("switch", { name: "Dépublication automatique en cas de rupture totale" }),
    );
    expect(
      await screen.findByText("Confirmation automatique active : aucune commande n'est appelée."),
    ).toBeInTheDocument();
    expect(
      screen.getByText("Annulation après 5 appel(s) sans réponse, rappel toutes les 15 min."),
    ).toBeInTheDocument();
    expect(screen.getByText("Les produits en rupture totale sont dépubliés.")).toBeInTheDocument();
  });

  it.each([
    [/Délai avant rappel/, "0", "Nombre de minutes entre 1 et 1440."],
    [/Délai avant rappel/, "1441", "Nombre de minutes entre 1 et 1440."],
    [/Tentatives max avant annulation/, "21", "Nombre entier entre 1 et 20."],
    [/Délai de confirmation/, "721", "Nombre d'heures entre 1 et 720."],
    [/Seuil d'alerte de stock/, "-3", "Nombre entier positif attendu."],
    [
      /Annulation auto si stock non réapprovisionné/,
      "800",
      "Nombre d'heures entre 0 et 720 (0 = désactivé).",
    ],
  ])("valeur invalide %s = %s : erreur, aucun PATCH", async (label, value, message) => {
    mockGet();
    let patched = 0;
    server.use(
      http.patch(proxyUrl("admin/settings/workflow"), () => {
        patched++;
        return HttpResponse.json(SETTINGS);
      }),
    );
    renderForm();
    fireEvent.change(await screen.findByLabelText(label), { target: { value } });
    fireEvent.click(save());
    expect(await screen.findByText(message)).toBeInTheDocument();
    expect(patched).toBe(0);
  });

  it("accepte 0 pour l'annulation auto et le seuil", async () => {
    mockGet();
    let body: Record<string, unknown> = {};
    server.use(
      http.patch(proxyUrl("admin/settings/workflow"), async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json({ ...SETTINGS, ...body });
      }),
    );
    renderForm();
    fireEvent.change(await screen.findByLabelText(/Annulation auto si stock non réapprovisionné/), {
      target: { value: "0" },
    });
    fireEvent.change(screen.getByLabelText(/Seuil d'alerte de stock/), { target: { value: "0" } });
    fireEvent.click(save());
    expect(await screen.findByText("Paramètres du workflow enregistrés.")).toBeInTheDocument();
    expect(body.auto_cancel_hours_without_restock).toBe(0);
    expect(body.critical_stock_threshold).toBe(0);
  });

  it("enregistrement : PATCH avec des nombres, toast, formulaire remis à zéro", async () => {
    mockGet();
    let body: Record<string, unknown> = {};
    server.use(
      http.patch(proxyUrl("admin/settings/workflow"), async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json({ ...SETTINGS, ...body, updated_by: "moi@lajouzi.dz" });
      }),
    );
    renderForm();
    fireEvent.change(await screen.findByLabelText(/Délai avant rappel/), {
      target: { value: "45" },
    });
    fireEvent.click(screen.getByRole("switch", { name: "Confirmation automatique" }));
    fireEvent.click(save());
    expect(await screen.findByText("Paramètres du workflow enregistrés.")).toBeInTheDocument();
    expect(body).toEqual({
      auto_confirmation: true,
      callback_delay_minutes: 45,
      max_attempts_before_cancellation: 3,
      confirmation_deadline_hours: 24,
      critical_stock_threshold: 5,
      auto_cancel_hours_without_restock: 48,
      auto_unpublish_out_of_stock: false,
    });
    await waitFor(() => expect(save()).toBeDisabled());
    expect(screen.getByText(/par moi@lajouzi.dz/)).toBeInTheDocument();
  });

  it("erreur 400 de l'API : message mappé sur le champ", async () => {
    mockGet();
    server.use(
      http.patch(proxyUrl("admin/settings/workflow"), () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", {
            callback_delay_minutes: [
              "Assurez-vous que cette valeur est inférieure ou égale à 1440.",
            ],
          }),
          { status: 400 },
        ),
      ),
    );
    renderForm();
    fireEvent.change(await screen.findByLabelText(/Délai avant rappel/), {
      target: { value: "60" },
    });
    fireEvent.click(save());
    expect(
      await screen.findByText("Assurez-vous que cette valeur est inférieure ou égale à 1440."),
    ).toBeInTheDocument();
  });

  it("erreur serveur : toast avec le message de l'API", async () => {
    mockGet();
    server.use(
      http.patch(proxyUrl("admin/settings/workflow"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Panne serveur."), { status: 500 }),
      ),
    );
    renderForm();
    fireEvent.change(await screen.findByLabelText(/Délai avant rappel/), {
      target: { value: "60" },
    });
    fireEvent.click(save());
    expect(await screen.findByText("Panne serveur.")).toBeInTheDocument();
  });
});

describe("hooks workflow", () => {
  it("clé de cache", () => {
    expect(settingsKeys.workflow()).toEqual(["settings", "workflow"]);
  });

  it("useWorkflowSettings charge GET admin/settings/workflow", async () => {
    mockGet();
    const queryClient = createTestQueryClient();
    const { result } = renderHook(() => useWorkflowSettings(), {
      wrapper: ({ children }) => <Providers queryClient={queryClient}>{children}</Providers>,
    });
    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(result.current.data?.critical_stock_threshold).toBe(5);
  });

  it("useUpdateWorkflowSettings met la réponse en cache", async () => {
    server.use(
      http.patch(proxyUrl("admin/settings/workflow"), async ({ request }) => {
        const body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json({ ...SETTINGS, ...body });
      }),
    );
    const queryClient = createTestQueryClient();
    const { result } = renderHook(() => useUpdateWorkflowSettings(), {
      wrapper: ({ children }) => <Providers queryClient={queryClient}>{children}</Providers>,
    });
    await act(async () => {
      await result.current.mutateAsync({
        auto_confirmation: true,
        callback_delay_minutes: 10,
        max_attempts_before_cancellation: 3,
        confirmation_deadline_hours: 24,
        critical_stock_threshold: 5,
        auto_cancel_hours_without_restock: 48,
        auto_unpublish_out_of_stock: false,
      });
    });
    expect(queryClient.getQueryData(settingsKeys.workflow())).toMatchObject({
      auto_confirmation: true,
      callback_delay_minutes: 10,
    });
  });
});
