"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { useForm } from "react-hook-form";
import { toast } from "sonner";

import { ConfirmDialog } from "@/components/shared/confirm-dialog";
import { FormField } from "@/components/shared/form-field";
import { SectionCard } from "@/components/shared/section-card";
import { ErrorState } from "@/components/shared/states";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Separator } from "@/components/ui/separator";
import { Skeleton } from "@/components/ui/skeleton";
import { formatDateTime, formatNumber } from "@/lib/format";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";
import { cn } from "@/lib/utils";

import {
  useConnectYalidine,
  useDisconnectYalidine,
  useTestYalidine,
  useYalidineIntegration,
} from "../hooks";
import { yalidineCredentialsSchema, type YalidineCredentialsValues } from "../schemas";
import type { YalidineIntegration } from "../types";

import { FcmCard, SmsCard, SmtpCard } from "./messaging-integrations";

/**
 * Settings › Integrations (Figma « Admin orders - 20 ») : la section
 * « Livraison » (transporteurs) est séparée des autres intégrations (to-do Figma) :
 * notifications push (FCM), serveur email (SMTP) et SMS (Module 10).
 */
export function IntegrationsSettings() {
  const t = useTranslations("settings.integrations");
  return (
    <div className="flex flex-col gap-8">
      <section className="flex flex-col gap-4" aria-labelledby="integrations-delivery">
        <div className="flex flex-col gap-1">
          <h2 id="integrations-delivery" className="text-body-1 font-medium text-primary">
            {t("deliveryTitle")}
          </h2>
          <p className="text-body-3 text-secondary">{t("deliveryHint")}</p>
        </div>
        <YalidineCard />
      </section>
      <section className="flex flex-col gap-4" aria-labelledby="integrations-other">
        <div className="flex flex-col gap-1">
          <h2 id="integrations-other" className="text-body-1 font-medium text-primary">
            {t("otherTitle")}
          </h2>
          <p className="text-body-3 text-secondary">{t("otherHint")}</p>
        </div>
        <FcmCard />
        <SmtpCard />
        <SmsCard />
      </section>
    </div>
  );
}

function StatusLabel({ connected }: { connected: boolean }) {
  const t = useTranslations("settings.integrations");
  return (
    <span className={cn("text-body-2", connected ? "text-success" : "text-secondary")}>
      {connected ? t("connected") : t("disconnected")}
    </span>
  );
}

function YalidineCard() {
  const t = useTranslations("settings.integrations");
  const tc = useTranslations("common");
  const { data, isLoading, isError, refetch } = useYalidineIntegration();

  if (isLoading) return <Skeleton className="h-64" />;
  if (isError || !data) {
    return <ErrorState title={t("loadError")} retryLabel={tc("retry")} onRetry={() => refetch()} />;
  }
  return (
    <SectionCard
      title={t("yalidine.title")}
      description={t("yalidine.description")}
      action={<StatusLabel connected={data.is_connected} />}
      bodyClassName="gap-6"
    >
      <Separator className="-mx-6 w-auto!" />
      {data.is_connected ? <YalidineConnected integration={data} /> : <YalidineConnectForm />}
      {data.last_error && (
        <p role="alert" className="text-label text-error">
          {t("yalidine.lastError", { error: data.last_error })}
        </p>
      )}
    </SectionCard>
  );
}

