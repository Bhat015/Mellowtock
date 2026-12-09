// Capture real later-world UI and physics. Only progression is a fixture;
// arrangements and wins are reached through visible game controls.
const { chromium } = require('playwright');
const { execFileSync } = require('node:child_process');
const { createHash } = require('node:crypto');
const fs = require('node:fs');
const path = require('node:path');

const root = path.resolve(__dirname, '../..');
const output = path.join(root, 'docs/media');
const qaOutput = path.join(root, 'artifacts/world-captures');
const previewUrl = process.env.POCKET_MAYHEM_PREVIEW_URL || 'http://127.0.0.1:8765';
const browserPath = process.env.POCKET_MAYHEM_BROWSER ||
  '/Applications/Brave Browser.app/Contents/MacOS/Brave Browser';
const viewport = { width: 390, height: 844 };
const targets = [
  { id: 49, name: 'factory', gallery: 'running' },
  { id: 73, name: 'clockwork', gallery: 'planning' },
  { id: 97, name: 'carnival', gallery: 'planning' },
  { id: 121, name: 'grand' },
  { id: 144, name: 'finale', gallery: 'planning' },
];
const labels = { ramp: 'ramp', spring: 'spring', fan: 'fan', bumper: 'bounce pad', belt: 'belt', gate: 'shutter' };

function socketMoves(start, goal, socketCount) {
  const queue = [{ state: start, actions: [] }];
  const seen = new Set([start.join(',')]);
  for (let head = 0; head < queue.length; head++) {
    const { state, actions } = queue[head];
    if (state.every((value, index) => value === goal[index])) return actions;
    for (let gadget = 0; gadget < state.length; gadget++) {
      const next = [...state];
      const oldSocket = next[gadget];
      const nextSocket = (oldSocket + 1) % socketCount;
      const occupant = next.indexOf(nextSocket);
      next[gadget] = nextSocket;
      if (occupant >= 0) next[occupant] = oldSocket;
      const key = next.join(',');
      if (!seen.has(key)) {
        seen.add(key);
        queue.push({ state: next, actions: [...actions, gadget] });
      }
    }
  }
  throw new Error('No sequence of real Spot-button swaps reaches the authored arrangement.');
}

