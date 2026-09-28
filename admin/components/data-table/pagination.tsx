"use client";

import { ChevronLeft, ChevronRight } from "lucide-react";

import { cn } from "@/lib/utils";

/** Pages à afficher : `1 2 3 4 5 … 13` (les bornes et une fenêtre autour de la page courante). */
export function pageItems(page: number, pageCount: number, window = 2): (number | "ellipsis")[] {
  if (pageCount <= 7) return Array.from({ length: pageCount }, (_, index) => index + 1);
  const start = Math.max(1, Math.min(page - window, pageCount - 2 * window - 1));
  const end = Math.min(pageCount, Math.max(page + window, 2 * window + 2));
  const items: (number | "ellipsis")[] = [];
  if (start > 1) items.push(1);
  if (start > 2) items.push("ellipsis");
  for (let value = start; value <= end; value += 1) items.push(value);
  if (end < pageCount - 1) items.push("ellipsis");
  if (end < pageCount) items.push(pageCount);
  return items;
}

type Props = {
  page: number;
  pageCount: number;
  onPageChange: (page: number) => void;
  labels: { previous: string; next: string; page: (page: number) => string; nav: string };
  className?: string;
};

/** Composant Figma « next_previous ». */
export function Pagination({ page, pageCount, onPageChange, labels, className }: Props) {
  if (pageCount <= 1) return null;
  const arrow =
    "flex size-8 items-center justify-center rounded-full text-icon-primary hover:bg-secondary disabled:text-icon-tertiary disabled:hover:bg-transparent";
  return (
    <nav
      aria-label={labels.nav}
      className={cn("flex items-center justify-center gap-2", className)}
    >
      <button
        type="button"
        className={arrow}
        onClick={() => onPageChange(page - 1)}
        disabled={page <= 1}
        aria-label={labels.previous}
      >
        <ChevronLeft className="size-4" />
      </button>
      {pageItems(page, pageCount).map((item, index) =>
        item === "ellipsis" ? (
          <span key={`ellipsis-${index}`} className="px-1 text-body-3 text-secondary" aria-hidden>
            …
          </span>
        ) : (
          <button
            key={item}
            type="button"
            onClick={() => onPageChange(item)}
            aria-label={labels.page(item)}
            aria-current={item === page ? "page" : undefined}
            className={cn(
              "h-8 min-w-8 rounded-full px-2 text-body-3",
              item === page ? "font-medium text-main" : "text-primary hover:bg-secondary",
            )}
          >
            {item}
          </button>
        ),
      )}
      <button
        type="button"
        className={arrow}
        onClick={() => onPageChange(page + 1)}
        disabled={page >= pageCount}
        aria-label={labels.next}
      >
        <ChevronRight className="size-4" />
      </button>
    </nav>
  );
}
