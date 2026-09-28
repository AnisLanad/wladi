import { expect, test } from "@playwright/test";

// Comptes créés par `manage.py seed_dev` (mot de passe DEV_SEED_PASSWORD).
const ADMIN = {
  email: "admin@lajouzi.dev",
  password: process.env.DEV_SEED_PASSWORD ?? "motdepasse123",
};
const CUSTOMER = { email: "client@lajouzi.dev", password: ADMIN.password };

test.describe("connexion au back-office", () => {
  test("redirige vers /login puis vers la page demandée après connexion", async ({ page }) => {
    await page.goto("/settings/general");
    await expect(page).toHaveURL(/\/login\?next=%2Fsettings%2Fgeneral/);

    await page.getByLabel("Email").fill(ADMIN.email);
    await page.getByLabel("Mot de passe", { exact: true }).fill(ADMIN.password);
    await page.getByRole("button", { name: "Se connecter" }).click();

    await expect(page).toHaveURL(/\/settings\/general$/);
    await expect(page.getByRole("heading", { name: "Informations de la boutique" })).toBeVisible();
  });

  test("refuse un compte client", async ({ page }) => {
    await page.goto("/login");
    await page.getByLabel("Email").fill(CUSTOMER.email);
    await page.getByLabel("Mot de passe", { exact: true }).fill(CUSTOMER.password);
    await page.getByRole("button", { name: "Se connecter" }).click();

    await expect(page.getByText("Ce compte n'a pas accès au back-office.")).toBeVisible();
    await expect(page).toHaveURL(/\/login/);
  });

  test("la déconnexion ferme la session", async ({ page }) => {
    await page.goto("/login");
    await page.getByLabel("Email").fill(ADMIN.email);
    await page.getByLabel("Mot de passe", { exact: true }).fill(ADMIN.password);
    await page.getByRole("button", { name: "Se connecter" }).click();
    await expect(page).toHaveURL(/\/dashboard$/);

    await page.getByRole("button", { name: "Menu du compte" }).click();
    await page.getByRole("menuitem", { name: "Déconnexion" }).click();
    await expect(page).toHaveURL(/\/login/);

    await page.goto("/profile");
    await expect(page).toHaveURL(/\/login\?next=%2Fprofile/);
  });
});
