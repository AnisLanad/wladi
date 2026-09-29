"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { CalendarClock, Send, TriangleAlert, X } from "lucide-react";
import Link from "next/link";
import { useLocale, useTranslations } from "next-intl";
import { useId, useMemo, useState } from "react";
import { Controller, useForm, useWatch } from "react-hook-form";
import { toast } from "sonner";

import { ConfirmDialog } from "@/components/shared/confirm-dialog";
import { FormField } from "@/components/shared/form-field";
import { SectionCard } from "@/components/shared/section-card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Separator } from "@/components/ui/separator";
import { Textarea } from "@/components/ui/textarea";
import { fromLocalInput } from "@/features/catalog/datetime";
import { useAllCategories } from "@/features/catalog/hooks";
import type { AdminCategory } from "@/features/catalog/types";
import { useGeneralSettings, useWilayas } from "@/features/settings/hooks";
import { formatDateTime, formatNumber } from "@/lib/format";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";
import { cn } from "@/lib/utils";

import { audienceParams, useAudienceEstimate, useCreateCampaign } from "../hooks";
import {
  AUDIENCES,
  CAMPAIGN_BODY_MAX,
  CAMPAIGN_TITLE_MAX,
  campaignSchema,
  type CampaignValues,
} from "../schemas";
import type { CampaignLanguage } from "../types";

const LANGUAGES: CampaignLanguage[] = ["all", "fr", "en"];

const DEFAULT_VALUES: CampaignValues = {
  audience: "all",
  wilayas: [],
  categories: [],
  language: "all",
  title: "",
  body: "",
  send_mode: "now",
  scheduled_at: "",
};

/** Bouton-choix des maquettes (« All users », « By region »… / « Send now »). */
function ChoiceChip({
  selected,
  onClick,
  children,
  pill = false,
  className,
}: {
  selected: boolean;
  onClick: () => void;
  children: React.ReactNode;
  pill?: boolean;
  className?: string;
}) {
  return (
    <button
      type="button"
      aria-pressed={selected}
      onClick={onClick}
      className={cn(
        "flex items-center justify-center gap-2 border px-5 py-4 text-body-2 transition-colors",
        pill ? "rounded-full" : "rounded-md",
        selected
          ? "border-2 border-main bg-main-subtle font-medium text-main"
          : "border-primary bg-surface text-secondary hover:text-primary",
        className,
      )}
    >
      {children}
    </button>
  );
}

/**
 * Notifications › Push notifications (Figma « Admin orders - 21 ») : audience,
 * contenu (compteurs 65 / 178), langue et envoi, aperçu et résumé.
 */
