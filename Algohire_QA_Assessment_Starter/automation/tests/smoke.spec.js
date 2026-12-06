const { test, expect } = require('@playwright/test');

test('public home page is reachable', async ({ page }) => {
  await page.goto('/');
  await expect(page.locator('body')).toBeVisible();
  await expect(page).not.toHaveTitle(/error|not found/i);
});

test('room listing has visible content', async ({ page }) => {
  await page.goto('/');
  // Replace this broad assertion with stable, product-specific locators after inspecting the live DOM.
  await expect(page.locator('body')).toContainText(/room|book|bed/i);
});

test('contact form exposes required inputs', async ({ page }) => {
  await page.goto('/');
  // Inspect the live DOM and update selectors if the contact form is on a separate route/section.
  const form = page.locator('form').filter({ has: page.locator('input, textarea') }).first();
  await expect(form).toBeVisible();
  await expect(form.locator('input, textarea').first()).toBeVisible();
});
