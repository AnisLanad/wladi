export type AdminPreferences = {
  notify_new_orders: boolean;
  notify_pending_receipts: boolean;
  notify_stock_alerts: boolean;
  notify_weekly_reports: boolean;
};

export type DeviceSession = {
  id: string;
  user_agent: string;
  ip_address: string | null;
  created_at: string;
  last_seen_at: string;
  is_current: boolean;
};

export const PREFERENCE_KEYS = [
  "notify_new_orders",
  "notify_pending_receipts",
  "notify_stock_alerts",
  "notify_weekly_reports",
] as const satisfies readonly (keyof AdminPreferences)[];
