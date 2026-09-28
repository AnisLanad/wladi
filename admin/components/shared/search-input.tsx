"use client";

import { Search, X } from "lucide-react";
import { useEffect, useRef, useState } from "react";

import { cn } from "@/lib/utils";

type Props = {
  value: string;
  onChange: (value: string) => void;
  placeholder: string;
  clearLabel: string;
  /** Délai avant de propager la saisie (ms). */
  debounceMs?: number;
  className?: string;
};

/** Champ « Search in the dashboard » des listes (propagation différée). */
export function SearchInput({
  value,
  onChange,
  placeholder,
  clearLabel,
  debounceMs = 300,
  className,
}: Props) {
  const [draft, setDraft] = useState(value);
  const onChangeRef = useRef(onChange);
  onChangeRef.current = onChange;

  useEffect(() => setDraft(value), [value]);

  useEffect(() => {
    if (draft === value) return;
    const timer = setTimeout(() => onChangeRef.current(draft), debounceMs);
    return () => clearTimeout(timer);
  }, [draft, value, debounceMs]);

  return (
    <div
      className={cn(
        "flex h-10 w-80 items-center gap-2 rounded-full border border-input-border bg-input-bg px-4 focus-within:border-input-border-focus",
        className,
      )}
    >
      <Search className="size-4 shrink-0 text-icon-secondary" aria-hidden />
      <input
        type="search"
        value={draft}
        onChange={(event) => setDraft(event.target.value)}
        placeholder={placeholder}
        aria-label={placeholder}
        className="min-w-0 flex-1 bg-transparent text-body-3 text-input-text outline-none placeholder:text-input-placeholder [&::-webkit-search-cancel-button]:hidden"
      />
      {draft && (
        <button
          type="button"
          onClick={() => {
            setDraft("");
            onChange("");
          }}
          aria-label={clearLabel}
          className="text-icon-secondary hover:text-icon-primary"
        >
          <X className="size-4" />
        </button>
      )}
    </div>
  );
}
