/** Tranches d'âge Wladi (Module 14) ; liste vide = tous âges. */
export const AGE_RANGES = ["0-2", "3-5", "6-9", "10-13", "14-18"] as const;
export type AgeRange = (typeof AGE_RANGES)[number];

/** Types de pièce de l'essayage virtuel (Module 15). */
export const TRYON_SLOTS = ["top", "bottom", "full_body", "outerwear", "shoes"] as const;
export type TryOnSlot = (typeof TRYON_SLOTS)[number];

/** `auto` : déduit du nom / de la catégorie ; `none` : jamais essayable ; sinon type imposé. */
export const TRYON_MODES = ["auto", "none", ...TRYON_SLOTS] as const;
export type TryOnMode = (typeof TRYON_MODES)[number];

export const AUDIENCES = ["unisex", "boy", "girl"] as const;
export type Audience = (typeof AUDIENCES)[number];

/** Types de l'API catalogue admin (`/api/admin/products`, référentiels). JSON snake_case. */

export const PRODUCT_STATUSES = ["draft", "published", "archived"] as const;
export type ProductStatus = (typeof PRODUCT_STATUSES)[number];

export const STOCK_STATUSES = ["in_stock", "out_of_stock", "backorder"] as const;
export type StockStatus = (typeof STOCK_STATUSES)[number];

/** Onglets de la liste (`?tab=`) ; les compteurs viennent de `meta.counts`. */
export const PRODUCT_TABS = ["all", "published", "out_of_stock", "drafts"] as const;
export type ProductTab = (typeof PRODUCT_TABS)[number] | "archived";

export const BULK_ACTIONS = ["publish", "archive", "draft", "delete"] as const;
export type BulkAction = (typeof BULK_ACTIONS)[number];

export type AdminProductRow = {
  id: string;
  slug: string;
  name: string;
  sku: string | null;
  category: { id: number; name: string } | null;
  brand: { id: number; name: string } | null;
  thumbnail: string | null;
  price: string;
  compare_at_price: string | null;
  stock: number;
  stock_status: StockStatus;
  status: ProductStatus;
  is_scheduled: boolean;
  planned_launch_at: string | null;
  sold_count: number;
  created_at: string;
  updated_at: string;
};

export type ProductListMeta = {
  page: number;
  limit: number;
  total: number;
  counts?: Record<ProductTab, number>;
};

export type ProductListResponse = { data: AdminProductRow[]; meta: ProductListMeta };

export type ProductImage = {
  id: number;
  image: string;
  thumbnail: string | null;
  position: number;
};
export type ProductAttribute = { id: number; name: string; value: string; position: number };
export type VariantOptions = { size?: string; color?: string };
export type ProductVariant = {
  id: number;
  options: VariantOptions;
  sku: string | null;
  price: string | null;
  stock: number;
  sold_count: number;
};

export const COMPLETION_ITEMS = [
  "title",
  "category",
  "description",
  "main_image",
  "variants",
  "stock",
] as const;
export type CompletionItem = (typeof COMPLETION_ITEMS)[number];

export type Completion = {
  percent: number;
  items: Record<CompletionItem, boolean>;
  missing: CompletionItem[];
};

export type AdminProduct = Omit<AdminProductRow, "category"> & {
  category: { id: number; name: string; parent: number | null } | null;
  description: string;
  allow_backorder: boolean;
  backorder_lead_time: number | null;
  video_url: string;
  fit: string;
  season: string;
  age_ranges: AgeRange[];
  audience: Audience;
  rating_avg: string;
  rating_count: number;
  published_at: string | null;
  images: ProductImage[];
  attributes: ProductAttribute[];
  variants: ProductVariant[];
  completion: Completion;
  is_low_stock: boolean;
  tryon_mode: TryOnMode;
  /** Photo utilisée pour l'essayage ; `null` : image principale. */
  tryon_image: number | null;
  /** Type retenu (`null` : non essayable, ex. sans image). */
  tryon_slot: TryOnSlot | null;
  /** Type que donnerait le mode `auto`. */
  tryon_suggested_slot: TryOnSlot | null;
};

/** Corps de `POST` / `PATCH /api/admin/products[/<id>]`. */
export type ProductWrite = Partial<{
  name: string;
  category: number | null;
  brand: number | null;
  description: string;
  price: string;
  compare_at_price: string | null;
  sku: string | null;
  allow_backorder: boolean;
  backorder_lead_time: number | null;
  planned_launch_at: string | null;
  fit: string;
  season: string;
  age_ranges: AgeRange[];
  audience: Audience;
  tryon_mode: TryOnMode;
  tryon_image: number | null;
}>;

export type VariantWrite = {
  id?: number;
  options: VariantOptions;
  sku: string | null;
  price: string | null;
  stock: number;
};

export type BulkResult = { done: string[]; failed: Record<string, string> };

// --- Référentiels -------------------------------------------------------------

export type AdminCategory = {
  id: number;
  parent: number | null;
  name: string;
  slug: string;
  image: string | null;
  position: number;
  is_active: boolean;
  is_featured: boolean;
  tryon_mode: TryOnMode;
  /** Type de pièce des produits de la catégorie (héritage du parent compris). */
  tryon_slot: TryOnSlot | null;
  product_count: number;
  children_count: number;
  created_at: string;
  updated_at: string;
};

export type AdminBrand = {
  id: number;
  name: string;
  slug: string;
  logo: string | null;
  is_active: boolean;
  product_count: number;
  created_at: string;
};

export type AdminColor = { id: number; name: string; hex: string; position: number };

export type AdminBanner = {
  id: number;
  title: string;
  subtitle: string;
  image: string | null;
  link: string;
  tab: string;
  position: number;
  is_active: boolean;
  created_at: string;
  updated_at: string;
};

export type AdminPromoStrip = {
  id: number;
  text: string;
  link: string;
  position: number;
  is_active: boolean;
  created_at: string;
  updated_at: string;
};

export type ReferenceResource = "categories" | "brands" | "colors" | "banners" | "promo-strips";

/** Onglets de l'éditeur produit (`?tab=`). */
export const EDITOR_TABS = ["information", "media", "attributes", "variants"] as const;
export type EditorTab = (typeof EDITOR_TABS)[number];

/** Noms de caractéristiques suggérés par catégorie racine (slug) — maquette « Characteristics - Electronics ». */
export const ATTRIBUTE_SUGGESTIONS: Record<string, string[]> = {
  electronics: ["Power", "Dimensions", "Weight", "Capacity"],
};

/** `GET /api/admin/stock-alerts` (encart du dashboard, Module 8). */
export type StockAlertProduct = { id: string; name: string; stock: number; status: string };
export type StockAlerts = {
  threshold: number;
  out_of_stock: { count: number; products: StockAlertProduct[] };
  low_stock: { count: number; products: StockAlertProduct[] };
};
