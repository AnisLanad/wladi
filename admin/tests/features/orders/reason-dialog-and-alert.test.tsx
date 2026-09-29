import { fireEvent, screen, waitFor } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it, vi } from "vitest";

import { PendingReceiptsAlert } from "@/features/orders/components/pending-receipts-alert";
import { ReasonDialog } from "@/features/orders/components/reason-dialog";

import { proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";

function renderDialog(overrides: Partial<React.ComponentProps<typeof ReasonDialog>> = {}) {
  const onConfirm = vi.fn();
  const onOpenChange = vi.fn();
  renderWithProviders(
    <ReasonDialog
      open
      onOpenChange={onOpenChange}
      title="Annuler ?"
      description="Description"
      label="Motif"
      confirmLabel="Valider"
      onConfirm={onConfirm}
      {...overrides}
    />,
  );
  return { onConfirm, onOpenChange };
}

describe("ReasonDialog", () => {
  it("affiche titre, description et champ obligatoire", () => {
    renderDialog();
    expect(screen.getByText("Annuler ?")).toBeInTheDocument();
    expect(screen.getByText("Description")).toBeInTheDocument();
    expect(screen.getByLabelText(/Motif/)).toBeInTheDocument();
  });

  it("motif vide : message d'erreur, onConfirm non appelé", async () => {
    const { onConfirm } = renderDialog();
    fireEvent.click(screen.getByRole("button", { name: "Valider" }));
    expect(await screen.findByText("Ce champ est obligatoire.")).toBeInTheDocument();
    expect(onConfirm).not.toHaveBeenCalled();
  });

  it("motif de plus de 300 caractères : refusé", async () => {
    const { onConfirm } = renderDialog();
    fireEvent.change(screen.getByLabelText(/Motif/), { target: { value: "a".repeat(301) } });
    fireEvent.click(screen.getByRole("button", { name: "Valider" }));
    expect(await screen.findByText("Ce texte est trop long.")).toBeInTheDocument();
    expect(onConfirm).not.toHaveBeenCalled();
  });

  it("motif valide : onConfirm reçoit le motif rogné", async () => {
    const { onConfirm } = renderDialog();
    fireEvent.change(screen.getByLabelText(/Motif/), { target: { value: "  Doublon  " } });
    fireEvent.click(screen.getByRole("button", { name: "Valider" }));
    await waitFor(() => expect(onConfirm).toHaveBeenCalledWith("Doublon"));
  });

  it("« Annuler » ferme la boîte", () => {
    const { onOpenChange } = renderDialog();
    fireEvent.click(screen.getByRole("button", { name: "Annuler" }));
    expect(onOpenChange).toHaveBeenCalledWith(false);
  });

  it("pending : boutons désactivés", () => {
    renderDialog({ pending: true });
    expect(screen.getByRole("button", { name: "Valider" })).toBeDisabled();
    expect(screen.getByRole("button", { name: "Annuler" })).toBeDisabled();
  });
});

describe("PendingReceiptsAlert", () => {
  function mockCount(count: number | undefined) {
    let params: URL | null = null;
    server.use(
      http.get(proxyUrl("admin/receipts"), ({ request }) => {
        params = new URL(request.url);
        return HttpResponse.json({
          data: [],
          meta: {
            page: 1,
            limit: 1,
            total: 0,
            ...(count === undefined ? {} : { counts: { to_confirm: count } }),
          },
        });
      }),
    );
    return () => params;
  }

  it("masqué quand il n'y a aucun reçu en attente", async () => {
    const getParams = mockCount(0);
    const { container } = renderWithProviders(<PendingReceiptsAlert />);
    await waitFor(() => expect(getParams()).not.toBeNull());
    expect(container).toBeEmptyDOMElement();
  });

  it("masqué sans compteurs", async () => {
    const getParams = mockCount(undefined);
    const { container } = renderWithProviders(<PendingReceiptsAlert />);
    await waitFor(() => expect(getParams()).not.toBeNull());
    expect(container).toBeEmptyDOMElement();
  });

  it("un reçu : singulier et lien vers les validations à valider", async () => {
    const getParams = mockCount(1);
    renderWithProviders(<PendingReceiptsAlert />);
    const link = await screen.findByRole("link", { name: "1 reçu en attente de validation" });
    expect(link).toHaveAttribute("href", "/validations?tab=to_confirm");
    expect(getParams()!.searchParams.get("tab")).toBe("to_confirm");
    expect(getParams()!.searchParams.get("limit")).toBe("1");
  });

  it("plusieurs reçus : pluriel", async () => {
    mockCount(5);
    renderWithProviders(<PendingReceiptsAlert />);
    expect(
      await screen.findByRole("link", { name: "5 reçus en attente de validation" }),
    ).toBeInTheDocument();
  });
});
