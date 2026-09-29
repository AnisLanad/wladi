export type AdminNotificationKind =
  "new_order" | "pending_receipt" | "stock_alert" | "confirmation" | "weekly_report" | "system";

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

// --- Campagnes push (Notifications › Push notifications) -----------------------------

export type CampaignAudience =
  "all" | "by_wilaya" | "by_category_interest" | "active_30d" | "inactive_30d" | "new_30d";

export type CampaignLanguage = "all" | "fr" | "en";

export type CampaignStatus = "draft" | "scheduled" | "sent" | "cancelled";

export type PushCampaign = {
  id: number;
  title: string;
  body: string;
  audience: CampaignAudience;
  audience_params: { wilayas?: number[]; categories?: number[] };
  language: CampaignLanguage;
  status: CampaignStatus;
  scheduled_at: string | null;
  sent_at: string | null;
  recipients_count: number;
  /** Notifications effectivement remises à Firebase (0 si FCM n'est pas connecté). */
  pushed_count: number;
  created_at: string;
  created_by: string | null;
};

export type CampaignListResponse = {
  data: PushCampaign[];
  meta: { page: number; limit: number; total: number; counts: Record<CampaignStatus, number> };
};

/** `GET /api/admin/campaigns/audience-count` */
export type AudienceEstimate = {
  recipients: number;
  devices: number;
  /** Firebase connecté : sinon, notifications visibles uniquement dans l'app. */
  push_enabled: boolean;
};

// --- Modèles transactionnels ---------------------------------------------------------

export type TemplateTrigger =
  | "received"
  | "confirmed"
  | "preparing"
  | "shipped"
  | "out_for_delivery"
  | "delivered"
  | "cancelled"
  | "receipt_approved"
  | "receipt_rejected";

export type TemplateChannel = "push" | "sms";

export type NotificationTemplate = {
  id: number;
  trigger: TemplateTrigger;
  trigger_label: string;
  channel: TemplateChannel;
  title_fr: string;
  title_en: string;
  message_fr: string;
  message_en: string;
  is_active: boolean;
  updated_at: string;
  updated_by: string | null;
};

export type TemplateListResponse = {
  data: NotificationTemplate[];
  meta: {
    page: number;
    limit: number;
    total: number;
    variables: string[];
    triggers: { value: TemplateTrigger; label: string }[];
  };
};
