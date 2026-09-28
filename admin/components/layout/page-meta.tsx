"use client";

import { createContext, useContext, useEffect, useState, type ReactNode } from "react";

/**
 * Titre et fil d'Ariane du header. Par défaut déduits de l'URL ; une page
 * peut les surcharger (ex. `#CR000123` sur une fiche commande) avec `usePageMeta`.
 */
export type Crumb = { label: string; href?: string };
export type PageMeta = { title?: string; subtitle?: string; crumbs?: Crumb[] };

const PageMetaContext = createContext<{
  meta: PageMeta;
  setMeta: (meta: PageMeta) => void;
}>({ meta: {}, setMeta: () => undefined });

export function PageMetaProvider({ children }: { children: ReactNode }) {
  const [meta, setMeta] = useState<PageMeta>({});
  return <PageMetaContext.Provider value={{ meta, setMeta }}>{children}</PageMetaContext.Provider>;
}

export function usePageMetaValue() {
  return useContext(PageMetaContext).meta;
}

export function usePageMeta(meta: PageMeta) {
  const { setMeta } = useContext(PageMetaContext);
  const key = JSON.stringify(meta);
  useEffect(() => {
    setMeta(JSON.parse(key) as PageMeta);
    return () => setMeta({});
  }, [key, setMeta]);
}
