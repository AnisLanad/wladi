"use client";

import { useTranslations } from "next-intl";

import { StatusBadge, type StatusTone } from "@/components/shared/status-badge";

import type { ConfirmationStatus } from "../types";

const TONES: Record<ConfirmationStatus, StatusTone> = {
  waiting: "success",
  reminder: "info",
  confirmed: "success",
  cancelled: "error",
};

/** Component set Figma « orderStatus » (« Waiting » en vert sur la maquette). */
export function ConfirmationStatusBadge({ status }: { status: ConfirmationStatus }) {
  const t = useTranslations("confirmations.status");
  return <StatusBadge tone={TONES[status]}>{t(status)}</StatusBadge>;
}
