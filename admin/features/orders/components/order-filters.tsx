"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";

import { FilterSheet } from "@/components/shared/filter-sheet";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { useWilayas } from "@/features/settings/hooks";

import { PAYMENT_METHODS } from "../types";
import { FilterSelect } from "./filter-select";

export const ORDER_FILTER_KEYS = ["wilaya", "payment_method", "date_from", "date_to"] as const;
type FilterKey = (typeof ORDER_FILTER_KEYS)[number];
export type OrderFilters = Record<FilterKey, string>;
const EMPTY: OrderFilters = { wilaya: "", payment_method: "", date_from: "", date_to: "" };

/** Filtres partagés par Orders et Validations : wilaya, paiement, période. */
export function OrderFilterSheet({
  filters,
  onApply,
  showPayment = true,
}: {
  filters: Record<string, string>;
  onApply: (filters: Partial<OrderFilters>) => void;
  showPayment?: boolean;
}) {
  const t = useTranslations("orders.filters");
  const tp = useTranslations("orders.paymentMethod");
  const tc = useTranslations("common");
  const { data: wilayas = [] } = useWilayas();
  const [draft, setDraft] = useState<OrderFilters>({ ...EMPTY, ...filters });
  const active = ORDER_FILTER_KEYS.filter((key) => filters[key]).length;
  const set = (key: FilterKey) => (value: string) =>
    setDraft((current) => ({ ...current, [key]: value }));

  return (
    <FilterSheet
      label={tc("filter")}
      title={t("title")}
      applyLabel={tc("apply")}
      resetLabel={tc("reset")}
      activeCount={active}
      onApply={() => onApply(draft)}
      onReset={() => {
        setDraft(EMPTY);
        onApply(EMPTY);
      }}
    >
      <FilterSelect
        id="filter-wilaya"
        label={t("wilaya")}
        value={draft.wilaya}
        onChange={set("wilaya")}
        options={wilayas.map((w) => ({
          value: String(w.code),
          label: `${String(w.code).padStart(2, "0")} — ${w.name}`,
        }))}
      />
      {showPayment && (
        <FilterSelect
          id="filter-payment"
          label={t("payment")}
          value={draft.payment_method}
          onChange={set("payment_method")}
          options={PAYMENT_METHODS.map((method) => ({ value: method, label: tp(method) }))}
        />
      )}
      <div className="grid grid-cols-2 gap-3">
        <div className="flex flex-col gap-2">
          <Label htmlFor="filter-from">{t("from")}</Label>
          <Input
            id="filter-from"
            type="date"
            value={draft.date_from}
            onChange={(event) => set("date_from")(event.target.value)}
          />
        </div>
        <div className="flex flex-col gap-2">
          <Label htmlFor="filter-to">{t("to")}</Label>
          <Input
            id="filter-to"
            type="date"
            value={draft.date_to}
            onChange={(event) => set("date_to")(event.target.value)}
          />
        </div>
      </div>
    </FilterSheet>
  );
}
