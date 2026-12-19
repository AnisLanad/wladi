"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { ImageUp, Trash2 } from "lucide-react";
import Image from "next/image";
import { useRouter } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";
import { useEffect, useId, useMemo, useRef, useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";

import { FormField } from "@/components/shared/form-field";
import { SectionCard } from "@/components/shared/section-card";
import { ErrorState } from "@/components/shared/states";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Skeleton } from "@/components/ui/skeleton";
import { setLocale } from "@/i18n/actions";
import { locales } from "@/i18n/config";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";
import { ACCEPTED_IMAGE_TYPES, validateImage } from "@/lib/images";
import { cn } from "@/lib/utils";

import { useGeneralSettings, useUpdateGeneralSettings } from "../hooks";
import {
  generalSettingsSchema,
  type GeneralSettingsInput,
  type GeneralSettingsValues,
} from "../schemas";
import { CURRENCIES, TIMEZONES, type StoreSettings } from "../types";

function toFormValues(settings: StoreSettings): GeneralSettingsInput {
  return {
    store_name: settings.store_name,
    contact_email: settings.contact_email,
    contact_phone: settings.contact_phone,
    timezone: settings.timezone,
    currency: settings.currency as GeneralSettingsInput["currency"],
    default_language: settings.default_language,
  };
}

/** Settings › General : informations boutique, logo, langue de l'interface, bloc « About ». */
export function GeneralSettingsForm() {
  const t = useTranslations("settings.general");
  const tc = useTranslations("common");
  const { data, isLoading, isError, refetch } = useGeneralSettings();

  if (isLoading) {
    return (
      <div className="grid grid-cols-4 gap-6">
        <Skeleton className="col-span-3 h-96" />
        <Skeleton className="h-96" />
      </div>
    );
  }
  if (isError || !data) {
    return <ErrorState title={t("loadError")} retryLabel={tc("retry")} onRetry={() => refetch()} />;
  }
  return <GeneralSettingsEditor settings={data} />;
}

