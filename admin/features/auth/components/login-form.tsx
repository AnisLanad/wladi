"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { Eye, EyeOff } from "lucide-react";
import { useRouter, useSearchParams } from "next/navigation";
import { useTranslations, type Messages } from "next-intl";
import { useState } from "react";
import { useForm } from "react-hook-form";

import { FormField } from "@/components/shared/form-field";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { ApiError } from "@/lib/api";
import { applyApiErrors } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useLogin } from "../hooks";
import { loginSchema, type LoginValues } from "../schemas";

/** N'accepte qu'une redirection interne (évite les open redirects). */
export function safeNext(next: string | null): string {
  return next && next.startsWith("/") && !next.startsWith("//") ? next : "/dashboard";
}

type LoginErrorKey = keyof Messages["auth"]["errors"];

const LOGIN_ERROR_CODES = new Set<string>([
  "INVALID_CREDENTIALS",
  "ADMIN_ONLY",
  "EMAIL_NOT_VERIFIED",
  "TOO_MANY_REQUESTS",
  "NETWORK_ERROR",
] satisfies LoginErrorKey[]);

function loginErrorKey(error: unknown): LoginErrorKey {
  const code = error instanceof ApiError ? error.code : "";
  return LOGIN_ERROR_CODES.has(code) ? (code as LoginErrorKey) : "generic";
}

export function LoginForm() {
  const t = useTranslations("auth");
  const fieldError = useFieldErrorMessage();
  const router = useRouter();
  const searchParams = useSearchParams();
  const login = useLogin();
  const [showPassword, setShowPassword] = useState(false);
  const [formError, setFormError] = useState<string | null>(null);

  const form = useForm<LoginValues>({
    resolver: zodResolver(loginSchema),
    defaultValues: { email: "", password: "" },
  });
  const { errors } = form.formState;

  const onSubmit = form.handleSubmit(async (values) => {
    setFormError(null);
    try {
      await login.mutateAsync(values);
      router.replace(safeNext(searchParams.get("next")));
      router.refresh();
    } catch (error) {
      if (applyApiErrors(error, form.setError)) return;
      setFormError(t(`errors.${loginErrorKey(error)}`));
    }
  });

  return (
    <form onSubmit={onSubmit} noValidate className="flex flex-col gap-5">
      {formError && (
        <p
          role="alert"
          className="rounded-lg border border-alert-error-border bg-alert-error-bg px-4 py-3 text-body-3 text-alert-error-text"
        >
          {formError}
        </p>
      )}
      <FormField id="email" label={t("email")} error={fieldError(errors.email?.message)}>
        <Input
          id="email"
          type="email"
          autoComplete="email"
          autoFocus
          placeholder={t("emailPlaceholder")}
          aria-invalid={Boolean(errors.email)}
          {...form.register("email")}
        />
      </FormField>
      <FormField id="password" label={t("password")} error={fieldError(errors.password?.message)}>
        <div className="relative">
          <Input
            id="password"
            type={showPassword ? "text" : "password"}
            autoComplete="current-password"
            className="pr-10"
            aria-invalid={Boolean(errors.password)}
            {...form.register("password")}
          />
          <button
            type="button"
            onClick={() => setShowPassword((value) => !value)}
            aria-label={showPassword ? t("hidePassword") : t("showPassword")}
            className="absolute inset-y-0 right-3 flex items-center text-icon-secondary hover:text-icon-primary"
          >
            {showPassword ? <EyeOff className="size-4" /> : <Eye className="size-4" />}
          </button>
        </div>
      </FormField>
      <Button type="submit" size="lg" className="mt-2 w-full" disabled={login.isPending}>
        {login.isPending ? t("submitting") : t("submit")}
      </Button>
    </form>
  );
}
