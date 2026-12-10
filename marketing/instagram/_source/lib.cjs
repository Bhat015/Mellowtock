const { launch, newPage, URL0 } = require('./common.cjs');
const fs = require('fs'), path = require('path');
const LV = JSON.parse(fs.readFileSync('/home/claude/pm/levels.json')).campaignData;
const labels = { ramp: 'ramp', spring: 'spring', fan: 'fan', bumper: 'bounce pad', belt: 'belt', gate: 'shutter' };
function level(id) { return LV.find(l => l.id === id); }

async function openLevel(browser, id, { dpr = 3, width = 390, height = 844 } = {}) {
  const init = { fn: ({ id }) => {
      if (location.origin !== 'http://127.0.0.1:8765') return;
      const progress = {}; for (let p = 1; p < id; p++) progress[p] = { stars: 1 };
      if (id > 1) localStorage.setItem('flutter.progress.v1', JSON.stringify(JSON.stringify(progress)));
      localStorage.setItem('flutter.sound', 'false'); localStorage.setItem('flutter.music', 'false');
      localStorage.setItem('flutter.haptics', 'false');
    }, arg: { id } };
  const { context, page } = await newPage(browser, { width, height, dpr, init });
  page.setDefaultTimeout(30000);
  await page.goto(URL0, { waitUntil: 'networkidle' });
  await page.waitForTimeout(3500);
  await page.locator('flt-semantics-placeholder').evaluateAll(n => n.forEach(x => x.click()));
  const L = level(id);
  if (id > 1) await page.getByRole('button', { name: 'Continue tinkering', exact: true }).tap();
  else await page.getByRole('button', { name: /Let.s make a little mayhem/ }).tap();
  await page.getByText(L.title, { exact: true }).first().waitFor();
  await page.getByRole('button', { name: 'Let it roll', exact: true }).waitFor();
  await page.waitForTimeout(600);
  return { context, page, L, state: { sockets: null, rots: null } };
}

// BFS over real Spot-button swaps (same as tools/browser/capture_worlds.cjs)
function socketMoves(start, goal, socketCount) {
  const queue = [{ state: start, actions: [] }]; const seen = new Set([start.join(',')]);
  for (let h = 0; h < queue.length; h++) {
    const { state, actions } = queue[h];
    if (state.every((v, i) => v === goal[i])) return actions;
    for (let g = 0; g < state.length; g++) {
      const next = [...state]; const old = next[g]; const ns = (old + 1) % socketCount;
      const occ = next.indexOf(ns); next[g] = ns; if (occ >= 0) next[occ] = old;
      const k = next.join(','); if (!seen.has(k)) { seen.add(k); queue.push({ state: next, actions: [...actions, g] }); }
    }
  }
  throw new Error('no route');
}

class Recorder {
  constructor(page, dir, clip, fps = 30) { this.page = page; this.dir = dir; this.clip = clip; this.fps = fps; this.k = 0; this.events = []; this.on = false;
    fs.rmSync(dir, { recursive: true, force: true }); fs.mkdirSync(dir, { recursive: true }); }
  async installClock() { await this.page.clock.install(); await this.page.clock.pauseAt(Date.now() + 500); this.clock = true; }
  async frames(n) {
    for (let i = 0; i < n; i++) {
      if (this.clock) await this.page.clock.runFor(1000 / this.fps); else await this.page.waitForTimeout(1000 / this.fps);
      if (this.on) { await this.page.screenshot({ path: path.join(this.dir, String(this.k).padStart(5, '0') + '.jpg'), type: 'jpeg', quality: 92, clip: this.clip }); this.k++; }
    }
  }
  async secs(s) { await this.frames(Math.round(s * this.fps)); }
  mark(type, extra = {}) { this.events.push({ frame: this.k, t: this.k / this.fps, type, ...extra }); }
  async tapRole(name, extra = {}) {
    const loc = this.page.getByRole('button', { name, exact: true });
    const box = await loc.boundingBox();
    this.mark('tap', { name, x: box ? box.x + box.width / 2 : null, y: box ? box.y + box.height / 2 : null, ...extra });
    await loc.tap();
  }
  async until(text, maxS = 15) {
    const loc = this.page.getByText(text, { exact: true });
    for (let i = 0; i < maxS * this.fps; i += 3) { await this.frames(3); if (await loc.isVisible().catch(() => false)) return true; }
    return false;
  }
  async rollUntilResult(maxS = 15) {
    await this.tapRole('Let it roll'); this.mark('roll');
    const win = this.page.getByText('Delightfully delivered!', { exact: true });
    const fail = this.page.getByText('A little adjustment?', { exact: true });
    for (let i = 0; i < maxS * this.fps; i += 2) {
      await this.frames(2);
      if (await win.isVisible().catch(() => false)) { this.mark('win'); return 'win'; }
      if (await fail.isVisible().catch(() => false)) { this.mark('fail'); return 'fail'; }
    }
    this.mark('timeout'); return 'timeout';
  }
  save() { fs.writeFileSync(path.join(this.dir, 'events.json'), JSON.stringify({ fps: this.fps, frames: this.k, clip: this.clip, events: this.events }, null, 1)); }
}

// Move from current arrangement (cur: Map gadgetId->[socket,rot]) to target via real buttons.
async function arrange(rec, L, cur, target, { pause = 0.35, record = true } = {}) {
  const sockets = L.gadgets.map(g => cur[g.id][0]); const goal = L.gadgets.map(g => target[g.id][0]);
  const select = async (i) => { const g = L.gadgets[i]; await rec.tapRole(`${labels[g.kind]} ${i + 1}`, { kind: 'select', gadget: g.id }); await rec.secs(pause); };
  for (const gi of socketMoves(sockets, goal, L.sockets.length)) {
    await select(gi);
    const old = sockets[gi]; const next = (old + 1) % L.sockets.length; const occ = sockets.indexOf(next);
    await rec.tapRole(`Spot ${old + 1}`, { kind: 'spot', gadget: L.gadgets[gi].id }); await rec.secs(pause);
    sockets[gi] = next; if (occ >= 0) sockets[occ] = old;
  }
  for (let i = 0; i < L.gadgets.length; i++) {
    const g = L.gadgets[i]; const n = g.angles.length; const from = cur[g.id][1], to = target[g.id][1];
    const fw = (to - from + n) % n, bw = (from - to + n) % n; const dir = fw <= bw ? 'right' : 'left'; const c = Math.min(fw, bw);
    if (c) await select(i);
    for (let s = 0; s < c; s++) { await rec.tapRole(`Rotate ${dir}`, { kind: 'rotate', gadget: g.id }); await rec.secs(pause); }
  }
  for (const g of L.gadgets) cur[g.id] = [...target[g.id]];
}
function placements(list) { const m = {}; for (const p of list) m[p[0]] = [p[1], p[2]]; return m; }
module.exports = { launch, openLevel, Recorder, arrange, placements, level, labels };
