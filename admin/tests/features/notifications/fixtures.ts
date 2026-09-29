import { http, HttpResponse } from "msw";

import type {
  AudienceEstimate,
  NotificationTemplate,
  PushCampaign,
} from "@/features/notifications/types";

import { proxyUrl, server } from "../../msw/server";

export function campaign(overrides: Partial<PushCampaign> = {}): PushCampaign {
  return {
    id: 1,
    title: "Soldes d'été",
    body: "Jusqu'à -50 %",
    audience: "all",
    audience_params: {},
    language: "all",
    status: "sent",
    scheduled_at: null,
    sent_at: "2026-09-20T10:00:00Z",
    recipients_count: 120,
    pushed_count: 100,
    created_at: "2026-09-20T09:00:00Z",
    created_by: "admin@lajouzi.dz",
    ...overrides,
  };
}

export function template(overrides: Partial<NotificationTemplate> = {}): NotificationTemplate {
  return {
    id: 1,
    trigger: "confirmed",
    trigger_label: "Confirmée",
    channel: "push",
    title_fr: "Commande confirmée",
    title_en: "",
    message_fr: "Bonjour {client_name}, votre commande {order_id} est confirmée.",
    message_en: "",
    is_active: true,
    updated_at: "2026-09-01T10:00:00Z",
    updated_by: null,
    ...overrides,
  };
}

export const ESTIMATE: AudienceEstimate = { recipients: 42, devices: 30, push_enabled: true };

export const META = {
  page: 1,
  limit: 20,
  total: 1,
  variables: ["order_id", "client_name", "tracking_number", "total", "reason"],
  triggers: [],
};

export const WILAYAS = [
  { code: 16, name: "Alger", name_ar: "الجزائر", is_delivered: true },
  { code: 31, name: "Oran", name_ar: "وهران", is_delivered: true },
];

export const CATEGORIES = [
  { id: 3, parent: null, name: "Homme", slug: "homme", product_count: 4, children_count: 1 },
  { id: 4, parent: 3, name: "Chaussures", slug: "chaussures", product_count: 2, children_count: 0 },
  { id: 5, parent: null, name: "Femme", slug: "femme", product_count: 6, children_count: 0 },
];

/** Réponses communes du formulaire d'envoi (réglages boutique, wilayas, catégories). */
export function mockReferences() {
  server.use(
    http.get(proxyUrl("admin/settings/general"), () =>
      HttpResponse.json({ store_name: "Lajouzi" }),
    ),
    http.get(proxyUrl("admin/geo/wilayas"), () =>
      HttpResponse.json({ data: WILAYAS, meta: { page: 1, limit: 100, total: 2 } }),
    ),
    http.get(proxyUrl("admin/categories"), () =>
      HttpResponse.json({ data: CATEGORIES, meta: { page: 1, limit: 100, total: 3 } }),
    ),
  );
}
