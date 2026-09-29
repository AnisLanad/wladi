import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { PagesManager } from "@/features/help/components/pages-manager";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { page, paged } from "./fixtures";

function render() {
  return renderWithProviders(
    <>
      <PagesManager />
      <Toaster />
    </>,
  );
}

function listPages(...rows: ReturnType<typeof page>[]) {
  server.use(http.get(proxyUrl("admin/pages"), () => HttpResponse.json(paged(rows))));
}

describe("PagesManager", () => {
  it("liste les pages avec slug, traduction et état", async () => {
    listPages(
      page({ id: 1, title_fr: "Promo", slug: "promo" }),
      page({ id: 2, title_fr: "FAQ", slug: "faq", body_en: "Hello", is_system: true }),
    );
    render();

    expect(await screen.findByText("Promo")).toBeInTheDocument();
    expect(screen.getByText("promo")).toBeInTheDocument();
    expect(screen.getByText("FR uniquement")).toBeInTheDocument();
    expect(screen.getByText("FR + EN")).toBeInTheDocument();
    expect(screen.getByRole("switch", { name: "Publiée Promo" })).toBeChecked();
  });

  it("liste vide : message dédié", async () => {
    listPages();
    render();
    expect(await screen.findByText("Aucune page")).toBeInTheDocument();
  });

  it("envoie les paramètres de tri par défaut à l'API", async () => {
    let url = "";
    server.use(
      http.get(proxyUrl("admin/pages"), ({ request }) => {
        url = request.url;
        return HttpResponse.json(paged([page()]));
      }),
    );
    render();
    await screen.findByText("Promo");
    expect(new URL(url).searchParams.get("sort")).toBe("position");
  });

  it("page système : cadenas et bouton supprimer désactivé", async () => {
    listPages(
      page({ id: 1, title_fr: "FAQ", slug: "faq", is_system: true }),
      page({ id: 2, title_fr: "Promo" }),
    );
    render();

    await screen.findByText("FAQ");
    expect(screen.getByLabelText("Page système")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Supprimer FAQ" })).toBeDisabled();
    expect(screen.getByRole("button", { name: "Supprimer Promo" })).toBeEnabled();
    expect(screen.getAllByLabelText("Page système")).toHaveLength(1);
  });

  it("création : POST avec les valeurs saisies puis toast", async () => {
    listPages();
    let body: unknown = null;
    server.use(
      http.post(proxyUrl("admin/pages"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(page({ id: 9, slug: "livraison" }), { status: 201 });
      }),
    );
    render();

    fireEvent.click(await screen.findByRole("button", { name: /Nouvelle page/ }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText(/Adresse \(slug\)/), {
      target: { value: "livraison" },
    });
    fireEvent.change(within(dialog).getByLabelText(/Titre \(FR\)/), {
      target: { value: "Livraison" },
    });
    fireEvent.change(within(dialog).getByLabelText("Ordre"), { target: { value: "3" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    await waitFor(() =>
      expect(body).toMatchObject({
        slug: "livraison",
        title_fr: "Livraison",
        position: 3,
        is_published: true,
      }),
    );
    expect(await screen.findByText("Page enregistrée.")).toBeInTheDocument();
    await waitFor(() => expect(screen.queryByRole("dialog")).not.toBeInTheDocument());
  });

  it("validation locale : slug invalide et titre manquant, aucun appel réseau", async () => {
    listPages();
    let called = false;
    server.use(
      http.post(proxyUrl("admin/pages"), () => {
        called = true;
        return HttpResponse.json(page(), { status: 201 });
      }),
    );
    render();

    fireEvent.click(await screen.findByRole("button", { name: /Nouvelle page/ }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText(/Adresse \(slug\)/), {
      target: { value: "Bad Slug" },
    });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    expect(
      await within(dialog).findByText("Minuscules, chiffres et tirets uniquement."),
    ).toBeInTheDocument();
    expect(within(dialog).getByText("Ce champ est obligatoire.")).toBeInTheDocument();
    expect(called).toBe(false);
  });

  it("erreur 400 mappée sur le champ slug, le dialog reste ouvert", async () => {
    listPages();
    server.use(
      http.post(proxyUrl("admin/pages"), () =>
        HttpResponse.json(
          apiError("VALIDATION_ERROR", "Invalide", { slug: ["Une page avec ce slug existe déjà."] }),
          { status: 400 },
        ),
      ),
    );
    render();

    fireEvent.click(await screen.findByRole("button", { name: /Nouvelle page/ }));
    const dialog = await screen.findByRole("dialog");
    fireEvent.change(within(dialog).getByLabelText(/Adresse \(slug\)/), { target: { value: "faq" } });
    fireEvent.change(within(dialog).getByLabelText(/Titre \(FR\)/), { target: { value: "FAQ" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    expect(await within(dialog).findByText("Une page avec ce slug existe déjà.")).toBeInTheDocument();
    expect(screen.getByRole("dialog")).toBeInTheDocument();
  });

  it("édition : préremplit, PATCH sur l'id, slug figé pour une page système", async () => {
    listPages(page({ id: 4, title_fr: "FAQ", slug: "faq", is_system: true, body_fr: "Texte" }));
    let patched: { url: string; body: unknown } | null = null;
    server.use(
      http.patch(proxyUrl("admin/pages/4"), async ({ request }) => {
        patched = { url: request.url, body: await request.json() };
        return HttpResponse.json(page({ id: 4 }));
      }),
    );
    render();

    fireEvent.click(await screen.findByRole("button", { name: "Modifier FAQ" }));
    const dialog = await screen.findByRole("dialog");
    const slug = within(dialog).getByLabelText(/Adresse \(slug\)/);
    expect(slug).toHaveValue("faq");
    expect(slug).toHaveAttribute("readonly");
    expect(within(dialog).getByLabelText(/Contenu \(FR\)/)).toHaveValue("Texte");
    expect(
      within(dialog).getByText("Adresse figée : la page est utilisée par l'application."),
    ).toBeInTheDocument();

    fireEvent.change(within(dialog).getByLabelText(/Titre \(FR\)/), {
      target: { value: "Questions" },
    });
    fireEvent.click(within(dialog).getByRole("button", { name: "Enregistrer" }));

    await waitFor(() => expect(patched).not.toBeNull());
    expect(patched!.body).toMatchObject({ slug: "faq", title_fr: "Questions" });
  });

  it("toggle publiée -> PATCH is_published", async () => {
    listPages(page({ id: 7, title_fr: "Promo", is_published: true }));
    let body: unknown = null;
    server.use(
      http.patch(proxyUrl("admin/pages/7"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(page({ id: 7, is_published: false }));
      }),
    );
    render();

    fireEvent.click(await screen.findByRole("switch", { name: "Publiée Promo" }));
    await waitFor(() => expect(body).toEqual({ is_published: false }));
  });

  it("toggle publiée en échec : toast d'erreur", async () => {
    listPages(page({ id: 7, title_fr: "Promo" }));
    server.use(
      http.patch(proxyUrl("admin/pages/7"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Oups serveur"), { status: 500 }),
      ),
    );
    render();
    fireEvent.click(await screen.findByRole("switch", { name: "Publiée Promo" }));
    expect(await screen.findByText("Oups serveur")).toBeInTheDocument();
  });

  it("suppression d'une page non système : confirmation puis DELETE", async () => {
    listPages(page({ id: 3, title_fr: "Promo" }));
    let deleted = false;
    server.use(
      http.delete(proxyUrl("admin/pages/3"), () => {
        deleted = true;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    render();

    fireEvent.click(await screen.findByRole("button", { name: "Supprimer Promo" }));
    const dialog = await screen.findByRole("alertdialog");
    expect(within(dialog).getByText("Supprimer « Promo » ?")).toBeInTheDocument();
    fireEvent.click(within(dialog).getByRole("button", { name: "Supprimer" }));

    await waitFor(() => expect(deleted).toBe(true));
    expect(await screen.findByText("Page supprimée.")).toBeInTheDocument();
  });

  it("annuler la suppression n'appelle pas l'API", async () => {
    listPages(page({ id: 3, title_fr: "Promo" }));
    let deleted = false;
    server.use(
      http.delete(proxyUrl("admin/pages/3"), () => {
        deleted = true;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    render();
    fireEvent.click(await screen.findByRole("button", { name: "Supprimer Promo" }));
    const dialog = await screen.findByRole("alertdialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Annuler" }));
    await waitFor(() => expect(screen.queryByRole("alertdialog")).not.toBeInTheDocument());
    expect(deleted).toBe(false);
  });

  it("422 SYSTEM_PAGE à la suppression : toast d'erreur", async () => {
    listPages(page({ id: 3, title_fr: "Promo" }));
    server.use(
      http.delete(proxyUrl("admin/pages/3"), () =>
        HttpResponse.json(apiError("SYSTEM_PAGE", "Cette page est utilisée par l'application."), {
          status: 422,
        }),
      ),
    );
    render();
    fireEvent.click(await screen.findByRole("button", { name: "Supprimer Promo" }));
    const dialog = await screen.findByRole("alertdialog");
    fireEvent.click(within(dialog).getByRole("button", { name: "Supprimer" }));
    expect(await screen.findByText("Cette page est utilisée par l'application.")).toBeInTheDocument();
  });

  it("erreur de chargement : état d'erreur avec réessai", async () => {
    server.use(
      http.get(proxyUrl("admin/pages"), () =>
        HttpResponse.json(apiError("SERVER_ERROR", "Erreur"), { status: 500 }),
      ),
    );
    render();
    expect(await screen.findByRole("button", { name: /Réessayer/ })).toBeInTheDocument();
  });
});
