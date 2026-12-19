"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { Upload } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
import { useRef, useState, type ReactNode } from "react";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";

import { ConfirmDialog } from "@/components/shared/confirm-dialog";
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
import { Separator } from "@/components/ui/separator";
import { Skeleton } from "@/components/ui/skeleton";
import { Textarea } from "@/components/ui/textarea";
import { formatDateTime, formatNumber } from "@/lib/format";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";
import { cn } from "@/lib/utils";

import {
  useFcmIntegration,
  useFcmMutations,
  useSmsIntegration,
  useSmsMutations,
  useSmtpIntegration,
  useSmtpMutations,
} from "../hooks";
import {
  fcmCredentialsSchema,
  smsCredentialsSchema,
  smtpCredentialsSchema,
  type FcmCredentialsValues,
  type SmsCredentialsValues,
  type SmtpCredentialsInput,
  type SmtpCredentialsValues,
} from "../schemas";
import type { FcmIntegration, SmsIntegration, SmtpIntegration } from "../types";

function StatusLabel({ connected }: { connected: boolean }) {
  const t = useTranslations("settings.integrations");
  return (
    <span className={cn("text-body-2", connected ? "text-success" : "text-secondary")}>
      {connected ? t("connected") : t("disconnected")}
    </span>
  );
}

/** Pied de carte commun : erreur du dernier test, « connecté le … par … ». */
function IntegrationFooter({
  integration,
}: {
  integration: { last_error: string; connected_at: string | null; connected_by: string | null };
}) {
  const t = useTranslations("settings.integrations");
  const locale = useLocale();
  return (
    <>
      {integration.last_error && (
        <p role="alert" className="text-label text-error">
          {t("lastError", { error: integration.last_error })}
        </p>
      )}
      {integration.connected_at && (
        <p className="text-label text-secondary">
          {t("connectedSinceShort", {
            date: formatDateTime(integration.connected_at, locale),
            user: integration.connected_by ?? "—",
          })}
        </p>
      )}
    </>
  );
}

/** Boutons « Tester » / « Déconnecter » (avec confirmation) d'une intégration connectée. */
function ConnectedActions({
  name,
  testPending,
  disconnectPending,
  onTest,
  onDisconnect,
  disconnectDescription,
}: {
  name: string;
  testPending: boolean;
  disconnectPending: boolean;
  onTest: () => void;
  onDisconnect: () => Promise<void>;
  disconnectDescription: string;
}) {
  const t = useTranslations("settings.integrations");
  const tc = useTranslations("common");
  const [open, setOpen] = useState(false);
  return (
    <div className="flex gap-3">
      <Button type="button" variant="outline" size="lg" onClick={onTest} disabled={testPending}>
        {testPending ? t("testing") : t("test")}
      </Button>
      <ConfirmDialog
        open={open}
        onOpenChange={setOpen}
        trigger={
          <Button type="button" variant="destructive" size="lg" className="w-50">
            {t("disconnect")}
          </Button>
        }
        title={t("disconnectTitle", { name })}
        description={disconnectDescription}
        confirmLabel={t("disconnect")}
        cancelLabel={tc("cancel")}
        destructive
        pending={disconnectPending}
        onConfirm={async () => {
          await onDisconnect();
          setOpen(false);
        }}
      />
    </div>
  );
}

function CardShell({
  isLoading,
  isError,
  onRetry,
  children,
}: {
  isLoading: boolean;
  isError: boolean;
  onRetry: () => void;
  children: ReactNode;
}) {
  const t = useTranslations("settings.integrations");
  const tc = useTranslations("common");
  if (isLoading) return <Skeleton className="h-56" />;
  if (isError)
    return <ErrorState title={t("loadError")} retryLabel={tc("retry")} onRetry={onRetry} />;
  return <>{children}</>;
}

// --- Firebase Cloud Messaging -------------------------------------------------------

/** Carte « Firebase Cloud Messaging » (maquette Integrations) : notifications push. */
export function FcmCard() {
  const t = useTranslations("settings.integrations.fcm");
  const { data, isLoading, isError, refetch } = useFcmIntegration();
  return (
    <CardShell
      isLoading={isLoading}
      isError={isError || (!isLoading && !data)}
      onRetry={() => refetch()}
    >
      {data && (
        <SectionCard
          title={t("title")}
          description={t("description")}
          action={<StatusLabel connected={data.is_connected} />}
          bodyClassName="gap-6"
        >
          <Separator className="-mx-6 w-auto!" />
          {data.is_connected ? <FcmConnected integration={data} /> : <FcmConnectForm />}
          <IntegrationFooter integration={data} />
        </SectionCard>
      )}
    </CardShell>
  );
}

