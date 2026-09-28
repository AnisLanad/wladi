"use client";

import { Bell } from "lucide-react";
import { useFormatter, useNow, useTranslations } from "next-intl";
import { useState } from "react";

import { NotificationCard } from "@/components/shared/notification-card";
import { Button } from "@/components/ui/button";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import { Skeleton } from "@/components/ui/skeleton";
import {
  useAdminNotifications,
  useMarkAllNotificationsRead,
  useMarkNotificationRead,
} from "@/features/notifications/hooks";

/** Cloche du header : alertes non lues de l'admin (GET /api/admin/notifications). */
export function NotificationBell() {
  const t = useTranslations("notifications");
  const format = useFormatter();
  const now = useNow({ updateInterval: 60_000 });
  const [open, setOpen] = useState(false);
  const { data, isLoading, isError } = useAdminNotifications();
  const markRead = useMarkNotificationRead();
  const markAll = useMarkAllNotificationsRead();
  const unread = data?.unread ?? 0;

  return (
    <Popover open={open} onOpenChange={setOpen}>
      <PopoverTrigger asChild>
        <Button
          variant="ghost"
          size="icon"
          className="relative rounded-full"
          aria-label={unread ? t("bellUnread", { count: unread }) : t("bell")}
        >
          <Bell className="size-6" />
          {unread > 0 && (
            <span className="absolute top-1 right-1 flex h-4 min-w-4 items-center justify-center rounded-full bg-destructive px-1 text-caption text-inverse">
              {unread > 9 ? "9+" : unread}
            </span>
          )}
        </Button>
      </PopoverTrigger>
      <PopoverContent align="end" className="w-96 gap-0 p-0">
        <div className="flex items-center justify-between border-b border-primary px-6 py-4">
          <p className="text-body-1 font-medium">{t("title")}</p>
          {unread > 0 && (
            <Button
              variant="link"
              size="xs"
              onClick={() => markAll.mutate()}
              disabled={markAll.isPending}
            >
              {t("markAllRead")}
            </Button>
          )}
        </div>
        <div className="max-h-96 divide-y divide-border overflow-y-auto">
          {isLoading &&
            Array.from({ length: 3 }, (_, index) => (
              <div key={index} className="px-6 py-5">
                <Skeleton className="h-10 w-full" />
              </div>
            ))}
          {isError && <p className="px-6 py-8 text-center text-secondary">{t("error")}</p>}
          {data?.items.length === 0 && (
            <p className="px-6 py-8 text-center text-secondary">{t("empty")}</p>
          )}
          {data?.items.map((notification) => (
            <NotificationCard
              key={notification.id}
              kind={notification.kind}
              title={notification.title}
              description={notification.body}
              meta={format.relativeTime(new Date(notification.created_at), now)}
              href={notification.link || undefined}
              unread={!notification.is_read}
              onClick={() => {
                if (!notification.is_read) markRead.mutate(notification.id);
                setOpen(false);
              }}
            />
          ))}
        </div>
      </PopoverContent>
    </Popover>
  );
}
