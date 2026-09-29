import { http, HttpResponse } from "msw";

import type {
  AdminCoupon,
  AdminCouponDetail,
  AdminPromotion,
  PeriodTab,
} from "@/features/promotions/types";

import { proxyUrl, server } from "../../msw/server";

export function couponRow(overrides: Partial<AdminCoupon> = {}): AdminCoupon {
  return {
    id: 1,
    code: "BACK2SCHOOL",
    name: "Back to school",
    description: "",
    type: "percent",
    value: "10.00",
    max_discount: null,
    min_order_amount: "3000.00",
    max_uses: 100,
    max_uses_per_user: 1,
    uses: 12,
    discount_total: "4500.00",
    starts_at: "2026-09-01T00:00:00Z",
    ends_at: "2026-10-31T00:00:00Z",
    is_active: true,
    is_public: true,
    status: "active",
    created_at: "2026-08-30T10:00:00Z",
    updated_at: "2026-08-30T10:00:00Z",
    ...overrides,
  };
}

export function couponDetail(overrides: Partial<AdminCouponDetail> = {}): AdminCouponDetail {
  return {
    ...couponRow(),
    stats: {
      uses: 12,
      customers: 9,
      discount_total: "4500.00",
      revenue: "58000.00",
      cancelled: 2,
      remaining: 88,
    },
    recent_redemptions: [
      {
        id: 1,
        order: { id: "o1", number: "CMD-2026-000042", status: "received", total: "3600.00" },
        customer: { id: "u1", name: "Amira Kaci", email: "amira@example.com" },
        amount: "400.00",
        created_at: "2026-09-20T10:00:00Z",
      },
    ],
    ...overrides,
  };
}

export function promotionRow(overrides: Partial<AdminPromotion> = {}): AdminPromotion {
  return {
    id: 3,
    name: "Summer sale",
    description: "30% OFF on selected items",
    discount_type: "percent",
    value: "30.00",
    label: "-30%",
    starts_at: "2026-09-01T00:00:00Z",
    ends_at: "2026-10-01T00:00:00Z",
    is_active: true,
    is_applied: true,
    status: "active",
    product_count: 2,
    created_at: "2026-08-30T10:00:00Z",
    updated_at: "2026-08-30T10:00:00Z",
    ...overrides,
  };
}

export const PERIOD_COUNTS: Partial<Record<PeriodTab, number>> = {
  all: 4,
  active: 1,
  scheduled: 1,
  expired: 1,
  inactive: 1,
};

/** Liste ; renvoie les requêtes reçues (paramètres). */
function mockList<T>(path: string, rows: T[], counts = PERIOD_COUNTS) {
  const requests: URL[] = [];
  server.use(
    http.get(proxyUrl(path), ({ request }) => {
      requests.push(new URL(request.url));
      return HttpResponse.json({
        data: rows,
        meta: { page: 1, limit: 20, total: rows.length, counts },
      });
    }),
  );
  return requests;
}

export const mockCouponList = (rows: AdminCoupon[] = [couponRow()], counts = PERIOD_COUNTS) =>
  mockList("admin/coupons", rows, counts);

export const mockPromotionList = (
  rows: AdminPromotion[] = [promotionRow()],
  counts = PERIOD_COUNTS,
) => mockList("admin/promotions", rows, counts);

export const PRODUCTS = [
  { id: "p1", name: "Tee coton", thumbnail: null, price: "1000.00", compare_at_price: null },
  { id: "p2", name: "Sac cuir", thumbnail: null, price: "5000.00", compare_at_price: "6000.00" },
];

/** Recherche de produits du sélecteur (filtre `q` côté mock). */
export function mockProducts(rows = PRODUCTS) {
  const requests: URL[] = [];
  server.use(
    http.get(proxyUrl("admin/products"), ({ request }) => {
      const url = new URL(request.url);
      requests.push(url);
      const q = (url.searchParams.get("q") ?? "").toLowerCase();
      const data = rows.filter((row) => row.name.toLowerCase().includes(q));
      return HttpResponse.json({
        data,
        meta: { page: 1, limit: 8, total: data.length, counts: {} },
      });
    }),
  );
  return requests;
}
