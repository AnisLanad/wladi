import { cookies } from "next/headers";
import { getRequestConfig } from "next-intl/server";

import { LOCALE_COOKIE, defaultLocale, isLocale } from "./config";

// Pas de préfixe de locale dans les URL : la langue vient du cookie NEXT_LOCALE.
export default getRequestConfig(async () => {
  const value = (await cookies()).get(LOCALE_COOKIE)?.value;
  const locale = isLocale(value) ? value : defaultLocale;
  return {
    locale,
    timeZone: "Africa/Algiers",
    messages: (await import(`../messages/${locale}.json`)).default,
  };
});
