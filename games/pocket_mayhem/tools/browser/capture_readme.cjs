// Record real UI input and physics from a running Pocket Mayhem web build.
// Run from any directory: node tools/browser/capture_readme.cjs
// Requires this directory's npm dependencies, an installed Chromium browser,
// ffmpeg, and the local preview server. No Playwright browser/encoder download.
const { chromium } = require('playwright');
const { execFileSync } = require('node:child_process');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');

const gameRoot = path.resolve(__dirname, '../..');
const output = path.join(gameRoot, 'docs/media');
const previewUrl = process.env.POCKET_MAYHEM_PREVIEW_URL || 'http://127.0.0.1:8765';
const browserPath = process.env.POCKET_MAYHEM_BROWSER ||
  '/Applications/Brave Browser.app/Contents/MacOS/Brave Browser';
const ffmpeg = process.env.POCKET_MAYHEM_FFMPEG || 'ffmpeg';
const viewport = { width: 390, height: 844 };

function encode(args) {
  execFileSync(ffmpeg, ['-hide_banner', '-loglevel', 'error', '-y', ...args], {
    stdio: 'inherit',
  });
}

async function capture() {
  fs.mkdirSync(output, { recursive: true });
  const temporary = fs.mkdtempSync(path.join(os.tmpdir(), 'pocket-mayhem-capture-'));
  const errors = [];
  const scenes = [];
  let browser;
  try {
    browser = await chromium.launch({
      executablePath: browserPath,
      headless: true,
      args: ['--disable-gpu', '--no-first-run', '--disable-features=BraveRewards'],
    });
    // A fresh browser context has no saved progress. Nothing is injected into
    // localStorage, game state, or the renderer; wins come from actual play.
    const context = await browser.newContext({
      viewport,
      deviceScaleFactor: 2,
      hasTouch: true,
    });
    const page = await context.newPage();
    page.setDefaultTimeout(15000);
    page.on('pageerror', error => errors.push(error.message));
    await page.goto(previewUrl, { waitUntil: 'networkidle' });
    await page.waitForTimeout(2500);
    // Enable Flutter's own accessibility tree to target the real controls.
    await page.locator('flt-semantics-placeholder').evaluateAll(nodes => {
      nodes.forEach(node => node.click());
    });
    const play = page.getByRole('button', { name: /Let.s make a little mayhem/ });
    await play.waitFor();
    await page.waitForTimeout(500);
    const frames = [];
    let firstFrameAt;
    const cdp = await context.newCDPSession(page);
    cdp.on('Page.screencastFrame', frame => {
      const name = `frame-${String(frames.length).padStart(5, '0')}.jpg`;
      fs.writeFileSync(path.join(temporary, name), Buffer.from(frame.data, 'base64'));
      frames.push({ name, timestamp: frame.metadata.timestamp });
      if (frames.length === 1) firstFrameAt = performance.now();
      cdp.send('Page.screencastFrameAck', { sessionId: frame.sessionId }).catch(() => {});
    });
    const started = performance.now();
    await cdp.send('Page.startScreencast', {
      format: 'jpeg', quality: 95, maxWidth: 780, maxHeight: 1688, everyNthFrame: 2,
    });
    const mark = name => scenes.push({
      name,
      seconds: Number(((performance.now() - started) / 1000).toFixed(2)),
    });

    mark('Fresh workshop home');
    await page.screenshot({ path: path.join(output, 'home.png') });
    await page.waitForTimeout(1500);
    await play.tap();
    await page.getByText('First bite', { exact: true }).waitFor();
    mark('Puzzle 1: authored tutorial setup');
    await page.waitForTimeout(1300);
    await page.getByRole('button', { name: 'Let it roll', exact: true }).tap();
    mark('Puzzle 1: live physics simulation');
    await page.getByText('Delightfully delivered!', { exact: true }).waitFor();
    mark('Puzzle 1: actual delivery');
    await page.waitForTimeout(1400);

    await page.getByRole('button', { name: 'Next puzzle', exact: true }).tap();
    await page.getByText('The other way', { exact: true }).waitFor();
    mark('Puzzle 2: initial ramp faces away from the bowl');
    await page.waitForTimeout(1600);
    // The rotation cycles from +37 degrees to -37 degrees. It is the same
    // button available to a player; no authored solution is injected.
    await page.getByRole('button', { name: 'Rotate right', exact: true }).tap();
    await page.waitForTimeout(800);
    mark('Puzzle 2: ramp rotated with the actual control');
    await page.screenshot({ path: path.join(output, 'puzzle.png') });
    await page.waitForTimeout(900);
    await page.getByRole('button', { name: 'Let it roll', exact: true }).tap();
    mark('Puzzle 2: live physics simulation');
    await page.getByText('Delightfully delivered!', { exact: true }).waitFor();
    mark('Puzzle 2: actual delivery');
    await page.waitForTimeout(650);
    await page.screenshot({ path: path.join(output, 'delivery.png') });
    await page.waitForTimeout(1900);
    await cdp.send('Page.stopScreencast');
    await cdp.detach();
    await context.close();
    await browser.close();
    browser = null;
    if (errors.length) throw new Error(`Browser errors: ${errors.join('; ')}`);

    if (frames.length < 30) throw new Error(`Too few captured frames: ${frames.length}`);
    const duration = frames[frames.length - 1].timestamp - frames[0].timestamp + 1 / 25;
    const recordingDelay = (firstFrameAt - started) / 1000;
    for (const scene of scenes) scene.seconds = Number(Math.max(0, scene.seconds - recordingDelay).toFixed(2));
    // Chromium timestamps retain real timing even when capture frames arrive
    // unevenly. Only loading before the home screen and shutdown are omitted.
    const concat = [];
    for (let i = 0; i < frames.length; i++) {
      const seconds = i + 1 < frames.length
        ? frames[i + 1].timestamp - frames[i].timestamp
        : Math.max(1 / 25, duration - (frames[i].timestamp - frames[0].timestamp));
      concat.push(`file '${frames[i].name}'`, `duration ${Math.max(.001, seconds).toFixed(6)}`);
    }
    concat.push(`file '${frames[frames.length - 1].name}'`);
    const manifest = path.join(temporary, 'frames.txt');
    fs.writeFileSync(manifest, `${concat.join('\n')}\n`);
    encode(['-f', 'concat', '-safe', '0', '-i', manifest, '-t', duration.toFixed(3),
      '-an', '-vf', 'fps=25,scale=390:844:flags=lanczos', '-c:v', 'libx264', '-preset', 'slow', '-crf', '22',
      '-pix_fmt', 'yuv420p', '-movflags', '+faststart',
      path.join(output, 'gameplay.mp4')]);
    encode(['-i', path.join(output, 'gameplay.mp4'), '-filter_complex',
      '[0:v]fps=12,scale=330:-1:flags=lanczos,split[a][b];' +
      '[a]palettegen=max_colors=128:stats_mode=diff[p];' +
      '[b][p]paletteuse=dither=bayer:bayer_scale=3:diff_mode=rectangle',
      '-loop', '0', path.join(output, 'gameplay.gif')]);

    const result = {
      source: 'Real Flutter web preview in Brave; fresh browser context',
      previewUrl,
      viewport,
      pngPixels: { width: 780, height: 1688 },
      durationSeconds: Number(duration.toFixed(2)),
      capturedFrames: frames.length,
      scenes,
      browserErrors: errors,
      files: Object.fromEntries(['home.png', 'puzzle.png', 'delivery.png',
        'gameplay.gif', 'gameplay.mp4'].map(name => [name, fs.statSync(path.join(output, name)).size])),
    };
    fs.writeFileSync(path.join(output, 'capture.json'), `${JSON.stringify(result, null, 2)}\n`);
    console.log(JSON.stringify(result, null, 2));
  } finally {
    if (browser) await browser.close();
    fs.rmSync(temporary, { recursive: true, force: true });
  }
}

capture().catch(error => { console.error(error); process.exitCode = 1; });
