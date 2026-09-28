"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useTranslations } from "next-intl";
import { useForm } from "react-hook-form";
import { toast } from "sonner";

import { FormField } from "@/components/shared/form-field";
import { SectionCard } from "@/components/shared/section-card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { ApiError } from "@/lib/api";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useChangePassword } from "../hooks";
import { passwordSchema, type PasswordValues } from "../schemas";

const EMPTY: PasswordValues = { current_password: "", new_password: "", confirm_password: "" };

export function PasswordCard() {
  const t = useTranslations("profile.password");
  const tc = useTranslations("common");
  const change = useChangePassword();
  const form = useForm<PasswordValues>({
    resolver: zodResolver(passwordSchema),
    defaultValues: EMPTY,
  });
  const { errors } = form.formState;
  const translateError = useFieldErrorMessage();
  const fieldError = (key: keyof PasswordValues) => translateError(errors[key]?.message);

  const onSubmit = form.handleSubmit(async (values) => {
    try {
      await change.mutateAsync(values);
      form.reset(EMPTY);
      toast.success(t("saved"));
    } catch (error) {
      if (error instanceof ApiError && error.code === "INVALID_PASSWORD") {
        form.setError("current_password", { type: "server", message: t("invalidCurrent") });
        return;
      }
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  return (
    <SectionCard title={t("title")} description={t("description")}>
      <form onSubmit={onSubmit} noValidate className="flex flex-col gap-5">
        <FormField
          id="current_password"
          label={t("current")}
          error={fieldError("current_password")}
        >
          <Input
            id="current_password"
            type="password"
            autoComplete="current-password"
            aria-invalid={Boolean(errors.current_password)}
            {...form.register("current_password")}
          />
        </FormField>
        <div className="grid grid-cols-2 gap-5">
          <FormField id="new_password" label={t("new")} error={fieldError("new_password")}>
            <Input
              id="new_password"
              type="password"
              autoComplete="new-password"
              aria-invalid={Boolean(errors.new_password)}
              {...form.register("new_password")}
            />
          </FormField>
          <FormField
            id="confirm_password"
            label={t("confirm")}
            error={fieldError("confirm_password")}
          >
            <Input
              id="confirm_password"
              type="password"
              autoComplete="new-password"
              aria-invalid={Boolean(errors.confirm_password)}
              {...form.register("confirm_password")}
            />
          </FormField>
        </div>
        <div className="flex justify-end">
          <Button type="submit" className="w-40" disabled={change.isPending}>
            {change.isPending ? tc("saving") : tc("save")}
          </Button>
        </div>
      </form>
    </SectionCard>
  );
}
