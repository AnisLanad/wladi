import type { Paginated } from "@/lib/api";

import type { AdminOrder, AdminOrderRow } from "@/features/orders/types";

export const CONFIRMATION_TABS = ["all", "waiting", "confirmed", "cancelled", "reminders"] as const;
export type ConfirmationTab = (typeof CONFIRMATION_TABS)[number];

/** Résultats d'appel de la maquette « Order to be confirmed » (6 valeurs). */
export const CALL_RESULTS = [
  "confirmed",
  "cancelled_by_client",
  "unreachable",
  "wrong_number",
  "callback_requested",
  "address_change_requested",
] as const;
export type CallResult = (typeof CALL_RESULTS)[number];

export type ConfirmationStatus = "waiting" | "reminder" | "confirmed" | "cancelled";

/** Ligne de `GET /api/admin/confirmations`. */
export type ConfirmationRow = AdminOrderRow & {
  confirmation_status: ConfirmationStatus;
  confirmation_attempts: number;
  next_callback_at: string | null;
  last_result: CallResult | null;
  last_call_at: string | null;
  locked_by: string | null;
};

export type ConfirmationListResponse = Paginated<ConfirmationRow> & {
  meta: {
    counts?: Partial<Record<ConfirmationTab, number>>;
    reminders_due?: number;
    treated_session?: number;
  };
};

export type CallAttempt = {
  id: number;
  result: CallResult;
  result_label: string;
  notes: string;
  callback_at: string | null;
  admin: string | null;
  created_at: string;
};

/** `GET /api/admin/confirmations/<id>` : fiche commande + file d'appels. */
export type ConfirmationDetail = AdminOrder &
  Omit<ConfirmationRow, keyof AdminOrderRow> & {
    attempts: CallAttempt[];
    /** `updated_at` de la commande, renvoyé avec le résultat (verrouillage optimiste). */
    version: string;
    workflow: { max_attempts_before_cancellation: number };
  };

/** `GET /api/admin/confirmations/next`. */
export type NextConfirmation = { order: ConfirmationDetail | null; remaining: number };

export type AddressChange = {
  first_name: string;
  last_name: string;
  phone: string;
  wilaya_code: number;
  commune_id: number;
  street: string;
  postcode: string;
};

export type CallResultPayload = {
  result: CallResult;
  notes: string;
  callback_at?: string | null;
  address?: AddressChange | null;
  confirm_after_update?: boolean;
  version?: string;
};

export type Commune = { id: number; name: string; name_ar: string; wilaya: number };
