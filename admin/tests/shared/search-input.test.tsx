import { fireEvent, screen } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { SearchInput } from "@/components/shared/search-input";

import { renderWithProviders } from "../utils";

describe("SearchInput", () => {
  beforeEach(() => vi.useFakeTimers());
  afterEach(() => vi.useRealTimers());

  it("propage la saisie après le délai de debounce", () => {
    const onChange = vi.fn();
    renderWithProviders(
      <SearchInput value="" onChange={onChange} placeholder="Rechercher" clearLabel="Effacer" />,
    );

    fireEvent.change(screen.getByPlaceholderText("Rechercher"), { target: { value: "amine" } });
    expect(onChange).not.toHaveBeenCalled();

    vi.advanceTimersByTime(300);
    expect(onChange).toHaveBeenCalledWith("amine");
  });

  it("affiche un bouton effacer qui vide le champ immédiatement", () => {
    const onChange = vi.fn();
    renderWithProviders(
      <SearchInput value="amine" onChange={onChange} placeholder="Rechercher" clearLabel="Effacer" />,
    );

    fireEvent.click(screen.getByLabelText("Effacer"));

    expect(onChange).toHaveBeenCalledWith("");
    expect(screen.getByPlaceholderText("Rechercher")).toHaveValue("");
  });

  it("n'affiche pas le bouton effacer quand le champ est vide", () => {
    renderWithProviders(
      <SearchInput value="" onChange={vi.fn()} placeholder="Rechercher" clearLabel="Effacer" />,
    );

    expect(screen.queryByLabelText("Effacer")).not.toBeInTheDocument();
  });
});
