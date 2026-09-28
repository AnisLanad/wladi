import { screen } from "@testing-library/react";
import { http, HttpResponse } from "msw";

import { api } from "@/lib/api";

import { proxyUrl, server } from "../msw/server";
import { renderWithProviders } from "../utils";

// Vérifie l'infrastructure de test (msw, i18n, providers) ; les tests
// fonctionnels du module sont écrits par le sous-agent test-writer.
describe("infrastructure de test", () => {
  it("intercepte les appels du proxy avec msw", async () => {
    server.use(http.get(proxyUrl("admin/profile"), () => HttpResponse.json({ email: "a@b.c" })));
    await expect(api.get<{ email: string }>("admin/profile")).resolves.toEqual({ email: "a@b.c" });
  });

  it("rend avec les traductions FR", () => {
    renderWithProviders(<p>ok</p>);
    expect(screen.getByText("ok")).toBeInTheDocument();
  });
});
