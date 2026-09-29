import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { ReviewList } from "@/features/reviews/components/review-list";

import { navigationState, routerMock } from "../../setup";
import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { COUNTS, mockReviewList, reviewRow } from "./fixtures";

describe("ReviewList", () => {
  it("colonnes et lignes : produit (lien), client, note, extrait, date, statut, actions", async () => {
    mockReviewList([
      reviewRow({ images: ["http://api/a.png", "http://api/b.png"] }),
      reviewRow({
        id: 6,
        product: { id: "p2", name: "Sac cuir", slug: "sac", thumbnail: null },
        customer: { id: "u2", name: "Nassim Haddad", email: "n@example.com", phone: "" },
        rating: 1,
        title: "",
        comment: "",
        status: "rejected",
        rejection_reason: "Spam",
      }),
    ]);
    renderWithProviders(<ReviewList />);
    await screen.findByText("Amira Kaci");
    const table = screen.getByRole("table");
    for (const header of ["Produit", "Client", "Note", "Avis", "Date", "Statut", "Action"]) {
      expect(within(table).getByRole("columnheader", { name: new RegExp(header) })).toBeInTheDocument();
    }
    expect(within(table).getByRole("link", { name: /Robe rouge/ })).toHaveAttribute(
      "href",
      "/catalogue/p1",
    );
    expect(within(table).getByRole("link", { name: /Sac cuir/ })).toHaveAttribute(
      "href",
      "/catalogue/p2",
    );
    expect(within(table).getByText("Amira Kaci")).toBeInTheDocument();
    expect(within(table).getByText("amira@example.com")).toBeInTheDocument();
    expect(within(table).getByRole("img", { name: "Note : 4 sur 5" })).toBeInTheDocument();
    expect(within(table).getByRole("img", { name: "Note : 1 sur 5" })).toBeInTheDocument();
    expect(within(table).getByText("Très joli")).toBeInTheDocument();
    expect(within(table).getByText("2 photos")).toBeInTheDocument();
    expect(within(table).getByText("Sans commentaire")).toBeInTheDocument();
    expect(within(table).getByText("À modérer")).toBeInTheDocument();
    expect(within(table).getByText("Refusé")).toBeInTheDocument();
    expect(within(table).getByText("Spam")).toBeInTheDocument();
    expect(within(table).getAllByRole("button", { name: "Approuver" })).toHaveLength(2);
  });

  it("onglets avec compteurs (pas de compteur sur « Tous »)", async () => {
    mockReviewList();
    renderWithProviders(<ReviewList />);
    const tablist = await screen.findByRole("tablist", { name: "Statut des avis" });
    await waitFor(() =>
      expect(within(tablist).getByRole("tab", { name: /À modérer-\(2\)/ })).toBeInTheDocument(),
    );
    expect(within(tablist).getByRole("tab", { name: /Publiés-\(1\)/ })).toBeInTheDocument();
    expect(within(tablist).getByRole("tab", { name: /Refusés-\(1\)/ })).toBeInTheDocument();
    expect(within(tablist).getByRole("tab", { name: "Tous" })).toHaveAttribute(
      "aria-selected",
      "true",
    );
  });

  it("lit tab, q, rating et tri depuis l'URL et les envoie à l'API", async () => {
    navigationState.searchParams = new URLSearchParams("tab=pending&q=robe&rating=4&sort=-rating");
    const requests = mockReviewList();
    renderWithProviders(<ReviewList />);
    await waitFor(() => expect(requests.length).toBeGreaterThan(0));
    const params = requests.at(-1)!.searchParams;
    expect(params.get("tab")).toBe("pending");
    expect(params.get("q")).toBe("robe");
    expect(params.get("rating")).toBe("4");
    expect(params.get("sort")).toBe("-rating");
    expect(await screen.findByRole("tab", { name: /À modérer/ })).toHaveAttribute(
      "aria-selected",
      "true",
    );
  });

  it("tri par défaut : -created_at", async () => {
    const requests = mockReviewList();
    renderWithProviders(<ReviewList />);
    await waitFor(() => expect(requests.length).toBeGreaterThan(0));
    expect(requests[0].searchParams.get("sort")).toBe("-created_at");
  });

  it("changer d'onglet pousse ?tab= dans l'URL ; « Tous » l'efface", async () => {
    navigationState.searchParams = new URLSearchParams("tab=approved");
    mockReviewList();
    renderWithProviders(<ReviewList />);
    fireEvent.click(await screen.findByRole("tab", { name: /Refusés/ }));
    await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
    expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("tab=rejected");
    fireEvent.click(screen.getByRole("tab", { name: "Tous" }));
    await waitFor(() =>
      expect(routerMock.replace.mock.calls.at(-1)?.[0]).not.toContain("tab="),
    );
  });

  it("recherche : met à jour ?q=", async () => {
    mockReviewList();
    renderWithProviders(<ReviewList />);
    fireEvent.change(await screen.findByPlaceholderText("Produit, client, commande, texte…"), {
      target: { value: "kaci" },
    });
    await waitFor(() => expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("q=kaci"));
  });

  it("filtre de note : sélectionner « 5 étoiles » met à jour ?rating=5", async () => {
    mockReviewList();
    renderWithProviders(<ReviewList />);
    fireEvent.click(await screen.findByRole("combobox", { name: "Filtrer par note" }));
    fireEvent.click(await screen.findByRole("option", { name: "5 étoiles" }));
    await waitFor(() => expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("rating=5"));
  });

  it("filtre de note : « Toutes les notes » retire le paramètre", async () => {
    navigationState.searchParams = new URLSearchParams("rating=3");
    mockReviewList();
    renderWithProviders(<ReviewList />);
    fireEvent.click(await screen.findByRole("combobox", { name: "Filtrer par note" }));
    fireEvent.click(await screen.findByRole("option", { name: "Toutes les notes" }));
    await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
    expect(routerMock.replace.mock.calls.at(-1)?.[0]).not.toContain("rating=");
  });

  it("tri : le menu propose les 4 tris et pousse ?sort=", async () => {
    mockReviewList();
    renderWithProviders(<ReviewList />);
    const user = userEvent.setup();
    await user.click(await screen.findByRole("button", { name: "Trier" }));
    for (const label of ["Plus récents", "Plus anciens", "Meilleures notes", "Moins bonnes notes"]) {
      expect(await screen.findByRole("menuitemradio", { name: label })).toBeInTheDocument();
    }
    await user.click(screen.getByRole("menuitemradio", { name: "Meilleures notes" }));
    await waitFor(() =>
      expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("sort=-rating"),
    );
  });

  it("clic sur l'en-tête « Note » trie par note", async () => {
    mockReviewList();
    renderWithProviders(<ReviewList />);
    fireEvent.click(await screen.findByRole("button", { name: /^Note/ }));
    await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
    expect(routerMock.replace.mock.calls.at(-1)?.[0]).toMatch(/sort=-?rating/);
  });

  it("bouton Exporter : lien CSV avec filtres, sans pagination", async () => {
    navigationState.searchParams = new URLSearchParams("tab=pending&rating=2&page=3");
    mockReviewList();
    renderWithProviders(<ReviewList />);
    const link = await screen.findByRole("link", { name: /Exporter/ });
    const href = link.getAttribute("href")!;
    expect(href).toContain("admin/reviews");
    expect(href).toContain("export=csv");
    expect(href).toContain("tab=pending");
    expect(href).toContain("rating=2");
    expect(href).not.toContain("page=");
  });

  it("pagination : total et changement de page", async () => {
    server.use(
      http.get(proxyUrl("admin/reviews"), () =>
        HttpResponse.json({
          data: [reviewRow()],
          meta: { page: 1, limit: 20, total: 45, counts: COUNTS },
        }),
      ),
    );
    renderWithProviders(<ReviewList />);
    await screen.findByText("Amira Kaci");
    fireEvent.click(await screen.findByRole("button", { name: /suivant|next|>/i }));
    await waitFor(() => expect(routerMock.replace.mock.calls.at(-1)?.[0]).toContain("page=2"));
  });

  it("état vide", async () => {
    mockReviewList([]);
    renderWithProviders(<ReviewList />);
    expect(await screen.findByText("Aucun avis")).toBeInTheDocument();
  });

  it("erreur API : « Réessayer » recharge", async () => {
    let fail = true;
    server.use(
      http.get(proxyUrl("admin/reviews"), () =>
        fail
          ? HttpResponse.json(apiError("SERVER_ERROR", "Erreur."), { status: 500 })
          : HttpResponse.json({
              data: [reviewRow()],
              meta: { page: 1, limit: 20, total: 1, counts: COUNTS },
            }),
      ),
    );
    renderWithProviders(<ReviewList />);
    const retry = await screen.findByRole("button", { name: "Réessayer" });
    fail = false;
    fireEvent.click(retry);
    expect(await screen.findByText("Amira Kaci")).toBeInTheDocument();
  });

  describe("dialogue d'un avis", () => {
    it("cliquer l'extrait ouvre le dialogue avec le texte complet", async () => {
      mockReviewList([reviewRow({ comment: "Texte complet de l'avis." })]);
      renderWithProviders(<ReviewList />);
      fireEvent.click(await screen.findByRole("button", { name: /Très joli/ }));
      const dialog = await screen.findByRole("dialog");
      expect(within(dialog).getByText("Texte complet de l'avis.")).toBeInTheDocument();
      expect(within(dialog).getByText(/Par Amira Kaci/)).toBeInTheDocument();
    });

    it("?review=<id> d'une ligne de la page : ouvre le dialogue depuis la liste", async () => {
      navigationState.searchParams = new URLSearchParams("review=5");
      let detailCalls = 0;
      server.use(
        http.get(proxyUrl("admin/reviews/5"), () => {
          detailCalls++;
          return HttpResponse.json(reviewRow());
        }),
      );
      mockReviewList();
      renderWithProviders(<ReviewList />);
      const dialog = await screen.findByRole("dialog");
      expect(within(dialog).getByText("Robe rouge")).toBeInTheDocument();
      // Le détail n'est jamais requis plus d'une fois (pas de rafale de requêtes).
      expect(detailCalls).toBeLessThanOrEqual(1);
    });

    it("?review=<id> hors page : récupère GET admin/reviews/<id> et ouvre", async () => {
      navigationState.searchParams = new URLSearchParams("tab=pending&review=42");
      server.use(
        http.get(proxyUrl("admin/reviews/42"), () =>
          HttpResponse.json(
            reviewRow({
              id: 42,
              product: { id: "p9", name: "Manteau lié", slug: "m", thumbnail: null },
            }),
          ),
        ),
      );
      mockReviewList([reviewRow()]);
      renderWithProviders(<ReviewList />);
      const dialog = await screen.findByRole("dialog");
      expect(await within(dialog).findByText("Manteau lié")).toBeInTheDocument();
    });

    it("?review=<id> introuvable (404) : pas de dialogue", async () => {
      navigationState.searchParams = new URLSearchParams("review=99");
      server.use(
        http.get(proxyUrl("admin/reviews/99"), () =>
          HttpResponse.json(apiError("NOT_FOUND", "Introuvable."), { status: 404 }),
        ),
      );
      mockReviewList();
      renderWithProviders(<ReviewList />);
      await screen.findByText("Amira Kaci");
      await new Promise((resolve) => setTimeout(resolve, 50));
      expect(screen.queryByRole("dialog")).toBeNull();
    });

    it("fermer un avis ouvert par lien retire ?review= de l'URL (les autres paramètres restent)", async () => {
      navigationState.searchParams = new URLSearchParams("tab=pending&review=5");
      mockReviewList();
      renderWithProviders(<ReviewList />);
      const dialog = await screen.findByRole("dialog");
      fireEvent.keyDown(dialog, { key: "Escape" });
      await waitFor(() => expect(routerMock.replace).toHaveBeenCalled());
      const target = routerMock.replace.mock.calls.at(-1)?.[0] as string;
      expect(target).toContain("tab=pending");
      expect(target).not.toContain("review=");
    });

    it("fermer sans paramètre ?review= ne touche pas à l'URL", async () => {
      mockReviewList();
      renderWithProviders(<ReviewList />);
      fireEvent.click(await screen.findByRole("button", { name: /Très joli/ }));
      const dialog = await screen.findByRole("dialog");
      fireEvent.keyDown(dialog, { key: "Escape" });
      await waitFor(() => expect(screen.queryByRole("dialog")).toBeNull());
      expect(routerMock.replace).not.toHaveBeenCalled();
    });
  });
});
