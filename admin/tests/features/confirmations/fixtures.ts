import type {
  CallAttempt,
  ConfirmationDetail,
  ConfirmationRow,
} from "@/features/confirmations/types";

import { order, orderRow } from "../orders/fixtures";

export function confirmationRow(overrides: Partial<ConfirmationRow> = {}): ConfirmationRow {
  return {
    ...orderRow(),
    confirmation_status: "waiting",
    confirmation_attempts: 0,
    next_callback_at: null,
    last_result: null,
    last_call_at: null,
    locked_by: null,
    ...overrides,
  };
}

export function attempt(overrides: Partial<CallAttempt> = {}): CallAttempt {
  return {
    id: 1,
    result: "unreachable",
    result_label: "Injoignable",
    notes: "",
    callback_at: null,
    admin: "admin@lajouzi.dz",
    created_at: "2026-09-27T12:00:00Z",
    ...overrides,
  };
}

export function confirmationDetail(
  overrides: Partial<ConfirmationDetail> = {},
): ConfirmationDetail {
  return {
    ...order({
      shipping: {
        first_name: "Amine",
        last_name: "Benali",
        phone: "+213550123456",
        street: "12 rue Didouche",
        commune: { id: 1, name: "Alger Centre" },
        wilaya: { code: 16, name: "Alger" },
        postcode: "16000",
        mode: "home",
        mode_label: "À domicile",
      },
    }),
    confirmation_status: "waiting",
    confirmation_attempts: 0,
    next_callback_at: null,
    last_result: null,
    last_call_at: null,
    locked_by: null,
    attempts: [],
    version: "2026-09-27T10:00:00Z",
    workflow: { max_attempts_before_cancellation: 3 },
    ...overrides,
  } as ConfirmationDetail;
}
