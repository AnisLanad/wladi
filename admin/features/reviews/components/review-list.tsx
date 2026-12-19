"use client";

import { Camera } from "lucide-react";
import Link from "next/link";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";

import { DataTable, type Column } from "@/components/data-table/data-table";
import { useTableUrlState } from "@/components/data-table/use-table-url-state";
import { CountTabs } from "@/components/shared/count-tabs";
import { ExportButton } from "@/components/shared/export-button";
import { SearchInput } from "@/components/shared/search-input";
import { SortMenu } from "@/components/shared/sort-menu";
import { Button } from "@/components/ui/button";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Thumbnail } from "@/features/catalog/components/product-thumbnail";
import { formatDate } from "@/lib/format";

import { useReview, useReviews } from "../hooks";
import { REVIEW_TABS, type AdminReview } from "../types";
import { ReviewActions } from "./review-actions";
import { RatingStars, ReviewStatusBadge } from "./review-bits";
import { ReviewDialog } from "./review-dialog";

const ALL_RATINGS = "__all__";

/**
 * Modération des avis produits (pas de maquette : calquée sur les Validations) :
 * GET /api/admin/reviews. `?review=<id>` ouvre directement un avis (cloche).
 */
export function ReviewList() {
  const t = useTranslations("reviews");
  const tc = useTranslations("common");
  const locale = useLocale();
  const router = useRouter();
  const pathname = usePathname();
  const searchParams = useSearchParams();
  const table = useTableUrlState({
    defaultSort: "-created_at",
    filterKeys: ["tab", "rating"],
  });
  const { data, isLoading, isError, refetch } = useReviews(table.params);
  const [viewingId, setViewingId] = useState<number | null>(null);

  const linkedId = Number(searchParams.get("review")) || null;
  const openId = viewingId ?? linkedId;
  const rows = data?.data ?? [];
  const fromList = rows.find((row) => row.id === openId);
  // Avis absent de la page affichée (lien de la cloche) : chargé à part, une fois la liste reçue.
  const linked = useReview(openId !== null && data && !fromList ? openId : null);
  const viewing = openId === null ? null : (fromList ?? linked.data ?? null);

  const close = () => {
    setViewingId(null);
    if (linkedId !== null) {
      const next = new URLSearchParams(searchParams.toString());
      next.delete("review");
      const query = next.toString();
      router.replace(query ? `${pathname}?${query}` : pathname, { scroll: false });
    }
  };

  const tab = table.filters.tab ?? "all";
  const counts = data?.meta.counts;

  const columns: Column<AdminReview>[] = [
    {
      id: "product",
      header: t("columns.product"),
      sortField: "product",
      cell: (row) => (
        <Link
          href={`/catalogue/${row.product.id}`}
          className="flex items-center gap-3 font-medium text-primary hover:underline"
        >
          <Thumbnail src={row.product.thumbnail} alt={row.product.name} />
          <span className="line-clamp-2">{row.product.name}</span>
        </Link>
      ),
      className: "min-w-56",
    },
    {
      id: "client",
      header: t("columns.client"),
      sortField: "customer",
      cell: (row) => (
        <span className="flex flex-col">
          <span className="font-medium text-primary">{row.customer.name}</span>
          <span className="text-label text-secondary">{row.customer.email}</span>
        </span>
      ),
    },
    {
      id: "rating",
      header: t("columns.rating"),
      sortField: "rating",
      cell: (row) => <RatingStars rating={row.rating} />,
      className: "whitespace-nowrap",
    },
    {
      id: "excerpt",
      header: t("columns.excerpt"),
      cell: (row) => (
        <Button
          variant="ghost"
          className="h-auto max-w-80 flex-col items-start gap-0.5 px-1 py-1 text-start whitespace-normal"
          onClick={() => setViewingId(row.id)}
        >
          {row.title && <span className="font-medium text-primary">{row.title}</span>}
          <span className="line-clamp-2 text-secondary">{row.comment || t("noComment")}</span>
          {row.images.length > 0 && (
            <span className="inline-flex items-center gap-1 text-label text-main">
              <Camera className="size-3.5" aria-hidden />
              {t("photos", { count: row.images.length })}
            </span>
          )}
        </Button>
      ),
    },
    {
      id: "date",
      header: t("columns.date"),
      sortField: "created_at",
      cell: (row) => formatDate(row.created_at, locale),
      className: "whitespace-nowrap",
    },
    {
      id: "status",
      header: t("columns.status"),
      sortField: "status",
      cell: (row) => (
        <span className="flex flex-col gap-1">
          <ReviewStatusBadge status={row.status} />
          {row.rejection_reason && (
            <span className="text-label text-secondary">{row.rejection_reason}</span>
          )}
        </span>
      ),
    },
    {
      id: "action",
      header: t("columns.action"),
      cell: (row) => <ReviewActions review={row} />,
      className: "w-64",
    },
  ];

  return (
    <div className="flex flex-col gap-4">
      <div className="flex flex-wrap items-center gap-3">
        <SearchInput
          value={table.q}
          onChange={table.setQuery}
          placeholder={t("searchPlaceholder")}
          clearLabel={tc("clear")}
        />
        <SortMenu
          label={tc("sort")}
          value={table.sort}
          onChange={table.setSort}
          options={[
            { value: "-created_at", label: t("sort.newest") },
            { value: "created_at", label: t("sort.oldest") },
            { value: "-rating", label: t("sort.ratingDesc") },
            { value: "rating", label: t("sort.ratingAsc") },
          ]}
        />
        <Select
          value={table.filters.rating || ALL_RATINGS}
          onValueChange={(value) =>
            table.setFilters({ ...table.filters, rating: value === ALL_RATINGS ? "" : value })
          }
        >
          <SelectTrigger className="w-44" aria-label={t("ratingFilter")}>
            <SelectValue />
          </SelectTrigger>
          <SelectContent>
            <SelectItem value={ALL_RATINGS}>{t("allRatings")}</SelectItem>
            {[5, 4, 3, 2, 1].map((stars) => (
              <SelectItem key={stars} value={String(stars)}>
                {t("stars", { count: stars })}
              </SelectItem>
            ))}
          </SelectContent>
        </Select>
        <ExportButton path="admin/reviews" params={table.params} label={tc("export")} />
      </div>

      <CountTabs
        ariaLabel={t("tabsLabel")}
        value={tab}
        onChange={(value) =>
          table.setFilters({ ...table.filters, tab: value === "all" ? "" : value })
        }
        tabs={REVIEW_TABS.map((value) => ({
          value,
          label: t(`tabs.${value}`),
          count: value === "all" ? undefined : counts?.[value],
        }))}
        className="self-start"
      />

      <DataTable
        columns={columns}
        rows={data?.data}
        getRowId={(row) => String(row.id)}
        isLoading={isLoading}
        isError={isError}
        onRetry={() => refetch()}
        sort={table.sort}
        onSortChange={table.setSort}
        emptyTitle={t("empty")}
        pagination={
          data
            ? {
                page: table.page,
                limit: table.limit,
                total: data.meta.total,
                onPageChange: table.setPage,
              }
            : undefined
        }
      />
      <ReviewDialog review={viewing} onOpenChange={(open) => !open && close()} />
    </div>
  );
}
