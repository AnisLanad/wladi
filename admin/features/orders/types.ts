import type { Paginated } from "@/lib/api";

export const ORDER_STATUSES = [
  "received",
  "confirmed",
  "preparing",
  "shipped",
  "out_for_delivery",
  "delivered",
  "cancelled",
] as const;
export type OrderStatus = (typeof ORDER_STATUSES)[number];

export const ORDER_TABS = ["all", "to_confirm", "confirmed", "delivered", "cancelled"] as const;
export type OrderTab = (typeof ORDER_TABS)[number];

export const PAYMENT_METHODS = ["cod", "bank_transfer"] as const;
export type PaymentMethod = (typeof PAYMENT_METHODS)[number];

export const PAYMENT_STATUSES = [
  "pending",
  "receipt_submitted",
  "approved",
  "rejected",
  "paid",
] as const;
export type PaymentStatus = (typeof PAYMENT_STATUSES)[number];

export const RECEIPT_TABS = ["all", "to_confirm", "confirmed", "rejected"] as const;
export type ReceiptTab = (typeof RECEIPT_TABS)[number];
export type ReceiptStatus = "pending" | "approved" | "rejected";

/** Ligne de `GET /api/admin/orders` (montants en chaînes « 4500.00 »). */
export type AdminOrderRow = {
  id: string;
  number: string;
  status: OrderStatus;
  status_label: string;
  payment_method: PaymentMethod;
  payment_status: PaymentStatus;
  total: string;
  currency: string;
  item_count: number;
  created_at: string;
  customer_name: string;
  customer_phone: string;
  customer_email: string;
  wilaya: string;
  wilaya_code: number | null;
  delivery_mode: "home" | "stopdesk" | "";
};

export type OrderListResponse = Paginated<AdminOrderRow> & {
  meta: { counts?: Partial<Record<OrderTab, number>> };
};

export type OrderItem = {
  id: number;
  product_id: string | null;
  product_slug: string;
  name: string;
  category: string;
  image: string | null;
  sku: string;
  options: Record<string, string>;
  size: string | null;
  color: string | null;
  quantity: number;
  unit_price: string;
  line_total: string;
  is_backorder: boolean;
};

export type OrderShipping = {
  first_name?: string;
  last_name?: string;
  phone?: string;
  wilaya?: { code: number; name: string };
  commune?: { id: number; name: string };
  postcode?: string;
  street?: string;
  mode?: "home" | "stopdesk";
  mode_label?: string;
  delivery_days?: string;
  stopdesk?: { id: string; name?: string; address?: string } | null;
};

export type Receipt = {
  id: number;
  status: ReceiptStatus;
  status_label: string;
  content_type: string;
  file_url: string;
  submitted_at: string;
  validated_at: string | null;
  validated_by: string | null;
  rejection_reason: string;
};

export type TimelineStep = {
  status: OrderStatus;
  label: string;
  at: string | null;
  done: boolean;
};

export type OrderActions = {
  confirm: boolean;
  cancel: boolean;
  next_statuses: OrderStatus[];
  can_ship: boolean;
  payment_blocked: boolean;
};

/** `GET /api/admin/orders/<id>`. */
export type AdminOrder = AdminOrderRow & {
  subtotal: string;
  discount: string;
  discount_label: string;
  shipping_fee: string;
  tax: string;
  items: OrderItem[];
  shipping: OrderShipping;
  delivery_service: string;
  tracking_number: string;
  notes: string;
  cancel_reason: string;
  cancel_reason_label: string;
  cancel_note: string;
  cancelled_by: "" | "customer" | "admin";
  cancelled_at: string | null;
  receipt: Receipt | null;
  receipts: Receipt[];
  timeline: TimelineStep[];
  history: {
    status: OrderStatus;
    status_label: string;
    note: string;
    changed_by: string | null;
    created_at: string;
  }[];
  customer: {
    id: string;
    email: string;
    name: string;
    phone: string;
    orders: number;
    delivered: number;
    cancelled: number;
  };
  actions: OrderActions;
};

/** Ligne de `GET /api/admin/receipts`. */
export type AdminReceiptRow = Receipt & { order: AdminOrderRow };

export type ReceiptListResponse = Paginated<AdminReceiptRow> & {
  meta: { counts?: Partial<Record<ReceiptTab, number>> };
};

/** `GET /api/admin/settings/payment`. */
export type PaymentSettings = {
  cod_enabled: boolean;
  bank_transfer_enabled: boolean;
  bank_name: string;
  ccp_account: string;
  rib: string;
  account_holder: string;
  receipt_validation_hours: number;
  updated_at: string;
  updated_by: string | null;
};
