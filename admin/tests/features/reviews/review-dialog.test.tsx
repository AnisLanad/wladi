import { fireEvent, screen, waitFor, within } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it, vi } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { ReviewDialog } from "@/features/reviews/components/review-dialog";
import type { AdminReview } from "@/features/reviews/types";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { reviewRow } from "./fixtures";

function renderDialog(review: AdminReview | null = reviewRow(), onOpenChange = vi.fn()) {
  renderWithProviders(
    <>
      <ReviewDialog review={review} onOpenChange={onOpenChange} />
      <Toaster />
    </>,
  );
  return onOpenChange;
}

describe("ReviewDialog", () => {
  it("fermé quand l'avis est nul", () => {
    renderDialog(null);
    expect(screen.queryByRole("dialog")).toBeNull();
  });

  it("affiche produit, auteur, date, note, titre, texte complet, client et lien commande", () => {
    renderDialog(reviewRow({ comment: "Ligne 1\nLigne 2 très longue" }));
    const dialog = screen.getByRole("dialog");
    expect(within(dialog).getByText("Robe rouge")).toBeInTheDocument();
    expect(within(dialog).getByText(/Par Amira Kaci ·/)).toBeInTheDocument();
    expect(within(dialog).getByRole("img", { name: "Note : 4 sur 5" })).toBeInTheDocument();
    expect(within(dialog).getByText("À modérer")).toBeInTheDocument();
    expect(within(dialog).getByText("Très joli")).toBeInTheDocument();
    expect(within(dialog).getByText(/Ligne 1/)).toHaveTextContent("Ligne 2 très longue");
    expect(within(dialog).getByText(/amira@example.com/)).toHaveTextContent("+213550123456");
    expect(within(dialog).getByRole("link", { name: "#CMD-2026-000001" })).toHaveAttribute(
      "href",
      "/orders/o1",
    );
  });

  it("sans commande, sans titre, sans commentaire : « Sans commentaire »", () => {
    renderDialog(reviewRow({ order: null, title: "", comment: "" }));
    const dialog = screen.getByRole("dialog");
    expect(within(dialog).getByText("Sans commentaire")).toBeInTheDocument();
    expect(within(dialog).queryByRole("link")).toBeNull();
  });

  it("photos : une vignette-lien par image (nouvel onglet)", () => {
    renderDialog(reviewRow({ images: ["http://api/media/a.png", "http://api/media/b.png"] }));
    const dialog = screen.getByRole("dialog");
    const images = within(dialog).getAllByRole("img", { name: /Photo \d de l'avis/ });
    expect(images).toHaveLength(2);
    const link = images[0].closest("a")!;
    expect(link).toHaveAttribute("href", "http://api/media/a.png");
    expect(link).toHaveAttribute("target", "_blank");
    expect(within(dialog).getByRole("img", { name: "Photo 2 de l'avis" })).toBeInTheDocument();
  });

  it("avis modéré : date, modérateur et motif du refus", () => {
    renderDialog(
      reviewRow({
        status: "rejected",
        moderated_at: "2026-09-28T09:00:00Z",
        moderated_by: "admin@lajouzi.dev",
        rejection_reason: "Hors sujet",
      }),
    );
    const dialog = screen.getByRole("dialog");
    expect(within(dialog).getByText("Modéré le")).toBeInTheDocument();
    expect(within(dialog).getByText(/admin@lajouzi.dev/)).toBeInTheDocument();
    expect(within(dialog).getByText("Motif")).toBeInTheDocument();
    expect(within(dialog).getByText("Hors sujet")).toBeInTheDocument();
    expect(within(dialog).getByText("Refusé")).toBeInTheDocument();
  });

  it("avis en attente : pas de bloc « Modéré le » ni motif", () => {
    renderDialog();
    expect(screen.queryByText("Modéré le")).toBeNull();
    expect(screen.queryByText("Motif")).toBeNull();
  });

  it("actions de modération incluses dans le dialogue", async () => {
    server.use(
      http.post(proxyUrl("admin/reviews/5/approve"), () =>
        HttpResponse.json(reviewRow({ status: "approved" })),
      ),
    );
    renderDialog();
    fireEvent.click(within(screen.getByRole("dialog")).getByRole("button", { name: "Approuver" }));
    expect(await screen.findByText("Avis publié.")).toBeInTheDocument();
  });

  it("suppression : ConfirmDialog, annuler n'appelle rien", async () => {
    let called = 0;
    server.use(
      http.delete(proxyUrl("admin/reviews/5"), () => {
        called++;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    const onOpenChange = renderDialog();
    fireEvent.click(within(screen.getByRole("dialog")).getByRole("button", { name: "Supprimer" }));
    const confirm = await screen.findByRole("alertdialog");
    expect(within(confirm).getByText("Supprimer cet avis ?")).toBeInTheDocument();
    fireEvent.click(within(confirm).getByRole("button", { name: "Annuler" }));
    await waitFor(() => expect(screen.queryByRole("alertdialog")).toBeNull());
    expect(called).toBe(0);
    expect(onOpenChange).not.toHaveBeenCalled();
  });

  it("suppression confirmée : DELETE, toast, dialogue fermé", async () => {
    let called = 0;
    server.use(
      http.delete(proxyUrl("admin/reviews/5"), () => {
        called++;
        return new HttpResponse(null, { status: 204 });
      }),
    );
    const onOpenChange = renderDialog();
    fireEvent.click(within(screen.getByRole("dialog")).getByRole("button", { name: "Supprimer" }));
    const confirm = await screen.findByRole("alertdialog");
    fireEvent.click(within(confirm).getByRole("button", { name: "Supprimer" }));
    expect(await screen.findByText("Avis supprimé.")).toBeInTheDocument();
    expect(called).toBe(1);
    expect(onOpenChange).toHaveBeenCalledWith(false);
  });

  it("suppression en échec : toast d'erreur, dialogue conservé", async () => {
    server.use(
      http.delete(proxyUrl("admin/reviews/5"), () =>
        HttpResponse.json(apiError("NOT_FOUND", "Avis introuvable."), { status: 404 }),
      ),
    );
    const onOpenChange = renderDialog();
    fireEvent.click(within(screen.getByRole("dialog")).getByRole("button", { name: "Supprimer" }));
    const confirm = await screen.findByRole("alertdialog");
    fireEvent.click(within(confirm).getByRole("button", { name: "Supprimer" }));
    expect(await screen.findByText("Avis introuvable.")).toBeInTheDocument();
    expect(onOpenChange).not.toHaveBeenCalledWith(false);
  });
});
