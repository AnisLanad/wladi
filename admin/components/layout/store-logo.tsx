"use client";

import Image from "next/image";

import { AppLogo } from "@/components/shared/app-logo";
import { useGeneralSettings } from "@/features/settings/hooks";
import { cn } from "@/lib/utils";

/** Logo de la boutique (Settings › General), ou logo Wladi à défaut. */
export function StoreLogo({ className }: { className?: string }) {
  const { data } = useGeneralSettings();
  if (data?.logo) {
    return (
      <span className={cn("relative block h-10 w-36", className)}>
        <Image
          src={data.logo}
          alt={data.store_name}
          fill
          unoptimized
          sizes="9rem"
          className="object-contain"
        />
      </span>
    );
  }
  return (
    <span className={cn("flex items-center text-main", className)}>
      <AppLogo title={data?.store_name ?? "Wladi"} className="h-8" />
    </span>
  );
}
