import { http, HttpResponse } from "msw";

import type { DashboardData, StatsData } from "@/features/dashboard/types";

import { proxyUrl, server } from "../../msw/server";

export function orderRow(
  overrides: Partial<DashboardData["recent_orders"][number]> = {},
): DashboardData["recent_orders"][number] {
  return {
    id: "o1",
    number: "LJ-0001",
    status: "received",
    status_label: "Reçue",
    payment_method: "cod",
    payment_status: "pending",
    total: "4500.00",
    currency: "DZD",
    item_count: 2,
    created_at: "2026-09-28T10:00:00Z",
    customer_name: "Sara Benali",
    customer_phone: "0555000000",
    customer_email: "sara@example.com",
    wilaya: "Alger",
    wilaya_code: 16,
    delivery_mode: "home",
    delivery_mode_label: "À domicile",
    ...overrides,
  };
}

export function dashboardData(overrides: Partial<DashboardData> = {}): DashboardData {
  return {
    period: {
      key: "week",
      from: "2026-09-22",
      to: "2026-09-28",
      days: 7,
      previous_from: "2026-09-15",
      previous_to: "2026-09-21",
    },
    currency: "DZD",
    kpis: {
      revenue: { value: "12345.00", previous: "10000.00", delta: 23.5 },
      orders_today: { value: 8, previous: 5, delta: 60 },
      confirmation_rate: { value: 72.5, previous: 70, delta: 2.5, confirmed: 29, received: 40 },
      total_transactions: { value: "50000.00", previous: "40000.00", delta: -3.6, count: 12 },
    },
    recent_orders: [orderRow(), orderRow({ id: "o2", number: "LJ-0002", delivery_mode: "stopdesk" })],
    pending_alerts: {
      orders_to_confirm: { count: 8, overdue: 3, deadline_hours: 24 },
      receipts_pending: { count: 2, overdue: 0, deadline_hours: 24 },
      products_out_of_stock: {
        count: 2,
        products: [
          { id: "p1", name: "T-shirt Noir", stock: 0, status: "published" },
          { id: "p2", name: "Casquette", stock: 0, status: "published" },
        ],
      },
      products_low_stock: { count: 0, threshold: 5 },
    },
    ...overrides,
  };
}

export function statsData(days = 7, overrides: Partial<StatsData> = {}): StatsData {
  return {
    range: { from: "2026-09-22", to: "2026-09-28" },
    currency: "DZD",
    totals: {
      revenue: "1000.00",
      transactions: "2000.00",
      orders: 5,
      delivered: 2,
      cancelled: 1,
      average_order_value: "400.00",
    },
    revenue_by_day: Array.from({ length: days }, (_, i) => ({
      date: `2026-09-${String(i + 1).padStart(2, "0")}`,
      revenue: String((i + 1) * 100),
      transactions: String((i + 1) * 300),
      orders: i,
    })),
    orders_by_status: [],
    top_products: [],
    new_customers: 3,
    confirmation_rate: 50,
    cancellation_rate: 10,
    sales_by_wilaya: [],
    ...overrides,
  };
}

export function mockDashboard(data: DashboardData = dashboardData(), stats: StatsData = statsData()) {
  const urls: URL[] = [];
  server.use(
    http.get(proxyUrl("admin/dashboard"), ({ request }) => {
      urls.push(new URL(request.url));
      return HttpResponse.json(data);
    }),
    http.get(proxyUrl("admin/stats"), () => HttpResponse.json(stats)),
  );
  return urls;
}
