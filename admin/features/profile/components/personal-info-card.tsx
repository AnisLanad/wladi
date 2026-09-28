"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useTranslations } from "next-intl";
import { useRef, useState } from "react";
import { useForm } from "react-hook-form";
import { toast } from "sonner";

import { FormField } from "@/components/shared/form-field";
import { SectionCard } from "@/components/shared/section-card";
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { displayName, initials, type AdminUser } from "@/features/auth/types";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";
import { ACCEPTED_IMAGE_TYPES, validateImage } from "@/lib/images";

import { useUpdateProfile } from "../hooks";
import { profileSchema, type ProfileInput, type ProfileValues } from "../schemas";

function toFormValues(user: AdminUser): ProfileInput {
  return { first_name: user.first_name, last_name: user.last_name, phone: user.phone ?? "" };
}

export function PersonalInfoCard({ user }: { user: AdminUser }) {
  const t = useTranslations("profile.personal");
  const tc = useTranslations("common");
  const tv = useTranslations("validation");
  const tr = useTranslations("profile.roles");
  const update = useUpdateProfile();
  const avatarUpload = useUpdateProfile();
  const fileInput = useRef<HTMLInputElement>(null);
  const [avatarError, setAvatarError] = useState<string | null>(null);

  const form = useForm<ProfileInput, unknown, ProfileValues>({
    resolver: zodResolver(profileSchema),
    values: toFormValues(user),
  });
  const { errors, isDirty } = form.formState;
  const translateError = useFieldErrorMessage();
  const fieldError = (key: keyof ProfileInput) => translateError(errors[key]?.message);

  const onSubmit = form.handleSubmit(async (values) => {
    try {
      await update.mutateAsync(values);
      toast.success(t("saved"));
    } catch (error) {
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  const onAvatarSelected = async (file: File | undefined) => {
    if (!file) return;
    const problem = validateImage(file);
    setAvatarError(problem ? tv(problem) : null);
    if (problem) return;
    try {
      await avatarUpload.mutateAsync({ avatar: file });
      toast.success(t("avatarSaved"));
    } catch (error) {
      toast.error(errorMessage(error, tc("saveError")));
    }
  };

  return (
    <SectionCard title={t("title")}>
      <div className="flex items-center gap-4">
        <Avatar className="size-16 rounded-md">
          {user.avatar_url && <AvatarImage src={user.avatar_url} alt="" className="rounded-md" />}
          <AvatarFallback className="rounded-md bg-main text-headline-3 text-inverse">
            {initials(user)}
          </AvatarFallback>
        </Avatar>
        <div className="flex flex-col gap-0.5">
          <span className="text-body-2 font-medium">{displayName(user)}</span>
          <span className="text-label text-secondary">{tr(user.role)}</span>
          <input
            ref={fileInput}
            type="file"
            accept={ACCEPTED_IMAGE_TYPES.join(",")}
            className="sr-only"
            aria-label={t("changeAvatar")}
            onChange={(event) => {
              void onAvatarSelected(event.target.files?.[0]);
              event.target.value = "";
            }}
          />
          <Button
            type="button"
            variant="link"
            className="h-auto justify-start p-0 text-body-3"
            onClick={() => fileInput.current?.click()}
            disabled={avatarUpload.isPending}
          >
            {avatarUpload.isPending ? tc("saving") : t("changeAvatar")}
          </Button>
        </div>
      </div>
      {avatarError && (
        <p role="alert" className="text-label text-error">
          {avatarError}
        </p>
      )}
      <form onSubmit={onSubmit} noValidate className="flex flex-col gap-5">
        <div className="grid grid-cols-2 gap-5">
          <FormField id="first_name" label={t("firstName")} error={fieldError("first_name")}>
            <Input id="first_name" autoComplete="given-name" {...form.register("first_name")} />
          </FormField>
          <FormField id="last_name" label={t("lastName")} error={fieldError("last_name")}>
            <Input id="last_name" autoComplete="family-name" {...form.register("last_name")} />
          </FormField>
          <FormField id="email" label={t("email")} hint={t("emailHint")}>
            <Input id="email" type="email" value={user.email} disabled readOnly />
          </FormField>
          <FormField id="phone" label={t("phone")} error={fieldError("phone")}>
            <Input
              id="phone"
              type="tel"
              autoComplete="tel"
              placeholder="+213 550 00 00 00"
              aria-invalid={Boolean(errors.phone)}
              {...form.register("phone")}
            />
          </FormField>
        </div>
        <div className="flex justify-end">
          <Button type="submit" className="w-40" disabled={!isDirty || update.isPending}>
            {update.isPending ? tc("saving") : tc("save")}
          </Button>
        </div>
      </form>
    </SectionCard>
  );
}
