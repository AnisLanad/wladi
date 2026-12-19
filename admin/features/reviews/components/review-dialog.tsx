"use client";

import Link from "next/link";
import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { toast } from "sonner";

import { ConfirmDialog } from "@/components/shared/confirm-dialog";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { formatDate } from "@/lib/format";
import { errorMessage } from "@/lib/forms";

import { useDeleteReview } from "../hooks";
import type { AdminReview } from "../types";
import { ReviewActions } from "./review-actions";
import { RatingStars, ReviewStatusBadge } from "./review-bits";

/** Détail d'un avis : texte complet, photos, commande, modération, suppression. */
export function ReviewDialog({
  review,
  onOpenChange,
}: {
  review: AdminReview | null;
  onOpenChange: (open: boolean) => void;
}) {
  const t = useTranslations("reviews");
  const tc = useTranslations("common");
  const locale = useLocale();
  const remove = useDeleteReview();
  const [confirming, setConfirming] = useState(false);

  const destroy = async () => {
    if (!review) return;
    try {
      await remove.mutateAsync(review.id);
      toast.success(t("deletedToast"));
      setConfirming(false);
      onOpenChange(false);
    } catch (err) {
      toast.error(errorMessage(err, t("actionError")));
    }
  };

  return (
    <Dialog open={review !== null} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-2xl">
        {review && (
          <>
            <DialogHeader>
              <DialogTitle>{review.product.name}</DialogTitle>
              <DialogDescription>
                {t("byline", {
                  name: review.customer.name,
                  date: formatDate(review.created_at, locale),
                })}
              </DialogDescription>
            </DialogHeader>
            <div className="flex flex-col gap-4 text-body-2">
              <div className="flex flex-wrap items-center gap-3">
                <RatingStars rating={review.rating} />
                <ReviewStatusBadge status={review.status} />
                {review.order && (
                  <Link href={`/orders/${review.order.id}`} className="text-main hover:underline">
                    <bdi dir="ltr">#{review.order.number}</bdi>
                  </Link>
                )}
              </div>
              {review.title && <p className="font-medium text-primary">{review.title}</p>}
              <p className="whitespace-pre-line text-secondary">
                {review.comment || t("noComment")}
              </p>
              {review.images.length > 0 && (
                <div className="flex flex-wrap gap-2">
                  {review.images.map((url, index) => (
                    <a
                      key={url}
                      href={url}
                      target="_blank"
                      rel="noreferrer"
                      className="block size-24 overflow-hidden rounded-md border border-primary"
                    >
                      {/* eslint-disable-next-line @next/next/no-img-element -- media servies par l'API */}
                      <img
                        src={url}
                        alt={t("photoAlt", { index: index + 1 })}
                        className="size-full object-cover"
                      />
                    </a>
                  ))}
                </div>
              )}
              <dl className="grid grid-cols-[max-content_1fr] gap-x-4 gap-y-1 text-label text-secondary">
                <dt>{t("columns.client")}</dt>
                <dd>
                  {review.customer.email}
                  {review.customer.phone && ` · ${review.customer.phone}`}
                </dd>
                {review.moderated_at && (
                  <>
                    <dt>{t("moderated")}</dt>
                    <dd>
                      {formatDate(review.moderated_at, locale)}
                      {review.moderated_by && ` · ${review.moderated_by}`}
                    </dd>
                  </>
                )}
                {review.rejection_reason && (
                  <>
                    <dt>{t("reason")}</dt>
                    <dd>{review.rejection_reason}</dd>
                  </>
                )}
              </dl>
              <div className="flex items-end justify-between gap-4 border-t border-primary pt-4">
                <Button
                  variant="outline"
                  className="text-alert-error-text"
                  onClick={() => setConfirming(true)}
                >
                  {tc("delete")}
                </Button>
                <div className="w-64">
                  <ReviewActions review={review} />
                </div>
              </div>
            </div>
            <ConfirmDialog
              open={confirming}
              onOpenChange={setConfirming}
              title={t("deleteTitle")}
              description={t("deleteDescription")}
              confirmLabel={tc("delete")}
              cancelLabel={tc("cancel")}
              destructive
              pending={remove.isPending}
              onConfirm={destroy}
            />
          </>
        )}
      </DialogContent>
    </Dialog>
  );
}
