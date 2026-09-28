"use client";

import { useTranslations } from "next-intl";

import { ErrorState } from "@/components/shared/states";
import { Skeleton } from "@/components/ui/skeleton";

import { useProfile } from "../hooks";
import { AccountCard } from "./account-card";
import { NotificationPreferencesCard } from "./notification-preferences-card";
import { PasswordCard } from "./password-card";
import { PersonalInfoCard } from "./personal-info-card";
import { SecurityCard } from "./security-card";

/** Page « My profile » (maquette Admin 22). */
export function ProfileView() {
  const tc = useTranslations("common");
  const t = useTranslations("profile");
  const { data: user, isLoading, isError, refetch } = useProfile();

  if (isLoading) {
    return (
      <div className="grid grid-cols-3 gap-6">
        <Skeleton className="col-span-2 h-96" />
        <Skeleton className="h-96" />
      </div>
    );
  }
  if (isError || !user) {
    return <ErrorState title={t("loadError")} retryLabel={tc("retry")} onRetry={() => refetch()} />;
  }
  return (
    <div className="grid grid-cols-3 items-start gap-6">
      <div className="col-span-2 flex flex-col gap-6">
        <PersonalInfoCard user={user} />
        <PasswordCard />
        <NotificationPreferencesCard />
      </div>
      <div className="flex flex-col gap-6">
        <SecurityCard />
        <AccountCard user={user} />
      </div>
    </div>
  );
}
