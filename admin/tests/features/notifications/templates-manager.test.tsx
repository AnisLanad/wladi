import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { TemplatesManager } from "@/features/notifications/components/templates-manager";

import { navigationState, routerMock } from "../../setup";
import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { META, template } from "./fixtures";

const LIST = proxyUrl("admin/notification-templates");

const ROWS = [
  template({ id: 1, trigger: "received", message_fr: "Commande {order_id} reçue." }),
  template({ id: 2, trigger: "cancelled", channel: "sms", message_fr: "Annulée : {reason}", is_active: false }),
];

function mockList(rows = ROWS, onRequest?: (url: URL) => void) {
  server.use(
    http.get(LIST, ({ request }) => {
      onRequest?.(new URL(request.url));
      return HttpResponse.json({ data: rows, meta: { ...META, total: rows.length } });
    }),
  );
}

function renderManager() {
  navigationState.pathname = "/notifications/templates";
  return renderWithProviders(
    <>
      <TemplatesManager />
      <Toaster />
    </>,
  );
}

describe("TemplatesManager - liste", () => {
  it("affiche statut, canal, message et état actif", async () => {
    mockList();
    renderManager();
    expect(await screen.findByText("Commande {order_id} reçue.")).toBeInTheDocument();
    expect(screen.getByText("Annulée : {reason}")).toBeInTheDocument();
    const active = screen.getByRole("switch", { name: "Activer le modèle Reçue (Push)" });
    expect(active).toBeChecked();
    expect(screen.getByRole("switch", { name: "Activer le modèle Annulée (SMS)" })).not.toBeChecked();
  });

  it("état vide", async () => {
    mockList([]);
    renderManager();
    expect(await screen.findByText("Aucun modèle.")).toBeInTheDocument();
  });

  it("le filtre canal passe par l'URL et par l'API", async () => {
    mockList();
    renderManager();
    await screen.findByText("Commande {order_id} reçue.");
    fireEvent.click(screen.getByRole("tab", { name: "SMS" }));
    expect(routerMock.replace).toHaveBeenCalledWith("/notifications/templates?channel=sms", {
      scroll: false,
    });
  });

  it("le filtre canal de l'URL est envoyé à l'API", async () => {
    navigationState.searchParams = new URLSearchParams("channel=push");
    let params: URLSearchParams | null = null;
    mockList(ROWS, (url) => (params = url.searchParams));
    renderManager();
    await screen.findByText("Commande {order_id} reçue.");
    expect(params!.get("channel")).toBe("push");
  });
});

describe("TemplatesManager - activation", () => {
  it("le switch envoie PATCH is_active et affiche un toast", async () => {
    mockList();
    let body: unknown = null;
    server.use(
      http.patch(`${LIST}/1`, async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(template({ id: 1, is_active: false }));
      }),
    );
    renderManager();
    fireEvent.click(await screen.findByRole("switch", { name: "Activer le modèle Reçue (Push)" }));
    expect(await screen.findByText("Modèle désactivé.")).toBeInTheDocument();
    expect(body).toEqual({ is_active: false });
  });

  it("échec du PATCH : toast d'erreur", async () => {
    mockList();
    server.use(
      http.patch(`${LIST}/2`, () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Impossible pour le moment."), { status: 500 }),
      ),
    );
    renderManager();
    fireEvent.click(await screen.findByRole("switch", { name: "Activer le modèle Annulée (SMS)" }));
    expect(await screen.findByText("Impossible pour le moment.")).toBeInTheDocument();
  });
});

