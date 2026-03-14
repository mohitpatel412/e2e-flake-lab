import { expect, test } from "@playwright/test";

test("smoke: baseline test passes consistently", async ({ page }) => {
  await page.goto("/");
  await expect(page.locator("#app-title")).toHaveText("Northstar Store");
  await expect(page.locator("#status-text")).toHaveText("ready");
  await page.click('button[data-add="hoodie"]');
  await expect(page.locator("#total-price")).toHaveText("Total: $72.00");
});
