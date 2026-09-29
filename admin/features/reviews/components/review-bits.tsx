"use client";

import { Star } from "lucide-react";
import { useTranslations } from "next-intl";

import { StatusBadge, type StatusTone } from "@/components/shared/status-badge";
import { cn } from "@/lib/utils";

import type { ReviewStatus } from "../types";

const TONES: Record<ReviewStatus, StatusTone> = {
  pending: "warning",
  approved: "success",
  rejected: "error",
};

export function ReviewStatusBadge({ status }: { status: ReviewStatus }) {
  const t = useTranslations("reviews.status");
  return <StatusBadge tone={TONES[status]}>{t(status)}</StatusBadge>;
}

/** Note en étoiles (lecture seule) ; libellé accessible « 4 sur 5 ». */
export function RatingStars({ rating, className }: { rating: number; className?: string }) {
  const t = useTranslations("reviews");
  return (
    <span
      role="img"
      aria-label={t("ratingLabel", { rating })}
      className={cn("inline-flex items-center gap-0.5", className)}
    >
      {[1, 2, 3, 4, 5].map((star) => (
        <Star
          key={star}
          aria-hidden
          className={cn(
            "size-4",
            star <= rating ? "fill-icon-warning text-icon-warning" : "text-icon-tertiary",
          )}
        />
      ))}
    </span>
  );
}
