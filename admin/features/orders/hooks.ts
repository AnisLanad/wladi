"use client";

import {
  keepPreviousData,
  useMutation,
  useQuery,
  useQueryClient,
  type QueryClient,
} from "@tanstack/react-query";

import { api, type QueryParams } from "@/lib/api";

import type {
  AdminOrder,
  AdminReceiptRow,
  OrderListResponse,
  OrderStatus,
  ReceiptListResponse,
} from "./types";

export const orderKeys = {
  all: ["orders"] as const,
  lists: () => [...orderKeys.all, "list"] as const,
  list: (params: QueryParams) => [...orderKeys.lists(), params] as const,
  detail: (id: string) => [...orderKeys.all, "detail", id] as const,
  receipts: () => ["receipts"] as const,
  receiptList: (params: QueryParams) => [...orderKeys.receipts(), "list", params] as const,
};

export function useOrders(params: QueryParams) {
  return useQuery({
    queryKey: orderKeys.list(params),
    queryFn: ({ signal }) => api.get<OrderListResponse>("admin/orders", params, signal),
    placeholderData: keepPreviousData,
  });
}

export function useOrder(id: string) {
  return useQuery({
    queryKey: orderKeys.detail(id),
    queryFn: ({ signal }) => api.get<AdminOrder>(`admin/orders/${id}`, undefined, signal),
  });
}

/** Détail mis à jour en cache ; listes et file des reçus invalidées (compteurs). */
function storeOrder(queryClient: QueryClient, order: AdminOrder) {
  queryClient.setQueryData(orderKeys.detail(order.id), order);
  void queryClient.invalidateQueries({ queryKey: orderKeys.lists() });
  void queryClient.invalidateQueries({ queryKey: orderKeys.receipts() });
}

export type OrderAction =
  | { type: "confirm" }
  | { type: "cancel"; reason: string }
  | { type: "status"; status: OrderStatus; note?: string }
  | { type: "ship"; tracking_number: string };

export function useOrderAction(id: string) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (action: OrderAction) => {
      const path = `admin/orders/${id}`;
      switch (action.type) {
        case "confirm":
          return api.post<AdminOrder>(`${path}/confirm`);
        case "cancel":
          return api.post<AdminOrder>(`${path}/cancel`, { reason: action.reason });
        case "status":
          return api.post<AdminOrder>(`${path}/status`, {
            status: action.status,
            note: action.note ?? "",
          });
        case "ship":
          return api.post<AdminOrder>(`${path}/ship`, { tracking_number: action.tracking_number });
      }
    },
    onSuccess: (order) => storeOrder(queryClient, order),
  });
}

export function useReceipts(params: QueryParams) {
  return useQuery({
    queryKey: orderKeys.receiptList(params),
    queryFn: ({ signal }) => api.get<ReceiptListResponse>("admin/receipts", params, signal),
    placeholderData: keepPreviousData,
  });
}

export type ReceiptDecision = { id: number } & (
  { decision: "approve" } | { decision: "reject"; reason: string }
);

export function useReceiptDecision() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (input: ReceiptDecision) =>
      input.decision === "approve"
        ? api.post<AdminReceiptRow>(`admin/receipts/${input.id}/approve`)
        : api.post<AdminReceiptRow>(`admin/receipts/${input.id}/reject`, { reason: input.reason }),
    onSuccess: (receipt) => {
      void queryClient.invalidateQueries({ queryKey: orderKeys.receipts() });
      void queryClient.invalidateQueries({ queryKey: orderKeys.detail(receipt.order.id) });
      void queryClient.invalidateQueries({ queryKey: orderKeys.lists() });
    },
  });
}
