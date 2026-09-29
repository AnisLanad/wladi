import { http, HttpResponse } from "msw";

import type { AdminReview, ReviewTab } from "@/features/reviews/types";

import { proxyUrl, server } from "../../msw/server";

export function reviewRow(overrides: Partial<AdminReview> = {}): AdminReview {
  return {
    id: 5,
    product: { id: "p1", name: "Robe rouge", slug: "robe-rouge", thumbnail: null },
    customer: {
      id: "u1",
      name: "Amira Kaci",
      email: "amira@example.com",
      phone: "+213550123456",
    },
    order: { id: "o1", number: "CMD-2026-000001" },
    rating: 4,
    title: "Très joli",
    comment: "Belle robe, taille conforme.",
    images: [],
    status: "pending",
    status_label: "En attente",
    rejection_reason: "",
    created_at: "2026-09-27T10:00:00Z",
    updated_at: "2026-09-27T10:00:00Z",
    moderated_at: null,
    moderated_by: null,
    ...overrides,
  };
}

export const COUNTS: Partial<Record<ReviewTab, number>> = {
  all: 4,
  pending: 2,
  approved: 1,
  rejected: 1,
};

/** Liste admin ; renvoie les requêtes reçues (pour vérifier les paramètres). */
export function mockReviewList(rows: AdminReview[] = [reviewRow()], counts = COUNTS) {
  const requests: URL[] = [];
  server.use(
    http.get(proxyUrl("admin/reviews"), ({ request }) => {
      requests.push(new URL(request.url));
      return HttpResponse.json({
        data: rows,
        meta: { page: 1, limit: 20, total: rows.length, counts },
      });
    }),
  );
  return requests;
}
