/** Contraintes des images envoyées à l'API (cf. MAX_IMAGE_UPLOAD_SIZE côté Django). */
export const MAX_IMAGE_BYTES = 2 * 1024 * 1024;
/** Images du catalogue (produits, catégories, marques, bannières) : MAX_PRODUCT_IMAGE_SIZE. */
export const MAX_CATALOG_IMAGE_BYTES = 5 * 1024 * 1024;
export const ACCEPTED_IMAGE_TYPES = ["image/png", "image/jpeg", "image/webp"];

/** Clé d'erreur i18n (`validation.*`) ou `null` si l'image est acceptable. */
export function validateImage(file: File): "imageType" | "imageTooLarge" | null {
  if (!ACCEPTED_IMAGE_TYPES.includes(file.type)) return "imageType";
  if (file.size > MAX_IMAGE_BYTES) return "imageTooLarge";
  return null;
}

/** Variante catalogue (≤ 5 Mo) : clé `validation.imageType` ou `validation.catalogImageTooLarge`. */
export function validateCatalogImage(file: File): "imageType" | "catalogImageTooLarge" | null {
  if (!ACCEPTED_IMAGE_TYPES.includes(file.type)) return "imageType";
  if (file.size > MAX_CATALOG_IMAGE_BYTES) return "catalogImageTooLarge";
  return null;
}