export function PushCampaignForm() {
  const t = useTranslations("notifications.push");
  const ta = useTranslations("notifications.audiences");
  const tc = useTranslations("common");
  const locale = useLocale();
  const formId = useId();
  const translate = useFieldErrorMessage();
  const create = useCreateCampaign();
  const store = useGeneralSettings();
  const [confirmOpen, setConfirmOpen] = useState(false);

  const form = useForm<CampaignValues>({
    resolver: zodResolver(campaignSchema),
    defaultValues: DEFAULT_VALUES,
  });
  const { errors } = form.formState;
  const values = useWatch({ control: form.control }) as CampaignValues;
  const audienceQuery = {
    audience: values.audience,
    wilayas: values.wilayas,
    categories: values.categories,
    language: values.language,
  };
  const estimate = useAudienceEstimate(audienceQuery);
  // Segment incomplet (aucune wilaya / catégorie) : pas d'estimation affichée.
  const segmentComplete = audienceParams(audienceQuery) !== null;
  const recipients = segmentComplete ? estimate.data?.recipients : undefined;
  const recipientsLabel =
    recipients === undefined
      ? "—"
      : t("users", { count: recipients, formatted: formatNumber(recipients, locale) });

  const sendLabel =
    values.send_mode === "schedule" && values.scheduled_at
      ? formatDateTime(fromLocalInput(values.scheduled_at) ?? values.scheduled_at, locale)
      : values.send_mode === "schedule"
        ? t("scheduled")
        : t("immediate");

  const onValid = () => setConfirmOpen(true);

  const onConfirm = async () => {
    const data = form.getValues();
    try {
      const campaign = await create.mutateAsync({
        title: data.title.trim(),
        body: data.body.trim(),
        audience: data.audience,
        wilayas: data.audience === "by_wilaya" ? data.wilayas : undefined,
        categories: data.audience === "by_category_interest" ? data.categories : undefined,
        language: data.language,
        scheduled_at: data.send_mode === "schedule" ? fromLocalInput(data.scheduled_at) : null,
      });
      setConfirmOpen(false);
      if (campaign.status === "scheduled") {
        toast.success(
          t("scheduledToast", { date: formatDateTime(campaign.scheduled_at ?? "", locale) }),
        );
      } else {
        toast.success(
          t("sentToast", {
            count: campaign.recipients_count,
            pushed: campaign.pushed_count,
          }),
        );
      }
      form.reset(DEFAULT_VALUES);
    } catch (error) {
      setConfirmOpen(false);
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, t("sendError")));
    }
  };

  return (
    <div className="grid grid-cols-[minmax(0,1fr)_24rem] items-start gap-6">
      <form
        id={formId}
        noValidate
        onSubmit={form.handleSubmit(onValid)}
        className="flex flex-col gap-6"
      >
        <SectionCard
          title={t("audience")}
          description={
            estimate.isFetching && recipients === undefined
              ? t("estimating")
              : t("estimate", { value: recipientsLabel })
          }
          bodyClassName="gap-4"
        >
          <Separator className="-mx-6 w-auto!" />
          <Controller
            control={form.control}
            name="audience"
            render={({ field }) => (
              <div role="group" aria-label={t("audience")} className="flex flex-wrap gap-3">
                {AUDIENCES.map((audience) => (
                  <ChoiceChip
                    key={audience}
                    selected={field.value === audience}
                    onClick={() => field.onChange(audience)}
                  >
                    {ta(audience)}
                  </ChoiceChip>
                ))}
              </div>
            )}
          />
          {values.audience === "by_wilaya" && (
            <Controller
              control={form.control}
              name="wilayas"
              render={({ field }) => (
                <WilayaPicker
                  value={field.value}
                  onChange={field.onChange}
                  error={translate(errors.wilayas?.message)}
                />
              )}
            />
          )}
          {values.audience === "by_category_interest" && (
            <Controller
              control={form.control}
              name="categories"
              render={({ field }) => (
                <CategoryPicker
                  value={field.value}
                  onChange={field.onChange}
                  error={translate(errors.categories?.message)}
                />
              )}
            />
          )}
          {estimate.data && !estimate.data.push_enabled && (
            <p role="status" className="flex items-start gap-2 text-label text-warning">
              <TriangleAlert className="size-4 shrink-0" aria-hidden />
              <span>
                {t("fcmMissing")}{" "}
                <Link href="/settings/integrations" className="underline">
                  {t("fcmMissingLink")}
                </Link>
              </span>
            </p>
          )}
        </SectionCard>

        <SectionCard title={t("content")}>
          <FormField
            id="campaign-title"
            label={t("titleLabel", { count: values.title.length, max: CAMPAIGN_TITLE_MAX })}
            error={translate(errors.title?.message)}
            required
          >
            <Input
              id="campaign-title"
              maxLength={CAMPAIGN_TITLE_MAX}
              placeholder={t("titlePlaceholder")}
              aria-invalid={Boolean(errors.title)}
              {...form.register("title")}
            />
          </FormField>
          <FormField
            id="campaign-body"
            label={t("bodyLabel", { count: values.body.length, max: CAMPAIGN_BODY_MAX })}
            error={translate(errors.body?.message)}
            required
          >
            <Textarea
              id="campaign-body"
              rows={3}
              maxLength={CAMPAIGN_BODY_MAX}
              placeholder={t("bodyPlaceholder")}
              aria-invalid={Boolean(errors.body)}
              {...form.register("body")}
            />
          </FormField>
        </SectionCard>

        <SectionCard title={t("languageAndSend")} bodyClassName="gap-4">
          <Separator className="-mx-6 w-auto!" />
          <p className="text-body-3 text-secondary">{t("languageHint")}</p>
          <Controller
            control={form.control}
            name="language"
            render={({ field }) => (
              <div role="group" aria-label={t("language")} className="flex gap-3">
                {LANGUAGES.map((language) => (
                  <ChoiceChip
                    key={language}
                    selected={field.value === language}
                    onClick={() => field.onChange(language)}
                    className="flex-1 py-3"
                  >
                    {t(`languages.${language}`)}
                  </ChoiceChip>
                ))}
              </div>
            )}
          />
          <Separator />
          <Controller
            control={form.control}
            name="send_mode"
            render={({ field }) => (
              <div role="group" aria-label={t("sendMode")} className="flex gap-3">
                <ChoiceChip
                  pill
                  selected={field.value === "now"}
                  onClick={() => field.onChange("now")}
                  className="flex-1"
                >
                  {t("sendNow")}
                </ChoiceChip>
                <ChoiceChip
                  pill
                  selected={field.value === "schedule"}
                  onClick={() => field.onChange("schedule")}
                  className="flex-1"
                >
                  {t("schedule")}
                </ChoiceChip>
              </div>
            )}
          />
          {values.send_mode === "schedule" && (
            <FormField
              id="campaign-scheduled-at"
              label={t("scheduledAt")}
              error={translate(errors.scheduled_at?.message)}
              required
            >
              <Input
                id="campaign-scheduled-at"
                type="datetime-local"
                aria-invalid={Boolean(errors.scheduled_at)}
                {...form.register("scheduled_at")}
              />
            </FormField>
          )}
        </SectionCard>

        <Button type="submit" size="lg" className="w-full" disabled={create.isPending}>
          {values.send_mode === "schedule" ? <CalendarClock /> : <Send />}
          {values.send_mode === "schedule" ? t("submitSchedule") : t("submit")}
        </Button>
      </form>

      <div className="flex flex-col gap-6">
        <SectionCard title={t("preview")}>
          <div
            aria-label={t("preview")}
            className="flex items-start gap-3 rounded-md bg-inverse p-4 text-inverse"
          >
            <span className="size-10 shrink-0 rounded-lg bg-main" aria-hidden />
            <span className="flex min-w-0 flex-col gap-1">
              <span className="text-body-3 font-medium break-words">
                {values.title.trim() || t("previewTitle")}
              </span>
              <span className="text-label break-words opacity-70">
                {values.body.trim() || t("previewBody")}
              </span>
              <span className="text-caption opacity-40">
                {t("previewMeta", { store: store.data?.store_name ?? "Lajouzi" })}
              </span>
            </span>
          </div>
        </SectionCard>
        <SectionCard title={t("summary")}>
          <dl className="grid grid-cols-[auto_1fr] gap-x-4 gap-y-2 text-body-2">
            <dt className="text-secondary">{t("recipients")}</dt>
            <dd className="text-right text-primary">{recipientsLabel}</dd>
            <dt className="text-secondary">{t("segment")}</dt>
            <dd className="text-right text-primary">{ta(values.audience)}</dd>
            <dt className="text-secondary">{t("send")}</dt>
            <dd className="text-right text-primary">{sendLabel}</dd>
          </dl>
          {estimate.data && (
            <p className="text-label text-secondary">
              {t("devices", { count: estimate.data.devices })}
            </p>
          )}
        </SectionCard>
      </div>

      <ConfirmDialog
        open={confirmOpen}
        onOpenChange={setConfirmOpen}
        title={values.send_mode === "schedule" ? t("confirmScheduleTitle") : t("confirmTitle")}
        description={t("confirmDescription", {
          value: recipientsLabel,
          segment: ta(values.audience),
        })}
        confirmLabel={create.isPending ? t("sending") : tc("yes")}
        cancelLabel={tc("cancel")}
        pending={create.isPending}
        onConfirm={onConfirm}
      />
    </div>
  );
}

