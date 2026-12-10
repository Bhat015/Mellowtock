// Real browser interactions; writes only ignored QA artifacts. Later-puzzle
// progression is a fixture, while arrangements and victories use actual UI.
const { chromium } = require('playwright');
const { execFileSync } = require('node:child_process');
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '../..');
const output = path.join(root, 'artifacts/controls-qa');
const url = process.env.POCKET_MAYHEM_PREVIEW_URL || 'http://127.0.0.1:8765';
const expectAdsUi = process.env.POCKET_MAYHEM_QA_ADS_UI === '1';
const browserPath = process.env.POCKET_MAYHEM_BROWSER ||
  '/Applications/Brave Browser.app/Contents/MacOS/Brave Browser';
const labels = { ramp: 'ramp', spring: 'spring', fan: 'fan', bumper: 'bounce pad', belt: 'belt', gate: 'shutter' };

function moves(start, goal, count) {
  const queue = [{ state: start, actions: [] }];
  const seen = new Set([start.join(',')]);
  for (let head = 0; head < queue.length; head++) {
    const { state, actions } = queue[head];
    if (state.every((value, index) => value === goal[index])) return actions;
    for (let gadget = 0; gadget < state.length; gadget++) {
      const next = [...state];
      const old = next[gadget];
      const socket = (old + 1) % count;
      const occupant = next.indexOf(socket);
      next[gadget] = socket;
      if (occupant >= 0) next[occupant] = old;
      const key = next.join(',');
      if (!seen.has(key)) {
        seen.add(key);
        queue.push({ state: next, actions: [...actions, gadget] });
      }
    }
  }
  throw new Error('No button arrangement path found.');
}

async function reveal(page, locator) {
  for (let attempt = 0; attempt < 12 && !(await locator.count()); attempt++) {
    await page.mouse.move(170, 500);
    await page.mouse.wheel(0, 220);
    await page.waitForTimeout(180);
  }
  await locator.waitFor({ state: 'visible' });
}

