import { expect, test } from '@playwright/test';

test('la page d’accueil affiche l’identité ANONYM', async ({ page }) => {
  await page.goto('/');
  await expect(page).toHaveTitle(/ANONYM/);
  await expect(page.getByRole('heading', { name: /Reçois les mots/ })).toBeVisible();
  await expect(page.getByRole('link', { name: /Créer mon lien/ })).toBeVisible();
});

test('la page d’accueil ne déborde pas sur mobile', async ({ page }) => {
  await page.goto('/');
  const dimensions = await page.evaluate(() => ({ width: document.documentElement.scrollWidth, viewport: window.innerWidth }));
  expect(dimensions.width).toBeLessThanOrEqual(dimensions.viewport);
});
