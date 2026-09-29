export type AuditLogEntry = {
  id: number;
  actor: string | null;
  actor_email: string;
  action: string;
  target_type: string;
  target_id: string;
  target_label: string;
  changes: Record<string, unknown>;
  ip_address: string | null;
  created_at: string;
};

export type AuditLogFilters = {
  actions: string[];
  /** Préfixes d'action (`order` pour `order.*`). */
  domains: string[];
  actors: { id: string; email: string }[];
};

/** Filtres du journal stockés dans l'URL. */
export const AUDIT_FILTER_KEYS = ["domain", "action", "actor", "date_from", "date_to"] as const;
export type AuditFilterKey = (typeof AUDIT_FILTER_KEYS)[number];
