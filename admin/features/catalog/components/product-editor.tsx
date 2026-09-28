"use client";

import { ArrowLeft, ChevronRight } from "lucide-react";
import Link from "next/link";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";
import { useEffect, useRef, useState } from "react";
import { toast } from "sonner";

import { usePageMeta } from "@/components/layout/page-meta";
import { ErrorState } from "@/components/shared/states";
import { Skeleton } from "@/components/ui/skeleton";
import { ApiError } from "@/lib/api";
import { formatDateTime } from "@/lib/format";
import { errorMessage } from "@/lib/forms";
import { cn } from "@/lib/utils";

import { fromLocalInput, toLocalInput } from "../datetime";
import { useProduct, useProductStatus, useUpdateProduct } from "../hooks";
import { EDITOR_TABS, type AdminProduct, type EditorTab } from "../types";
import { AttributesTab } from "./attributes-tab";
import { CompletionPanel } from "./completion-panel";
import type { TabHandle, TabSaveResult } from "./editor-tab";
import { InformationTab } from "./information-tab";
import { MediaTab } from "./media-tab";
import { PublicationPanel } from "./publication-panel";
import { VariantsTab } from "./variants-tab";

/** Création (`/catalogue/new`) ou édition (`/catalogue/<id>`) d'un produit. */
export function ProductEditor({ productId }: { productId?: string }) {
  const t = useTranslations("catalog.editor");
  const tc = useTranslations("common");
  const { data, isLoading, isError, error, refetch } = useProduct(productId);

  if (productId && isLoading) {
    return (
      <div className="grid grid-cols-4 gap-6">
        <Skeleton className="col-span-3 h-120" />
        <Skeleton className="h-120" />
      </div>
    );
  }
  if (productId && (isError || !data)) {
    const notFound = error instanceof ApiError && error.status === 404;
    return (
      <ErrorState
        title={notFound ? t("notFound") : t("loadError")}
        retryLabel={notFound ? undefined : tc("retry")}
        onRetry={notFound ? undefined : () => refetch()}
      />
    );
  }
  return <EditorShell key={productId ?? "new"} product={data} />;
}

function isEditorTab(value: string | null): value is EditorTab {
  return EDITOR_TABS.includes(value as EditorTab);
}

