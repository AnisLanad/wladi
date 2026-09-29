import { http, HttpResponse } from "msw";

import type { CustomerDetail, CustomerRow } from "@/features/customers/types";
import type { AdminOrderRow } from "@/features/orders/types";

import { proxyUrl, server } from "../../msw/server";

export function customerRow(overrides: Partial<CustomerRow> = {}): CustomerRow {
  return {
    id: "c1",
    email: "sara@example.com",
    first_name: "Sara",
    last_name: "Benali",
    full_name: "Sara Benali",
    phone: "+213555111222",
    avatar_url: "",
    status: "active",
    is_active: true,
    is_verified: true,
    orders_count: 4,
    total_spent: "12500.00",
    last_order_at: "2026-09-20T10:00:00Z",
    last_login: "2026-09-25T08:00:00Z",
    created_at: "2026-01-10T09:00:00Z",
    ...overrides,
  };
}

export function customerDetail(overrides: Partial<CustomerDetail> = {}): CustomerDetail {
  return {
    ...customerRow(),
    birth_date: null,
    gender: "",
    deleted_at: null,
    stats: {
      orders: 4,
      delivered: 2,
      cancelled: 1,
      in_progress: 1,
      total_spent: "12500.00",
      average_order_value: "4166.67",
    },
    addresses: [
      {
        id: "a1",
        full_name: "Sara Benali",
        phone: "+213555111222",
        street: "12 rue Didouche",
        postcode: "16000",
        wilaya: "Alger",
        commune: "Alger Centre",
        is_default: true,
      },
    ],
    active_sessions: 2,
    ...overrides,
  };
}

export function orderRow(overrides: Partial<AdminOrderRow> = {}): AdminOrderRow {
  return {
    id: "o1",
    number: "LJ-0100",
    status: "delivered",
    status_label: "Livrée",
    payment_method: "cod",
    payment_status: "paid",
    total: "3000.00",
    currency: "DZD",
    item_count: 1,
    created_at: "2026-09-20T10:00:00Z",
    customer_name: "Sara Benali",
    customer_phone: "0555",
    customer_email: "sara@example.com",
    wilaya: "Alger",
    wilaya_code: 16,
    delivery_mode: "home",
    ...overrides,
  };
}

export function mockCustomerList(
  rows: CustomerRow[] = [customerRow()],
  counts: Record<string, number> = { all: 5, active: 3, inactive: 2 },
) {
  const requests: URL[] = [];
  server.use(
    http.get(proxyUrl("admin/users"), ({ request }) => {
      requests.push(new URL(request.url));
      return HttpResponse.json({
        data: rows,
        meta: { page: 1, limit: 10, total: rows.length, counts },
      });
    }),
  );
  return requests;
}

export function mockCustomerDetail(detail: CustomerDetail = customerDetail(), orders: AdminOrderRow[] = [orderRow()]) {
  server.use(
    http.get(proxyUrl(`admin/users/${detail.id}`), () => HttpResponse.json(detail)),
    http.get(proxyUrl(`admin/users/${detail.id}/orders`), () =>
      HttpResponse.json({ data: orders, meta: { page: 1, limit: 10, total: orders.length } }),
    ),
  );
}
