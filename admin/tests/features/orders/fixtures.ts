import { http, HttpResponse } from "msw";

import type {
  AdminOrder,
  AdminOrderRow,
  AdminReceiptRow,
  OrderActions,
  Receipt,
  TimelineStep,
} from "@/features/orders/types";

import { proxyUrl, server } from "../../msw/server";

export function orderRow(overrides: Partial<AdminOrderRow> = {}): AdminOrderRow {
  return {
    id: "o1",
    number: "CMD-2026-000001",
    status: "received",
    status_label: "Commande reçue",
    payment_method: "cod",
    payment_status: "pending",
    total: "2600.00",
    currency: "DZD",
    item_count: 2,
    created_at: "2026-09-27T10:00:00Z",
    customer_name: "Amine Benali",
    customer_phone: "+213550123456",
    customer_email: "amine@example.com",
    wilaya: "Alger",
    wilaya_code: 16,
    delivery_mode: "home",
    ...overrides,
  };
}

export const TIMELINE: TimelineStep[] = [
  { status: "received", label: "Commande reçue", at: "2026-09-27T10:00:00Z", done: true },
  { status: "confirmed", label: "Confirmée", at: null, done: false },
  { status: "preparing", label: "En préparation", at: null, done: false },
  { status: "shipped", label: "Expédiée", at: null, done: false },
  { status: "out_for_delivery", label: "En cours", at: null, done: false },
  { status: "delivered", label: "Livrée", at: null, done: false },
];

export function actions(overrides: Partial<OrderActions> = {}): OrderActions {
  return {
    confirm: true,
    cancel: true,
    next_statuses: ["confirmed"],
    can_ship: false,
    payment_blocked: false,
    ...overrides,
  };
}

export function receipt(overrides: Partial<Receipt> = {}): Receipt {
  return {
    id: 7,
    status: "pending",
    status_label: "À valider",
    content_type: "image/png",
    file_url: "http://localhost:3000/api/admin/receipts/7/file",
    submitted_at: "2026-09-27T11:00:00Z",
    validated_at: null,
    validated_by: null,
    rejection_reason: "",
    ...overrides,
  };
}

export function order(overrides: Partial<AdminOrder> = {}): AdminOrder {
  return {
    ...orderRow(),
    subtotal: "2000.00",
    discount: "0.00",
    discount_label: "",
    shipping_fee: "600.00",
    tax: "0.00",
    items: [
      {
        id: 1,
        product_id: "p1",
        product_slug: "t-shirt",
        name: "T-shirt",
        category: "Homme",
        image: null,
        sku: "TS-1",
        options: { size: "M", color: "Noir" },
        size: "M",
        color: "Noir",
        quantity: 2,
        unit_price: "1000.00",
        line_total: "2000.00",
        is_backorder: false,
      },
    ],
    shipping: {
      street: "12 rue Didouche",
      commune: { id: 1, name: "Alger Centre" },
      wilaya: { code: 16, name: "Alger" },
      postcode: "16000",
      mode: "home",
    },
    delivery_service: "yalidine",
    tracking_number: "",
    notes: "",
    cancel_reason: "",
    cancel_reason_label: "",
    cancel_note: "",
    cancelled_by: "",
    cancelled_at: null,
    receipt: null,
    receipts: [],
    timeline: TIMELINE,
    history: [],
    customer: {
      id: "u1",
      email: "amine@example.com",
      name: "Amine Benali",
      phone: "+213550123456",
      orders: 3,
      delivered: 1,
      cancelled: 0,
    },
    actions: actions(),
    ...overrides,
  };
}

export function receiptRow(overrides: Partial<AdminReceiptRow> = {}): AdminReceiptRow {
  return {
    ...receipt(),
    order: orderRow({ payment_method: "bank_transfer", payment_status: "receipt_submitted" }),
    ...overrides,
  };
}

/** `useWilayas` est appelé par la feuille de filtres. */
export function mockWilayas() {
  server.use(
    http.get(proxyUrl("admin/geo/wilayas"), () =>
      HttpResponse.json({
        data: [
          { code: 16, name: "Alger", name_ar: "", is_delivered: true },
          { code: 31, name: "Oran", name_ar: "", is_delivered: true },
        ],
        meta: { page: 1, limit: 58, total: 2 },
      }),
    ),
  );
}
