import { ImageOff } from "lucide-react";
import Image from "next/image";

import { cn } from "@/lib/utils";

const SIZES = { sm: "size-10", md: "size-14", lg: "size-24" } as const;
const PIXELS = { sm: 40, md: 56, lg: 96 } as const;

/** Miniature carrée (produit, catégorie, marque) ; pictogramme si aucune image. */
export function Thumbnail({
  src,
  alt,
  size = "sm",
  className,
}: {
  src: string | null | undefined;
  alt: string;
  size?: keyof typeof SIZES;
  className?: string;
}) {
  return (
    <span
      className={cn(
        "flex shrink-0 items-center justify-center overflow-hidden rounded-md bg-secondary",
        SIZES[size],
        className,
      )}
    >
      {src ? (
        <Image
          src={src}
          alt={alt}
          width={PIXELS[size]}
          height={PIXELS[size]}
          unoptimized
          className="size-full object-cover"
        />
      ) : (
        <ImageOff className="size-4 text-icon-tertiary" aria-hidden />
      )}
    </span>
  );
}
