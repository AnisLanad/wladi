/** Page de contenu administrable (`/api/admin/pages`). */
export type ContentPage = {
  id: number;
  slug: string;
  title_fr: string;
  title_en: string;
  body_fr: string;
  body_en: string;
  is_published: boolean;
  /** Page référencée par l'app mobile : slug figé, non supprimable. */
  is_system: boolean;
  position: number;
  created_at: string;
  updated_at: string;
};

export type SupportStatus = "open" | "resolved";

export type SupportSubject = "order" | "payment" | "delivery" | "product" | "account" | "other";

/** Message « Nous contacter » de l'app mobile (`/api/admin/support`). */
export type SupportTicket = {
  id: number;
  user: string | null;
  name: string;
  email: string;
  phone: string;
  subject: SupportSubject;
  subject_label: string;
  order_number: string;
  message: string;
  status: SupportStatus;
  admin_note: string;
  resolved_at: string | null;
  resolved_by_email: string | null;
  created_at: string;
};

export type SupportListResponse = {
  data: SupportTicket[];
  meta: { page: number; limit: number; total: number; counts: Record<SupportStatus, number> };
};
