"use client";

import { useFormatter, useNow, useTranslations } from "next-intl";
import { useState } from "react";
import { toast } from "sonner";

import { ConfirmDialog } from "@/components/shared/confirm-dialog";
import { SectionCard } from "@/components/shared/section-card";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { Switch } from "@/components/ui/switch";
import { Tooltip, TooltipContent, TooltipTrigger } from "@/components/ui/tooltip";
import { describeUserAgent } from "@/lib/format";
import { errorMessage } from "@/lib/forms";

import { useRevokeSession, useSessions } from "../hooks";
import type { DeviceSession } from "../types";

/** Sécurité : 2FA (interface seule, backend reporté) et sessions actives. */
export function SecurityCard() {
  const t = useTranslations("profile.security");
  const tc = useTranslations("common");
  const format = useFormatter();
  const now = useNow({ updateInterval: 60_000 });
  const { data: sessions, isLoading, isError } = useSessions();
  const revoke = useRevokeSession();
  const [target, setTarget] = useState<DeviceSession | null>(null);

  return (
    <SectionCard title={t("title")}>
      <div className="flex items-center justify-between gap-4">
        <div className="flex flex-col gap-0.5">
          <label htmlFor="two-factor" className="text-body-3">
            {t("twoFactor")}
          </label>
          <p className="text-label text-secondary">{t("twoFactorHint")}</p>
        </div>
        <Tooltip>
          <TooltipTrigger asChild>
            <span>
              <Switch id="two-factor" checked={false} disabled aria-describedby="two-factor-soon" />
            </span>
          </TooltipTrigger>
          <TooltipContent id="two-factor-soon">{t("twoFactorSoon")}</TooltipContent>
        </Tooltip>
      </div>

      <div className="flex flex-col gap-3">
        <h3 className="text-body-3 font-medium">{t("sessions")}</h3>
        {isLoading && <Skeleton className="h-12 w-full" />}
        {isError && <p className="text-label text-error">{t("sessionsError")}</p>}
        <ul className="flex flex-col divide-y divide-border">
          {sessions?.map((session) => (
            <li key={session.id} className="flex items-center justify-between gap-3 py-3">
              <div className="flex min-w-0 flex-col">
                <span className="truncate text-body-3">
                  {describeUserAgent(session.user_agent)}
                </span>
                <span className="truncate text-label text-secondary">
                  {[session.ip_address, format.relativeTime(new Date(session.last_seen_at), now)]
                    .filter(Boolean)
                    .join(" · ")}
                </span>
              </div>
              {session.is_current ? (
                <span className="text-label text-success">{t("current")}</span>
              ) : (
                <Button
                  variant="link"
                  size="xs"
                  className="text-error"
                  onClick={() => setTarget(session)}
                >
                  {t("revoke")}
                </Button>
              )}
            </li>
          ))}
        </ul>
      </div>

      <ConfirmDialog
        open={target !== null}
        onOpenChange={(open) => !open && setTarget(null)}
        title={t("revokeTitle")}
        description={
          target
            ? t("revokeDescription", { device: describeUserAgent(target.user_agent) })
            : undefined
        }
        confirmLabel={t("revoke")}
        cancelLabel={tc("cancel")}
        destructive
        pending={revoke.isPending}
        onConfirm={() => {
          if (!target) return;
          revoke.mutate(target.id, {
            onSuccess: () => {
              toast.success(t("revoked"));
              setTarget(null);
            },
            onError: (error) => toast.error(errorMessage(error, tc("saveError"))),
          });
        }}
      />
    </SectionCard>
  );
}
