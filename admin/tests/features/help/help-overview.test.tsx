import { screen } from "@testing-library/react";
import { http, HttpResponse } from "msw";
import { describe, expect, it } from "vitest";

import { HelpNav } from "@/features/help/components/help-nav";
import { HelpOverview } from "@/features/help/components/help-overview";

import { navigationState } from "../../setup";
import { proxyUrl, server } from "../../msw/server";
import { renderWithProviders } from "../../utils";
import { paged, ticket } from "./fixtures";

function support(open: number, onRequest?: (url: URL) => void) {
  server.use(
    http.get(proxyUrl("admin/support"), ({ request }) => {
      onRequest?.(new URL(request.url));
      return HttpResponse.json(paged([ticket()], { counts: { open, resolved: 2 } }));
    }),
  );
}

describe("HelpOverview", () => {
  it("demande uniquement les messages ouverts (limit=1) et affiche le compteur", async () => {
    let params: URLSearchParams | null = null;
    support(4, (url) => (params = url.searchParams));
    renderWithProviders(<HelpOverview />);

    expect(await screen.findByText("4 messages en attente")).toBeInTheDocument();
    expect(params!.get("status")).toBe("open");
    expect(params!.get("limit")).toBe("1");
  });

  it("pluriel : 1 message / aucun message", async () => {
    support(1);
    const first = renderWithProviders(<HelpOverview />);
    expect(await screen.findByText("1 message en attente")).toBeInTheDocument();
    first.unmount();

    support(0);
    renderWithProviders(<HelpOverview />);
    expect(await screen.findByText("Aucun message en attente")).toBeInTheDocument();
  });

  it("chargement : points de suspension avant la réponse", () => {
    support(2);
    renderWithProviders(<HelpOverview />);
    expect(screen.getByText("…")).toBeInTheDocument();
  });

  it("liens vers les messages et les pages ; guide rapide affiché", async () => {
    support(2);
    renderWithProviders(<HelpOverview />);
    expect(screen.getByRole("link", { name: "Voir les messages" })).toHaveAttribute(
      "href",
      "/help/support",
    );
    expect(screen.getByRole("link", { name: "Gérer les pages" })).toHaveAttribute(
      "href",
      "/help/pages",
    );
    expect(screen.getByText("Guide rapide")).toBeInTheDocument();
    expect(screen.getByText("Confirmations")).toBeInTheDocument();
    await screen.findByText("2 messages en attente");
  });
});

describe("HelpNav", () => {
  it("marque la section courante avec aria-current", () => {
    navigationState.pathname = "/help/pages";
    renderWithProviders(<HelpNav />);
    expect(screen.getByRole("link", { name: "Pages de contenu" })).toHaveAttribute(
      "aria-current",
      "page",
    );
    expect(screen.getByRole("link", { name: "Accueil" })).not.toHaveAttribute("aria-current");
    expect(screen.getByRole("link", { name: "Messages clients" })).toHaveAttribute(
      "href",
      "/help/support",
    );
  });
});
