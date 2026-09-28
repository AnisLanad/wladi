import { getTranslations } from "next-intl/server";

import { ComingSoon } from "@/components/shared/states";

export default async function Page() {
  const t = await getTranslations("comingSoon");
  return <ComingSoon title={t("title")} description={t("settings_integrations")} />;
}
