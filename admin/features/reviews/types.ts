import type { Paginated } from "@/lib/api";

export const REVIEW_TABS = ["all", "pending", "approved", "rejected"] as const;
export type ReviewTab = (typeof REVIEW_TABS)[number];
export type ReviewStatus = "pending" | "approved" | "rejected";

/** Ligne de `GET /api/admin/reviews` (et réponse des actions de modération). */
export type AdminReview = {
  id: number;
  product: { id: string; name: string; slug: string; thumbnail: string | null };
  customer: { id: string; name: string; email: string; phone: string };
  order: { id: string; number: string } | null;
  rating: number;
  title: string;
  comment: string;
  images: string[];
  status: ReviewStatus;
  status_label: string;
  rejection_reason: string;
  created_at: string;
  updated_at: string;
  moderated_at: string | null;
  moderated_by: string | null;
};

export type ReviewListResponse = Paginated<AdminReview> & {
  meta: { counts?: Partial<Record<ReviewTab, number>> };
};
