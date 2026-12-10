// Builds Play Store art from the game's own sprites, levels and real captures.
//   NODE_PATH=<dir with playwright> node tools/store/make_store_art.cjs
// Inputs: assets/ (sprites, fonts, levels), docs/media/browser/*.png (actual
// browser-preview captures). Outputs: docs/store/feature-graphic.png and
// docs/store/screenshot-*.png. Nothing is downloaded.
const fs = require('fs');
const path = require('path');
const { chromium } = require(process.env.PLAYWRIGHT || 'playwright');

const ROOT = path.resolve(__dirname, '..', '..');
const STORE = path.join(ROOT, 'docs/store');
const MEDIA = path.join(ROOT, 'docs/media/browser');
const asset = (p) => 'file://' + path.join(ROOT, p);
const levels = JSON.parse(fs.readFileSync(path.join(ROOT, 'assets/levels/campaign.json'), 'utf8')).levels;
const shapes = JSON.parse(fs.readFileSync(path.join(ROOT, 'tools/art/shapes.json'), 'utf8'));
const tints = JSON.parse(fs.readFileSync(path.join(__dirname, 'tints.json'), 'utf8'));

const fonts = `
@font-face { font-family: Fredoka; src: url('${asset('assets/fonts/Fredoka.ttf')}'); font-weight: 300 700; }
@font-face { font-family: DMSans; src: url('${asset('assets/fonts/DMSans.ttf')}'); font-weight: 100 1000; }
* { box-sizing: border-box; margin: 0; }
body { width: VAR_W; height: VAR_H; overflow: hidden; }`;

function dims(kind, rot) {
  const rows = shapes[kind];
  const w0 = rows[0].length, h0 = rows.length;
  return rot % 2 ? [h0, w0, w0, h0] : [w0, h0, w0, h0];
}

function cellsOf(kind, rot) {
  let cells = [];
  shapes[kind].forEach((row, y) => [...row].forEach((ch, x) => ch === '#' && cells.push([x, y])));
  for (let i = 0; i < rot; i++) {
    const h = Math.max(...cells.map((c) => c[1])) + 1;
    cells = cells.map(([x, y]) => [h - 1 - y, x]);
  }
  const mx = Math.min(...cells.map((c) => c[0])), my = Math.min(...cells.map((c) => c[1]));
  return cells.map(([x, y]) => [x - mx, y - my]);
}

/// A solved box drawn the way the game draws it: frame, felt, pads, sprites.
function boxHtml(level, cell, frame, felt) {
  const w = level.mask[0].length, h = level.mask.length;
  const t = cell * 0.3;
  let html = `<div style="position:relative;width:${w * cell + 2 * t}px;height:${h * cell + 2 * t}px;border-radius:${t * 1.2}px;
    background:linear-gradient(${frame}, ${frame}); box-shadow: 0 ${cell * 0.16}px ${cell * 0.3}px rgba(60,30,10,.25), inset 0 0 0 ${cell * 0.045}px rgba(0,0,0,.25);">
    <div style="position:absolute;left:${t}px;top:${t}px;width:${w * cell}px;height:${h * cell}px;background:${felt};
      box-shadow: inset 0 ${cell * 0.08}px ${cell * 0.12}px rgba(0,0,0,.16); border-radius:${cell * 0.06}px;"></div>`;
  for (const [id, x, y, rot] of level.solution) {
    const kind = level.pieces.find((p) => p.id === id).kind;
    const [rw, rh, w0, h0] = dims(kind, rot);
    for (const [cx, cy] of cellsOf(kind, rot)) {
      html += `<div style="position:absolute;left:${t + (x + cx) * cell + cell * 0.05}px;top:${t + (y + cy) * cell + cell * 0.05}px;width:${cell * 0.9}px;height:${cell * 0.9}px;border-radius:${cell * 0.2}px;background:${tints[kind]};box-shadow:0 ${cell * 0.035}px 0 rgba(0,0,0,.14)"></div>`;
    }
    const cxp = t + (x + rw / 2) * cell, cyp = t + (y + rh / 2) * cell;
    html += `<img src="${asset(`assets/items/${kind}.png`)}" style="position:absolute;left:${cxp - (w0 * cell) / 2}px;top:${cyp - (h0 * cell) / 2}px;width:${w0 * cell}px;height:${h0 * cell}px;transform:rotate(${rot * 90}deg)">`;
  }
  return html + '</div>';
}

function wordmark(size) {
  const colors = ['#E9765E', '#E59A3B', '#4E8463', '#79AEDB'];
  let k = 0;
  return [...'Tidy Tuck'].map((ch) => ch === ' ' ? `<span style="display:inline-block;width:${size * 0.25}px"></span>`
    : `<span style="display:inline-block;color:${colors[k % 4]};transform:rotate(${((k++ % 3) - 1) * 3}deg);text-shadow:0 ${size * 0.05}px 0 #fff">${ch}</span>`).join('');
}

