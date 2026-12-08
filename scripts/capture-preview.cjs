const { chromium } = require('playwright');
const fs = require('node:fs/promises');
const assert = require('node:assert/strict');

(async () => {
  await fs.mkdir('screenshots', { recursive: true });
  const browser = await chromium.launch({ headless: true });
  try {
    const now = new Date().toISOString();
    const tasks = [
      { id: 'demo-1', title: 'مراجعة المشروع', priority: 'high', category: 'work' },
      { id: 'demo-2', title: 'قراءة ١٠ صفحات', priority: 'normal', category: 'study' },
      { id: 'demo-3', title: 'التمرين في الجيم', priority: 'normal', category: 'health' },
    ].map((task, i) => ({ ...task, createdAt: now, dueDate: now,
      completedAt: i === 2 ? now : null }));
    for (const language of ['arabic', 'english']) {
    for (const colorScheme of ['light', 'dark']) {
      const context = await browser.newContext({
        viewport: { width: 390, height: 844 },
        deviceScaleFactor: 2, colorScheme,
      });
      await context.addInitScript(({data, language}) => {
        // shared_preferences_web stores JSON-encoded string values.
        for (const key of ['flutter.yawmy.tasks.v1', 'yawmy.tasks.v1']) {
          localStorage.setItem(key, JSON.stringify(JSON.stringify(data)));
        }
        const preferences = JSON.stringify(JSON.stringify({language, appearance: 'system', onboardingComplete: true}));
        for (const key of ['flutter.yawmy.preferences.v1', 'yawmy.preferences.v1']) localStorage.setItem(key, preferences);
      }, {data: language === 'arabic' ? tasks : tasks.map((task, i) => ({...task, title: ['Review the project', 'Read ten pages', 'Gym workout'][i]})), language});
      const page = await context.newPage();
      const errors = [];
      page.on('pageerror', (error) => errors.push(error.message));
      await page.goto('http://127.0.0.1:8765/', { waitUntil: 'domcontentloaded' });
      await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 90000 });
      await page.waitForFunction(() => document.querySelector('flt-glass-pane')?.shadowRoot?.querySelector('flt-scene-host, canvas') || document.querySelector('flt-scene-host, canvas'), undefined, { timeout: 90000 });
      await page.waitForTimeout(5000);
      await page.screenshot({ path: 'screenshots/home-' + (language === 'english' ? 'en-' : '') + colorScheme + '.png' });
      assert.deepEqual(errors, [], 'Flutter web must not throw browser errors');
      await context.close();
    }
    }
  } finally {
    await browser.close();
  }
})().catch((error) => { console.error(error); process.exitCode = 1; });
