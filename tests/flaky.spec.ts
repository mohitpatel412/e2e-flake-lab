import { expect, test } from "@playwright/test";

test("search status transitions to ready for hoodie search", async ({ page }) => {
  await page.goto("/");
  await page.fill("#search-input", "hoodie");
  await expect(page.locator("#status-text")).toHaveText("ready");
});

test("search status transitions to ready for tee search", async ({ page }) => {
  await page.goto("/");
  await page.fill("#search-input", "tee");
  await expect(page.locator("#status-text")).toHaveText("ready");
});
