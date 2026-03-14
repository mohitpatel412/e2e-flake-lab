import { expect, test } from "@playwright/test";

test("regression: deterministic failure when INTENTIONAL_REGRESSION=1", async ({ page }) => {
  await page.goto("/");
  await expect(page.locator("#checkout-title")).toHaveText("Checkout");
  await expect(page.locator("#total-price")).toHaveText("Total: $0.00");

  const forcedFailure = process.env.INTENTIONAL_REGRESSION === "1";
  expect(
    forcedFailure,
    "Intentional regression gate triggered because INTENTIONAL_REGRESSION=1."
  ).toBe(false);
});