async function render(page, html, w, h, file) {
  await page.setViewportSize({ width: w, height: h });
  // Load from a file:// page so local sprites, captures and fonts resolve.
  const tmp = path.join(require('os').tmpdir(), 'tidy-tuck-store-art.html');
  fs.writeFileSync(tmp, `<html><head><style>${fonts.replace('VAR_W', w + 'px').replace('VAR_H', h + 'px')}</style></head><body>${html}</body></html>`);
  await page.goto('file://' + tmp);
  await page.evaluate(() => document.fonts.ready);
  await page.waitForTimeout(300);
  await page.screenshot({ path: file });
  console.log('wrote', path.relative(ROOT, file));
}

async function featureGraphic(page) {
  const level = levels.find((l) => l.id === 'lunch-11');
  const html = `
  <div style="width:1024px;height:500px;position:relative;overflow:hidden;
    background: radial-gradient(circle at 70% 40%, #FFF3DD 0%, #FBE1C3 55%, #F4C9A0 100%); font-family:Fredoka">
    ${Array.from({ length: 60 }, (_, i) => `<div style="position:absolute;left:${(i * 97) % 1024}px;top:${(i * 53) % 500}px;width:6px;height:6px;border-radius:3px;background:rgba(255,255,255,.55)"></div>`).join('')}
    <div style="position:absolute;left:60px;top:118px;font-size:104px;font-weight:700;line-height:1">${wordmark(104)}</div>
    <div style="position:absolute;left:66px;top:250px;width:420px;font-family:DMSans;font-size:30px;font-weight:600;color:#3B2F2A;line-height:1.25">
      Tuck every little thing into its perfect place.</div>
    <div style="position:absolute;left:66px;top:350px;display:flex;gap:10px;font-family:DMSans;font-weight:700;font-size:19px;color:#3B2F2A">
      <span style="background:#fff;border-radius:16px;padding:8px 14px">160 cosy boxes</span>
      <span style="background:#fff;border-radius:16px;padding:8px 14px">A new box daily</span></div>
    <div style="position:absolute;left:556px;top:98px;transform:rotate(-3deg)">${boxHtml(level, 76, '#EE8A6B', '#FCE1C6')}</div>
    <img src="${asset('assets/tuck/tuck_peek.png')}" style="position:absolute;left:820px;top:-6px;width:150px">
    <img src="${asset('assets/items/cookie.png')}" style="position:absolute;left:500px;top:36px;width:70px;transform:rotate(-14deg)">
    <img src="${asset('assets/items/spoon.png')}" style="position:absolute;left:470px;top:400px;width:190px;transform:rotate(18deg)">
  </div>`;
  await render(page, html, 1024, 500, path.join(STORE, 'feature-graphic.png'));
}

const shots = [
  ['kitchen', 'Tuck every little thing', 'into its perfect place', '#FCEFE0'],
  ['home', '160 cosy boxes', 'in 8 rooms around the house', '#FBF4E6'],
  ['pairs', 'Best friends', 'like to sit together', '#F0F6E8'],
  ['shapes', 'Round tins and hearts', 'odd little boxes to fill', '#FBEEF3'],
  ['zones', 'Every tool', 'has its own spot', '#EDF1F3'],
  ['tucked', 'Tucked!', 'earn a Neat star with no hints', '#F3EEFA'],
  ['daily', 'A new box every day', 'with a gentle streak', '#FDF5E2'],
  ['room', 'Fill your shelves', 'no timers, no lives, no stress', '#FFF0E6'],
];

async function screenshots(page) {
  let n = 0;
  for (const [name, title, sub, bg] of shots) {
    const src = path.join(MEDIA, `${name}.png`);
    if (!fs.existsSync(src)) { console.log('missing capture', name); continue; }
    n++;
    const html = `
    <div style="width:1080px;height:1920px;position:relative;background:${bg};overflow:hidden;font-family:Fredoka;text-align:center">
      <div style="position:absolute;left:0;right:0;top:92px;font-size:86px;font-weight:700;color:#3B2F2A;line-height:1.05">${title}</div>
      <div style="position:absolute;left:0;right:0;top:196px;font-family:DMSans;font-size:44px;font-weight:600;color:#6F6058">${sub}</div>
      <div style="position:absolute;left:150px;top:300px;width:780px;height:1560px;border-radius:64px;overflow:hidden;
        box-shadow:0 30px 60px rgba(59,47,42,.22), 0 0 0 14px #fff;">
        <img src="file://${src}" style="width:780px;height:1560px;display:block"></div>
    </div>`;
    await render(page, html, 1080, 1920, path.join(STORE, `screenshot-${n}-${name}.png`));
  }
}

(async () => {
  const b = await chromium.launch(process.env.CHROME ? { executablePath: process.env.CHROME } : {});
  const page = await b.newPage();
  await featureGraphic(page);
  await screenshots(page);
  await b.close();
})();
