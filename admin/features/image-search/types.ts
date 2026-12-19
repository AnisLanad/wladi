/** Types de l'API admin de la recherche par image (`/api/admin/image-search/*`, Module 16). JSON snake_case. */

/** `GET` / `PATCH /api/admin/image-search/settings`. */
export type ImageSearchSettings = {
  enabled: boolean;
  daily_user_limit: number;
  /** Plafond global de recherches facturées par jour (tous clients). */
  daily_search_limit: number;
  /** Clé OpenRouter présente dans le `.env` du serveur. */
  configured: boolean;
  /** Activée, configurée et catalogue indexé : ce que voient les clients. */
  available: boolean;
  /** Modèle principal puis modèle de secours. */
  models: string[];
  indexed_at: string | null;
  /** Recherches facturées aujourd'hui (comparées à `daily_search_limit`). */
  searches_today: number;
  /** Coût moyen observé d'une recherche facturée sur 30 jours (USD, chaîne décimale), estimation par défaut sinon. */
  estimated_cost_usd: string;
};

export type ImageSearchPeriodStats = {
  searches: number;
  /** Recherches facturées (hors cache et échecs). */
  paid: number;
  cache_hits: number;
  approximate: number;
  no_match: number;
  failed: number;
  users: number;
  cost_usd: number;
  index_cost_usd: number;
  avg_latency_ms: number | null;
};

/** Avancement de l'index des photos pour un modèle. */
export type ImageSearchIndexStatus = {
  model: string;
  total: number;
  indexed: number;
  pending: number;
  failed: number;
};

/** `GET /api/admin/image-search/stats`. */
export type ImageSearchStats = {
  today: ImageSearchPeriodStats;
  last_30_days: ImageSearchPeriodStats;
  index: ImageSearchIndexStatus[];
  /** Crédit du compte OpenRouter (USD), `null` si inconnu. */
  credits: { total_credits: number; total_usage: number; remaining: number } | null;
};

/** `POST /api/admin/image-search/reindex`. */
export type ImageSearchReindexResult = {
  reset: number;
  index: ImageSearchIndexStatus[];
};
