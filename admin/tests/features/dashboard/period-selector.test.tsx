import { fireEvent, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";

import { PeriodSelector } from "@/features/dashboard/components/period-selector";

import { renderWithProviders } from "../../utils";

describe("PeriodSelector", () => {
  it("marque la période active", () => {
    renderWithProviders(<PeriodSelector value={{ period: "month" }} onChange={vi.fn()} />);
    expect(screen.getByRole("radio", { name: "30 derniers jours" })).toHaveAttribute(
      "aria-checked",
      "true",
    );
    expect(screen.getByRole("radio", { name: "7 derniers jours" })).toHaveAttribute(
      "aria-checked",
      "false",
    );
    expect(screen.queryByLabelText("Du")).toBeNull();
  });

  it("clic sur 30 jours → onChange({ period: 'month' })", () => {
    const onChange = vi.fn();
    renderWithProviders(<PeriodSelector value={{ period: "week" }} onChange={onChange} />);
    fireEvent.click(screen.getByRole("radio", { name: "30 derniers jours" }));
    expect(onChange).toHaveBeenCalledWith({ period: "month" });
  });

  it("« Personnalisée » affiche les dates sans appeler onChange", () => {
    const onChange = vi.fn();
    renderWithProviders(<PeriodSelector value={{ period: "week" }} onChange={onChange} />);
    fireEvent.click(screen.getByRole("radio", { name: "Personnalisée" }));
    expect(onChange).not.toHaveBeenCalled();
    expect(screen.getByLabelText("Du")).toBeInTheDocument();
    expect(screen.getByLabelText("Au")).toBeInTheDocument();
    expect(screen.getByRole("radio", { name: "Personnalisée" })).toHaveAttribute(
      "aria-checked",
      "true",
    );
  });

  it("Appliquer désactivé tant que les dates sont vides ou inversées", () => {
    const onChange = vi.fn();
    renderWithProviders(<PeriodSelector value={{ period: "week" }} onChange={onChange} />);
    fireEvent.click(screen.getByRole("radio", { name: "Personnalisée" }));
    const apply = screen.getByRole("button", { name: "Appliquer" });
    expect(apply).toBeDisabled();

    fireEvent.change(screen.getByLabelText("Du"), { target: { value: "2026-09-10" } });
    expect(apply).toBeDisabled();
    fireEvent.change(screen.getByLabelText("Au"), { target: { value: "2026-09-01" } });
    expect(apply).toBeDisabled();

    fireEvent.change(screen.getByLabelText("Au"), { target: { value: "2026-09-20" } });
    expect(apply).toBeEnabled();
    fireEvent.click(apply);
    expect(onChange).toHaveBeenCalledWith({ period: "custom", from: "2026-09-10", to: "2026-09-20" });
  });

  it("valeur custom initiale : dates préremplies et bouton actif", () => {
    renderWithProviders(
      <PeriodSelector
        value={{ period: "custom", from: "2026-09-01", to: "2026-09-07" }}
        onChange={vi.fn()}
      />,
    );
    expect(screen.getByLabelText("Du")).toHaveValue("2026-09-01");
    expect(screen.getByLabelText("Au")).toHaveValue("2026-09-07");
    expect(screen.getByRole("button", { name: "Appliquer" })).toBeEnabled();
  });

  it("revenir à 7 jours depuis custom appelle onChange", () => {
    const onChange = vi.fn();
    renderWithProviders(
      <PeriodSelector
        value={{ period: "custom", from: "2026-09-01", to: "2026-09-07" }}
        onChange={onChange}
      />,
    );
    fireEvent.click(screen.getByRole("radio", { name: "7 derniers jours" }));
    expect(onChange).toHaveBeenCalledWith({ period: "week" });
    expect(screen.queryByLabelText("Du")).toBeNull();
  });
});
