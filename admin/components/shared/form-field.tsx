import type { ReactNode } from "react";

import { Label } from "@/components/ui/label";
import { cn } from "@/lib/utils";

/** Composant Figma « Input fields » : libellé, champ, aide ou erreur. */
export function FormField({
  id,
  label,
  error,
  hint,
  required,
  children,
  className,
}: {
  id: string;
  label: string;
  error?: string;
  hint?: string;
  required?: boolean;
  children: ReactNode;
  className?: string;
}) {
  return (
    <div className={cn("flex flex-col gap-2", className)}>
      <Label htmlFor={id} className="text-body-3 font-normal text-primary">
        {label}
        {required && <span className="text-error">*</span>}
      </Label>
      {children}
      {error ? (
        <p id={`${id}-error`} role="alert" className="text-label text-error">
          {error}
        </p>
      ) : (
        hint && <p className="text-label text-input-helper">{hint}</p>
      )}
    </div>
  );
}
