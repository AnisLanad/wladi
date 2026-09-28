"use client";

import { SlidersHorizontal } from "lucide-react";
import { useState, type ReactNode } from "react";

import { Button } from "@/components/ui/button";
import {
  Sheet,
  SheetContent,
  SheetDescription,
  SheetFooter,
  SheetHeader,
  SheetTitle,
  SheetTrigger,
} from "@/components/ui/sheet";

type Props = {
  label: string;
  title: string;
  description?: string;
  applyLabel: string;
  resetLabel: string;
  /** Nombre de filtres actifs (pastille sur le bouton). */
  activeCount?: number;
  onApply: () => void;
  onReset: () => void;
  children: ReactNode;
};

/** Bouton « Filter » ouvrant un panneau latéral de filtres (valeurs appliquées à l'URL par l'appelant). */
export function FilterSheet({
  label,
  title,
  description,
  applyLabel,
  resetLabel,
  activeCount = 0,
  onApply,
  onReset,
  children,
}: Props) {
  const [open, setOpen] = useState(false);
  return (
    <Sheet open={open} onOpenChange={setOpen}>
      <SheetTrigger asChild>
        <Button variant="outline">
          {label}
          {activeCount > 0 && (
            <span className="flex size-5 items-center justify-center rounded-full bg-main text-label text-inverse">
              {activeCount}
            </span>
          )}
          <SlidersHorizontal data-icon="inline-end" />
        </Button>
      </SheetTrigger>
      <SheetContent className="w-96 sm:max-w-96">
        <SheetHeader>
          <SheetTitle className="text-body-1">{title}</SheetTitle>
          {description && <SheetDescription>{description}</SheetDescription>}
        </SheetHeader>
        <div className="flex flex-1 flex-col gap-6 overflow-y-auto px-4">{children}</div>
        <SheetFooter className="flex-row justify-end gap-2">
          <Button
            variant="outline"
            onClick={() => {
              onReset();
              setOpen(false);
            }}
          >
            {resetLabel}
          </Button>
          <Button
            onClick={() => {
              onApply();
              setOpen(false);
            }}
          >
            {applyLabel}
          </Button>
        </SheetFooter>
      </SheetContent>
    </Sheet>
  );
}