function YalidineConnectForm() {
  const t = useTranslations("settings.integrations");
  const tc = useTranslations("common");
  const connect = useConnectYalidine();
  const form = useForm<YalidineCredentialsValues>({
    resolver: zodResolver(yalidineCredentialsSchema),
    defaultValues: { api_id: "", api_token: "" },
  });
  const { errors } = form.formState;
  const translateError = useFieldErrorMessage();

  const onSubmit = form.handleSubmit(async (values) => {
    try {
      await connect.mutateAsync(values);
      toast.success(t("yalidine.connectedToast"));
    } catch (error) {
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  return (
    <form onSubmit={onSubmit} noValidate className="flex items-end gap-6">
      <div className="grid flex-1 grid-cols-2 gap-6">
        <FormField
          id="yalidine_api_id"
          label={t("yalidine.apiId")}
          error={translateError(errors.api_id?.message)}
          required
        >
          <Input
            id="yalidine_api_id"
            autoComplete="off"
            aria-invalid={Boolean(errors.api_id)}
            {...form.register("api_id")}
          />
        </FormField>
        <FormField
          id="yalidine_api_token"
          label={t("yalidine.apiToken")}
          error={translateError(errors.api_token?.message)}
          required
        >
          <Input
            id="yalidine_api_token"
            type="password"
            autoComplete="new-password"
            aria-invalid={Boolean(errors.api_token)}
            {...form.register("api_token")}
          />
        </FormField>
      </div>
      <Button type="submit" size="lg" className="w-50" disabled={connect.isPending}>
        {connect.isPending ? t("yalidine.connecting") : t("yalidine.connect")}
      </Button>
    </form>
  );
}

function YalidineConnected({ integration }: { integration: YalidineIntegration }) {
  const t = useTranslations("settings.integrations");
  const tc = useTranslations("common");
  const locale = useLocale();
  const [confirmOpen, setConfirmOpen] = useState(false);
  const disconnect = useDisconnectYalidine();
  const test = useTestYalidine();

  const onTest = async () => {
    try {
      await test.mutateAsync();
      toast.success(t("yalidine.testOk"));
    } catch (error) {
      toast.error(errorMessage(error, t("yalidine.testFailed")));
    }
  };

  const onDisconnect = async () => {
    try {
      await disconnect.mutateAsync();
      setConfirmOpen(false);
      toast.success(t("yalidine.disconnectedToast"));
    } catch (error) {
      toast.error(errorMessage(error, tc("saveError")));
    }
  };

  const stats = integration.stats;
  const stat = (value: number | undefined) =>
    value === undefined ? "—" : formatNumber(value, locale);

  return (
    <>
      <div className="flex items-end gap-6">
        <div className="grid flex-1 grid-cols-2 gap-6">
          <FormField id="yalidine_api_id" label={t("yalidine.apiId")}>
            <Input id="yalidine_api_id" value={integration.api_id} readOnly />
          </FormField>
          <FormField id="yalidine_api_token" label={t("yalidine.apiToken")}>
            <Input id="yalidine_api_token" value={integration.api_token_masked} readOnly />
          </FormField>
        </div>
        <Button
          type="button"
          variant="outline"
          size="lg"
          onClick={onTest}
          disabled={test.isPending}
        >
          {test.isPending ? t("yalidine.testing") : t("yalidine.test")}
        </Button>
        <ConfirmDialog
          open={confirmOpen}
          onOpenChange={setConfirmOpen}
          trigger={
            <Button type="button" variant="destructive" size="lg" className="w-50">
              {t("yalidine.disconnect")}
            </Button>
          }
          title={t("yalidine.disconnectTitle")}
          description={t("yalidine.disconnectDescription")}
          confirmLabel={t("yalidine.disconnect")}
          cancelLabel={tc("cancel")}
          destructive
          pending={disconnect.isPending}
          onConfirm={onDisconnect}
        />
      </div>
      <div className="grid grid-cols-3 gap-3">
        {(
          [
            ["shipments", stats?.shipments],
            ["delivered", stats?.delivered],
            ["returned", stats?.returned],
          ] as const
        ).map(([key, value]) => (
          <div
            key={key}
            className="grid grid-cols-2 rounded-md border border-primary bg-page px-6 py-3"
          >
            <span className="self-start text-body-2 text-secondary">{t(`yalidine.${key}`)}</span>
            <span className="self-end justify-self-end text-headline-2 text-primary">
              {stat(value)}
            </span>
          </div>
        ))}
      </div>
      <p className="text-label text-secondary">
        {stats ? t("yalidine.statsHint") : t("yalidine.statsUnavailable")}
        {integration.connected_at &&
          ` · ${t("yalidine.connectedSince", {
            date: formatDateTime(integration.connected_at, locale),
            user: integration.connected_by ?? "—",
          })}`}
      </p>
    </>
  );
}
