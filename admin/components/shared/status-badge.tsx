import { cn } from "@/lib/utils";

export type StatusTone = "success" | "warning" | "error" | "info" | "neutral";

const TONES: Record<StatusTone, string> = {
  success: "bg-alert-success-bg text-alert-success-text",
  warning: "bg-alert-warning-bg text-alert-warning-text",
  error: "bg-alert-error-bg text-alert-error-text",
  info: "bg-alert-info-bg text-alert-info-text",
  neutral: "bg-secondary text-secondary",
};

/**
 * Pastille de statut (component sets Figma « orderStatus » / « ProductStatus »).
 * Chaque module associe ses statuts à un ton (ex. Delivered -> success,
 * Waiting -> warning, Cancelled / Out of stock -> error).
 */
export function StatusBadge({
  tone,
  children,
  className,
}: {
  tone: StatusTone;
  children: React.ReactNode;
  className?: string;
}) {
  return (
    <span
      className={cn(
        "inline-flex h-6 items-center rounded-md px-2.5 text-label font-medium whitespace-nowrap",
        TONES[tone],
        className,
      )}
    >
      {children}
    </span>
  );
}
