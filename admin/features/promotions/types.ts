import type { Paginated } from "@/lib/api";

export const PERIOD_TABS = ["all", "active", "scheduled", "expired", "inactive"] as const;
export type PeriodTab = (typeof PERIOD_TABS)[number];
export type PeriodStatus = Exclude<PeriodTab, "all">;

export const COUPON_TYPES = ["percent", "fixed", "free_shipping"] as const;
export type CouponType = (typeof COUPON_TYPES)[number];

export const DISCOUNT_TYPES = ["percent", "fixed"] as const;
export type DiscountType = (typeof DISCOUNT_TYPES)[number];

/** Ligne de `GET /api/admin/coupons`. */
export type AdminCoupon = {
  id: number;
  code: string;
  name: string;
  description: string;
  type: CouponType;
  value: string;
  max_discount: string | null;
  min_order_amount: string | null;
  max_uses: number | null;
  max_uses_per_user: number | null;
  uses: number;
  discount_total: string;
  starts_at: string | null;
  ends_at: string | null;
  is_active: boolean;
  is_public: boolean;
  status: PeriodStatus;
  created_at: string;
  updated_at: string;
};

export type CouponRedemption = {
  id: number;
  order: { id: string; number: string; status: string; total: string };
  customer: { id: string; name: string; email: string } | null;
  amount: string;
  created_at: string;
};

/** `GET /api/admin/coupons/<id>` : ligne + statistiques d'utilisation. */
export type AdminCouponDetail = AdminCoupon & {
  stats: {
    uses: number;
    customers: number;
    discount_total: string;
    revenue: string;
    cancelled: number;
    remaining: number | null;
  };
  recent_redemptions: CouponRedemption[];
};

export type CouponWrite = {
  code: string;
  name: string;
  description: string;
  type: CouponType;
  value: string;
  max_discount: string | null;
  min_order_amount: string | null;
  max_uses: number | null;
  max_uses_per_user: number | null;
  starts_at: string | null;
  ends_at: string | null;
  is_active: boolean;
  is_public: boolean;
};

export type PromotionProduct = {
  id: string;
  name: string;
  slug: string;
  sku: string | null;
  status: string;
  thumbnail: string | null;
  original_price: string;
  promo_price: string;
  stock: number;
};

/** Ligne de `GET /api/admin/promotions` (le détail ajoute `products`). */
export type AdminPromotion = {
  id: number;
  name: string;
  description: string;
  discount_type: DiscountType;
  value: string;
  label: string;
  starts_at: string;
  ends_at: string;
  is_active: boolean;
  is_applied: boolean;
  status: PeriodStatus;
  product_count: number;
  created_at: string;
  updated_at: string;
  products?: PromotionProduct[];
};

export type PromotionWrite = {
  name: string;
  description: string;
  discount_type: DiscountType;
  value: string;
  starts_at: string;
  ends_at: string;
  is_active: boolean;
  product_ids: string[];
};

export type PeriodListResponse<T> = Paginated<T> & {
  meta: { counts?: Partial<Record<PeriodTab, number>> };
};

/** Produit retenu dans le sélecteur d'une promotion. */
export type PickedProduct = {
  id: string;
  name: string;
  thumbnail: string | null;
  price: string;
};