describe("TemplatesManager - édition", () => {
  async function openEdit(name = "Modifier le modèle Reçue (Push)") {
    fireEvent.click(await screen.findByRole("button", { name }));
    return screen.findByRole("dialog");
  }

  it("préremplit le dialogue et affiche l'aperçu avec exemples", async () => {
    mockList();
    renderManager();
    const dialog = await openEdit();
    expect(within(dialog).getByLabelText(/Message \(FR\)/)).toHaveValue("Commande {order_id} reçue.");
    expect(within(dialog).getByText("Commande CMD-2026-001856 reçue.")).toBeInTheDocument();
    // le sélecteur d'événement / canal n'existe qu'en création
    expect(within(dialog).queryByLabelText(/Événement/)).not.toBeInTheDocument();
  });

  it("insère une variable dans le message", async () => {
    mockList();
    renderManager();
    const dialog = await openEdit();
    const message = within(dialog).getByLabelText(/Message \(FR\)/);
    fireEvent.change(message, { target: { value: "Bonjour" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "{client_name}" }));
    expect(message).toHaveValue("Bonjour {client_name}");
    expect(within(dialog).getByText("Bonjour Amira")).toBeInTheDocument();
  });

  it("variable inconnue : erreur, aucun appel", async () => {
    mockList();
    let called = false;
    server.use(
      http.patch(`${LIST}/1`, () => {
        called = true;
        return HttpResponse.json(template());
      }),
    );
    renderManager();
    const dialog = await openEdit();
    fireEvent.change(within(dialog).getByLabelText(/Message \(FR\)/), {
      target: { value: "Salut {nope}" },
    });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));
    await waitFor(() =>
      expect(within(dialog).getByLabelText(/Message \(FR\)/)).toHaveAttribute("aria-invalid", "true"),
    );
    expect(called).toBe(false);
  });

  it("message FR vide : erreur obligatoire", async () => {
    mockList();
    renderManager();
    const dialog = await openEdit();
    fireEvent.change(within(dialog).getByLabelText(/Message \(FR\)/), { target: { value: "" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));
    expect(await within(dialog).findByText("Ce champ est obligatoire.")).toBeInTheDocument();
  });

  it("enregistre : PATCH sans trigger ni canal, toast, dialogue fermé", async () => {
    mockList();
    let body: Record<string, unknown> | null = null;
    server.use(
      http.patch(`${LIST}/1`, async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(template({ id: 1 }));
      }),
    );
    renderManager();
    const dialog = await openEdit();
    fireEvent.change(within(dialog).getByLabelText(/Message \(FR\)/), {
      target: { value: "Nouveau texte {order_id}" },
    });
    fireEvent.change(within(dialog).getByLabelText(/Message \(EN\)/), {
      target: { value: "New text" },
    });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));
    expect(await screen.findByText("Modèle enregistré.")).toBeInTheDocument();
    expect(body).toMatchObject({ message_fr: "Nouveau texte {order_id}", message_en: "New text" });
    expect(body).not.toHaveProperty("trigger");
    expect(body).not.toHaveProperty("channel");
    await waitFor(() => expect(screen.queryByRole("dialog")).not.toBeInTheDocument());
  });

  it("erreurs 400 de l'API mappées sur les champs", async () => {
    mockList();
    server.use(
      http.patch(`${LIST}/1`, () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide.", { message_fr: ["Message refusé par l'API."] }),
          { status: 400 },
        ),
      ),
    );
    renderManager();
    const dialog = await openEdit();
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));
    expect(await within(dialog).findByText("Message refusé par l'API.")).toBeInTheDocument();
  });

  it("supprimer : confirmation puis DELETE", async () => {
    mockList();
    let deleted = false;
    server.use(
      http.delete(`${LIST}/1`, () => {
        deleted = true;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    renderManager();
    const dialog = await openEdit();
    fireEvent.click(within(dialog).getByRole("button", { name: "Supprimer" }));
    const confirm = await screen.findByRole("alertdialog");
    expect(deleted).toBe(false);
    expect(confirm).toHaveTextContent("Supprimer ce modèle ?");
    fireEvent.click(within(confirm).getByRole("button", { name: "Supprimer" }));
    expect(await screen.findByText("Modèle supprimé.")).toBeInTheDocument();
    expect(deleted).toBe(true);
  });

  it("refuser la suppression ne supprime pas", async () => {
    mockList();
    let deleted = false;
    server.use(
      http.delete(`${LIST}/1`, () => {
        deleted = true;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    renderManager();
    const dialog = await openEdit();
    fireEvent.click(within(dialog).getByRole("button", { name: "Supprimer" }));
    const confirm = await screen.findByRole("alertdialog");
    fireEvent.click(within(confirm).getByRole("button", { name: "Annuler" }));
    await waitFor(() => expect(screen.queryByRole("alertdialog")).not.toBeInTheDocument());
    expect(deleted).toBe(false);
  });
});

describe("TemplatesManager - création", () => {
  it("crée un modèle avec événement et canal choisis", async () => {
    mockList();
    let body: Record<string, unknown> | null = null;
    server.use(
      http.post(LIST, async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(template({ id: 9 }), { status: 201 });
      }),
    );
    renderManager();
    fireEvent.click(await screen.findByRole("button", { name: /Nouveau modèle/ }));
    const dialog = await screen.findByRole("dialog");
    expect(within(dialog).getByLabelText(/Événement/)).toBeInTheDocument();
    fireEvent.change(within(dialog).getByLabelText(/Message \(FR\)/), {
      target: { value: "Reçue {order_id}" },
    });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));
    expect(await screen.findByText("Modèle enregistré.")).toBeInTheDocument();
    expect(body).toMatchObject({
      trigger: "received",
      channel: "push",
      message_fr: "Reçue {order_id}",
      is_active: true,
    });
  });

  it("409 TEMPLATE_EXISTS : toast, dialogue conservé", async () => {
    mockList();
    server.use(
      http.post(LIST, () =>
        HttpResponse.json(
          apiError("TEMPLATE_EXISTS", "Un modèle existe déjà pour cet événement et ce canal."),
          { status: 409 },
        ),
      ),
    );
    renderManager();
    fireEvent.click(await screen.findByRole("button", { name: /Nouveau modèle/ }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText(/Message \(FR\)/), { target: { value: "x" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));
    expect(
      await screen.findByText("Un modèle existe déjà pour cet événement et ce canal."),
    ).toBeInTheDocument();
    expect(screen.getByRole("dialog")).toBeInTheDocument();
  });
});