function WilayaPicker({
  value,
  onChange,
  error,
}: {
  value: number[];
  onChange: (value: number[]) => void;
  error?: string;
}) {
  const t = useTranslations("notifications.push");
  const wilayas = useWilayas();
  const byCode = useMemo(
    () => new Map((wilayas.data ?? []).map((wilaya) => [wilaya.code, wilaya])),
    [wilayas.data],
  );
  const available = (wilayas.data ?? []).filter((wilaya) => !value.includes(wilaya.code));
  return (
    <div className="flex flex-col gap-3">
      <Select
        value=""
        onValueChange={(code) => onChange([...value, Number(code)].sort((a, b) => a - b))}
      >
        <SelectTrigger aria-label={t("addWilaya")} className="w-72" aria-invalid={Boolean(error)}>
          <SelectValue placeholder={t("addWilaya")} />
        </SelectTrigger>
        <SelectContent>
          {available.map((wilaya) => (
            <SelectItem key={wilaya.code} value={String(wilaya.code)}>
              {String(wilaya.code).padStart(2, "0")} — {wilaya.name}
            </SelectItem>
          ))}
        </SelectContent>
      </Select>
      {value.length > 0 && (
        <ul className="flex flex-wrap gap-2" aria-label={t("selectedWilayas")}>
          {value.map((code) => (
            <li key={code}>
              <button
                type="button"
                onClick={() => onChange(value.filter((c) => c !== code))}
                aria-label={t("removeWilaya", { name: byCode.get(code)?.name ?? code })}
                className="flex items-center gap-1 rounded-md border border-main bg-main-subtle px-3 py-1.5 text-body-3 text-main"
              >
                <X className="size-3.5" aria-hidden />
                {byCode.get(code)?.name ?? code}
              </button>
            </li>
          ))}
        </ul>
      )}
      {error && (
        <p role="alert" className="text-label text-error">
          {error}
        </p>
      )}
    </div>
  );
}

function CategoryPicker({
  value,
  onChange,
  error,
}: {
  value: number[];
  onChange: (value: number[]) => void;
  error?: string;
}) {
  const t = useTranslations("notifications.push");
  const categories = useAllCategories();
  // Catégories racines : leurs sous-catégories sont incluses côté API.
  const roots = (categories.data ?? []).filter(
    (category: AdminCategory) => category.parent === null,
  );
  const toggle = (id: number) =>
    onChange(value.includes(id) ? value.filter((v) => v !== id) : [...value, id]);
  return (
    <div className="flex flex-col gap-3">
      <p className="text-label text-secondary">{t("categoriesHint")}</p>
      <div role="group" aria-label={t("categories")} className="flex flex-wrap gap-2">
        {roots.map((category) => (
          <button
            key={category.id}
            type="button"
            aria-pressed={value.includes(category.id)}
            onClick={() => toggle(category.id)}
            className={cn(
              "rounded-md border px-3 py-1.5 text-body-3 transition-colors",
              value.includes(category.id)
                ? "border-main bg-main-subtle text-main"
                : "border-primary bg-surface text-secondary hover:text-primary",
            )}
          >
            {category.name}
          </button>
        ))}
      </div>
      {error && (
        <p role="alert" className="text-label text-error">
          {error}
        </p>
      )}
    </div>
  );
}
