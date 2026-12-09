const { chromium } = require('playwright');
const fs = require('node:fs/promises');
const path = require('node:path');
const assert = require('node:assert/strict');

async function totalBytes(dir) {
  let size = 0;
  for (const entry of await fs.readdir(dir, {withFileTypes: true})) {
    const file = path.join(dir, entry.name);
    size += entry.isDirectory() ? await totalBytes(file) : (await fs.stat(file)).size;
  }
  return size;
}

const median = values => [...values].sort((a, b) => a - b)[Math.floor(values.length / 2)];

(async () => {
  const browser = await chromium.launch({headless: true});
  const samples = [];
  try {
    for (let i = 0; i < 5; i++) {
      const context = await browser.newContext({
        viewport: {width: 390, height: 844}, deviceScaleFactor: 1,
        serviceWorkers: 'block',
      });
      try {
        await context.addInitScript(() => {
          const prefs = JSON.stringify(JSON.stringify({
            language: 'arabic', appearance: 'light', onboardingComplete: true,
          }));
          for (const key of ['flutter.yawmy.preferences.v1', 'yawmy.preferences.v1'])
            localStorage.setItem(key, prefs);
        });
        const page = await context.newPage();
        const errors = [];
        page.on('pageerror', error => errors.push(error.message));
        await page.goto('http://127.0.0.1:8765/', {waitUntil: 'domcontentloaded'});
        await page.waitForFunction(() => {
          const host = document.querySelector('flt-glass-pane');
          return host?.shadowRoot?.querySelector('flt-scene-host, canvas') ||
            document.querySelector('flt-scene-host, canvas');
        }, undefined, {timeout: 90000, polling: 'raf'});
        const timing = await page.evaluate(() => ({
          firstSceneObservedMs: Math.round(performance.now()),
          transferredBytesAtScene: performance.getEntriesByType('resource')
            .reduce((sum, resource) => sum + resource.transferSize, 0),
        }));
        await page.waitForTimeout(500);
        assert.deepEqual(errors, []);
        samples.push(timing);
      } finally {
        await context.close();
      }
    }
  } finally {
    await browser.close();
  }
  const report = {
    method: 'Five isolated Chromium contexts; local release web build; service workers blocked. Scene observation is a proxy, not usable UI readiness or native cold start.',
    samples,
    medianFirstSceneObservedMs: median(samples.map(s => s.firstSceneObservedMs)),
    medianTransferredBytesAtScene: median(samples.map(s => s.transferredBytesAtScene)),
    totalUncompressedWebBytes: await totalBytes('build/web'),
    mainJavascriptBytes: (await fs.stat('build/web/main.dart.js')).size,
    browserVersion: browser.version(),
    commit: process.env.GITHUB_SHA || null,
  };
  await fs.writeFile('performance-report.json', JSON.stringify(report, null, 2) + '\n');
  console.log(JSON.stringify(report, null, 2));
})().catch(error => { console.error(error); process.exitCode = 1; });
