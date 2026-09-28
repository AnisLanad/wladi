import { expect, test } from "@playwright/test";

// Comptes / données créés par `manage.py seed_dev` (mot de passe DEV_SEED_PASSWORD).
const ADMIN = {
  email: "admin@lajouzi.dev",
  password: process.env.DEV_SEED_PASSWORD ?? "motdepasse123",
};

// PNG 1x1 minimal encodé en base64 : évite de dépendre d'un fichier fixture sur disque.
const PNG_1X1 = Buffer.from(
  "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=",
  "base64",
);

test.describe("catalogue : création d'un produit (parcours critique)", () => {
  test("remplit les 4 onglets, enregistre en brouillon puis publie", async ({ page, request }) => {
    await page.goto("/login");
    await page.getByLabel("Email").fill(ADMIN.email);
    await page.getByLabel("Mot de passe", { exact: true }).fill(ADMIN.password);
    await page.getByRole("button", { name: "Se connecter" }).click();
    await expect(page).toHaveURL(/\/dashboard$/);

    const productName = `Produit test e2e ${Date.now()}`;
    let productId: string | null = null;

    try {
      // --- Onglet Information ---------------------------------------------------
      await page.goto("/catalogue/new");
      await page.waitForSelector("#product-name", { timeout: 30_000 });

      await page.fill("#product-name", productName);
      await page.fill("#product-description", "Description créée par le test e2e.");
      await page.locator("#product-category").click();
      await page.getByRole("option", { name: "Headphones" }).click();

      // Le premier changement d'onglet crée le brouillon (POST) puis redirige.
      await page.getByRole("tab", { name: "Médias" }).click();
      await page.waitForURL(/\/catalogue\/[0-9a-f-]{36}\?tab=media$/, { timeout: 30_000 });
      const match = page.url().match(/\/catalogue\/([0-9a-f-]{36})/);
      productId = match?.[1] ?? null;
      expect(productId).not.toBeNull();

      // --- Onglet Médias ----------------------------------------------------------
      await page.setInputFiles("#product-images", {
        name: "produit.png",
        mimeType: "image/png",
        buffer: PNG_1X1,
      });
      await expect(page.getByText("Image principale")).toBeVisible({ timeout: 30_000 });

      // --- Onglet Caractéristiques --------------------------------------------------
      await page.getByRole("tab", { name: "Caractéristiques" }).click();
      await page.getByRole("button", { name: "Power" }).click();
      await page.getByLabel(/Valeur 1/).fill("25 W");

      // --- Onglet Variantes & stock ------------------------------------------------
      await page.getByRole("tab", { name: "Variantes & stock" }).click();
      await page.getByRole("button", { name: "Ajouter une variante" }).click();
      await page.getByLabel(/Taille \/ option 1/).fill("Standard");
      await page.getByLabel(/^Stock 1$/).fill("12");

      // --- Enregistrement en brouillon puis publication -----------------------------
      await page.getByRole("button", { name: "Enregistrer en brouillon" }).click();
      await expect(page.getByText("Brouillon enregistré.")).toBeVisible({ timeout: 15_000 });
      await expect(page.getByText("100%")).toBeVisible({ timeout: 15_000 });

      const publish = page.getByRole("button", { name: "Publier" });
      await expect(publish).toBeEnabled();
      await publish.click();
      await expect(page.getByText("Produit publié.")).toBeVisible({ timeout: 15_000 });
    } finally {
      // Nettoyage : supprime le produit créé par le test en appelant l'API Django directement
      // (`request` de Playwright est un contexte indépendant du navigateur, sans le cookie de
      // session admin posé par le proxy Next : on se réauthentifie pour obtenir un Bearer).
      if (productId) {
        const apiBase = process.env.E2E_API_BASE_URL ?? "http://localhost:3000";
        const loginResponse = await request.post(`${apiBase}/api/admin/auth/login`, {
          data: { email: ADMIN.email, password: ADMIN.password },
        });
        const { access } = (await loginResponse.json()) as { access: string };
        await request.delete(`${apiBase}/api/admin/products/${productId}`, {
          headers: { Authorization: `Bearer ${access}` },
        });
      }
    }
  });
});
