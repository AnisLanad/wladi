"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { Mail, Phone } from "lucide-react";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";
import { useForm } from "react-hook-form";
import { toast } from "sonner";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { CountTabs } from "@/components/shared/count-tabs";
import { ExportButton } from "@/components/shared/export-button";
import { FormField } from "@/components/shared/form-field";
import { SearchInput } from "@/components/shared/search-input";
import { StatusBadge } from "@/components/shared/status-badge";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Skeleton } from "@/components/ui/skeleton";
import { Textarea } from "@/components/ui/textarea";
import { formatDateTime } from "@/lib/format";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useSupportTicket, useSupportTickets, useUpdateTicket } from "../hooks";
import { ticketNoteSchema, type TicketNoteValues } from "../schemas";
import type { SupportStatus, SupportTicket } from "../types";

const TABS = ["open", "resolved", "all"] as const;

export function TicketStatusBadge({ status }: { status: SupportStatus }) {
  const t = useTranslations("help.support.status");
  return <StatusBadge tone={status === "open" ? "warning" : "success"}>{t(status)}</StatusBadge>;
}

/** Messages « Nous contacter » de l'app mobile : /api/admin/support (?ticket=<id> ouvre la fiche). */
export function SupportList() {
  const t = useTranslations("help.support");
  const tc = useTranslations("common");
  const locale = useLocale();
  const router = useRouter();
  const pathname = usePathname();
  const searchParams = useSearchParams();
  const table = useTableUrlState({ defaultSort: "-created_at", filterKeys: ["status"] });
  // Onglet par défaut : messages ouverts (`?status=all` pour tout voir).
  const tab = table.filters.status ?? "open";
  const params = { ...table.params, status: tab === "all" ? undefined : tab };
  const { data, isLoading, isError, refetch } = useSupportTickets(params);

  const ticketParam = Number(searchParams.get("ticket"));
  const openId = Number.isInteger(ticketParam) && ticketParam > 0 ? ticketParam : null;
  const setOpenId = (id: number | null) => {
    const next = new URLSearchParams(searchParams.toString());
    if (id === null) next.delete("ticket");
    else next.set("ticket", String(id));
    const query = next.toString();
    router.replace(query ? `${pathname}?${query}` : pathname, { scroll: false });
  };

  const counts = data?.meta.counts;
  const columns: Column<SupportTicket>[] = [
    {
      id: "created_at",
      header: t("columns.date"),
      sortField: "created_at",
      cell: (row) => formatDateTime(row.created_at, locale),
      className: "whitespace-nowrap",
    },
    {
      id: "client",
      header: t("columns.client"),
      sortField: "name",
      cell: (row) => (
        <span className="flex flex-col">
          <span className="font-medium">{row.name}</span>
          <span className="text-label text-secondary">{row.email}</span>
        </span>
      ),
    },
    { id: "subject", header: t("columns.subject"), cell: (row) => t(`subjects.${row.subject}`) },
    {
      id: "order",
      header: t("columns.order"),
      cell: (row) => row.order_number || "—",
      className: "whitespace-nowrap",
    },
    {
      id: "message",
      header: t("columns.message"),
      cell: (row) => <span className="line-clamp-2 max-w-md text-secondary">{row.message}</span>,
    },
    {
      id: "status",
      header: t("columns.status"),
      sortField: "status",
      cell: (row) => <TicketStatusBadge status={row.status} />,
    },
    {
      id: "actions",
      header: <span className="sr-only">{tc("actions")}</span>,
      cell: (row) => (
        <Button variant="outline" size="sm" onClick={() => setOpenId(row.id)}>
          {t("view")}
        </Button>
      ),
    },
  ];

  return (
    <div className="flex flex-col gap-4">
      <div className="flex flex-wrap items-center gap-3">
        <CountTabs
          ariaLabel={t("tabsLabel")}
          value={tab}
          onChange={(value) => table.setFilters({ status: value === "open" ? "" : value })}
          tabs={TABS.map((value) => ({
            value,
            label: t(`tabs.${value}`),
            count:
              value === "all"
                ? counts
                  ? counts.open + counts.resolved
                  : undefined
                : counts?.[value],
          }))}
        />
        <SearchInput
          value={table.q}
          onChange={table.setQuery}
          placeholder={t("searchPlaceholder")}
          clearLabel={tc("clear")}
        />
        <div className="ms-auto">
          <ExportButton path="admin/support" params={params} label={tc("export")} />
        </div>
      </div>
      <DataTable
        columns={columns}
        rows={data?.data}
        getRowId={(row) => String(row.id)}
        isLoading={isLoading}
        isError={isError}
        onRetry={() => refetch()}
        sort={table.sort}
        onSortChange={table.setSort}
        onRowClick={(row) => setOpenId(row.id)}
        emptyTitle={t(tab === "open" ? "emptyOpen" : "empty")}
        pagination={
          data
            ? {
                page: table.page,
                limit: table.limit,
                total: data.meta.total,
                onPageChange: table.setPage,
              }
            : undefined
        }
      />
      {openId !== null && (
        <TicketDialog
          key={openId}
          id={openId}
          initial={data?.data.find((row) => row.id === openId)}
          onClose={() => setOpenId(null)}
        />
      )}
    </div>
  );
}

