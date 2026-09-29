"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";
import { toast } from "sonner";

import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { errorMessage } from "@/lib/forms";

import { useReviewDecision } from "../hooks";
import type { AdminReview } from "../types";

/**
 * Modération d'un avis (même principe que les Validations) : Approuver en un
 * clic, Refuser avec un motif facultatif (affiché au client). Un avis déjà
 * modéré peut être basculé dans l'autre état.
 */
export function ReviewActions({ review }: { review: AdminReview }) {
  const t = useTranslations("reviews");
  const tc = useTranslations("common");
  const decide = useReviewDecision();
  const [rejecting, setRejecting] = useState(false);
  const [reason, setReason] = useState("");

  const approve = async () => {
    try {
      await decide.mutateAsync({ id: review.id, decision: "approve" });
      toast.success(t("approvedToast"));
    } catch (err) {
      toast.error(errorMessage(err, t("actionError")));
    }
  };

  const reject = async () => {
    try {
      await decide.mutateAsync({ id: review.id, decision: "reject", reason: reason.trim() });
      toast.success(t("rejectedToast"));
      setRejecting(false);
      setReason("");
    } catch (err) {
      toast.error(errorMessage(err, t("actionError")));
    }
  };

  if (rejecting) {
    return (
      <div className="flex flex-col gap-2">
        <Input
          autoFocus
          value={reason}
          maxLength={255}
          placeholder={t("reasonPlaceholder")}
          aria-label={t("reasonPlaceholder")}
          onChange={(event) => setReason(event.target.value)}
          onKeyDown={(event) => {
            if (event.key === "Enter") void reject();
          }}
          className="h-8"
        />
        <div className="grid grid-cols-2 gap-2">
          <Button
            size="xs"
            variant="outline"
            disabled={decide.isPending}
            onClick={() => {
              setRejecting(false);
              setReason("");
            }}
          >
            {tc("cancel")}
          </Button>
          <Button
            size="xs"
            disabled={decide.isPending}
            onClick={reject}
            className="bg-alert-error-text text-inverse hover:bg-alert-error-border"
          >
            {t("confirmReject")}
          </Button>
        </div>
      </div>
    );
  }

  return (
    <div className="grid grid-cols-2 gap-2">
      <Button
        size="xs"
        variant="destructive"
        disabled={decide.isPending || review.status === "rejected"}
        onClick={() => setRejecting(true)}
      >
        {t("reject")}
      </Button>
      <Button
        size="xs"
        disabled={decide.isPending || review.status === "approved"}
        onClick={approve}
        className="bg-button-success-bg text-button-success-text hover:bg-button-success-bg-hover"
      >
        {t("approve")}
      </Button>
    </div>
  );
}
