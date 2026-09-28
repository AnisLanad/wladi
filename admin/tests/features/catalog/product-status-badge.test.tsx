import { screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { ProductStatusBadges } from "@/features/catalog/components/product-status-badge";

import { renderWithProviders } from "../../utils";

describe("ProductStatusBadges", () => {
  it("published : badge succès, pas de badge de stock si en stock", () => {
    renderWithProviders(
      <ProductStatusBadges status="published" stockStatus="in_stock" isScheduled={false} />,
    );
    expect(screen.getByText("Publié")).toBeInTheDocument();
    expect(screen.queryByText("Rupture de stock")).not.toBeInTheDocument();
    expect(screen.queryByText("Précommande")).not.toBeInTheDocument();
  });

  it("draft : badge neutre « Brouillon »", () => {
    renderWithProviders(<ProductStatusBadges status="draft" />);
    expect(screen.getByText("Brouillon")).toBeInTheDocument();
  });

  it("draft planifié : badge « Planifié » au lieu de « Brouillon »", () => {
    renderWithProviders(<ProductStatusBadges status="draft" isScheduled />);
    expect(screen.getByText("Planifié")).toBeInTheDocument();
    expect(screen.queryByText("Brouillon")).not.toBeInTheDocument();
  });

  it("archived : badge « Archivé », jamais de badge de stock", () => {
    renderWithProviders(
      <ProductStatusBadges status="archived" stockStatus="out_of_stock" isScheduled={false} />,
    );
    expect(screen.getByText("Archivé")).toBeInTheDocument();
    expect(screen.queryByText("Rupture de stock")).not.toBeInTheDocument();
  });

  it("out_of_stock ajoute un badge d'erreur en plus du statut", () => {
    renderWithProviders(<ProductStatusBadges status="published" stockStatus="out_of_stock" />);
    expect(screen.getByText("Publié")).toBeInTheDocument();
    expect(screen.getByText("Rupture de stock")).toBeInTheDocument();
  });

  it("backorder ajoute un badge d'avertissement", () => {
    renderWithProviders(<ProductStatusBadges status="published" stockStatus="backorder" />);
    expect(screen.getByText("Précommande")).toBeInTheDocument();
  });

  it("in_stock n'ajoute aucun badge supplémentaire", () => {
    renderWithProviders(<ProductStatusBadges status="published" stockStatus="in_stock" />);
    expect(screen.queryByText("Rupture de stock")).not.toBeInTheDocument();
    expect(screen.queryByText("Précommande")).not.toBeInTheDocument();
  });
});
