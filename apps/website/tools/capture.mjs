// Inspect the actual static site and refresh its README image.
// Reuses the monorepo's existing browser tooling; downloads nothing.
import { createRequire } from 'node:module';
import { mkdir, mkdtemp, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { execFileSync } from 'node:child_process';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const require = createRequire(path.resolve(root, '../../games/pocket_mayhem/tools/browser/package.json'));
const { chromium } = require('playwright');
const origin = process.env.MELLOWTOCK_PREVIEW_URL || 'http://127.0.0.1:4173';
const output = path.join(root, 'docs/media');
const artifacts = path.join(root, 'artifacts');
const temporary = await mkdtemp(path.join(tmpdir(), 'mellowtock-site-'));
const browser = await chromium.launch({
  executablePath: process.env.POCKET_MAYHEM_BROWSER || '/Applications/Brave Browser.app/Contents/MacOS/Brave Browser',
  headless: true,
});
const errors = [];
const externalRequests = new Set();
const checked = [];
try {
  await mkdir(output, { recursive: true });
  await mkdir(artifacts, { recursive: true });
  for (const width of [390, 1440]) {
    const context = await browser.newContext({ viewport: { width, height: 1000 }, reducedMotion: 'reduce' });
    const page = await context.newPage();
    page.on('pageerror', error => errors.push(error.message));
    page.on('request', request => {
      if (!request.url().startsWith(origin) && /^https?:/.test(request.url())) externalRequests.add(request.url());
    });
    for (const route of ['/', '/games/pocket-mayhem', '/support', '/privacy', '/terms']) {
      const response = await page.goto(`${origin}${route}`, { waitUntil: 'networkidle' });
      if (response.status() !== 200) throw new Error(`${route}: HTTP ${response.status()}`);
      await page.evaluate(() => document.fonts.ready);
      const state = await page.evaluate(() => ({
        overflow: document.documentElement.scrollWidth > innerWidth,
        missingImages: [...document.images].filter(image => image.complete && !image.naturalWidth).length,
        localStorageKeys: Object.keys(localStorage),
        sessionStorageKeys: Object.keys(sessionStorage),
      }));
      if (state.overflow || state.missingImages || state.localStorageKeys.length || state.sessionStorageKeys.length) {
        throw new Error(`${width} ${route}: ${JSON.stringify(state)}`);
      }
      checked.push({ width, route });
      if (route === '/') {
        await page.keyboard.press('Tab');
        if (await page.evaluate(() => document.activeElement === document.body)) throw new Error('No keyboard focus target');
        await page.mouse.click(10, 10);
        const destination = width === 1440 ? path.join(temporary, 'studio.png') : path.join(artifacts, 'studio-mobile.png');
        await page.screenshot({ path: destination, fullPage: false });
        if (width === 1440) execFileSync('cwebp', ['-quiet', '-q', '88', destination, '-o', path.join(output, 'studio.webp')]);
      }
      if (route === '/games/pocket-mayhem') {
        const video = page.locator('video');
        await video.evaluate(async element => { element.muted = true; await element.play(); });
        await page.waitForTimeout(600);
        if (!(await video.evaluate(element => element.currentTime > 0 && !element.error))) throw new Error('Video did not play');
        await video.evaluate(element => element.pause());
        if (width === 390) await page.screenshot({ path: path.join(artifacts, 'game-mobile.png'), fullPage: true });
      }
    }
    await context.close();
  }
  if (errors.length || externalRequests.size) throw new Error(JSON.stringify({ errors, externalRequests: [...externalRequests] }));
  const report = { source: 'Actual local studio website in Chromium', checked, browserErrors: errors, externalRequests: [...externalRequests], videoPlayback: true, addedStorage: false };
  await writeFile(path.join(output, 'capture.json'), `${JSON.stringify(report, null, 2)}\n`);
  console.log(JSON.stringify(report, null, 2));
} finally {
  await browser.close();
  await rm(temporary, { recursive: true, force: true });
}