function FcmConnectForm() {
  const t = useTranslations("settings.integrations.fcm");
  const tc = useTranslations("common");
  const { connect } = useFcmMutations();
  const translate = useFieldErrorMessage();
  const fileRef = useRef<HTMLInputElement>(null);
  const form = useForm<FcmCredentialsValues>({
    resolver: zodResolver(fcmCredentialsSchema),
    defaultValues: { service_account: "" },
  });
  const { errors } = form.formState;

  const onFile = async (file: File | undefined) => {
    if (!file) return;
    form.setValue("service_account", await file.text(), { shouldValidate: true });
  };

  const onSubmit = form.handleSubmit(async (values) => {
    try {
      await connect.mutateAsync(values);
      toast.success(t("connectedToast"));
    } catch (error) {
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  return (
    <form onSubmit={onSubmit} noValidate className="flex flex-col gap-4">
      <FormField
        id="fcm_service_account"
        label={t("serviceAccount")}
        hint={t("serviceAccountHint")}
        error={translate(errors.service_account?.message)}
        required
      >
        <Textarea
          id="fcm_service_account"
          rows={4}
          spellCheck={false}
          autoComplete="off"
          placeholder='{ "type": "service_account", "project_id": "…" }'
          className="font-mono text-label"
          aria-invalid={Boolean(errors.service_account)}
          {...form.register("service_account")}
        />
      </FormField>
      <div className="flex items-center justify-between gap-3">
        <input
          ref={fileRef}
          type="file"
          accept="application/json,.json"
          className="sr-only"
          aria-label={t("importFile")}
          onChange={(event) => void onFile(event.target.files?.[0])}
        />
        <Button type="button" variant="outline" onClick={() => fileRef.current?.click()}>
          <Upload />
          {t("importFile")}
        </Button>
        <Button type="submit" size="lg" className="w-50" disabled={connect.isPending}>
          {connect.isPending ? t("connecting") : t("connect")}
        </Button>
      </div>
    </form>
  );
}

function FcmConnected({ integration }: { integration: FcmIntegration }) {
  const t = useTranslations("settings.integrations.fcm");
  const ti = useTranslations("settings.integrations");
  const tc = useTranslations("common");
  const locale = useLocale();
  const { test, disconnect } = useFcmMutations();
  return (
    <>
      <div className="flex items-end gap-6">
        <div className="grid flex-1 grid-cols-2 gap-6">
          <FormField id="fcm_project" label={t("projectId")}>
            <Input id="fcm_project" value={integration.project_id} readOnly />
          </FormField>
          <FormField id="fcm_client_email" label={t("clientEmail")}>
            <Input id="fcm_client_email" value={integration.client_email} readOnly />
          </FormField>
        </div>
        <ConnectedActions
          name={t("title")}
          testPending={test.isPending}
          disconnectPending={disconnect.isPending}
          disconnectDescription={t("disconnectDescription")}
          onTest={async () => {
            try {
              await test.mutateAsync();
              toast.success(ti("testOk", { name: t("title") }));
            } catch (error) {
              toast.error(errorMessage(error, ti("testFailed")));
            }
          }}
          onDisconnect={async () => {
            try {
              await disconnect.mutateAsync();
              toast.success(ti("disconnectedToast", { name: t("title") }));
            } catch (error) {
              toast.error(errorMessage(error, tc("saveError")));
            }
          }}
        />
      </div>
      <p className="text-label text-secondary">
        {t("devices", {
          count: integration.devices_count,
          formatted: formatNumber(integration.devices_count, locale),
        })}
      </p>
    </>
  );
}

// --- Serveur email (SMTP) ---------------------------------------------------------

const SMTP_ENCRYPTIONS = ["tls", "ssl", "none"] as const;

/** Carte « Email (SMTP) » : codes de vérification et emails de commande. */
export function SmtpCard() {
  const t = useTranslations("settings.integrations.smtp");
  const { data, isLoading, isError, refetch } = useSmtpIntegration();
  return (
    <CardShell
      isLoading={isLoading}
      isError={isError || (!isLoading && !data)}
      onRetry={() => refetch()}
    >
      {data && (
        <SectionCard
          title={t("title")}
          description={t("description")}
          action={<StatusLabel connected={data.is_connected} />}
          bodyClassName="gap-6"
        >
          <Separator className="-mx-6 w-auto!" />
          {data.is_connected ? <SmtpConnected integration={data} /> : <SmtpConnectForm />}
          <IntegrationFooter integration={data} />
        </SectionCard>
      )}
    </CardShell>
  );
}

function SmtpConnectForm() {
  const t = useTranslations("settings.integrations.smtp");
  const tc = useTranslations("common");
  const { connect } = useSmtpMutations();
  const translate = useFieldErrorMessage();
  const form = useForm<SmtpCredentialsInput, unknown, SmtpCredentialsValues>({
    resolver: zodResolver(smtpCredentialsSchema),
    defaultValues: {
      host: "",
      port: "587",
      encryption: "tls",
      username: "",
      password: "",
      from_email: "",
      from_name: "",
    },
  });
  const { errors } = form.formState;

  const onSubmit = form.handleSubmit(async (values) => {
    try {
      await connect.mutateAsync(values);
      toast.success(t("connectedToast"));
    } catch (error) {
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  const text = (
    name: "host" | "port" | "username" | "from_email" | "from_name",
    options: { required?: boolean; hint?: string; placeholder?: string } = {},
  ) => (
    <FormField
      id={`smtp_${name}`}
      label={t(name)}
      hint={options.hint}
      error={translate(errors[name]?.message)}
      required={options.required}
    >
      <Input
        id={`smtp_${name}`}
        autoComplete="off"
        inputMode={name === "port" ? "numeric" : undefined}
        placeholder={options.placeholder}
        aria-invalid={Boolean(errors[name])}
        {...form.register(name)}
      />
    </FormField>
  );

  return (
    <form onSubmit={onSubmit} noValidate className="flex flex-col gap-4">
      <div className="grid grid-cols-2 gap-6">
        {text("host", { required: true, hint: t("hostHint"), placeholder: "smtp-relay.brevo.com" })}
        <div className="grid grid-cols-2 gap-6">
          {text("port", { required: true })}
          <FormField id="smtp_encryption" label={t("encryption")} required>
            <Controller
              control={form.control}
              name="encryption"
              render={({ field }) => (
                <Select value={field.value} onValueChange={field.onChange}>
                  <SelectTrigger id="smtp_encryption">
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    {SMTP_ENCRYPTIONS.map((value) => (
                      <SelectItem key={value} value={value}>
                        {t(`encryptions.${value}`)}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              )}
            />
          </FormField>
        </div>
        {text("username")}
        <FormField
          id="smtp_password"
          label={t("password")}
          hint={t("passwordHint")}
          error={translate(errors.password?.message)}
        >
          <Input
            id="smtp_password"
            type="password"
            autoComplete="new-password"
            aria-invalid={Boolean(errors.password)}
            {...form.register("password")}
          />
        </FormField>
        {text("from_email", { required: true, hint: t("fromEmailHint") })}
        {text("from_name", { placeholder: t("fromNamePlaceholder") })}
      </div>
      <div className="flex justify-end">
        <Button type="submit" size="lg" className="w-50" disabled={connect.isPending}>
          {connect.isPending ? t("connecting") : t("connect")}
        </Button>
      </div>
    </form>
  );
}

function SmtpConnected({ integration }: { integration: SmtpIntegration }) {
  const t = useTranslations("settings.integrations.smtp");
  const ti = useTranslations("settings.integrations");
  const tc = useTranslations("common");
  const { test, disconnect } = useSmtpMutations();
  const { credentials } = integration;
  const sender = credentials.from_name
    ? `${credentials.from_name} <${credentials.from_email}>`
    : credentials.from_email;
  return (
    <div className="flex items-end gap-6">
      <div className="grid flex-1 grid-cols-3 gap-6">
        <FormField id="smtp_server_ro" label={t("host")}>
          <Input
            id="smtp_server_ro"
            value={`${credentials.host}:${credentials.port}`}
            readOnly
          />
        </FormField>
        <FormField id="smtp_username_ro" label={t("username")}>
          <Input id="smtp_username_ro" value={credentials.username} readOnly />
        </FormField>
        <FormField id="smtp_sender_ro" label={t("sender")}>
          <Input id="smtp_sender_ro" value={sender} readOnly />
        </FormField>
      </div>
      <ConnectedActions
        name={t("title")}
        testPending={test.isPending}
        disconnectPending={disconnect.isPending}
        disconnectDescription={t("disconnectDescription")}
        onTest={async () => {
          try {
            await test.mutateAsync();
            toast.success(t("testSent"));
          } catch (error) {
            toast.error(errorMessage(error, ti("testFailed")));
          }
        }}
        onDisconnect={async () => {
          try {
            await disconnect.mutateAsync();
            toast.success(ti("disconnectedToast", { name: t("title") }));
          } catch (error) {
            toast.error(errorMessage(error, tc("saveError")));
          }
        }}
      />
    </div>
  );
}

// --- Fournisseur SMS -----------------------------------------------------------------

/** Carte « SMS provider (optional) » : choix du fournisseur et identifiants. */
export function SmsCard() {
  const t = useTranslations("settings.integrations.sms");
  const { data, isLoading, isError, refetch } = useSmsIntegration();
  return (
    <CardShell
      isLoading={isLoading}
      isError={isError || (!isLoading && !data)}
      onRetry={() => refetch()}
    >
      {data && (
        <SectionCard
          title={t("title")}
          description={t("description")}
          action={<StatusLabel connected={data.is_connected} />}
          bodyClassName="gap-6"
        >
          <Separator className="-mx-6 w-auto!" />
          {data.is_connected ? (
            <SmsConnected integration={data} />
          ) : (
            <SmsConnectForm integration={data} />
          )}
          <IntegrationFooter integration={data} />
        </SectionCard>
      )}
    </CardShell>
  );
}

function SmsConnectForm({ integration }: { integration: SmsIntegration }) {
  const t = useTranslations("settings.integrations.sms");
  const tc = useTranslations("common");
  const { connect } = useSmsMutations();
  const translate = useFieldErrorMessage();
  const form = useForm<SmsCredentialsValues>({
    resolver: zodResolver(smsCredentialsSchema),
    defaultValues: {
      provider: integration.providers[0]?.code ?? "",
      account_sid: "",
      auth_token: "",
      sender: "",
    },
  });
  const { errors } = form.formState;

  const onSubmit = form.handleSubmit(async (values) => {
    try {
      await connect.mutateAsync(values);
      toast.success(t("connectedToast"));
    } catch (error) {
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  return (
    <form onSubmit={onSubmit} noValidate className="flex flex-col gap-4">
      <div className="grid grid-cols-2 gap-6">
        <FormField id="sms_provider" label={t("provider")} hint={t("providerHint")} required>
          <Controller
            control={form.control}
            name="provider"
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger id="sms_provider">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  {integration.providers.map((provider) => (
                    <SelectItem key={provider.code} value={provider.code}>
                      {provider.name}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
        </FormField>
        <FormField
          id="sms_sender"
          label={t("sender")}
          hint={t("senderHint")}
          error={translate(errors.sender?.message)}
          required
        >
          <Input
            id="sms_sender"
            autoComplete="off"
            aria-invalid={Boolean(errors.sender)}
            {...form.register("sender")}
          />
        </FormField>
        <FormField
          id="sms_account_sid"
          label={t("accountSid")}
          error={translate(errors.account_sid?.message)}
          required
        >
          <Input
            id="sms_account_sid"
            autoComplete="off"
            aria-invalid={Boolean(errors.account_sid)}
            {...form.register("account_sid")}
          />
        </FormField>
        <FormField
          id="sms_auth_token"
          label={t("authToken")}
          error={translate(errors.auth_token?.message)}
          required
        >
          <Input
            id="sms_auth_token"
            type="password"
            autoComplete="new-password"
            aria-invalid={Boolean(errors.auth_token)}
            {...form.register("auth_token")}
          />
        </FormField>
      </div>
      <div className="flex justify-end">
        <Button type="submit" size="lg" className="w-50" disabled={connect.isPending}>
          {connect.isPending ? t("connecting") : t("connect")}
        </Button>
      </div>
    </form>
  );
}

function SmsConnected({ integration }: { integration: SmsIntegration }) {
  const t = useTranslations("settings.integrations.sms");
  const ti = useTranslations("settings.integrations");
  const tc = useTranslations("common");
  const { test, disconnect } = useSmsMutations();
  const name = integration.name || t("title");
  return (
    <div className="flex items-end gap-6">
      <div className="grid flex-1 grid-cols-3 gap-6">
        <FormField id="sms_provider_ro" label={t("provider")}>
          <Input id="sms_provider_ro" value={integration.name} readOnly />
        </FormField>
        <FormField id="sms_sender_ro" label={t("sender")}>
          <Input id="sms_sender_ro" value={integration.credentials.sender ?? ""} readOnly />
        </FormField>
        <FormField id="sms_token_ro" label={t("authToken")}>
          <Input id="sms_token_ro" value={integration.credentials.auth_token ?? ""} readOnly />
        </FormField>
      </div>
      <ConnectedActions
        name={name}
        testPending={test.isPending}
        disconnectPending={disconnect.isPending}
        disconnectDescription={t("disconnectDescription")}
        onTest={async () => {
          try {
            await test.mutateAsync();
            toast.success(ti("testOk", { name }));
          } catch (error) {
            toast.error(errorMessage(error, ti("testFailed")));
          }
        }}
        onDisconnect={async () => {
          try {
            await disconnect.mutateAsync();
            toast.success(ti("disconnectedToast", { name }));
          } catch (error) {
            toast.error(errorMessage(error, tc("saveError")));
          }
        }}
      />
    </div>
  );
}
