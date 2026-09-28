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

/** Actions connues (filtre) ; les modules suivants ajoutent les leurs. */
export const AUDIT_ACTIONS = [
  "settings.update",
  "profile.update",
  "profile.password_change",
  "session.revoke",
  "account.delete",
] as const;
