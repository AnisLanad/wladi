import type { AdminOrderRow, OrderStatus } from "@/features/orders/types";

export const PERIODS = ["week", "month", "custom"] as const;
export type PeriodKey = (typeof PERIODS)[number];

export type DashboardPeriod = {
  key: PeriodKey;
  from: string;
  to: string;
  days: number;
  previous_from: string;
  previous_to: string;
};

/** `delta` : variation en % vs période précédente (`null` si la précédente vaut 0). */
export type Kpi<T> = { value: T; previous: T; delta: number | null };

export type DashboardData = {
  period: DashboardPeriod;
  currency: string;
  kpis: {
    revenue: Kpi<string>;
    orders_today: Kpi<number>;
    /** `delta` en points de pourcentage. */
    confirmation_rate: Kpi<number> & { confirmed: number; received: number };
    total_transactions: Kpi<string> & { count: number };
  };
  recent_orders: (AdminOrderRow & { delivery_mode_label: string })[];
  pending_alerts: {
    orders_to_confirm: { count: number; overdue: number; deadline_hours: number };
    receipts_pending: { count: number; overdue: number; deadline_hours: number };
    products_out_of_stock: {
      count: number;
      products: { id: string; name: string; stock: number; status: string }[];
    };
    products_low_stock: { count: number; threshold: number };
  };
};

export type StatsData = {
  range: { from: string; to: string };
  currency: string;
  totals: {
    revenue: string;
    transactions: string;
    orders: number;
    delivered: number;
    cancelled: number;
    average_order_value: string;
  };
  revenue_by_day: { date: string; revenue: string; transactions: string; orders: number }[];
  orders_by_status: { status: OrderStatus; label: string; count: number }[];
  top_products: {
    product_id: string | null;
    name: string;
    quantity: number;
    revenue: string;
    orders: number;
  }[];
  new_customers: number;
  confirmation_rate: number;
  cancellation_rate: number;
  sales_by_wilaya: { wilaya_code: number | null; wilaya: string; orders: number; revenue: string }[];
};

export type DashboardQuery = { period: PeriodKey; from?: string; to?: string };
