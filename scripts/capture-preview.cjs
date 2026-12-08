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
    for (const viewport of [{width: 390, height: 844}, {width: 1024, height: 800}]) {
      const context = await browser.newContext({
        viewport,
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
      const wide = viewport.width >= 840;
      const prefix = (language === 'english' ? 'en-' : '') + colorScheme + (wide ? '-tablet' : '');
      const capture = async name => page.screenshot({path: 'screenshots/' + name + '-' + prefix + '.png'});
      await capture('home');
      // Enable Flutter's accessibility tree and use destination semantics rather than pixel coordinates.
      const enable = page.locator('flt-semantics-placeholder');
      if (await enable.count()) {
        await enable.first().evaluate(element => element.click());
        await page.waitForTimeout(500);
      }
      const labels = language === 'english'
        ? ['Focus', 'Insights', 'Settings'] : ['تركيز', 'إنجازاتي', 'الإعدادات'];
      for (let i = 0; i < labels.length; i++) {
        const destination = page.getByLabel(new RegExp('^' + labels[i] + '(?:\\s|$)', 'u'));
        // Flutter exposes labels through its semantics DOM. Fail rather than capture the wrong screen.
        await destination.first().click({timeout: 15000});
        const headings = language === 'english'
          ? ['Focus time', 'Your progress', 'Settings'] : ['وقت التركيز', 'إنجازاتك', 'الإعدادات'];
        await page.getByLabel(headings[i], {exact: true}).first().waitFor({state: 'attached', timeout: 10000});
        await page.waitForTimeout(650);
        await capture(['focus', 'insights', 'settings'][i]);
      }
      assert.deepEqual(errors, [], 'Flutter web must not throw browser errors');
      await context.close();
    }
    }
    }
  } finally {
    await browser.close();
  }
})().catch((error) => { console.error(error); process.exitCode = 1; });
