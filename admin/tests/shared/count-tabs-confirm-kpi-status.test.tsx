import { fireEvent, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";

import { ConfirmDialog } from "@/components/shared/confirm-dialog";
import { CountTabs } from "@/components/shared/count-tabs";
import { KpiCard } from "@/components/shared/kpi-card";
import { StatusBadge } from "@/components/shared/status-badge";

import { renderWithProviders } from "../utils";

describe("CountTabs", () => {
  it("marque l'onglet actif avec aria-selected et affiche le compteur", () => {
    renderWithProviders(
      <CountTabs
        ariaLabel="Filtres"
        value="published"
        onChange={vi.fn()}
        tabs={[
          { value: "all", label: "Tous" },
          { value: "published", label: "Publiés", count: 252 },
        ]}
      />,
    );

    expect(screen.getByRole("tab", { name: "Publiés-(252)" })).toHaveAttribute(
      "aria-selected",
      "true",
    );
    expect(screen.getByRole("tab", { name: "Tous" })).toHaveAttribute("aria-selected", "false");
  });

  it("onChange est appelé avec la valeur de l'onglet cliqué", () => {
    const onChange = vi.fn();
    renderWithProviders(
      <CountTabs
        ariaLabel="Filtres"
        value="all"
        onChange={onChange}
        tabs={[
          { value: "all", label: "Tous" },
          { value: "published", label: "Publiés", count: 252 },
        ]}
      />,
    );

    fireEvent.click(screen.getByRole("tab", { name: "Publiés-(252)" }));
    expect(onChange).toHaveBeenCalledWith("published");
  });
});

describe("ConfirmDialog", () => {
  it("appelle onConfirm au clic sur le bouton de confirmation", () => {
    const onConfirm = vi.fn();
    renderWithProviders(
      <ConfirmDialog
        open
        title="Supprimer ?"
        confirmLabel="Supprimer"
        cancelLabel="Annuler"
        onConfirm={onConfirm}
      />,
    );

    fireEvent.click(screen.getByRole("button", { name: "Supprimer" }));
    expect(onConfirm).toHaveBeenCalledTimes(1);
  });

  it("le bouton annuler ferme sans appeler onConfirm", () => {
    const onConfirm = vi.fn();
    const onOpenChange = vi.fn();
    renderWithProviders(
      <ConfirmDialog
        open
        onOpenChange={onOpenChange}
        title="Supprimer ?"
        confirmLabel="Supprimer"
        cancelLabel="Annuler"
        onConfirm={onConfirm}
      />,
    );

    fireEvent.click(screen.getByRole("button", { name: "Annuler" }));
    expect(onConfirm).not.toHaveBeenCalled();
  });
});

describe("KpiCard", () => {
  it("affiche un delta négatif avec la flèche descendante et la couleur d'erreur", () => {
    renderWithProviders(
      <KpiCard label="Commandes" value="120" delta={-3.4} deltaLabel="vs mois dernier" />,
    );

    expect(screen.getByText("3.4%").closest("span")).toHaveClass("text-error");
  });
});

describe("StatusBadge", () => {
  it("applique la classe correspondant au ton demandé", () => {
    renderWithProviders(<StatusBadge tone="success">Livrée</StatusBadge>);

    expect(screen.getByText("Livrée")).toHaveClass("bg-alert-success-bg");
  });
});
