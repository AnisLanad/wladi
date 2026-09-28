"use client";

import { cn } from "@/lib/utils";

export type CountTab = { value: string; label: string; count?: number };

/** Onglets de filtre des listes : « All · Published-(252) · Out of stock-(26) ». */
export function CountTabs({
  tabs,
  value,
  onChange,
  ariaLabel,
  className,
}: {
  tabs: CountTab[];
  value: string;
  onChange: (value: string) => void;
  ariaLabel: string;
  className?: string;
}) {
  return (
    <div
      role="tablist"
      aria-label={ariaLabel}
      className={cn(
        "flex items-center gap-1 rounded-full border border-primary bg-surface p-1",
        className,
      )}
    >
      {tabs.map((tab) => {
        const selected = tab.value === value;
        return (
          <button
            key={tab.value}
            type="button"
            role="tab"
            aria-selected={selected}
            onClick={() => onChange(tab.value)}
            className={cn(
              "h-8 rounded-full px-4 text-body-3 transition-colors",
              selected ? "bg-main text-inverse" : "text-primary hover:bg-secondary",
            )}
          >
            {tab.label}
            {tab.count !== undefined && `-(${tab.count})`}
          </button>
        );
      })}
    </div>
  );
}
