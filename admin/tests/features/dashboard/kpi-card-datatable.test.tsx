import { screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { KpiCard } from "@/components/shared/kpi-card";

import { renderWithProviders } from "../../utils";

describe("KpiCard deltaUnit", () => {
  it("défaut : « % » collé à la valeur", () => {
    renderWithProviders(<KpiCard label="CA" value="10" delta={3.6} deltaLabel="vs hier" />);
    expect(screen.getByText(/3[.,]6%/)).toBeInTheDocument();
    expect(screen.getByText("vs hier")).toBeInTheDocument();
  });

  it("deltaUnit=pts : « 2,5 pts », pas de %", () => {
    renderWithProviders(<KpiCard label="Taux" value="70" delta={2.5} deltaUnit="pts" />);
    expect(screen.getByText(/2[.,]5\s+pts/)).toBeInTheDocument();
    expect(screen.queryByText(/%$/)).toBeNull();
  });

  it("delta négatif : valeur absolue affichée + classe d'erreur", () => {
    renderWithProviders(<KpiCard label="Taux" value="70" delta={-4} deltaUnit="pts" />);
    const el = screen.getByText(/4\s+pts/);
    expect(el).toHaveClass("text-error");
    expect(el.textContent).not.toContain("-");
  });

  it("delta positif : classe de succès", () => {
    renderWithProviders(<KpiCard label="CA" value="10" delta={1} />);
    expect(screen.getByText(/1%/)).toHaveClass("text-success");
  });

  it("delta absent : rien n'est affiché", () => {
    renderWithProviders(<KpiCard label="CA" value="10" deltaLabel="vs hier" />);
    expect(screen.queryByText("vs hier")).toBeNull();
  });

  it("delta 0 est affiché (différent de « absent »)", () => {
    renderWithProviders(<KpiCard label="CA" value="10" delta={0} deltaLabel="vs hier" />);
    expect(screen.getByText("vs hier")).toBeInTheDocument();
    expect(screen.getByText(/^0%$/)).toBeInTheDocument();
  });
});

type Row = { id: string; name: string };
const columns: Column<Row>[] = [{ id: "name", header: "Nom", cell: (r) => r.name }];
const rows: Row[] = [{ id: "1", name: "Alpha" }];

describe("DataTable tableClassName", () => {
  it("défaut : min-w-4xl", () => {
    renderWithProviders(<DataTable columns={columns} rows={rows} getRowId={(r) => r.id} />);
    expect(screen.getByRole("table")).toHaveClass("min-w-4xl");
  });

  it("tableClassName=min-w-0 remplace min-w-4xl", () => {
    renderWithProviders(
      <DataTable columns={columns} rows={rows} getRowId={(r) => r.id} tableClassName="min-w-0" />,
    );
    const table = screen.getByRole("table");
    expect(table).toHaveClass("min-w-0");
    expect(table).not.toHaveClass("min-w-4xl");
  });
});
