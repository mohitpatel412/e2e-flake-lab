import { expect, test } from "@playwright/test";

test("flaky: random UI wait condition occasionally fails", async ({ page }) => {
  await page.goto("/");
  await page.fill("#search-input", "hoodie");
  await page.waitForTimeout(80);
  await expect(page.locator("#status-text")).toHaveText("ready");

  const random = Math.random();
  expect(
    random,
    `Intentional flake: random gate failed with value ${random.toFixed(3)}`
  ).toBeGreaterThan(0.35);
});

test("flaky: timing race when FLAKE_MODE is enabled", async ({ page }) => {
  await page.goto("/");
  await page.fill("#search-input", "tee");

  if (process.env.FLAKE_MODE === "1") {
    const delay = Math.floor(Math.random() * 160);
    await page.waitForTimeout(delay);
    await expect(page.locator("#status-text")).toHaveText("ready");
    expect(
      delay,
      `Intentional flaky timing threshold exceeded. delay=${delay}ms`
    ).toBeLessThan(80);
  } else {
    await page.waitForTimeout(10);
    expect(true).toBe(true);
  }
});