function GeneralSettingsEditor({ settings }: { settings: StoreSettings }) {
  const t = useTranslations("settings.general");
  const tc = useTranslations("common");
  const tv = useTranslations("validation");
  const tl = useTranslations("nav.languages");
  const router = useRouter();
  const currentLocale = useLocale();
  const formId = useId();
  const fileInput = useRef<HTMLInputElement>(null);
  const update = useUpdateGeneralSettings();

  // `undefined` : logo inchangé ; `null` : à retirer ; File : nouveau logo.
  const [logo, setLogo] = useState<File | null | undefined>(undefined);
  const [logoError, setLogoError] = useState<string | null>(null);
  const preview = useMemo(() => (logo ? URL.createObjectURL(logo) : null), [logo]);
  useEffect(
    () => () => {
      if (preview) URL.revokeObjectURL(preview);
    },
    [preview],
  );
  const logoSrc = logo === null ? null : (preview ?? settings.logo);

  const form = useForm<GeneralSettingsInput, unknown, GeneralSettingsValues>({
    resolver: zodResolver(generalSettingsSchema),
    defaultValues: toFormValues(settings),
  });
  const { errors, isDirty } = form.formState;
  const values = form.watch();
  const translateError = useFieldErrorMessage();
  const fieldError = (key: keyof GeneralSettingsInput) => translateError(errors[key]?.message);

  const onSubmit = form.handleSubmit(async (formValues) => {
    try {
      const saved = await update.mutateAsync({ ...formValues, logo });
      form.reset(toFormValues(saved));
      setLogo(undefined);
      toast.success(t("saved"));
      if (saved.default_language !== currentLocale) {
        await setLocale(saved.default_language);
        router.refresh();
      }
    } catch (error) {
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  const onLogoSelected = (file: File | undefined) => {
    if (!file) return;
    const problem = validateImage(file);
    setLogoError(problem ? tv(problem) : null);
    if (!problem) setLogo(file);
  };

  return (
    <div className="grid grid-cols-4 items-start gap-6">
      <form id={formId} onSubmit={onSubmit} noValidate className="col-span-3 flex flex-col gap-6">
        <SectionCard title={t("storeInfo")}>
          <FormField
            id="store_name"
            label={t("storeName")}
            error={fieldError("store_name")}
            required
          >
            <Input
              id="store_name"
              aria-invalid={Boolean(errors.store_name)}
              {...form.register("store_name")}
            />
          </FormField>
          <div className="grid grid-cols-2 gap-5">
            <FormField id="contact_email" label={t("email")} error={fieldError("contact_email")}>
              <Input
                id="contact_email"
                type="email"
                placeholder="contact@demo.app"
                aria-invalid={Boolean(errors.contact_email)}
                {...form.register("contact_email")}
              />
            </FormField>
            <FormField id="contact_phone" label={t("phone")} error={fieldError("contact_phone")}>
              <Input
                id="contact_phone"
                type="tel"
                placeholder="+213 550 00 00 00"
                aria-invalid={Boolean(errors.contact_phone)}
                {...form.register("contact_phone")}
              />
            </FormField>
          </div>
          <div className="grid grid-cols-2 gap-5">
            <FormField id="timezone" label={t("timezone")} error={fieldError("timezone")}>
              <Controller
                control={form.control}
                name="timezone"
                render={({ field }) => (
                  <Select value={field.value} onValueChange={field.onChange}>
                    <SelectTrigger id="timezone" className="w-full">
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      {TIMEZONES.map((zone) => (
                        <SelectItem key={zone} value={zone}>
                          {zone}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                )}
              />
            </FormField>
            <FormField id="currency" label={t("currency")} error={fieldError("currency")}>
              <Controller
                control={form.control}
                name="currency"
                render={({ field }) => (
                  <Select value={field.value} onValueChange={field.onChange}>
                    <SelectTrigger id="currency" className="w-full">
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      {CURRENCIES.map((currency) => (
                        <SelectItem key={currency} value={currency}>
                          {t(`currencies.${currency}`)}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                )}
              />
            </FormField>
          </div>
        </SectionCard>

        <SectionCard title={t("interfaceLanguage")} description={t("interfaceLanguageHint")}>
          <Controller
            control={form.control}
            name="default_language"
            render={({ field }) => (
              <div
                role="radiogroup"
                aria-label={t("interfaceLanguage")}
                className="grid grid-cols-3 gap-4"
              >
                {locales.map((locale) => (
                  <button
                    key={locale}
                    type="button"
                    role="radio"
                    aria-checked={field.value === locale}
                    onClick={() => field.onChange(locale)}
                    className={cn(
                      "h-10 rounded-full border text-body-3 transition-colors",
                      field.value === locale
                        ? "border-main bg-main-subtle text-main"
                        : "border-primary text-primary hover:bg-secondary",
                    )}
                  >
                    {tl(locale)}
                  </button>
                ))}
              </div>
            )}
          />
        </SectionCard>
      </form>

      <SectionCard title={t("about")}>
        <div className="flex items-center gap-3">
          <div
            className={cn(
              "flex size-14 shrink-0 items-center justify-center overflow-hidden rounded-md",
              logoSrc ? "border border-primary bg-surface p-1.5" : "bg-main",
            )}
          >
            {logoSrc ? (
              <Image
                src={logoSrc}
                alt={t("logo")}
                width={56}
                height={56}
                unoptimized
                className="size-full object-contain"
              />
            ) : (
              <span className="text-headline-3 text-inverse">
                {(values.store_name || "L")[0]?.toUpperCase()}
              </span>
            )}
          </div>
          <div className="flex min-w-0 flex-col">
            <span className="truncate text-body-2 font-medium">{values.store_name}</span>
            <span className="text-label text-secondary">{t("storeLabel")}</span>
          </div>
        </div>
        <div className="flex flex-wrap gap-2">
          <input
            ref={fileInput}
            type="file"
            accept={ACCEPTED_IMAGE_TYPES.join(",")}
            className="sr-only"
            aria-label={t("changeLogo")}
            onChange={(event) => {
              onLogoSelected(event.target.files?.[0]);
              event.target.value = "";
            }}
          />
          <Button
            type="button"
            variant="outline"
            size="sm"
            onClick={() => fileInput.current?.click()}
          >
            <ImageUp /> {t("changeLogo")}
          </Button>
          {logoSrc && (
            <Button
              type="button"
              variant="ghost"
              size="sm"
              onClick={() => setLogo(settings.logo ? null : undefined)}
            >
              <Trash2 /> {t("removeLogo")}
            </Button>
          )}
        </div>
        {logoError && (
          <p role="alert" className="text-label text-error">
            {logoError}
          </p>
        )}
        <dl className="grid grid-cols-[auto_1fr] gap-x-4 gap-y-2 text-body-3">
          <dt className="text-secondary">{t("phone")}</dt>
          <dd className="truncate text-end">{values.contact_phone || "—"}</dd>
          <dt className="text-secondary">{t("email")}</dt>
          <dd className="truncate text-end">{values.contact_email || "—"}</dd>
          <dt className="text-secondary">{t("currency")}</dt>
          <dd className="text-end">{values.currency}</dd>
          <dt className="text-secondary">{t("language")}</dt>
          <dd className="text-end">
            {values.default_language ? tl(values.default_language) : "—"}
          </dd>
        </dl>
        <Button
          type="submit"
          form={formId}
          size="lg"
          className="w-full"
          disabled={update.isPending || (!isDirty && logo === undefined)}
        >
          {update.isPending ? tc("saving") : tc("save")}
        </Button>
      </SectionCard>
    </div>
  );
}
