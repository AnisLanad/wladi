import type { ReactNode } from "react";

import { cn } from "@/lib/utils";

/** Carte de section des pages admin (« Store information », « Security »…). */
export function SectionCard({
  title,
  description,
  action,
  children,
  className,
  bodyClassName,
}: {
  title?: string;
  description?: string;
  action?: ReactNode;
  children: ReactNode;
  className?: string;
  bodyClassName?: string;
}) {
  return (
    <section className={cn("rounded-lg border border-primary bg-surface", className)}>
      {(title || action) && (
        <header className="flex items-start justify-between gap-4 px-6 pt-6">
          <div className="flex flex-col gap-1">
            {title && <h2 className="text-body-1 font-medium text-primary">{title}</h2>}
            {description && <p className="text-label text-secondary">{description}</p>}
          </div>
          {action}
        </header>
      )}
      <div className={cn("flex flex-col gap-5 p-6", bodyClassName)}>{children}</div>
    </section>
  );
}