async function main() {
  fs.mkdirSync(output, { recursive: true });
  const browser = await chromium.launch({ executablePath: browserPath, headless: true,
    args: ['--disable-gpu', '--no-first-run', '--disable-features=BraveRewards'] });
  const report = { browser: await browser.version(), viewport: { width: 320, height: 640 },
    errors: [], checks: [], fixture: 'Fresh local browser storage; level 144 has only prior completion IDs seeded.' };
  async function open(id = 1) {
    const context = await browser.newContext({ viewport: report.viewport, deviceScaleFactor: 2, hasTouch: true });
    await context.addInitScript(({ id, origin }) => {
      if (location.origin !== origin) return;
      localStorage.setItem('flutter.sound', 'false');
      localStorage.setItem('flutter.music', 'false');
      localStorage.setItem('flutter.haptics', 'false');
      if (id > 1) {
        const progress = {};
        for (let prior = 1; prior < id; prior++) progress[prior] = { stars: 1 };
        localStorage.setItem('flutter.progress.v1', JSON.stringify(JSON.stringify(progress)));
      }
    }, { id, origin: new URL(url).origin });
    const page = await context.newPage();
    page.setDefaultTimeout(10_000);
    page.on('pageerror', error => report.errors.push(error.message));
    await page.goto(url, { waitUntil: 'networkidle' });
    await page.waitForTimeout(1600);
    await page.locator('flt-semantics-placeholder').evaluateAll(nodes => nodes.forEach(node => node.click()));
    return { page, context };
  }
  async function shot(page, name) {
    await page.mouse.move(2, 2);
    await page.waitForTimeout(400);
    await page.screenshot({ path: path.join(output, `${name}.png`) });
  }
  try {
    const first = await open();
    const page = first.page;
    if (expectAdsUi) {
      const age = page.getByRole('button', { name: 'Choose age group', exact: true });
      await reveal(page, age);
      await age.tap();
      for (const name of ['Under 13', '13–15', '16–17', '18 or older', 'Not now']) {
        assert.equal(await page.getByRole('button', { name, exact: true }).count(), 1);
      }
      await shot(page, 'age-choice');
      await page.getByRole('button', { name: 'Not now', exact: true }).tap();
      report.checks.push('Neutral age choice / skip');
    } else {
      await reveal(page, page.getByText('A little challenge for today', { exact: true }));
      assert.equal(await page.getByRole('button', { name: 'Choose age group', exact: true }).count(), 0);
      report.checks.push('Ad-free home hides age prompt');
    }
    await page.getByRole('button', { name: /Let.s make a little mayhem/ }).tap();
    await page.getByRole('button', { name: 'Let it roll', exact: true }).tap();
    await page.getByRole('button', { name: 'Pause', exact: true }).tap();
    await page.getByText('A little breather', { exact: true }).waitFor();
    await shot(page, 'paused');
    await page.getByRole('button', { name: 'Keep tinkering', exact: true }).tap();
    await page.getByText('Delightfully delivered!', { exact: true }).waitFor();
    await page.getByRole('button', { name: 'Next puzzle', exact: true }).tap();
    await page.getByRole('button', { name: 'Rotate left', exact: true }).tap();
    await page.getByRole('button', { name: 'Rotate left', exact: true }).tap();
    await page.getByRole('button', { name: 'Let it roll', exact: true }).tap();
    await page.getByText('Delightfully delivered!', { exact: true }).waitFor();
    await shot(page, 'second-delivery');
    await page.getByRole('button', { name: 'Back to workshop', exact: true }).tap();
    await page.mouse.wheel(0, -1500);
    await page.waitForTimeout(300);
    await page.getByRole('button', { name: 'Settings', exact: true }).tap();
    if (!expectAdsUi) {
      for (const label of ['Age group', 'Privacy choices', 'Restore purchases']) {
        assert.equal(await page.getByText(label, { exact: true }).count(), 0);
      }
      report.checks.push('Ad-free Settings hide ad and purchase controls');
    }
    await page.getByRole('button', { name: 'Support', exact: true }).tap();
    await page.getByRole('textbox', { name: 'Answer', exact: true }).fill('1');
    await page.getByRole('button', { name: 'Continue', exact: true }).tap();
    await page.getByText('Please try again.', { exact: true }).waitFor();
    await shot(page, 'grown-up-check');
    await page.getByRole('button', { name: 'Back to play', exact: true }).tap();
    // Intercept policy destinations to verify external invocation without a
    // network request. These documents must remain reachable without a gate.
    await first.context.route('https://mellowtock.web.app/**', route =>
      route.fulfill({ contentType: 'text/html', body: '<title>Policy test destination</title>' }));
    for (const [name, pathname] of [['Privacy policy', '/privacy'], ['Terms', '/terms']]) {
      const popup = first.context.waitForEvent('page');
      await page.getByRole('button', { name, exact: true }).tap();
      const destination = await popup;
      await destination.waitForLoadState();
      assert.equal(new URL(destination.url()).pathname, pathname);
      assert.equal(await page.getByText('For grown-ups', { exact: true }).count(), 0);
      await destination.close();
    }
    report.checks.push('Real pause and resume', 'Tutorial delivery',
      'Level 2 rotation and real delivery', 'Wrong grown-up answer and cancellation',
      'Privacy and Terms open directly without a grown-up gate');
    await first.context.close();

    const raw = execFileSync('dart', ['run', 'tools/export_capture_catalog.dart'], { cwd: root, encoding: 'utf8' });
    const level = JSON.parse(raw.slice(raw.indexOf('[{'))).find(entry => entry.id === 144);
    const finale = await open(144);
    const last = finale.page;
    await last.getByRole('button', { name: 'Continue tinkering', exact: true }).tap();
    await last.getByText(level.title, { exact: true }).waitFor();
    const byId = new Map(level.initial.map(p => [p[0], p]));
    const answer = new Map(level.solution.map(p => [p[0], p]));
    const sockets = level.gadgets.map(g => byId.get(g.id)[1]);
    const target = level.gadgets.map(g => answer.get(g.id)[1]);
    const select = index => last.getByRole('button', {
      name: `${labels[level.gadgets[index].kind]} ${index + 1}`, exact: true }).tap();
    for (const gadget of moves(sockets, target, level.sockets)) {
      await select(gadget);
      const old = sockets[gadget];
      const next = (old + 1) % level.sockets;
      const occupant = sockets.indexOf(next);
      await last.getByRole('button', { name: `Spot ${old + 1}`, exact: true }).tap();
      sockets[gadget] = next;
      if (occupant >= 0) sockets[occupant] = old;
    }
    for (let index = 0; index < level.gadgets.length; index++) {
      const gadget = level.gadgets[index];
      const count = (answer.get(gadget.id)[2] - byId.get(gadget.id)[2] + gadget.rotations) % gadget.rotations;
      if (count) await select(index);
      for (let step = 0; step < count; step++) {
        await last.getByRole('button', { name: 'Rotate right', exact: true }).tap();
      }
    }
    await shot(last, 'finale-arranged');
    await last.getByRole('button', { name: 'Let it roll', exact: true }).tap();
    await last.getByText('Delightfully delivered!', { exact: true }).waitFor({ timeout: 20_000 });
    await shot(last, 'finale-delivered');
    await last.getByRole('button', { name: 'Workshop', exact: true }).tap();
    await last.getByRole('button', { name: 'Settings', exact: true }).waitFor();
    report.checks.push('Level 144 arrangement through Spot/rotation controls', 'Level 144 real delivery and exit');
    await finale.context.close();
    assert.deepEqual(report.errors, []);
  } finally {
    fs.writeFileSync(path.join(output, 'report.json'), JSON.stringify(report, null, 2) + '\n');
    await browser.close();
  }
  console.log(JSON.stringify(report));
}
main().catch(error => { console.error(error); process.exitCode = 1; });
