import { expect, test } from "@playwright/test";

test("intentional fail: wrong storefront title", async ({ page }) => {
  await page.goto("/");
  await expect(page.locator("#app-title")).toHaveText("Northstar Shop");
});

test("intentional fail: wrong cart total after adding hoodie", async ({ page }) => {
  await page.goto("/");
  await page.click('button[data-add="hoodie"]');
  await expect(page.locator("#total-price")).toHaveText("Total: $70.00");
});

test("control pass: checkout header is visible", async ({ page }) => {
  await page.goto("/");
  await expect(page.locator("#checkout-title")).toHaveText("Checkout");
});

