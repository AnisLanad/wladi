import { fireEvent, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";

import { DataTable, type Column } from "@/components/data-table/data-table";

import { renderWithProviders } from "../utils";

type Row = { id: string; name: string };

const rows: Row[] = [
  { id: "1", name: "Alpha" },
  { id: "2", name: "Beta" },
];

const columns: Column<Row>[] = [
  { id: "name", header: "Nom", cell: (row) => row.name, sortField: "name" },
];

describe("DataTable", () => {
  it("affiche des lignes de chargement pendant isLoading", () => {
    renderWithProviders(
      <DataTable columns={columns} rows={undefined} getRowId={(r) => r.id} isLoading />,
    );

    expect(screen.getAllByTestId("data-table-skeleton").length).toBeGreaterThan(0);
  });

  it("affiche un état d'erreur avec bouton de nouvelle tentative", () => {
    const onRetry = vi.fn();
    renderWithProviders(
      <DataTable
        columns={columns}
        rows={undefined}
        getRowId={(r) => r.id}
        isError
        onRetry={onRetry}
      />,
    );

    const retryButton = screen.getByRole("button", { name: "Réessayer" });
    fireEvent.click(retryButton);
    expect(onRetry).toHaveBeenCalled();
  });

  it("affiche un état vide", () => {
    renderWithProviders(
      <DataTable columns={columns} rows={[]} getRowId={(r) => r.id} emptyTitle="Rien ici" />,
    );

    expect(screen.getByText("Rien ici")).toBeInTheDocument();
  });

  it("rend les lignes de données", () => {
    renderWithProviders(<DataTable columns={columns} rows={rows} getRowId={(r) => r.id} />);

    expect(screen.getByText("Alpha")).toBeInTheDocument();
    expect(screen.getByText("Beta")).toBeInTheDocument();
  });

  it("appelle onRowClick avec la ligne cliquée", () => {
    const onRowClick = vi.fn();
    renderWithProviders(
      <DataTable columns={columns} rows={rows} getRowId={(r) => r.id} onRowClick={onRowClick} />,
    );

    fireEvent.click(screen.getByText("Alpha"));
    expect(onRowClick).toHaveBeenCalledWith(rows[0]);
  });

  it("tri cyclique : champ -> -champ -> vide", () => {
    const onSortChange = vi.fn();
    const { rerender } = renderWithProviders(
      <DataTable
        columns={columns}
        rows={rows}
        getRowId={(r) => r.id}
        sort=""
        onSortChange={onSortChange}
      />,
    );

    fireEvent.click(screen.getByRole("button", { name: /Nom/ }));
    expect(onSortChange).toHaveBeenLastCalledWith("name");

    rerender(
      <DataTable
        columns={columns}
        rows={rows}
        getRowId={(r) => r.id}
        sort="name"
        onSortChange={onSortChange}
      />,
    );
    fireEvent.click(screen.getByRole("button", { name: /Nom/ }));
    expect(onSortChange).toHaveBeenLastCalledWith("-name");

    rerender(
      <DataTable
        columns={columns}
        rows={rows}
        getRowId={(r) => r.id}
        sort="-name"
        onSortChange={onSortChange}
      />,
    );
    fireEvent.click(screen.getByRole("button", { name: /Nom/ }));
    expect(onSortChange).toHaveBeenLastCalledWith("");
  });

  it("sélection d'une ligne puis tout sélectionner (indéterminé)", () => {
    const onSelectionChange = vi.fn();
    const { rerender } = renderWithProviders(
      <DataTable
        columns={columns}
        rows={rows}
        getRowId={(r) => r.id}
        selectedIds={new Set()}
        onSelectionChange={onSelectionChange}
      />,
    );

    const rowCheckboxes = screen.getAllByRole("checkbox", { name: "Sélectionner la ligne" });
    fireEvent.click(rowCheckboxes[0]);
    expect(onSelectionChange).toHaveBeenLastCalledWith(new Set(["1"]));

    rerender(
      <DataTable
        columns={columns}
        rows={rows}
        getRowId={(r) => r.id}
        selectedIds={new Set(["1"])}
        onSelectionChange={onSelectionChange}
      />,
    );
    const selectAll = screen.getByRole("checkbox", { name: "Tout sélectionner" });
    expect(selectAll).toHaveAttribute("data-state", "indeterminate");

    fireEvent.click(selectAll);
    expect(onSelectionChange).toHaveBeenLastCalledWith(new Set(["1", "2"]));
  });
});
