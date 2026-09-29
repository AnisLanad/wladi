"use client";

import { PackageX, TriangleAlert } from "lucide-react";
import Link from "next/link";
import { useTranslations } from "next-intl";

import { useStockAlerts } from "../hooks";
import type { StockAlertProduct } from "../types";

function names(products: StockAlertProduct[], total: number, more: (count: number) => string) {
  const list = products.map((product) => product.name).join(", ");
  return total > products.length ? `${list} ${more(total - products.length)}` : list;
}

/** Alertes stock du dashboard : « 2 produits en rupture : Nespresso Vertuo, Dior Sauvage ». */
export function StockAlertsBanner() {
  const t = useTranslations("catalog.stockAlerts");
  const { data } = useStockAlerts();
  if (!data || (!data.out_of_stock.count && !data.low_stock.count)) return null;
  const more = (count: number) => t("more", { count });
  return (
    <div className="flex flex-col gap-3">
      {data.out_of_stock.count > 0 && (
        <Link
          href="/catalogue?stock_status=out_of_stock"
          className="flex items-center gap-3 rounded-lg border border-error bg-alert-error-bg px-5 py-4 text-body-2 text-alert-error-text hover:underline"
        >
          <PackageX className="size-5 shrink-0" aria-hidden />
          {t("outOfStock", {
            count: data.out_of_stock.count,
            names: names(data.out_of_stock.products, data.out_of_stock.count, more),
          })}
        </Link>
      )}
      {data.low_stock.count > 0 && (
        <Link
          href="/catalogue?sort=stock"
          className="flex items-center gap-3 rounded-lg border border-warning bg-alert-warning-bg px-5 py-4 text-body-2 text-alert-warning-text hover:underline"
        >
          <TriangleAlert className="size-5 shrink-0" aria-hidden />
          {t("lowStock", {
            count: data.low_stock.count,
            threshold: data.threshold,
            names: names(data.low_stock.products, data.low_stock.count, more),
          })}
        </Link>
      )}
    </div>
  );
}
