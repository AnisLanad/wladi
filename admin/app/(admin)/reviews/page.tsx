import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Suspense } from "react";

import { ReviewList } from "@/features/reviews/components/review-list";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("nav");
  return { title: t("reviews") };
}

export default function ReviewsPage() {
  return (
    <Suspense>
      <ReviewList />
    </Suspense>
  );
}
