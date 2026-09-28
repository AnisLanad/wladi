import { CircleAlert, Construction, Inbox, type LucideIcon } from "lucide-react";
import type { ReactNode } from "react";

import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

type StateProps = {
  title: string;
  description?: string;
  icon?: LucideIcon;
  action?: ReactNode;
  className?: string;
};

function State({ title, description, icon: Icon = Inbox, action, className }: StateProps) {
  return (
    <div
      className={cn(
        "flex flex-col items-center justify-center gap-3 px-6 py-16 text-center",
        className,
      )}
    >
      <Icon className="size-10 text-icon-tertiary" aria-hidden />
      <p className="text-body-1 text-primary">{title}</p>
      {description && <p className="max-w-md text-body-3 text-secondary">{description}</p>}
      {action}
    </div>
  );
}

export function EmptyState(props: StateProps) {
  return <State {...props} />;
}

export function ErrorState({
  title,
  description,
  retryLabel,
  onRetry,
  className,
}: StateProps & { retryLabel?: string; onRetry?: () => void }) {
  return (
    <State
      title={title}
      description={description}
      icon={CircleAlert}
      className={className}
      action={
        onRetry && retryLabel ? (
          <Button variant="outline" onClick={onRetry}>
            {retryLabel}
          </Button>
        ) : undefined
      }
    />
  );
}

/** Page d'une section livrée dans un module ultérieur de PROGRESS.md. */
export function ComingSoon({ title, description }: { title: string; description: string }) {
  return (
    <div className="rounded-lg border border-primary bg-surface">
      <State title={title} description={description} icon={Construction} />
    </div>
  );
}
