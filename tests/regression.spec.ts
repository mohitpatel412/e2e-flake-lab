import { expect, test } from "@playwright/test";

test("regression: checkout baseline remains stable", async ({ page }) => {
  await page.goto("/");
  await expect(page.locator("#checkout-title")).toHaveText("Checkout");
  await expect(page.locator("#total-price")).toHaveText("Total: $0.00");
});
