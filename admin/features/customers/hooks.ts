"use client";

import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { api, type Paginated, type QueryParams } from "@/lib/api";
import type { AdminOrderRow } from "@/features/orders/types";

import type { CustomerDetail, CustomerListResponse } from "./types";

export const customerKeys = {
  all: ["customers"] as const,
  lists: () => [...customerKeys.all, "list"] as const,
  list: (params: QueryParams) => [...customerKeys.lists(), params] as const,
  detail: (id: string) => [...customerKeys.all, "detail", id] as const,
  orders: (id: string, params: QueryParams) =>
    [...customerKeys.all, "orders", id, params] as const,
};

export function useCustomers(params: QueryParams) {
  return useQuery({
    queryKey: customerKeys.list(params),
    queryFn: ({ signal }) => api.get<CustomerListResponse>("admin/users", params, signal),
    placeholderData: keepPreviousData,
  });
}

export function useCustomer(id: string) {
  return useQuery({
    queryKey: customerKeys.detail(id),
    queryFn: ({ signal }) => api.get<CustomerDetail>(`admin/users/${id}`, undefined, signal),
  });
}

export function useCustomerOrders(id: string, params: QueryParams) {
  return useQuery({
    queryKey: customerKeys.orders(id, params),
    queryFn: ({ signal }) =>
      api.get<Paginated<AdminOrderRow>>(`admin/users/${id}/orders`, params, signal),
    placeholderData: keepPreviousData,
  });
}

/** Désactivation (sessions révoquées) ou réactivation d'un compte client. */
export function useSetCustomerActive(id: string) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ active, reason }: { active: boolean; reason?: string }) =>
      api.post<CustomerDetail>(
        `admin/users/${id}/${active ? "activate" : "deactivate"}`,
        active ? {} : { reason: reason ?? "" },
      ),
    onSuccess: (customer) => {
      queryClient.setQueryData(customerKeys.detail(id), customer);
      void queryClient.invalidateQueries({ queryKey: customerKeys.lists() });
    },
  });
}
