import { defineConfig, devices } from "@playwright/test";

/**
 * Parcours critiques du back-office. Prérequis : API Django démarrée
 * (`docker compose up -d` ou `manage.py runserver 0.0.0.0:3000`) et
 * données de dev (`manage.py seed_dev`). L'app admin est lancée par Playwright.
 */
export default defineConfig({
  testDir: "./e2e",
  fullyParallel: false,
  retries: process.env.CI ? 1 : 0,
  reporter: [["list"], ["html", { open: "never" }]],
  use: {
    baseURL: process.env.E2E_BASE_URL ?? "http://localhost:3001",
    viewport: { width: 1440, height: 1000 },
    trace: "retain-on-failure",
    locale: "fr-FR",
  },
  projects: [
    {
      name: "chromium",
      use: { ...devices["Desktop Chrome"], viewport: { width: 1440, height: 1000 } },
    },
  ],
  webServer: {
    command: "npm run dev",
    url: "http://localhost:3001/login",
    reuseExistingServer: true,
    timeout: 120_000,
  },
});
