const { chromium } = require('playwright');
const fs = require('node:fs/promises');
const assert = require('node:assert/strict');

(async () => {
  await fs.mkdir('screenshots', {recursive: true});
  const browser = await chromium.launch({headless: true});
  try {
    const now = new Date().toISOString();
    const screens = ['home', 'focus', 'insights', 'settings', 'editor', 'validation', 'onboarding'];
    for (const language of ['arabic', 'english']) {
      const titles = language === 'arabic'
        ? ['مراجعة المشروع', 'قراءة ١٠ صفحات', 'التمرين في الجيم']
        : ['Review the project', 'Read ten pages', 'Gym workout'];
      const tasks = titles.map((title, i) => ({
        id: 'demo-' + i, title, category: ['work', 'study', 'health'][i],
        priority: i === 0 ? 'high' : 'normal', createdAt: now, dueDate: now,
        completedAt: i === 2 ? now : null,
      }));
      for (const colorScheme of ['light', 'dark']) {
        for (const viewport of [{width:390,height:844}, {width:1024,height:800}]) {
          const context = await browser.newContext({viewport, deviceScaleFactor:2, colorScheme});
          try {
            await context.addInitScript(({tasks, language}) => {
              for (const key of ['flutter.yawmy.tasks.v1', 'yawmy.tasks.v1'])
                localStorage.setItem(key, JSON.stringify(JSON.stringify(tasks)));
              const prefs = JSON.stringify(JSON.stringify({language, appearance:'system', onboardingComplete: new URLSearchParams(location.search).get('previewTab') !== 'onboarding'}));
              for (const key of ['flutter.yawmy.preferences.v1', 'yawmy.preferences.v1'])
                localStorage.setItem(key, prefs);
            }, {tasks, language});
            const page = await context.newPage();
            const errors = [];
            page.on('pageerror', error => errors.push(error.message));
            const prefix = (language === 'english' ? 'en-' : '') + colorScheme + (viewport.width >= 840 ? '-tablet' : '');
            for (const screen of screens) {
              await page.goto('http://127.0.0.1:8765/?previewTab=' + screen, {waitUntil:'domcontentloaded'});
              await page.locator('flt-glass-pane').waitFor({state:'attached', timeout:90000});
              await page.waitForFunction(() => document.querySelector('flt-glass-pane')?.shadowRoot?.querySelector('flt-scene-host, canvas') || document.querySelector('flt-scene-host, canvas'), undefined, {timeout:90000});
              await page.waitForTimeout(3500);
              await page.screenshot({path:'screenshots/' + screen + '-' + prefix + '.png'});
            }
            assert.deepEqual(errors, [], 'Flutter web must not throw browser errors');
          } finally {
            await context.close();
          }
        }
      }
    }
    assert.equal((await fs.readdir('screenshots')).filter(name => name.endsWith('.png')).length, 56);
  } finally {
    await browser.close();
  }
})().catch(error => { console.error(error); process.exitCode = 1; });
