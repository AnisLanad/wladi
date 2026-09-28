import { Header } from "@/components/layout/header";
import { PageMetaProvider } from "@/components/layout/page-meta";
import { Sidebar } from "@/components/layout/sidebar";

/** Coque du back-office (protégée par middleware.ts) : sidebar fixe + header. */
export default function AdminLayout({ children }: { children: React.ReactNode }) {
  return (
    <PageMetaProvider>
      <Sidebar />
      <div className="flex min-h-screen flex-col pl-sidebar">
        <Header />
        <main className="flex-1 p-7">{children}</main>
      </div>
    </PageMetaProvider>
  );
}