function TicketDialog({
  id,
  initial,
  onClose,
}: {
  id: number;
  initial?: SupportTicket;
  onClose: () => void;
}) {
  const t = useTranslations("help.support");
  const tc = useTranslations("common");
  const locale = useLocale();
  const translate = useFieldErrorMessage();
  const detail = useSupportTicket(initial ? null : id);
  const ticket = initial ?? detail.data;
  const update = useUpdateTicket();
  const form = useForm<TicketNoteValues>({
    resolver: zodResolver(ticketNoteSchema),
    values: { admin_note: ticket?.admin_note ?? "" },
  });

  const submit = (status?: SupportStatus) =>
    form.handleSubmit(async ({ admin_note }) => {
      if (!ticket) return;
      try {
        await update.mutateAsync({ id: ticket.id, patch: { admin_note, status } });
        toast.success(status ? t(`toast.${status}`) : t("toast.saved"));
        onClose();
      } catch (error) {
        if (!applyApiErrors(error, form.setError))
          toast.error(errorMessage(error, tc("saveError")));
      }
    })();

  return (
    <Dialog open onOpenChange={(open) => !open && onClose()}>
      <DialogContent className="sm:max-w-2xl">
        <DialogHeader>
          <DialogTitle>
            {ticket ? `${t(`subjects.${ticket.subject}`)} · ${ticket.name}` : t("loading")}
          </DialogTitle>
          <DialogDescription>
            {ticket ? formatDateTime(ticket.created_at, locale) : ""}
          </DialogDescription>
        </DialogHeader>
        {!ticket ? (
          detail.isError ? (
            <p className="text-body-3 text-error">{t("notFound")}</p>
          ) : (
            <Skeleton className="h-40 w-full" />
          )
        ) : (
          <div className="flex flex-col gap-5">
            <div className="flex flex-wrap items-center gap-x-6 gap-y-2 text-body-3">
              <TicketStatusBadge status={ticket.status} />
              <a
                href={`mailto:${ticket.email}`}
                className="flex items-center gap-2 text-main hover:underline"
              >
                <Mail className="size-4" aria-hidden />
                {ticket.email}
              </a>
              {ticket.phone && (
                <a
                  href={`tel:${ticket.phone}`}
                  className="flex items-center gap-2 text-main hover:underline"
                >
                  <Phone className="size-4" aria-hidden />
                  <bdi dir="ltr">{ticket.phone}</bdi>
                </a>
              )}
              {ticket.order_number && (
                <span className="text-secondary">
                  {t("orderLabel", { number: ticket.order_number })}
                </span>
              )}
            </div>
            <p className="rounded-md bg-secondary p-4 text-body-3 whitespace-pre-line text-primary">
              {ticket.message}
            </p>
            {ticket.status === "resolved" && ticket.resolved_at && (
              <p className="text-label text-secondary">
                {t("resolvedBy", {
                  date: formatDateTime(ticket.resolved_at, locale),
                  admin: ticket.resolved_by_email ?? "—",
                })}
              </p>
            )}
            <FormField
              id="ticket-note"
              label={t("note")}
              hint={t("noteHint")}
              error={translate(form.formState.errors.admin_note?.message)}
            >
              <Textarea id="ticket-note" rows={3} {...form.register("admin_note")} />
            </FormField>
          </div>
        )}
        <DialogFooter>
          <Button type="button" variant="outline" onClick={onClose}>
            {tc("cancel")}
          </Button>
          <Button
            type="button"
            variant="outline"
            disabled={!ticket || update.isPending}
            onClick={() => submit()}
          >
            {t("saveNote")}
          </Button>
          <Button
            type="button"
            disabled={!ticket || update.isPending}
            onClick={() => submit(ticket?.status === "open" ? "resolved" : "open")}
          >
            {ticket?.status === "open" ? t("markResolved") : t("reopen")}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
