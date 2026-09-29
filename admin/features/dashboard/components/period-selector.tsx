"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";

import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { cn } from "@/lib/utils";

import { PERIODS, type DashboardQuery, type PeriodKey } from "../types";

type Props = {
  value: DashboardQuery;
  onChange: (query: DashboardQuery) => void;
};

/** Sélecteur de période des KPIs : 7 jours / 30 jours / personnalisée (hors maquette). */
export function PeriodSelector({ value, onChange }: Props) {
  const t = useTranslations("dashboard.period");
  const [custom, setCustom] = useState(value.period === "custom");
  const [from, setFrom] = useState(value.from ?? "");
  const [to, setTo] = useState(value.to ?? "");
  const active: PeriodKey = custom ? "custom" : value.period;
  const invalid = !from || !to || from > to;

  return (
    <div className="flex flex-wrap items-center gap-3">
      <div
        role="radiogroup"
        aria-label={t("label")}
        className="flex items-center gap-1 rounded-full border border-primary bg-surface p-1"
      >
        {PERIODS.map((period) => (
          <button
            key={period}
            type="button"
            role="radio"
            aria-checked={active === period}
            onClick={() => {
              if (period === "custom") {
                setCustom(true);
                return;
              }
              setCustom(false);
              onChange({ period });
            }}
            className={cn(
              "rounded-full px-4 py-1.5 text-body-3 transition-colors",
              active === period
                ? "bg-main text-inverse"
                : "text-secondary hover:bg-secondary hover:text-primary",
            )}
          >
            {t(period)}
          </button>
        ))}
      </div>
      {custom && (
        <form
          className="flex flex-wrap items-center gap-2"
          onSubmit={(event) => {
            event.preventDefault();
            if (!invalid) onChange({ period: "custom", from, to });
          }}
        >
          <Input
            type="date"
            aria-label={t("from")}
            value={from}
            max={to || undefined}
            onChange={(event) => setFrom(event.target.value)}
            className="w-40"
          />
          <span className="text-body-3 text-secondary">→</span>
          <Input
            type="date"
            aria-label={t("to")}
            value={to}
            min={from || undefined}
            onChange={(event) => setTo(event.target.value)}
            className="w-40"
          />
          <Button type="submit" size="sm" disabled={invalid}>
            {t("apply")}
          </Button>
        </form>
      )}
    </div>
  );
}
