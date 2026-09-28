"use client";

import { useRouter } from "next/navigation";
import { useFormatter, useNow, useTranslations } from "next-intl";
import { toast } from "sonner";

import { ConfirmDialog } from "@/components/shared/confirm-dialog";
import { SectionCard } from "@/components/shared/section-card";
import { Button } from "@/components/ui/button";
import type { AdminUser } from "@/features/auth/types";
import { ApiError } from "@/lib/api";
import { errorMessage } from "@/lib/forms";

import { useDeleteAccount } from "../hooks";

export function AccountCard({ user }: { user: AdminUser }) {
  const t = useTranslations("profile.account");
  const tc = useTranslations("common");
  const tr = useTranslations("profile.roles");
  const format = useFormatter();
  const now = useNow({ updateInterval: 60_000 });
  const router = useRouter();
  const remove = useDeleteAccount();

  const rows: [string, string][] = [
    [t("role"), tr(user.role)],
    [t("createdAt"), format.dateTime(new Date(user.created_at), { dateStyle: "medium" })],
    [t("lastLogin"), user.last_login ? format.relativeTime(new Date(user.last_login), now) : "—"],
    [t("twoFactor"), t("twoFactorDisabled")],
  ];

  return (
    <>
      <SectionCard title={t("title")}>
        <dl className="grid grid-cols-[auto_1fr] gap-x-4 gap-y-2 text-body-3">
          {rows.map(([label, value]) => (
            <div key={label} className="contents">
              <dt className="text-secondary">{label}</dt>
              <dd className="text-right">{value}</dd>
            </div>
          ))}
        </dl>
      </SectionCard>
      <ConfirmDialog
        trigger={
          <Button variant="destructive" className="w-full">
            {t("delete")}
          </Button>
        }
        title={t("deleteTitle")}
        description={t("deleteDescription")}
        confirmLabel={t("deleteConfirm")}
        cancelLabel={tc("cancel")}
        destructive
        pending={remove.isPending}
        onConfirm={() =>
          remove.mutate(undefined, {
            onSuccess: async () => {
              await fetch("/api/auth/logout", { method: "POST" }).catch(() => undefined);
              router.replace("/login");
              router.refresh();
            },
            onError: (error) =>
              toast.error(
                error instanceof ApiError && error.code === "LAST_ADMIN"
                  ? t("lastAdmin")
                  : errorMessage(error, tc("saveError")),
              ),
          })
        }
      />
    </>
  );
}
