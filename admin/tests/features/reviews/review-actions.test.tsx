import { fireEvent, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { Toaster } from "@/components/ui/sonner";
import { ReviewActions } from "@/features/reviews/components/review-actions";
import type { AdminReview } from "@/features/reviews/types";

import { apiError, proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { reviewRow } from "./fixtures";

function renderActions(review: AdminReview = reviewRow()) {
  return renderWithProviders(
    <>
      <ReviewActions review={review} />
      <Toaster />
    </>,
  );
}

describe("ReviewActions", () => {
  it("avis en attente : Approuver et Refuser actifs", () => {
    renderActions();
    expect(screen.getByRole("button", { name: "Approuver" })).toBeEnabled();
    expect(screen.getByRole("button", { name: "Refuser" })).toBeEnabled();
  });

  it("avis approuvé : Approuver désactivé, Refuser actif", () => {
    renderActions(reviewRow({ status: "approved" }));
    expect(screen.getByRole("button", { name: "Approuver" })).toBeDisabled();
    expect(screen.getByRole("button", { name: "Refuser" })).toBeEnabled();
  });

  it("avis refusé : Refuser désactivé, Approuver actif", () => {
    renderActions(reviewRow({ status: "rejected" }));
    expect(screen.getByRole("button", { name: "Refuser" })).toBeDisabled();
    expect(screen.getByRole("button", { name: "Approuver" })).toBeEnabled();
  });

  it("approbation en un clic : POST /approve puis toast", async () => {
    let called = 0;
    server.use(
      http.post(proxyUrl("admin/reviews/5/approve"), () => {
        called++;
        return HttpResponse.json(reviewRow({ status: "approved" }));
      }),
    );
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Approuver" }));
    expect(await screen.findByText("Avis publié.")).toBeInTheDocument();
    expect(called).toBe(1);
  });

  it("échec de l'approbation : toast avec le message de l'API (422)", async () => {
    server.use(
      http.post(proxyUrl("admin/reviews/5/approve"), () =>
        HttpResponse.json(apiError("ALREADY_MODERATED", "Cet avis est déjà approuvé."), {
          status: 422,
        }),
      ),
    );
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Approuver" }));
    expect(await screen.findByText("Cet avis est déjà approuvé.")).toBeInTheDocument();
  });

  it("Refuser : le champ de motif (facultatif) apparaît, Approuver disparaît", () => {
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Refuser" }));
    expect(screen.getByLabelText("Motif (facultatif, visible par le client)")).toHaveAttribute(
      "maxlength",
      "255",
    );
    expect(screen.getByRole("button", { name: "Confirmer" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Annuler" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Approuver" })).toBeNull();
  });

  it("refus sans motif autorisé : reason vide envoyé", async () => {
    let body: unknown;
    server.use(
      http.post(proxyUrl("admin/reviews/5/reject"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(reviewRow({ status: "rejected" }));
      }),
    );
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Refuser" }));
    fireEvent.click(screen.getByRole("button", { name: "Confirmer" }));
    expect(await screen.findByText("Avis refusé.")).toBeInTheDocument();
    expect(body).toEqual({ reason: "" });
    // retour aux deux boutons
    expect(await screen.findByRole("button", { name: "Approuver" })).toBeInTheDocument();
  });

  it("refus avec motif : rogné, envoyé, toast, champ réinitialisé", async () => {
    let body: unknown;
    server.use(
      http.post(proxyUrl("admin/reviews/5/reject"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(reviewRow({ status: "rejected" }));
      }),
    );
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Refuser" }));
    fireEvent.change(screen.getByLabelText("Motif (facultatif, visible par le client)"), {
      target: { value: "  Hors sujet  " },
    });
    fireEvent.click(screen.getByRole("button", { name: "Confirmer" }));
    await waitFor(() => expect(body).toEqual({ reason: "Hors sujet" }));
    expect(await screen.findByText("Avis refusé.")).toBeInTheDocument();
    fireEvent.click(await screen.findByRole("button", { name: "Refuser" }));
    expect(screen.getByLabelText("Motif (facultatif, visible par le client)")).toHaveValue("");
  });

  it("la touche Entrée valide le refus", async () => {
    let body: unknown;
    server.use(
      http.post(proxyUrl("admin/reviews/5/reject"), async ({ request }) => {
        body = await request.json();
        return HttpResponse.json(reviewRow({ status: "rejected" }));
      }),
    );
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Refuser" }));
    const input = screen.getByLabelText("Motif (facultatif, visible par le client)");
    fireEvent.change(input, { target: { value: "Spam" } });
    fireEvent.keyDown(input, { key: "Enter" });
    await waitFor(() => expect(body).toEqual({ reason: "Spam" }));
  });

  it("Annuler : aucun appel, retour aux boutons", () => {
    let called = 0;
    server.use(
      http.post(proxyUrl("admin/reviews/5/reject"), () => {
        called++;
        return HttpResponse.json(reviewRow());
      }),
    );
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Refuser" }));
    fireEvent.change(screen.getByLabelText("Motif (facultatif, visible par le client)"), {
      target: { value: "abc" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Annuler" }));
    expect(screen.getByRole("button", { name: "Approuver" })).toBeInTheDocument();
    expect(called).toBe(0);
  });

  it("échec du refus : toast d'erreur, le champ de motif reste ouvert", async () => {
    server.use(
      http.post(proxyUrl("admin/reviews/5/reject"), () =>
        HttpResponse.json(apiError("ALREADY_MODERATED", "Cet avis est déjà refusé."), {
          status: 422,
        }),
      ),
    );
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Refuser" }));
    fireEvent.click(screen.getByRole("button", { name: "Confirmer" }));
    expect(await screen.findByText("Cet avis est déjà refusé.")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Confirmer" })).toBeInTheDocument();
  });

  it("erreur réseau sans message API : texte générique", async () => {
    server.use(http.post(proxyUrl("admin/reviews/5/approve"), () => HttpResponse.error()));
    renderActions();
    fireEvent.click(screen.getByRole("button", { name: "Approuver" }));
    expect(await screen.findByText("Impossible de joindre le serveur.")).toBeInTheDocument();
  });
});