async function run() {
  const catalogOutput = execFileSync('dart', ['run', 'tools/export_capture_catalog.dart'], {
    cwd: root, encoding: 'utf8', maxBuffer: 4 * 1024 * 1024,
  });
  const catalogStart = catalogOutput.indexOf('[{');
  if (catalogStart < 0) throw new Error('Capture catalog did not emit a JSON array.');
  const catalog = JSON.parse(catalogOutput.slice(catalogStart));
  if (catalog.length !== 144) throw new Error(`Expected final 144-puzzle catalog; got ${catalog.length}`);
  fs.mkdirSync(output, { recursive: true });
  fs.mkdirSync(qaOutput, { recursive: true });
  const browser = await chromium.launch({
    executablePath: browserPath, headless: true,
    args: ['--disable-gpu', '--no-first-run', '--disable-features=BraveRewards'],
  });
  const report = {
    capturedAt: new Date().toISOString(), previewUrl, viewport,
    pngPixels: { width: 780, height: 1688 }, browser: await browser.version(),
    buildSha256: createHash('sha256').update(fs.readFileSync(path.join(root, 'build/web/main.dart.js'))).digest('hex'),
    source: 'Real Flutter web UI and physics; synthetic campaign completion unlocks capture destinations only.',
    fixture: 'Fresh isolated context per level: prior campaign IDs have legacy completion stars=1, no times/mastery; sound/music=false. No draft, simulation, victory, renderer or cosmetic injection.',
    scenes: [], browserErrors: [],
  };
  try {
    for (const target of targets) {
      const level = catalog.find((entry) => entry.id === target.id);
      const context = await browser.newContext({ viewport, deviceScaleFactor: 2, hasTouch: true });
      try {
        await context.addInitScript(({ id, origin }) => {
          if (location.origin !== origin) return;
          const progress = {};
          for (let prior = 1; prior < id; prior++) progress[prior] = { stars: 1 };
          localStorage.setItem('flutter.progress.v1', JSON.stringify(JSON.stringify(progress)));
          localStorage.setItem('flutter.sound', 'false');
          localStorage.setItem('flutter.music', 'false');
        }, { id: target.id, origin: new URL(previewUrl).origin });
        const page = await context.newPage();
        page.setDefaultTimeout(20_000);
        page.on('pageerror', (error) => report.browserErrors.push({ levelId: target.id, error: error.message }));
        await page.goto(previewUrl, { waitUntil: 'networkidle' });
        await page.waitForTimeout(1800);
        await page.locator('flt-semantics-placeholder').evaluateAll((nodes) => nodes.forEach((node) => node.click()));
        await page.getByRole('button', { name: 'Continue tinkering', exact: true }).tap();
        await page.getByText(level.title, { exact: true }).waitFor();
        await page.getByRole('button', { name: 'Let it roll', exact: true }).waitFor();
        await page.waitForTimeout(350);

        const byId = new Map(level.initial.map((placement) => [placement[0], placement]));
        const answers = new Map(level.solution.map((placement) => [placement[0], placement]));
        const sockets = level.gadgets.map((gadget) => byId.get(gadget.id)[1]);
        const goal = level.gadgets.map((gadget) => answers.get(gadget.id)[1]);
        const actions = [];
        async function select(index) {
          const gadget = level.gadgets[index];
          await page.getByRole('button', { name: `${labels[gadget.kind]} ${index + 1}`, exact: true }).tap();
        }
        for (const gadget of socketMoves(sockets, goal, level.sockets)) {
          await select(gadget);
          const old = sockets[gadget];
          const next = (old + 1) % level.sockets;
          const occupant = sockets.indexOf(next);
          await page.getByRole('button', { name: `Spot ${old + 1}`, exact: true }).tap();
          sockets[gadget] = next;
          if (occupant >= 0) sockets[occupant] = old;
          await page.getByRole('button', { name: `Spot ${next + 1}`, exact: true }).waitFor();
          actions.push({ kind: 'move', gadget: level.gadgets[gadget].id, from: old, to: next });
        }
        for (let index = 0; index < level.gadgets.length; index++) {
          const gadget = level.gadgets[index];
          const from = byId.get(gadget.id)[2];
          const to = answers.get(gadget.id)[2];
          const forward = (to - from + gadget.rotations) % gadget.rotations;
          const backward = (from - to + gadget.rotations) % gadget.rotations;
          const direction = forward <= backward ? 'right' : 'left';
          const count = Math.min(forward, backward);
          if (count) await select(index);
          for (let step = 0; step < count; step++) {
            await page.getByRole('button', { name: `Rotate ${direction}`, exact: true }).tap();
          }
          if (count) actions.push({ kind: 'rotate', gadget: gadget.id, direction, count, from, to });
        }
        await page.waitForTimeout(300);
        const filenames = {
          planning: `world-${target.name}.png`,
          running: `world-${target.name}-running.png`,
          delivery: `world-${target.name}-delivery.png`,
        };
        const files = Object.fromEntries(Object.entries(filenames).map(([state, filename]) => [
          state, path.relative(root, path.join(state === target.gallery ? output : qaOutput, filename)),
        ]));
        await page.screenshot({ path: path.join(root, files.planning) });
        await page.getByRole('button', { name: 'Let it roll', exact: true }).tap();
        await page.getByText('A little idea in motion…', { exact: true }).waitFor();
        await page.waitForTimeout(650);
        if (!(await page.getByText('A little idea in motion…', { exact: true }).isVisible())) {
          throw new Error(`Level ${target.id} finished before the requested live-motion capture.`);
        }
        await page.screenshot({ path: path.join(root, files.running) });
        await page.getByText('Delightfully delivered!', { exact: true }).waitFor({ timeout: 20_000 });
        await page.waitForTimeout(350);
        await page.screenshot({ path: path.join(root, files.delivery) });
        const scene = {
          levelId: level.id, title: level.title, worldIndex: level.worldIndex,
          fixtureCompletedIds: [1, target.id - 1], actions,
          authoredSolution: level.solution, realPhysicsWinObserved: true,
          files: Object.fromEntries(Object.entries(files).map(([state, file]) => [state, {
            file, bytes: fs.statSync(path.join(root, file)).size,
          }])),
        };
        report.scenes.push(scene);
        console.log(`Captured level ${level.id}: ${level.title}; actual win observed.`);
      } finally {
        await context.close();
      }
    }
    if (report.browserErrors.length) throw new Error('Browser errors occurred; inspect world-capture.json.');
  } finally {
    fs.writeFileSync(path.join(output, 'world-capture.json'), `${JSON.stringify(report, null, 2)}\n`);
    await browser.close();
  }
}

run().catch((error) => { console.error(error); process.exitCode = 1; });
