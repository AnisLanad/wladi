import type { Paginated } from "@/lib/api";

export const CUSTOMER_TABS = ["all", "active", "inactive"] as const;
export type CustomerTab = (typeof CUSTOMER_TABS)[number];

/** `deleted` : compte supprimé (anonymisé) par le client lui-même. */
export type CustomerStatus = "active" | "inactive" | "deleted";

export type CustomerRow = {
  id: string;
  email: string;
  first_name: string;
  last_name: string;
  full_name: string;
  phone: string;
  avatar_url: string;
  status: CustomerStatus;
  is_active: boolean;
  is_verified: boolean;
  orders_count: number;
  total_spent: string;
  last_order_at: string | null;
  last_login: string | null;
  created_at: string;
};

export type CustomerListResponse = Paginated<CustomerRow> & {
  meta: { counts?: Partial<Record<CustomerTab, number>> };
};

export type CustomerAddress = {
  id: string;
  full_name: string;
  phone: string;
  street: string;
  postcode: string;
  wilaya: string;
  commune: string;
  is_default: boolean;
};

export type CustomerDetail = CustomerRow & {
  birth_date: string | null;
  gender: "male" | "female" | "";
  deleted_at: string | null;
  stats: {
    orders: number;
    delivered: number;
    cancelled: number;
    in_progress: number;
    total_spent: string;
    average_order_value: string;
  };
  addresses: CustomerAddress[];
  active_sessions: number;
  /** Module 14 : profils enfants et centres d'intérêt saisis à l'onboarding. */
  children?: CustomerChild[];
  interests?: CustomerInterest[];
};

export type CustomerChild = {
  id: string;
  first_name: string;
  gender: "boy" | "girl";
  age_range: string;
};

export type CustomerInterest = { slug: string; name: string; name_en: string; name_ar: string };
