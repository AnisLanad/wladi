import "@testing-library/jest-dom/vitest";

import { cleanup } from "@testing-library/react";
import { toast } from "sonner";
import { afterAll, afterEach, beforeAll, vi } from "vitest";

import { server } from "./msw/server";

// Next : navigation mockée (App Router indisponible hors serveur Next).
export const routerMock = {
  push: vi.fn(),
  replace: vi.fn(),
  refresh: vi.fn(),
  back: vi.fn(),
  prefetch: vi.fn(),
};
export const navigationState = { pathname: "/dashboard", searchParams: new URLSearchParams() };

vi.mock("next/navigation", () => ({
  useRouter: () => routerMock,
  usePathname: () => navigationState.pathname,
  useSearchParams: () => navigationState.searchParams,
  redirect: vi.fn(),
}));

// Server action : pas d'exécution serveur en test.
vi.mock("@/i18n/actions", () => ({ setLocale: vi.fn(async () => undefined) }));

beforeAll(() => server.listen({ onUnhandledFrame: "error" }));
afterEach(() => {
  server.resetHandlers();
  cleanup();
  vi.clearAllMocks();
  navigationState.pathname = "/dashboard";
  navigationState.searchParams = new URLSearchParams();
  // Sonner garde ses toasts dans un état global indépendant de React : sans ça, un toast
  // affiché par un test (ex. "Enregistré.") reste visible et pollue les assertions suivantes.
  toast.dismiss();
});
afterAll(() => server.close());

// Radix UI : APIs absentes de jsdom.
class ResizeObserverStub {
  observe() {}
  unobserve() {}
  disconnect() {}
}
globalThis.ResizeObserver ??= ResizeObserverStub as unknown as typeof ResizeObserver;
Element.prototype.scrollIntoView ??= () => {};
Element.prototype.hasPointerCapture ??= () => false;
Element.prototype.releasePointerCapture ??= () => {};

// jsdom : `URL.createObjectURL` existe mais échoue sur un `File` (aperçu d'image en amont d'un upload).
URL.createObjectURL = vi.fn(() => "blob:mock");
URL.revokeObjectURL = vi.fn();