function EditorShell({ product }: { product?: AdminProduct }) {
  const t = useTranslations("catalog.editor");
  const tp = useTranslations("catalog.publication");
  const tn = useTranslations("nav");
  const locale = useLocale();
  const router = useRouter();
  const pathname = usePathname();
  const searchParams = useSearchParams();
  const tabParam = searchParams.get("tab");
  const tab: EditorTab = product && isEditorTab(tabParam) ? tabParam : "information";

  const handle = useRef<TabHandle>(null);
  const [busy, setBusy] = useState(false);
  const [launchAt, setLaunchAt] = useState(() => toLocalInput(product?.planned_launch_at));
  const update = useUpdateProduct(product?.id ?? "");
  const status = useProductStatus(product?.id ?? "");

  const title = product ? t("editTitle") : t("createTitle");
  usePageMeta({
    title: tn("catalogue"),
    crumbs: [
      { label: tn("dashboard"), href: "/dashboard" },
      { label: tn("catalogue"), href: "/catalogue" },
      { label: product ? product.name : t("newCrumb") },
    ],
  });

  // Avertit avant de quitter la page avec des modifications non enregistrées.
  useEffect(() => {
    const onBeforeUnload = (event: BeforeUnloadEvent) => {
      if (handle.current?.isDirty()) event.preventDefault();
    };
    window.addEventListener("beforeunload", onBeforeUnload);
    return () => window.removeEventListener("beforeunload", onBeforeUnload);
  }, []);

  /** Sauvegarde l'onglet courant s'il est modifié (toujours pour un produit pas encore créé). */
  const saveCurrent = async (): Promise<TabSaveResult & { saved: boolean }> => {
    const current = handle.current;
    if (!current) return { ok: true, saved: false };
    if (product && !current.isDirty()) return { ok: true, saved: false };
    const result = await current.save();
    return { ...result, saved: result.ok };
  };

  const goToCreated = (created: AdminProduct, nextTab: EditorTab) => {
    toast.success(t("created"));
    router.replace(`/catalogue/${created.id}${nextTab === "information" ? "" : `?tab=${nextTab}`}`);
  };

  const changeTab = async (next: EditorTab) => {
    if (next === tab || busy) return;
    setBusy(true);
    try {
      const result = await saveCurrent();
      if (!result.ok) return;
      if (result.created) return goToCreated(result.created, next);
      if (result.saved) toast.success(t("autoSaved"));
      const params = new URLSearchParams(searchParams.toString());
      if (next === "information") params.delete("tab");
      else params.set("tab", next);
      const query = params.toString();
      router.replace(query ? `${pathname}?${query}` : pathname, { scroll: false });
    } finally {
      setBusy(false);
    }
  };

  /** Enregistre la date de lancement si elle a changé. */
  const saveLaunchDate = async () => {
    if (!product || toLocalInput(product.planned_launch_at) === launchAt) return;
    await update.mutateAsync({ planned_launch_at: fromLocalInput(launchAt) });
  };

  const onSaveDraft = async () => {
    setBusy(true);
    try {
      const result = await saveCurrent();
      if (!result.ok) return;
      if (result.created) return goToCreated(result.created, tab);
      if (!product) return;
      await saveLaunchDate();
      if (product.status !== "draft") await status.mutateAsync("unpublish");
      toast.success(tp("draftSaved"));
    } catch (error) {
      toast.error(errorMessage(error, t("saveError")));
    } finally {
      setBusy(false);
    }
  };

  const onPublish = async () => {
    if (!product) return;
    setBusy(true);
    try {
      const result = await saveCurrent();
      if (!result.ok) return;
      await saveLaunchDate();
      const published = await status.mutateAsync("publish");
      if (published.is_scheduled && published.planned_launch_at) {
        toast.success(
          tp("scheduled", { date: formatDateTime(published.planned_launch_at, locale) }),
        );
      } else {
        toast.success(tp("published"));
      }
    } catch (error) {
      toast.error(errorMessage(error, tp("publishError")));
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="flex flex-col gap-5">
      <nav aria-label="breadcrumb" className="flex items-center gap-2 text-body-3">
        <Link
          href="/catalogue"
          className="flex items-center gap-2 text-main hover:underline"
          aria-label={t("backToList")}
        >
          <ArrowLeft className="size-4" aria-hidden />
          {tn("catalogue")}
        </Link>
        <ChevronRight className="size-3.5 text-icon-secondary" aria-hidden />
        <span className="text-secondary" aria-current="page">
          {title}
        </span>
      </nav>

      <div className="grid grid-cols-4 items-start gap-6">
        <section className="col-span-3 rounded-lg border border-primary bg-surface">
          <div
            role="tablist"
            aria-label={t("tabsLabel")}
            className="mx-6 flex gap-2 border-b border-primary pt-4"
          >
            {EDITOR_TABS.map((value) => (
              <button
                key={value}
                id={`product-tab-${value}`}
                type="button"
                role="tab"
                aria-selected={tab === value}
                aria-controls="product-tab-panel"
                disabled={busy}
                onClick={() => void changeTab(value)}
                className={cn(
                  "-mb-px border-b-2 px-4 py-3 text-body-3 transition-colors disabled:cursor-wait",
                  tab === value
                    ? "border-main text-main"
                    : "border-transparent text-secondary hover:text-primary",
                )}
              >
                {t(`tabs.${value}`)}
              </button>
            ))}
          </div>
          <div
            id="product-tab-panel"
            role="tabpanel"
            aria-labelledby={`product-tab-${tab}`}
            className="p-6"
          >
            {tab === "information" && (
              <InformationTab
                ref={handle}
                product={product}
                createExtras={
                  launchAt ? { planned_launch_at: fromLocalInput(launchAt) } : undefined
                }
              />
            )}
            {product && tab === "media" && <MediaTab ref={handle} product={product} />}
            {product && tab === "attributes" && <AttributesTab ref={handle} product={product} />}
            {product && tab === "variants" && <VariantsTab ref={handle} product={product} />}
          </div>
        </section>

        <aside className="flex flex-col gap-6">
          <PublicationPanel
            product={product}
            launchAt={launchAt}
            onLaunchAtChange={setLaunchAt}
            onSaveDraft={() => void onSaveDraft()}
            onPublish={() => void onPublish()}
            pending={busy}
          />
          <CompletionPanel completion={product?.completion} />
        </aside>
      </div>
    </div>
  );
}
