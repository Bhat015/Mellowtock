const { launch, openLevel, Recorder, arrange, placements, labels } = require('./lib.cjs');
const OUT = '/home/claude/pm/clips';
function variant(L, gid, d) { const sol = placements(L.solution); const g = L.gadgets.find(x => x.id === gid); const n = g.angles.length; sol[gid][1] = (sol[gid][1] + d + n) % n; return sol; }
async function withLevel(b, id, name, fn) {
  const { page, context, L } = await openLevel(b, id, { dpr: 3 });
  const rec = new Recorder(page, `${OUT}/${name}`, { x: 0, y: 0, width: 390, height: 844 }, 30);
  rec.L = L; rec.on = false; await rec.installClock(); await rec.secs(0.4);
  const cur = placements(L.initialPlacements);
  const t0 = Date.now();
  await fn(rec, L, cur, page);
  rec.save(); console.log(name, 'frames', rec.k, 'secs', ((Date.now() - t0) / 1000).toFixed(0), JSON.stringify(rec.events.filter(e => ['roll','win','fail','timeout'].includes(e.type)).map(e => e.type + '@' + e.frame)));
  await context.close();
}
// annotate select taps with board position of the gadget
async function sel(rec, L, cur, i) {
  const g = L.gadgets[i]; const s = L.sockets[cur[g.id][0]];
  await rec.tapRole(`${labels[g.kind]} ${i + 1}`, { kind: 'select', gadget: g.id, wx: s.x, wy: s.y });
}
async function rot(rec, L, cur, i, dir) {
  const g = L.gadgets[i]; const s = L.sockets[cur[g.id][0]]; const n = g.angles.length;
  await rec.tapRole(`Rotate ${dir}`, { kind: 'rotate', gadget: g.id, wx: s.x, wy: s.y });
  cur[g.id][1] = (cur[g.id][1] + (dir === 'right' ? 1 : -1) + n) % n;
}
const clips = {
  async w12(b) { await withLevel(b, 12, 'w12', async (rec, L, cur) => {
    const fi = L.gadgets.findIndex(g => g.kind === 'fan');
    await arrange(rec, L, cur, variant(L, L.gadgets[fi].id, 1), { pause: 0.2 });
    await rec.secs(0.5); rec.on = true; rec.mark('start');
    await rec.secs(2.5); await rec.rollUntilResult(12); await rec.secs(1.3);
    await rec.tapRole('Tweak & try again'); rec.mark('tweak'); await rec.secs(0.8);
    await sel(rec, L, cur, fi); await rec.secs(0.5);
    await rot(rec, L, cur, fi, 'left'); await rec.secs(0.9);
    await rec.rollUntilResult(12); await rec.secs(2.5);
  }); },
  async c97(b) { await withLevel(b, 97, 'c97', async (rec, L, cur) => {
    const fi = L.gadgets.findIndex(g => g.kind === 'fan');
    await arrange(rec, L, cur, variant(L, L.gadgets[fi].id, 1), { pause: 0.2 });
    await sel(rec, L, cur, fi); await rec.secs(0.5);
    rec.on = true; rec.mark('start');
    await rec.secs(2.0); await rec.rollUntilResult(12); await rec.secs(1.3);
    await rec.tapRole('Tweak & try again'); rec.mark('tweak'); await rec.secs(0.8);
    await sel(rec, L, cur, fi); await rec.secs(0.5);
    await rot(rec, L, cur, fi, 'left'); await rec.secs(0.9);
    await rec.rollUntilResult(12); await rec.secs(2.5);
  }); },
  async tour(b, id) { await withLevel(b, id, `t${id}`, async (rec, L, cur) => {
    await arrange(rec, L, cur, placements(L.solution), { pause: 0.2 });
    await rec.secs(0.6); rec.on = true; rec.mark('start');
    await rec.secs(1.2); await rec.rollUntilResult(15); await rec.secs(2.2);
  }); },
  async f144(b, vlist) { await withLevel(b, 144, 'f144', async (rec, L, cur) => {
    await rec.secs(0.3); rec.on = true; rec.mark('start');
    await rec.secs(1.5); await rec.rollUntilResult(14); await rec.secs(1.0);
    for (const [gid, d] of vlist) {
      await rec.tapRole('Tweak & try again'); rec.mark('tweak'); await rec.secs(0.5);
      await arrange(rec, L, cur, variant(L, gid, d), { pause: 0.25 }); rec.mark('arranged'); await rec.secs(0.5);
      await rec.rollUntilResult(14); await rec.secs(1.0);
    }
    await rec.tapRole('Tweak & try again'); rec.mark('tweak'); await rec.secs(0.5);
    await arrange(rec, L, cur, placements(L.solution), { pause: 0.25 }); rec.mark('arranged'); await rec.secs(0.6);
    await rec.rollUntilResult(14); await rec.secs(2.8);
  }); },
};
(async () => {
  const b = await launch();
  const which = process.argv[2];
  if (which === 'tour') for (const id of process.argv.slice(3).map(Number)) await clips.tour(b, id);
  else if (which === 'f144') await clips.f144(b, JSON.parse(process.argv[3]));
  else await clips[which](b);
  await b.close();
})();
