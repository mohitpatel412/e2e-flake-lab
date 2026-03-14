import { expect, test } from "@playwright/test";

test("storefront title matches live copy", async ({ page }) => {
  await page.goto("/");
  await expect(page.locator("#app-title")).toHaveText("Northstar Store");
});

test("cart total updates after adding hoodie", async ({ page }) => {
  await page.goto("/");
  await page.click('button[data-add="hoodie"]');
  await expect(page.locator("#total-price")).toHaveText("Total: $72.00");
});

test("checkout header is visible", async ({ page }) => {
  await page.goto("/");
  await expect(page.locator("#checkout-title")).toHaveText("Checkout");
});

