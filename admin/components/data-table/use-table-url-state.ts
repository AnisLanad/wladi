"use client";

import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { useCallback, useMemo } from "react";

import type { QueryParams } from "@/lib/api";

export type TableUrlState = {
  page: number;
  limit: number;
  sort: string;
  q: string;
  filters: Record<string, string>;
};

/**
 * État d'une liste admin stocké dans l'URL (`?page=&sort=&q=&<filtres>`) pour
 * être partageable. Tout changement de recherche, tri ou filtre revient à la page 1.
 */
export function useTableUrlState({
  defaultSort = "",
  limit = 10,
  filterKeys = [],
}: { defaultSort?: string; limit?: number; filterKeys?: string[] } = {}) {
  const router = useRouter();
  const pathname = usePathname();
  const searchParams = useSearchParams();
  const filterKey = filterKeys.join(",");

  const state = useMemo<TableUrlState>(() => {
    const page = Number(searchParams.get("page"));
    const keys = filterKey ? filterKey.split(",") : [];
    return {
      page: Number.isInteger(page) && page > 0 ? page : 1,
      limit,
      sort: searchParams.get("sort") ?? defaultSort,
      q: searchParams.get("q") ?? "",
      filters: Object.fromEntries(
        keys.map((key) => [key, searchParams.get(key) ?? ""]).filter(([, value]) => value),
      ),
    };
  }, [searchParams, defaultSort, limit, filterKey]);

  const update = useCallback(
    (changes: Record<string, string | number | null>, resetPage = true) => {
      const next = new URLSearchParams(searchParams.toString());
      for (const [key, value] of Object.entries(changes)) {
        if (value === null || value === "") next.delete(key);
        else next.set(key, String(value));
      }
      if (resetPage && !("page" in changes)) next.delete("page");
      const query = next.toString();
      router.replace(query ? `${pathname}?${query}` : pathname, { scroll: false });
    },
    [router, pathname, searchParams],
  );

  const setPage = useCallback(
    (page: number) => update({ page: page > 1 ? page : null }, false),
    [update],
  );
  const setSort = useCallback(
    (sort: string) => update({ sort: sort === defaultSort ? null : sort || null }),
    [update, defaultSort],
  );
  const setQuery = useCallback((q: string) => update({ q: q || null }), [update]);
  const setFilters = useCallback(
    (filters: Record<string, string>) => {
      const keys = filterKey ? filterKey.split(",") : [];
      update(Object.fromEntries(keys.map((key) => [key, filters[key] || null])));
    },
    [update, filterKey],
  );

  /** Paramètres envoyés à l'API (`?page=&limit=&sort=&q=&...`). */
  const params: QueryParams = useMemo(
    () => ({
      page: state.page,
      limit: state.limit,
      sort: state.sort,
      q: state.q,
      ...state.filters,
    }),
    [state],
  );

  return { ...state, params, setPage, setSort, setQuery, setFilters };
}
