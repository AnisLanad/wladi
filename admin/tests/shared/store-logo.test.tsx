import { screen } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { StoreLogo } from "@/components/layout/store-logo";

import { proxyUrl, server } from "../msw/server";
import { renderWithProviders } from "../utils";

const SETTINGS = {
  store_name: "Boutique Test",
  contact_email: "c@demo.app",
  contact_phone: "0555123456",
  timezone: "Africa/Algiers",
  currency: "DZD",
  default_language: "fr",
  logo: null as string | null,
  updated_at: "2026-01-01T00:00:00Z",
};

function mockSettings(overrides: Partial<typeof SETTINGS> = {}) {
  server.use(
    http.get(proxyUrl("admin/settings/general"), () =>
      HttpResponse.json({ ...SETTINGS, ...overrides }),
    ),
  );
}

describe("StoreLogo", () => {
  it("affiche le logo Wladi avant la réponse de l'API", () => {
    server.use(http.get(proxyUrl("admin/settings/general"), () => new Promise(() => {})));
    renderWithProviders(<StoreLogo />);

    const logo = screen.getByRole("img", { name: "Wladi" });
    expect(logo.tagName.toLowerCase()).toBe("svg");
  });

  it("repli : logo Wladi nommé d'après la boutique", async () => {
    mockSettings();
    const { container } = renderWithProviders(<StoreLogo />);

    const logo = await screen.findByRole("img", { name: "Boutique Test" });
    expect(logo.tagName.toLowerCase()).toBe("svg");
    expect(container.querySelector("img")).toBeNull();
  });

  it("affiche l'image quand un logo est défini", async () => {
    mockSettings({ logo: "https://cdn.example.com/logo.png" });
    const { container } = renderWithProviders(<StoreLogo />);

    const img = await screen.findByRole("img", { name: "Boutique Test" });
    expect(img.tagName.toLowerCase()).toBe("img");
    expect(img.getAttribute("src")).toContain("logo.png");
    expect(container.querySelector("svg")).toBeNull();
    expect(screen.queryByText("Boutique Test")).toBeNull();
  });

  it("fusionne className", () => {
    server.use(http.get(proxyUrl("admin/settings/general"), () => new Promise(() => {})));
    const { container } = renderWithProviders(<StoreLogo className="extra-cls" />);
    expect(container.firstElementChild).toHaveClass("extra-cls");
  });
});
