"use client";

import { ExternalLink } from "lucide-react";
import { useTranslations } from "next-intl";

import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { buildUrl } from "@/lib/api";

import type { Receipt } from "../types";

/** URL du fichier via le proxy authentifié (le reçu n'est jamais public). */
export function receiptFileUrl(receipt: Pick<Receipt, "id">): string {
  return buildUrl(`admin/receipts/${receipt.id}/file`);
}

/** Visionneuse « See receipt » : image ou PDF. */
export function ReceiptViewer({
  receipt,
  orderNumber,
  onOpenChange,
}: {
  receipt: Receipt | null;
  orderNumber?: string;
  onOpenChange: (open: boolean) => void;
}) {
  const t = useTranslations("validations.viewer");
  const url = receipt ? receiptFileUrl(receipt) : "";
  const isPdf = receipt?.content_type === "application/pdf";
  return (
    <Dialog open={receipt !== null} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-3xl">
        <DialogHeader>
          <DialogTitle>{t("title", { number: orderNumber ?? "" })}</DialogTitle>
          <DialogDescription>{t("description")}</DialogDescription>
        </DialogHeader>
        {receipt &&
          (isPdf ? (
            <iframe
              src={url}
              title={t("title", { number: orderNumber ?? "" })}
              className="h-[70vh] w-full rounded-md border border-primary"
            />
          ) : (
            // eslint-disable-next-line @next/next/no-img-element -- fichier privé servi par le proxy
            <img
              src={url}
              alt={t("alt", { number: orderNumber ?? "" })}
              className="max-h-[70vh] w-full rounded-md border border-primary object-contain"
            />
          ))}
        <Button variant="outline" asChild className="self-end">
          <a href={url} target="_blank" rel="noopener noreferrer">
            {t("open")}
            <ExternalLink data-icon="inline-end" />
          </a>
        </Button>
      </DialogContent>
    </Dialog>
  );
}
