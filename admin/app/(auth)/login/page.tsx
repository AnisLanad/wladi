import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Suspense } from "react";

import { AppLogo } from "@/components/shared/app-logo";
import { LoginForm } from "@/features/auth/components/login-form";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("auth");
  return { title: t("title") };
}

export default async function LoginPage() {
  const t = await getTranslations("auth");
  return (
    <main className="flex min-h-screen items-center justify-center bg-secondary p-6">
      <div className="flex w-full max-w-md flex-col gap-8 rounded-lg border border-primary bg-surface p-10">
        <div className="flex flex-col gap-2 text-center">
          <AppLogo title="Wladi" className="mx-auto mb-2 h-10 text-main" />
          <h1 className="text-headline-3 text-primary">{t("title")}</h1>
          <p className="text-body-3 text-secondary">{t("subtitle")}</p>
        </div>
        <Suspense>
          <LoginForm />
        </Suspense>
      </div>
    </main>
  );
}
