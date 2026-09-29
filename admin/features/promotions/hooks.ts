"use client";

import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { api, type QueryParams } from "@/lib/api";

import type {
  AdminCoupon,
  AdminCouponDetail,
  AdminPromotion,
  CouponWrite,
  PeriodListResponse,
  PromotionWrite,
} from "./types";

export const promotionKeys = {
  coupons: ["coupons"] as const,
  couponLists: () => [...promotionKeys.coupons, "list"] as const,
  couponList: (params: QueryParams) => [...promotionKeys.couponLists(), params] as const,
  coupon: (id: number) => [...promotionKeys.coupons, "detail", id] as const,
  promotions: ["promotions"] as const,
  promotionLists: () => [...promotionKeys.promotions, "list"] as const,
  promotionList: (params: QueryParams) => [...promotionKeys.promotionLists(), params] as const,
  promotion: (id: number) => [...promotionKeys.promotions, "detail", id] as const,
};

// --- Codes promo ----------------------------------------------------------------

export function useCoupons(params: QueryParams) {
  return useQuery({
    queryKey: promotionKeys.couponList(params),
    queryFn: ({ signal }) =>
      api.get<PeriodListResponse<AdminCoupon>>("admin/coupons", params, signal),
    placeholderData: keepPreviousData,
  });
}

export function useCoupon(id: number | null) {
  return useQuery({
    queryKey: promotionKeys.coupon(id ?? 0),
    queryFn: ({ signal }) => api.get<AdminCouponDetail>(`admin/coupons/${id}`, undefined, signal),
    enabled: id !== null,
  });
}

export function useSaveCoupon() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ id, values }: { id?: number; values: Partial<CouponWrite> }) =>
      id
        ? api.patch<AdminCouponDetail>(`admin/coupons/${id}`, values)
        : api.post<AdminCouponDetail>("admin/coupons", values),
    onSuccess: (coupon) => {
      queryClient.setQueryData(promotionKeys.coupon(coupon.id), coupon);
      void queryClient.invalidateQueries({ queryKey: promotionKeys.couponLists() });
    },
  });
}

export function useDeleteCoupon() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: number) => api.delete(`admin/coupons/${id}`),
    onSuccess: (_, id) => {
      queryClient.removeQueries({ queryKey: promotionKeys.coupon(id) });
      void queryClient.invalidateQueries({ queryKey: promotionKeys.couponLists() });
    },
  });
}

// --- Promotions produit --------------------------------------------------------

export function usePromotions(params: QueryParams) {
  return useQuery({
    queryKey: promotionKeys.promotionList(params),
    queryFn: ({ signal }) =>
      api.get<PeriodListResponse<AdminPromotion>>("admin/promotions", params, signal),
    placeholderData: keepPreviousData,
  });
}

export function usePromotion(id: number | null) {
  return useQuery({
    queryKey: promotionKeys.promotion(id ?? 0),
    queryFn: ({ signal }) => api.get<AdminPromotion>(`admin/promotions/${id}`, undefined, signal),
    enabled: id !== null,
  });
}

/** Les prix des produits changent : le catalogue est aussi invalidé. */
function useInvalidatePromotionData() {
  const queryClient = useQueryClient();
  return () => {
    void queryClient.invalidateQueries({ queryKey: promotionKeys.promotionLists() });
    void queryClient.invalidateQueries({ queryKey: ["catalog"] });
  };
}

export function useSavePromotion() {
  const queryClient = useQueryClient();
  const invalidate = useInvalidatePromotionData();
  return useMutation({
    mutationFn: ({ id, values }: { id?: number; values: Partial<PromotionWrite> }) =>
      id
        ? api.patch<AdminPromotion>(`admin/promotions/${id}`, values)
        : api.post<AdminPromotion>("admin/promotions", values),
    onSuccess: (promotion) => {
      queryClient.setQueryData(promotionKeys.promotion(promotion.id), promotion);
      invalidate();
    },
  });
}

export function useDeletePromotion() {
  const queryClient = useQueryClient();
  const invalidate = useInvalidatePromotionData();
  return useMutation({
    mutationFn: (id: number) => api.delete(`admin/promotions/${id}`),
    onSuccess: (_, id) => {
      queryClient.removeQueries({ queryKey: promotionKeys.promotion(id) });
      invalidate();
    },
  });
}
