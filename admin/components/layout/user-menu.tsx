"use client";

import { ChevronDown, History, Languages, LogOut, UserRound } from "lucide-react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";
import { useTransition } from "react";

import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuRadioGroup,
  DropdownMenuRadioItem,
  DropdownMenuSeparator,
  DropdownMenuSub,
  DropdownMenuSubContent,
  DropdownMenuSubTrigger,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { useLogout } from "@/features/auth/hooks";
import { displayName, initials } from "@/features/auth/types";
import { useProfile } from "@/features/profile/hooks";
import { setLocale } from "@/i18n/actions";
import { locales } from "@/i18n/config";

export function UserAvatar({ className }: { className?: string }) {
  const { data: user } = useProfile();
  return (
    <Avatar className={className}>
      {user?.avatar_url && <AvatarImage src={user.avatar_url} alt="" />}
      <AvatarFallback className="bg-main text-body-1 text-inverse">
        {user ? initials(user) : ""}
      </AvatarFallback>
    </Avatar>
  );
}

/** Avatar du header : profil, journal d'activité, langue, déconnexion. */
export function UserMenu() {
  const t = useTranslations("nav");
  const locale = useLocale();
  const router = useRouter();
  const [, startTransition] = useTransition();
  const { data: user } = useProfile();
  const logout = useLogout();

  return (
    <DropdownMenu>
      <DropdownMenuTrigger
        className="relative rounded-full outline-none focus-visible:ring-3 focus-visible:ring-ring/50"
        aria-label={t("userMenu")}
      >
        <UserAvatar className="size-12" />
        <span className="absolute -right-0.5 -bottom-0.5 flex size-4 items-center justify-center rounded-full border border-primary bg-surface">
          <ChevronDown className="size-3 text-icon-main" aria-hidden />
        </span>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end" className="w-64">
        {user && (
          <DropdownMenuLabel className="flex flex-col">
            <span className="text-body-3 font-medium text-primary">{displayName(user)}</span>
            <span className="truncate text-label font-normal text-secondary">{user.email}</span>
          </DropdownMenuLabel>
        )}
        <DropdownMenuSeparator />
        <DropdownMenuItem asChild>
          <Link href="/profile">
            <UserRound /> {t("profile")}
          </Link>
        </DropdownMenuItem>
        <DropdownMenuItem asChild>
          <Link href="/activity">
            <History /> {t("activity")}
          </Link>
        </DropdownMenuItem>
        <DropdownMenuSub>
          <DropdownMenuSubTrigger>
            <Languages /> {t("language")}
          </DropdownMenuSubTrigger>
          <DropdownMenuSubContent>
            <DropdownMenuRadioGroup
              value={locale}
              onValueChange={(value) =>
                startTransition(async () => {
                  await setLocale(value);
                  router.refresh();
                })
              }
            >
              {locales.map((value) => (
                <DropdownMenuRadioItem key={value} value={value}>
                  {t(`languages.${value}`)}
                </DropdownMenuRadioItem>
              ))}
            </DropdownMenuRadioGroup>
          </DropdownMenuSubContent>
        </DropdownMenuSub>
        <DropdownMenuSeparator />
        <DropdownMenuItem variant="destructive" onSelect={() => logout.mutate()}>
          <LogOut /> {t("logout")}
        </DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
