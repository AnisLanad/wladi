import { TrendingDown, TrendingUp, type LucideIcon } from "lucide-react";

import { cn } from "@/lib/utils";

type Props = {
  label: string;
  value: string;
  unit?: string;
  /** Variation en % vs période précédente (ex. 3.6 ou -1.2). */
  delta?: number;
  /** Unité de la variation : `%` (défaut) ou `pts` (taux, en points de pourcentage). */
  deltaUnit?: string;
  deltaLabel?: string;
  icon?: LucideIcon;
  /** Carte mise en avant (fond rose, « Revenue » sur le dashboard). */
  highlighted?: boolean;
  /** Couleur de la valeur : rose Wladi par défaut ; tons des cartes « Waiting / Confirmed / Cancelled » des confirmations. */
  tone?: "highlight" | "main" | "warning" | "success" | "error";
  className?: string;
};

const TONE_CLASSES = {
  highlight: "text-highlight",
  main: "text-main",
  warning: "text-warning",
  success: "text-success",
  error: "text-error",
} as const;

/** Composant Figma « Stats cards ». */
export function KpiCard({
  label,
  value,
  unit,
  delta,
  deltaUnit = "%",
  deltaLabel,
  icon: Icon = TrendingUp,
  highlighted = false,
  tone = "highlight",
  className,
}: Props) {
  const negative = delta !== undefined && delta < 0;
  const DeltaIcon = negative ? TrendingDown : TrendingUp;
  return (
    <section
      className={cn(
        "flex flex-col gap-4 rounded-lg border p-6",
        highlighted
          ? "border-transparent bg-linear-to-br from-kpi-highlight-from to-kpi-highlight-to text-inverse"
          : "border-primary bg-surface",
        className,
      )}
    >
      <header className="flex items-center justify-between gap-2">
        <h3 className={cn("text-body-1", highlighted ? "text-inverse" : "text-primary")}>
          {label}
        </h3>
        <Icon
          className={cn("size-5", highlighted ? "text-inverse" : "text-icon-primary")}
          aria-hidden
        />
      </header>
      <p className="flex items-baseline gap-2">
        <span
          className={cn(
            "text-headline-2 font-semibold",
            highlighted ? "text-inverse italic" : TONE_CLASSES[tone],
          )}
        >
          {value}
        </span>
        {unit && (
          <span className={cn("text-body-1", highlighted ? "text-inverse" : TONE_CLASSES[tone])}>
            {unit}
          </span>
        )}
      </p>
      {delta !== undefined && (
        <p
          className={cn(
            "flex items-center gap-2 text-body-3",
            highlighted ? "text-inverse" : "text-secondary",
          )}
        >
          <span
            className={cn(
              "flex items-center gap-1",
              !highlighted && (negative ? "text-error" : "text-success"),
            )}
          >
            <DeltaIcon className="size-4" aria-hidden />
            {Math.abs(delta).toLocaleString(undefined, { maximumFractionDigits: 1 })}
            {deltaUnit === "%" ? "%" : ` ${deltaUnit}`}
          </span>
          {deltaLabel}
        </p>
      )}
    </section>
  );
}
