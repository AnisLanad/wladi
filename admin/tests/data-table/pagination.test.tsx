import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";

import { Pagination, pageItems } from "@/components/data-table/pagination";

const labels = {
  previous: "Page précédente",
  next: "Page suivante",
  page: (page: number) => `Page ${page}`,
  nav: "Pagination",
};

describe("pageItems", () => {
  it("liste toutes les pages quand il y en a peu (<= 7)", () => {
    expect(pageItems(1, 5)).toEqual([1, 2, 3, 4, 5]);
  });

  it("ajoute des ellipses et les bornes pour beaucoup de pages", () => {
    expect(pageItems(7, 13)).toEqual([1, "ellipsis", 5, 6, 7, 8, 9, "ellipsis", 13]);
  });

  it("pas d'ellipse en début de liste si la page courante est proche du début", () => {
    const items = pageItems(1, 13);
    expect(items[0]).toBe(1);
    expect(items[1]).not.toBe("ellipsis");
    expect(items.at(-1)).toBe(13);
  });

  it("pas d'ellipse en fin de liste si la page courante est proche de la fin", () => {
    const items = pageItems(13, 13);
    expect(items.at(-1)).toBe(13);
    expect(items.at(-2)).not.toBe("ellipsis");
  });
});

describe("Pagination", () => {
  it("ne rend rien s'il n'y a qu'une page", () => {
    const { container } = render(
      <Pagination page={1} pageCount={1} onPageChange={vi.fn()} labels={labels} />,
    );
    expect(container).toBeEmptyDOMElement();
  });

  it("désactive précédent sur la première page et suivant sur la dernière", () => {
    render(<Pagination page={1} pageCount={3} onPageChange={vi.fn()} labels={labels} />);

    expect(screen.getByLabelText("Page précédente")).toBeDisabled();
    expect(screen.getByLabelText("Page suivante")).not.toBeDisabled();
  });

  it("marque la page courante avec aria-current", () => {
    render(<Pagination page={2} pageCount={3} onPageChange={vi.fn()} labels={labels} />);

    expect(screen.getByLabelText("Page 2")).toHaveAttribute("aria-current", "page");
    expect(screen.getByLabelText("Page 1")).not.toHaveAttribute("aria-current");
  });

  it("appelle onPageChange avec la bonne page", () => {
    const onPageChange = vi.fn();
    render(<Pagination page={2} pageCount={3} onPageChange={onPageChange} labels={labels} />);

    fireEvent.click(screen.getByLabelText("Page suivante"));
    expect(onPageChange).toHaveBeenCalledWith(3);

    fireEvent.click(screen.getByLabelText("Page 1"));
    expect(onPageChange).toHaveBeenCalledWith(1);
  });
});
