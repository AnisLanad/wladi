import type { ContentPage, SupportTicket } from "@/features/help/types";

export function page(overrides: Partial<ContentPage> = {}): ContentPage {
  return {
    id: 1,
    slug: "promo",
    title_fr: "Promo",
    title_en: "",
    body_fr: "Corps",
    body_en: "",
    is_published: true,
    is_system: false,
    position: 0,
    created_at: "2026-01-01T00:00:00Z",
    updated_at: "2026-01-02T10:00:00Z",
    ...overrides,
  };
}

export function ticket(overrides: Partial<SupportTicket> = {}): SupportTicket {
  return {
    id: 5,
    user: null,
    name: "Sara Ali",
    email: "sara@example.com",
    phone: "0555123456",
    subject: "order",
    subject_label: "Commande",
    order_number: "LJ-0042",
    message: "Ma commande est en retard",
    status: "open",
    admin_note: "",
    resolved_at: null,
    resolved_by_email: null,
    created_at: "2026-09-27T09:00:00Z",
    ...overrides,
  };
}

export function paged<T>(data: T[], extra: Record<string, unknown> = {}) {
  return { data, meta: { page: 1, limit: 10, total: data.length, ...extra } };
}
