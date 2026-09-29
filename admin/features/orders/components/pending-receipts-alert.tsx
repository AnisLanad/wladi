"use client";

import { ClipboardCheck } from "lucide-react";
import Link from "next/link";
import { useTranslations } from "next-intl";

import { useReceipts } from "../hooks";

/** Alerte « X receipts pending » du dashboard (masquée s'il n'y en a aucun). */
export function PendingReceiptsAlert() {
  const t = useTranslations("validations");
  const { data } = useReceipts({ tab: "to_confirm", limit: 1 });
  const count = data?.meta.counts?.to_confirm ?? 0;
  if (!count) return null;
  return (
    <Link
      href="/validations?tab=to_confirm"
      className="flex items-center gap-3 rounded-lg border border-warning bg-alert-warning-bg px-5 py-4 text-body-2 text-alert-warning-text hover:underline"
    >
      <ClipboardCheck className="size-5" aria-hidden />
      {t("pendingAlert", { count })}
    </Link>
  );
}
