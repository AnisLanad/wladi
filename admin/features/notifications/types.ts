export type AdminNotificationKind =
  "new_order" | "pending_receipt" | "stock_alert" | "weekly_report" | "system";

export type AdminNotification = {
  id: number;
  kind: AdminNotificationKind;
  title: string;
  body: string;
  link: string;
  is_read: boolean;
  read_at: string | null;
  created_at: string;
};
