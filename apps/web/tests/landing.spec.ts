import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Page } from '@playwright/test';

const pages = [
  { path: '/', lang: 'ar', dir: 'rtl', heading: /فاتورتك محفوظة\s+وكفالتك محسوبة/ },
  { path: '/en', lang: 'en', dir: 'ltr', heading: /Receipts kept\s+Warranties counted/ },
];

/** Collects errors, including anything that the content security policy blocks. */
function watch(page: Page) {
  const errors: string[] = [];
  page.on('pageerror', (error) => errors.push(error.message));
  page.on('console', (message) => {
    if (message.type() === 'error') errors.push(message.text());
  });
  return errors;
}

const storyReady = (page: Page) => page.locator('[data-hero-stage][data-ready]').waitFor();

/** Moves to a part of a pinned scene. 0 is its start and 1 its end. */
const scrollInto = (page: Page, selector: string, part: number) =>
  page.evaluate(
    ([target, share]) => {
      const box = document.querySelector(target)!.getBoundingClientRect();
      scrollTo({
        top: scrollY + box.top + share * (box.height - innerHeight),
        behavior: 'instant',
      });
    },
    [selector, part] as const,
  );

const opacity = (page: Page, selector: string) =>
  page.locator(selector).evaluate((element) => Number(getComputedStyle(element).opacity));

for (const { path, lang, dir, heading } of pages) {
  test.describe(lang, () => {
    test('has the right language, headings and links, without errors', async ({ page }) => {
      const errors = watch(page);
      await page.goto(path);
      await storyReady(page);
      await expect(page.locator('html')).toHaveAttribute('lang', lang);
      await expect(page.locator('html')).toHaveAttribute('dir', dir);
      await expect(page.getByRole('heading', { level: 1 })).toHaveText(heading);
      await expect(page.locator('a[href="https://example.com/kafalati.apk"]')).toHaveCount(2);
      await expect(page.locator('a[href="https://github.com/example/kafalati"]')).toHaveCount(1);
      expect(errors).toEqual([]);
    });

    for (const width of [320, 390, 768, 1440]) {
      test(`fits a width of ${width}`, async ({ page }) => {
        await page.setViewportSize({ width, height: 800 });
        await page.goto(path);
        await storyReady(page);
        for (const scene of [
          '[data-problem]',
          '[data-how]',
          '[data-offline-scene]',
          '[data-last]',
        ]) {
          await scrollInto(page, scene, 0.6);
          expect(
            await page.evaluate(() => document.documentElement.scrollWidth - innerWidth),
          ).toBeLessThanOrEqual(0);
        }
        // The pinned scenes fit the height as well.
        for (const scene of ['[data-how]', '[data-offline-scene]']) {
          await scrollInto(page, scene, 0.5);
          const [content, room] = await page
            .locator(`${scene} > div`)
            .evaluate((element) => [element.scrollHeight, element.clientHeight]);
          expect(content).toBeLessThanOrEqual(room);
        }
      });
    }

    for (const reducedMotion of ['reduce', 'no-preference'] as const) {
      test(`is accessible, motion: ${reducedMotion}`, async ({ page }) => {
        await page.emulateMedia({ reducedMotion });
        await page.goto(path);
        if (reducedMotion === 'no-preference') await storyReady(page);
        for (const [scene, part] of [
          ['[data-hero]', 0],
          ['[data-problem]', 1],
          ['[data-how]', 0.62],
          ['[data-reminder]', 1],
          ['[data-offline-scene]', 1],
          ['[data-last]', 1],
        ] as const) {
          await scrollInto(page, scene, part);
          // The colors of the captions change over 250 ms.
          await page.waitForTimeout(400);
          // The faded ink is a drawing, hidden from screen readers.
          const { violations } = await new AxeBuilder({ page })
            .include(scene)
            .exclude('[data-paper]')
            .analyze();
          expect(violations).toEqual([]);
        }
      });
    }
  });
}

test('scrolling scans, reads and saves the receipt', async ({ page }) => {
  await page.goto('/');
  await storyReady(page);
  // The later screens must not show before the scene starts.
  expect(await opacity(page, '[data-screen="3"]')).toBe(0);
  expect(await opacity(page, '[data-stage] [data-offline]')).toBe(0);

  const scene = page.locator('[data-how]');
  await scrollInto(page, '[data-how]', 0.1);
  await expect(scene).toHaveAttribute('data-step', '1');
  await scrollInto(page, '[data-how]', 0.6);
  await expect(scene).toHaveAttribute('data-step', '2');
  await expect.poll(() => opacity(page, '[data-screen="2"]')).toBe(1);
  expect(await opacity(page, '[data-screen="3"]')).toBe(0);
  await scrollInto(page, '[data-how]', 1);
  await expect(scene).toHaveAttribute('data-step', '3');
  await expect.poll(() => opacity(page, '[data-stamp]')).toBe(1);
});

