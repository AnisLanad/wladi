"use client";

import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { api, type QueryParams } from "@/lib/api";

import type { AdminReview, ReviewListResponse } from "./types";

export const reviewKeys = {
  all: ["reviews"] as const,
  lists: () => [...reviewKeys.all, "list"] as const,
  list: (params: QueryParams) => [...reviewKeys.lists(), params] as const,
  detail: (id: number) => [...reviewKeys.all, "detail", id] as const,
};

export function useReviews(params: QueryParams) {
  return useQuery({
    queryKey: reviewKeys.list(params),
    queryFn: ({ signal }) => api.get<ReviewListResponse>("admin/reviews", params, signal),
    placeholderData: keepPreviousData,
  });
}

/** Avis ouvert depuis un lien (`/reviews?review=<id>`, alerte de la cloche). */
export function useReview(id: number | null) {
  return useQuery({
    queryKey: reviewKeys.detail(id ?? 0),
    queryFn: ({ signal }) => api.get<AdminReview>(`admin/reviews/${id}`, undefined, signal),
    enabled: id !== null,
  });
}

export type ReviewDecision = { id: number } & (
  { decision: "approve" } | { decision: "reject"; reason: string }
);

export function useReviewDecision() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (input: ReviewDecision) =>
      input.decision === "approve"
        ? api.post<AdminReview>(`admin/reviews/${input.id}/approve`)
        : api.post<AdminReview>(`admin/reviews/${input.id}/reject`, { reason: input.reason }),
    onSuccess: (review) => {
      queryClient.setQueryData(reviewKeys.detail(review.id), review);
      void queryClient.invalidateQueries({ queryKey: reviewKeys.lists() });
    },
  });
}

export function useDeleteReview() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (id: number) => api.delete(`admin/reviews/${id}`),
    onSuccess: (_, id) => {
      queryClient.removeQueries({ queryKey: reviewKeys.detail(id) });
      void queryClient.invalidateQueries({ queryKey: reviewKeys.lists() });
    },
  });
}
