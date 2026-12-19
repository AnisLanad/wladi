import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { SupportList } from "@/features/help/components/support-list";

import { navigationState, routerMock } from "../../setup";
import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { paged, ticket } from "./fixtures";

const COUNTS = { open: 3, resolved: 8 };

function render() {
  navigationState.pathname = "/help/support";
  return renderWithProviders(
    <>
      <SupportList />
      <Toaster />
    </>,
  );
}

function listSupport(rows: ReturnType<typeof ticket>[], onRequest?: (url: URL) => void) {
  // Ouvrir une fiche via ?ticket= déclenche le GET détail tant que la liste n'est pas chargée.
  server.use(
    http.get(proxyUrl("admin/support/:id"), ({ params }) => {
      const row = rows.find((r) => String(r.id) === params.id);
      return row
        ? HttpResponse.json(row)
        : HttpResponse.json(apiError("NOT_FOUND", "Introuvable"), { status: 404 });
    }),
  );
  server.use(
    http.get(proxyUrl("admin/support"), ({ request }) => {
      onRequest?.(new URL(request.url));
      return HttpResponse.json(paged(rows, { counts: COUNTS }));
    }),
  );
}

describe("SupportList", () => {
  it("affiche les onglets avec les compteurs de meta.counts", async () => {
    listSupport([ticket()]);
    render();

    expect(await screen.findByRole("tab", { name: "À traiter-(3)" })).toHaveAttribute(
      "aria-selected",
      "true",
    );
    expect(screen.getByRole("tab", { name: "Traités-(8)" })).toBeInTheDocument();
    expect(screen.getByRole("tab", { name: "Tous-(11)" })).toBeInTheDocument();
  });

  it("onglet par défaut : filtre status=open envoyé à l'API", async () => {
    let params: URLSearchParams | null = null;
    listSupport([ticket()], (url) => (params = url.searchParams));
    render();
    await screen.findByText("Sara Ali");
    expect(params!.get("status")).toBe("open");
    expect(params!.get("sort")).toBe("-created_at");
  });

  it("?status=resolved envoie status=resolved ; ?status=all n'envoie pas de filtre", async () => {
    let params: URLSearchParams | null = null;
    listSupport([ticket({ status: "resolved" })], (url) => (params = url.searchParams));
    navigationState.searchParams = new URLSearchParams("status=resolved");
    const first = render();
    await screen.findByText("Sara Ali");
    expect(params!.get("status")).toBe("resolved");
    first.unmount();

    params = null;
    navigationState.searchParams = new URLSearchParams("status=all");
    render();
    await screen.findByText("Sara Ali");
    expect(params!.has("status")).toBe(false);
  });

  it("changer d'onglet met à jour l'URL (status) ; retour à « À traiter » retire le filtre", async () => {
    listSupport([ticket()]);
    render();
    fireEvent.click(await screen.findByRole("tab", { name: "Traités-(8)" }));
    await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
    expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("status=resolved");

    fireEvent.click(screen.getByRole("tab", { name: "À traiter-(3)" }));
    await waitFor(() => {
      const last = routerMock.replace.mock.calls.at(-1)?.[0] as string;
      expect(last).not.toContain("status=");
    });
  });

  it("liste : client, sujet traduit, n° de commande, message, statut", async () => {
    listSupport([
      ticket({ id: 1, order_number: "LJ-0042", subject: "delivery" }),
      ticket({ id: 2, name: "Bob", email: "bob@example.com", order_number: "", subject: "other" }),
    ]);
    render();

    expect(await screen.findByText("Sara Ali")).toBeInTheDocument();
    expect(screen.getByText("sara@example.com")).toBeInTheDocument();
    expect(screen.getByText("Livraison")).toBeInTheDocument();
    expect(screen.getByText("LJ-0042")).toBeInTheDocument();
    expect(screen.getAllByText("Ma commande est en retard")).toHaveLength(2);
    expect(screen.getAllByText("À traiter").length).toBeGreaterThan(0);
  });

  it("liste vide (onglet ouvert) : message dédié", async () => {
    listSupport([]);
    render();
    expect(await screen.findByText(/Aucun message en attente/)).toBeInTheDocument();
  });

  it("« Voir » place ?ticket=<id> dans l'URL", async () => {
    listSupport([ticket({ id: 5 })]);
    render();
    fireEvent.click(await screen.findByRole("button", { name: "Voir" }));
    expect(routerMock.replace).toHaveBeenCalledWith("/help/support?ticket=5", { scroll: false });
  });

  it("?ticket=<id> ouvre la fiche : message, note, liens mailto / tel", async () => {
    listSupport([ticket({ id: 5, message: "Détail du message", admin_note: "Note existante" })]);
    navigationState.searchParams = new URLSearchParams("ticket=5");
    render();

    const dialog = await screen.findByRole("dialog");
    expect(await within(dialog).findByText("Commande · Sara Ali")).toBeInTheDocument();
    expect(within(dialog).getByText("Détail du message")).toBeInTheDocument();
    expect(within(dialog).getByLabelText("Note interne")).toHaveValue("Note existante");
    expect(within(dialog).getByRole("link", { name: /sara@example.com/ })).toHaveAttribute(
      "href",
      "mailto:sara@example.com",
    );
    expect(within(dialog).getByRole("link", { name: /0555123456/ })).toHaveAttribute(
      "href",
      "tel:0555123456",
    );
  });

  it("?ticket=<id> absent de la liste : GET détail", async () => {
    listSupport([ticket({ id: 1, name: "Autre" })]);
    server.use(
      http.get(proxyUrl("admin/support/99"), () =>
        HttpResponse.json(ticket({ id: 99, name: "Lointain", message: "Vieux message" })),
      ),
    );
    navigationState.searchParams = new URLSearchParams("ticket=99");
    render();

    const dialog = await screen.findByRole("dialog");
    expect(await within(dialog).findByText("Vieux message")).toBeInTheDocument();
    expect(within(dialog).getByText("Commande · Lointain")).toBeInTheDocument();
  });

  it("?ticket=<id> inconnu : message « introuvable »", async () => {
    listSupport([]);
    server.use(
      http.get(proxyUrl("admin/support/404"), () =>
        HttpResponse.json(apiError("NOT_FOUND", "Introuvable"), { status: 404 }),
      ),
    );
    navigationState.searchParams = new URLSearchParams("ticket=404");
    render();
    const dialog = await screen.findByRole("dialog");
    expect(await within(dialog).findByText("Message introuvable.")).toBeInTheDocument();
    expect(within(dialog).getByRole("button", { name: "Rouvrir" })).toBeDisabled();
    expect(within(dialog).getByRole("button", { name: "Enregistrer la note" })).toBeDisabled();
  });

  it("?ticket invalide (non numérique) : pas de dialog", async () => {
    listSupport([ticket()]);
    navigationState.searchParams = new URLSearchParams("ticket=abc");
    render();
    await screen.findByText("Sara Ali");
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
  });

  it("« Marquer comme traité » -> PATCH status resolved + admin_note", async () => {
    listSupport([ticket({ id: 5 })]);
    let body: unknown = null;
    server.use(
      http.patch(proxyUrl("admin/support/5"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(ticket({ id: 5, status: "resolved" }));
      }),
    );
    navigationState.searchParams = new URLSearchParams("ticket=5");
    render();

    const dialog = await screen.findByRole("dialog");
    await within(dialog).findByLabelText("Note interne");
    fireEvent.change(within(dialog).getByLabelText("Note interne"), {
      target: { value: "Client rappelé" },
    });
    fireEvent.click(within(dialog).getByRole("button", { name: "Marquer comme traité" }));

    await waitFor(() => expect(body).toEqual({ admin_note: "Client rappelé", status: "resolved" }));
    expect(await screen.findByText("Message marqué comme traité.")).toBeInTheDocument();
    // le dialog se ferme : ?ticket retiré de l'URL
    expect(routerMock.replace).toHaveBeenCalledWith("/help/support", { scroll: false });
  });

  it("« Enregistrer la note » n'envoie pas de statut", async () => {
    listSupport([ticket({ id: 5 })]);
    let body: Record<string, unknown> | null = null;
    server.use(
      http.patch(proxyUrl("admin/support/5"), async ({ request }) => {
        body = (await request.json()) as Record<string, unknown>;
        return HttpResponse.json(ticket({ id: 5 }));
      }),
    );
    navigationState.searchParams = new URLSearchParams("ticket=5");
    render();
    const dialog = await screen.findByRole("dialog");
    await within(dialog).findByLabelText("Note interne");
    fireEvent.change(within(dialog).getByLabelText("Note interne"), { target: { value: "Note" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer la note" }));

    await waitFor(() => expect(body).not.toBeNull());
    expect(body!.admin_note).toBe("Note");
    expect(body!.status).toBeUndefined();
    expect(await screen.findByText("Note enregistrée.")).toBeInTheDocument();
  });

  it("ticket traité : « Rouvrir » -> PATCH status open ; affiche qui l'a traité", async () => {
    listSupport([
      ticket({
        id: 5,
        status: "resolved",
        resolved_at: "2026-09-28T08:00:00Z",
        resolved_by_email: "admin@demo.app",
      }),
    ]);
    let body: unknown = null;
    server.use(
      http.patch(proxyUrl("admin/support/5"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(ticket({ id: 5, status: "open" }));
      }),
    );
    navigationState.searchParams = new URLSearchParams("ticket=5&status=resolved");
    render();

    const dialog = await screen.findByRole("dialog");
    expect(await within(dialog).findByText(/admin@demo\.app/)).toBeInTheDocument();
    expect(within(dialog).queryByRole("button", { name: "Marquer comme traité" })).toBeNull();
    fireEvent.click(within(dialog).getByRole("button", { name: "Rouvrir" }));

    await waitFor(() => expect(body).toEqual({ admin_note: "", status: "open" }));
    expect(await screen.findByText("Message rouvert.")).toBeInTheDocument();
  });

  it("erreur 400 sur la note mappée sur le champ", async () => {
    listSupport([ticket({ id: 5 })]);
    server.use(
      http.patch(proxyUrl("admin/support/5"), () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide", {
            admin_note: ["Note trop longue côté serveur."],
          }),
          { status: 400 },
        ),
      ),
    );
    navigationState.searchParams = new URLSearchParams("ticket=5");
    render();
    const dialog = await screen.findByRole("dialog");
    await within(dialog).findByLabelText("Note interne");
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer la note" }));
    expect(await within(dialog).findByText("Note trop longue côté serveur.")).toBeInTheDocument();
  });

  it("note > 500 caractères refusée localement", async () => {
    listSupport([ticket({ id: 5 })]);
    let called = false;
    server.use(
      http.patch(proxyUrl("admin/support/5"), () => {
        called = true;
        return HttpResponse.json(ticket());
      }),
    );
    navigationState.searchParams = new URLSearchParams("ticket=5");
    render();
    const dialog = await screen.findByRole("dialog");
    await within(dialog).findByLabelText("Note interne");
    fireEvent.change(within(dialog).getByLabelText("Note interne"), {
      target: { value: "a".repeat(501) },
    });
    fireEvent.click(within(dialog).getByRole("button", { name: "Marquer comme traité" }));
    expect(await within(dialog).findByText("Ce texte est trop long.")).toBeInTheDocument();
    expect(called).toBe(false);
  });

  it("l'export CSV cible admin/support avec le filtre courant", async () => {
    listSupport([ticket()]);
    render();
    const link = await screen.findByRole("link", { name: /Exporter/ });
    const href = new URL(link.getAttribute("href")!, "http://localhost");
    expect(href.pathname).toBe("/api/proxy/admin/support");
    expect(href.searchParams.get("export")).toBe("csv");
    expect(href.searchParams.get("status")).toBe("open");
  });
});