test('the product reaches the account after the connection returns', async ({ page }) => {
  await page.goto('/');
  await storyReady(page);
  await scrollInto(page, '[data-offline-scene]', 0.55);
  await expect.poll(() => opacity(page, '[data-stage] [data-offline]')).toBe(1);
  await expect.poll(() => opacity(page, '[data-stage] [data-saved="phone"]')).toBe(1);
  expect(await opacity(page, '[data-stage] [data-saved="account"]')).toBe(0);
  await scrollInto(page, '[data-offline-scene]', 1);
  await expect.poll(() => opacity(page, '[data-stage] [data-online]')).toBe(1);
  await expect.poll(() => opacity(page, '[data-stage] [data-saved="account"]')).toBe(1);
});

test('reduced motion shows everything at once and leaves scrolling alone', async ({ page }) => {
  await page.emulateMedia({ reducedMotion: 'reduce' });
  await page.goto('/');
  await expect(page.locator('html')).not.toHaveAttribute('data-motion');
  await expect(page.locator('html')).not.toHaveClass(/lenis/);
  for (const screen of [1, 2, 3]) {
    await expect(page.locator(`[data-screen="${screen}"]`)).toBeVisible();
  }
  await expect(page.locator('.caption')).toHaveCount(6);

  // Changing the setting later starts and stops the story.
  await page.emulateMedia({ reducedMotion: 'no-preference' });
  await storyReady(page);
  await expect(page.locator('html')).toHaveClass(/lenis/);
  await page.emulateMedia({ reducedMotion: 'reduce' });
  await expect(page.locator('html')).not.toHaveClass(/lenis/);
  await expect(page.locator('[data-screen="1"]')).toHaveCSS('opacity', '1');
  await expect(page.locator('[data-screen="3"]')).toHaveCSS('opacity', '1');
  await expect(page.locator('[data-hero-paper]')).toHaveCSS('opacity', '1');
});

test.describe('without JavaScript', () => {
  test.use({ javaScriptEnabled: false });
  test('all content is there', async ({ page }) => {
    await page.goto('/');
    await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
    await expect(page.locator('[data-hero-paper]')).toHaveCSS('opacity', '1');
    await expect(page.getByRole('heading')).toHaveCount(12);
    for (const heading of await page.getByRole('heading').all())
      await expect(heading).toBeVisible();
  });
});

test('without WebGL, the receipt is still shown', async ({ page }) => {
  await page.addInitScript(() => {
    HTMLCanvasElement.prototype.getContext = () => null;
  });
  await page.goto('/');
  await expect(page.locator('[data-hero-stage]')).toHaveAttribute('data-ready', 'html');
  await expect(page.locator('[data-hero-paper]')).toHaveCSS('opacity', '1');
});

test('keyboard scrolling, the skip link and anchors work', async ({ page }) => {
  await page.goto('/');
  await storyReady(page);
  await page.keyboard.press('Tab');
  const skip = page.locator('a[href="#main"]');
  await expect(skip).toBeFocused();
  await expect(skip).toBeInViewport();
  await page.keyboard.press('PageDown');
  await expect.poll(() => page.evaluate(() => scrollY)).toBeGreaterThan(200);

  await page.evaluate(() => scrollTo({ top: 0, behavior: 'instant' }));
  await page.locator('nav a[href="#reminder"]').click();
  await expect(page.locator('#reminder-title')).toBeInViewport();
});

test('a button without a valid https address is hidden', async ({ page }) => {
  await page.goto('http://localhost:3102/');
  await expect(page.getByText('نسخة أندرويد قيد التجهيز')).toBeVisible();
  await expect(page.locator('a[href*="example.com"], a[href*="github.com"]')).toHaveCount(0);
});

test('sends security headers and a new nonce each time', async ({ request }) => {
  const policies = [];
  for (let visit = 0; visit < 2; visit++) {
    const headers = (await request.get('/')).headers();
    policies.push(headers['content-security-policy']);
    expect(headers['x-frame-options']).toBe('DENY');
    expect(headers['x-content-type-options']).toBe('nosniff');
    expect(headers['strict-transport-security']).toContain('max-age=');
    expect(headers['x-powered-by']).toBeUndefined();
  }
  expect(policies[0]).toMatch(/script-src 'self' 'nonce-[\w=]+' 'strict-dynamic';/);
  expect(policies[0]).not.toContain('unsafe');
  expect(policies[0]).not.toBe(policies[1]);
});

test('an unknown address answers in the language of its path', async ({ page }) => {
  const arabic = await page.goto('/nothing');
  expect(arabic?.status()).toBe(404);
  await expect(page.getByRole('heading')).toHaveText('هذه الصفحة غير موجودة');
  await page.goto('/en/nothing');
  await expect(page.getByRole('heading')).toHaveText('This page does not exist');
  await expect(page.locator('html')).toHaveAttribute('dir', 'ltr');
});

test('link previews have an image', async ({ page, request }) => {
  for (const { path, lang } of pages) {
    await page.goto(path);
    const image = await page.locator('meta[property="og:image"]').getAttribute('content');
    expect(image).toContain(`/og-${lang}.png`);
    const response = await request.get(new URL(image!).pathname);
    expect(response.headers()['content-type']).toBe('image/png');
  }
});
