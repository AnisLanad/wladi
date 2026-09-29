"use client";

import {
  keepPreviousData,
  useMutation,
  useQuery,
  useQueryClient,
  type QueryClient,
} from "@tanstack/react-query";

import { api, toFormData, type Paginated, type QueryParams } from "@/lib/api";

import type {
  AdminCategory,
  AdminColor,
  AdminProduct,
  BulkAction,
  BulkResult,
  ProductAttribute,
  ProductImage,
  ProductListResponse,
  ProductVariant,
  ProductWrite,
  ReferenceResource,
  StockAlerts,
  VariantWrite,
} from "./types";

export const catalogKeys = {
  all: ["catalog"] as const,
  products: () => [...catalogKeys.all, "products"] as const,
  productList: (params: QueryParams) => [...catalogKeys.products(), "list", params] as const,
  product: (id: string) => [...catalogKeys.products(), "detail", id] as const,
  reference: (resource: ReferenceResource) => [...catalogKeys.all, resource] as const,
  referenceList: (resource: ReferenceResource, params: QueryParams) =>
    [...catalogKeys.reference(resource), "list", params] as const,
  referenceAll: (resource: ReferenceResource) =>
    [...catalogKeys.reference(resource), "all"] as const,
  stockAlerts: () => [...catalogKeys.products(), "stock-alerts"] as const,
};

// --- Alertes stock (Module 8) -----------------------------------------------------

export function useStockAlerts() {
  return useQuery({
    queryKey: catalogKeys.stockAlerts(),
    queryFn: ({ signal }) => api.get<StockAlerts>("admin/stock-alerts", undefined, signal),
    staleTime: 60_000,
  });
}

// --- Produits -------------------------------------------------------------------

export function useProducts(params: QueryParams) {
  return useQuery({
    queryKey: catalogKeys.productList(params),
    queryFn: ({ signal }) => api.get<ProductListResponse>("admin/products", params, signal),
    placeholderData: keepPreviousData,
  });
}

export function useProduct(id: string | undefined) {
  return useQuery({
    queryKey: catalogKeys.product(id ?? ""),
    queryFn: ({ signal }) => api.get<AdminProduct>(`admin/products/${id}`, undefined, signal),
    enabled: Boolean(id),
  });
}

/** Met à jour le détail en cache et invalide les listes (compteurs, lignes). */
function storeProduct(queryClient: QueryClient, product: AdminProduct) {
  queryClient.setQueryData(catalogKeys.product(product.id), product);
  void queryClient.invalidateQueries({ queryKey: [...catalogKeys.products(), "list"] });
}

/** Les sous-ressources (images, variantes…) changent la complétion : on relit le produit. */
function refreshProduct(queryClient: QueryClient, id: string) {
  void queryClient.invalidateQueries({ queryKey: catalogKeys.product(id) });
  void queryClient.invalidateQueries({ queryKey: [...catalogKeys.products(), "list"] });
}

export function useCreateProduct() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (body: ProductWrite) => api.post<AdminProduct>("admin/products", body),
    onSuccess: (product) => storeProduct(queryClient, product),
  });
}

export function useUpdateProduct(id: string) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (body: ProductWrite) => api.patch<AdminProduct>(`admin/products/${id}`, body),
    onSuccess: (product) => storeProduct(queryClient, product),
  });
}

export type StatusAction = "publish" | "unpublish" | "archive";

export function useProductStatus(id: string) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (action: StatusAction) => api.post<AdminProduct>(`admin/products/${id}/${action}`),
    onSuccess: (product) => storeProduct(queryClient, product),
  });
}

export function useDeleteProduct() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => api.delete(`admin/products/${id}`),
    onSuccess: (_, id) => {
      queryClient.removeQueries({ queryKey: catalogKeys.product(id) });
      void queryClient.invalidateQueries({ queryKey: [...catalogKeys.products(), "list"] });
    },
  });
}

export function useBulkProducts() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (body: { ids: string[]; action: BulkAction }) =>
      api.post<BulkResult>("admin/products/bulk", body),
    onSettled: () => queryClient.invalidateQueries({ queryKey: catalogKeys.products() }),
  });
}

export function useUploadImages(id: string) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (files: File[]) => {
      const form = new FormData();
      files.forEach((file) => form.append("images", file));
      return api.post<{ data: ProductImage[] }>(`admin/products/${id}/images`, form);
    },
    onSettled: () => refreshProduct(queryClient, id),
  });
}

export function useReorderImages(id: string) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (ids: number[]) =>
      api.post<{ data: ProductImage[] }>(`admin/products/${id}/images/reorder`, { ids }),
    onSettled: () => refreshProduct(queryClient, id),
  });
}

export function useDeleteImage(id: string) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (imageId: number) => api.delete(`admin/products/${id}/images/${imageId}`),
    onSettled: () => refreshProduct(queryClient, id),
  });
}

export function useSaveAttributes(id: string) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (items: { name: string; value: string }[]) =>
      api.put<{ data: ProductAttribute[] }>(`admin/products/${id}/attributes`, items),
    onSuccess: () => refreshProduct(queryClient, id),
  });
}

export function useSaveVariants(id: string) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (items: VariantWrite[]) =>
      api.put<{ data: ProductVariant[] }>(`admin/products/${id}/variants`, items),
    onSuccess: () => refreshProduct(queryClient, id),
  });
}

// --- Référentiels (catégories, marques, couleurs, bannières, bandeaux) ------------

const MAX_LIMIT = 100;

/** Lit toutes les pages d'un référentiel (listes courtes : sélecteurs, arbre des catégories). */
async function fetchAll<T>(path: string, signal?: AbortSignal): Promise<T[]> {
  const items: T[] = [];
  for (let page = 1; page < 50; page += 1) {
    const response = await api.get<Paginated<T>>(path, { page, limit: MAX_LIMIT }, signal);
    items.push(...response.data);
    if (items.length >= response.meta.total || response.data.length === 0) break;
  }
  return items;
}

export function useReferenceList<T>(resource: ReferenceResource, params: QueryParams) {
  return useQuery({
    queryKey: catalogKeys.referenceList(resource, params),
    queryFn: ({ signal }) => api.get<Paginated<T>>(`admin/${resource}`, params, signal),
    placeholderData: keepPreviousData,
  });
}

export function useAllReferences<T>(resource: ReferenceResource) {
  return useQuery({
    queryKey: catalogKeys.referenceAll(resource),
    queryFn: ({ signal }) => fetchAll<T>(`admin/${resource}`, signal),
    staleTime: 60_000,
  });
}

export const useAllCategories = () => useAllReferences<AdminCategory>("categories");
export const useAllColors = () => useAllReferences<AdminColor>("colors");

/**
 * Création / modification d'un élément de référentiel. Multipart seulement si
 * un fichier est envoyé ; `null` retire l'image en JSON.
 */
export function useSaveReference<T>(resource: ReferenceResource) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, values }: { id?: number; values: Record<string, unknown> }) => {
      const hasFile = Object.values(values).some((value) => value instanceof File);
      const body = hasFile ? toFormData(values) : values;
      return id === undefined
        ? api.post<T>(`admin/${resource}`, body)
        : api.patch<T>(`admin/${resource}/${id}`, body);
    },
    onSuccess: () => queryClient.invalidateQueries({ queryKey: catalogKeys.reference(resource) }),
  });
}

export function useDeleteReference(resource: ReferenceResource) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: number) => api.delete(`admin/${resource}/${id}`),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: catalogKeys.reference(resource) }),
  });
}
