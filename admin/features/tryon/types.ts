import type { TryOnSlot } from "@/features/catalog/types";

/** Types de l'API d'essayage virtuel admin (`/api/admin/tryon/*`, Module 15). JSON snake_case. */

/** `GET` / `PATCH /api/admin/tryon/settings`. */
export type TryOnSettings = {
  enabled: boolean;
  daily_user_limit: number;
  /** USD, chaîne décimale (« 1.00 »). */
  daily_budget_usd: string;
  /** Clé OpenRouter présente dans le `.env` du serveur. */
  configured: boolean;
  /** Activé, configuré : ce que voient les clients. */
  available: boolean;
  model: string;
  fallback_model: string;
  estimated_cost_usd: string;
  worker_alive: boolean;
  worker_seen_at: string | null;
};

export type TryOnPeriodStats = {
  requests: number;
  cache_hits: number;
  /** 0 à 1. */
  cache_hit_rate: number;
  users: number;
  generations: number;
  failures: number;
  cost_usd: string;
  avg_latency_ms: number | null;
};

export type TryOnRecentRender = {
  id: string;
  image_url: string | null;
  mannequin: string;
  items: { name: string; slot: TryOnSlot }[];
  model: string;
  cost_usd: string;
  latency_ms: number | null;
  hit_count: number;
  completed_at: string | null;
};

/** `GET /api/admin/tryon/stats`. */
export type TryOnStats = {
  today: TryOnPeriodStats;
  last_30_days: TryOnPeriodStats;
  spent_today_usd: string;
  daily_budget_usd: string;
  in_progress: number;
  /** Crédit du compte OpenRouter (USD), `null` si inconnu. */
  credits: { total_credits: number; total_usage: number; remaining: number } | null;
  recent: TryOnRecentRender[];
};

export type TryOnReportStatus = "open" | "kept" | "withdrawn";
export type TryOnReportReason = "inappropriate" | "distorted" | "inaccurate" | "other";

/** Image IA signalée par un client (`/api/admin/tryon/reports`). */
export type TryOnReport = {
  id: number;
  status: TryOnReportStatus;
  reason: TryOnReportReason;
  reason_label: string;
  comment: string;
  customer: { id: string; name: string; email: string };
  render: {
    id: string;
    /** `null` une fois l'image retirée. */
    image_url: string | null;
    mannequin: string;
    items: { name: string; slot: TryOnSlot }[];
  };
  created_at: string;
  resolved_at: string | null;
  resolved_by: string | null;
};

export const TRYON_REPORT_TABS = ["open", "handled", "all"] as const;
export type TryOnReportTab = (typeof TRYON_REPORT_TABS)[number];

export type TryOnReportListResponse = {
  data: TryOnReport[];
  meta: { page: number; limit: number; total: number; counts: Record<TryOnReportTab, number> };
};
