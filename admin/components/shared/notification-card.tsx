import {
  Bell,
  ChevronRight,
  FileText,
  Package,
  Phone,
  TrendingUp,
  type LucideIcon,
} from "lucide-react";
import Link from "next/link";

import type { AdminNotificationKind } from "@/features/notifications/types";
import { cn } from "@/lib/utils";

const KIND_ICONS: Record<AdminNotificationKind, { icon: LucideIcon; className: string }> = {
  new_order: { icon: Phone, className: "text-icon-success" },
  pending_receipt: { icon: FileText, className: "text-icon-warning" },
  stock_alert: { icon: Package, className: "text-icon-primary" },
  confirmation: { icon: Phone, className: "text-icon-warning" },
  weekly_report: { icon: TrendingUp, className: "text-icon-main" },
  system: { icon: Bell, className: "text-icon-secondary" },
};

type Props = {
  kind: AdminNotificationKind;
  title: string;
  description?: string;
  meta?: string;
  href?: string;
  unread?: boolean;
  onClick?: () => void;
  className?: string;
};

/** Composant Figma « Notification card » (alertes du dashboard et de la cloche). */
export function NotificationCard({
  kind,
  title,
  description,
  meta,
  href,
  unread,
  onClick,
  className,
}: Props) {
  const { icon: Icon, className: iconClass } = KIND_ICONS[kind] ?? KIND_ICONS.system;
  const content = (
    <>
      <Icon className={cn("size-6 shrink-0", iconClass)} aria-hidden />
      <span className="flex min-w-0 flex-1 flex-col gap-0.5 text-start">
        <span className={cn("truncate text-body-2 text-primary", unread && "font-medium")}>
          {title}
        </span>
        {description && <span className="truncate text-body-3 text-secondary">{description}</span>}
        {meta && <span className="text-label text-tertiary">{meta}</span>}
      </span>
      {unread && <span className="size-2 shrink-0 rounded-full bg-main" aria-hidden />}
      {href && <ChevronRight className="size-5 shrink-0 text-icon-secondary" aria-hidden />}
    </>
  );
  const classes = cn(
    "flex w-full items-center gap-4 px-6 py-5 transition-colors hover:bg-secondary",
    className,
  );
  if (href) {
    return (
      <Link href={href} onClick={onClick} className={classes}>
        {content}
      </Link>
    );
  }
  return onClick ? (
    <button type="button" onClick={onClick} className={classes}>
      {content}
    </button>
  ) : (
    <div className={classes}>{content}</div>
  );
}
