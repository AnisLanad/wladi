import { renderHook } from "@testing-library/react";
import { beforeEach, describe, expect, it } from "vitest";

import { useTableUrlState } from "@/components/data-table/use-table-url-state";

import { navigationState, routerMock } from "../setup";

describe("useTableUrlState", () => {
  beforeEach(() => {
    navigationState.pathname = "/activity";
    navigationState.searchParams = new URLSearchParams();
  });

  it("lit page/sort/q/filtres depuis l'URL", () => {
    navigationState.searchParams = new URLSearchParams("page=3&sort=-created_at&q=amine&action=settings.update");

    const { result } = renderHook(() =>
      useTableUrlState({ defaultSort: "-created_at", filterKeys: ["action"] }),
    );

    expect(result.current.page).toBe(3);
    expect(result.current.sort).toBe("-created_at");
    expect(result.current.q).toBe("amine");
    expect(result.current.filters).toEqual({ action: "settings.update" });
  });

  it("setQuery remet la page à 1 (retire le param page)", () => {
    navigationState.searchParams = new URLSearchParams("page=3");
    const { result } = renderHook(() => useTableUrlState());

    result.current.setQuery("amine");

    expect(routerMock.replace).toHaveBeenCalledWith("/activity?q=amine", { scroll: false });
  });

  it("setPage met à jour le param page (absent si page 1)", () => {
    const { result } = renderHook(() => useTableUrlState());

    result.current.setPage(2);
    expect(routerMock.replace).toHaveBeenLastCalledWith("/activity?page=2", { scroll: false });

    result.current.setPage(1);
    expect(routerMock.replace).toHaveBeenLastCalledWith("/activity", { scroll: false });
  });

  it("setSort retire le param quand il revient au tri par défaut", () => {
    navigationState.searchParams = new URLSearchParams("sort=action");
    const { result } = renderHook(() => useTableUrlState({ defaultSort: "-created_at" }));

    result.current.setSort("-created_at");

    expect(routerMock.replace).toHaveBeenLastCalledWith("/activity", { scroll: false });
  });

  it("setSort pose le nouveau tri s'il diffère du défaut", () => {
    const { result } = renderHook(() => useTableUrlState({ defaultSort: "-created_at" }));

    result.current.setSort("action");

    expect(routerMock.replace).toHaveBeenLastCalledWith("/activity?sort=action", {
      scroll: false,
    });
  });
});
