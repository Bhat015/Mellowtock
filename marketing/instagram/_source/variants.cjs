const { launch, openLevel, Recorder, arrange, placements } = require('./lib.cjs');
(async () => {
  const ids = process.argv.slice(2).map(Number);
  const b = await launch();
  for (const id of ids) {
    const { page, context, L } = await openLevel(b, id, { dpr: 1 });
    const rec = new Recorder(page, `/tmp/var${id}`, null, 30); rec.on = false;
    await rec.installClock(); await rec.secs(0.5);
    const cur = placements(L.initialPlacements); const sol = placements(L.solution);
    const variants = [{ name: 'initial', p: placements(L.initialPlacements) }];
    for (const g of L.gadgets) for (const d of [-1, 1]) {
      const n = g.angles.length; const v = JSON.parse(JSON.stringify(sol)); v[g.id][1] = (sol[g.id][1] + d + n) % n;
      variants.push({ name: `${g.id} rot${d > 0 ? '+' : ''}${d}`, p: v });
    }
    variants.push({ name: 'solution', p: sol });
    const out = [];
    for (const v of variants) {
      await arrange(rec, L, cur, v.p, { pause: 0.2 });
      const t0 = rec.k; const k0 = Date.now();
      const before = rec.events.length;
      const res = await rec.rollUntilResult(14);
      const roll = rec.events.filter(e => e.type === 'roll').pop();
      out.push(`${id} ${L.title} | ${v.name} -> ${res}`);
      console.log(out[out.length - 1]);
      if (res === 'fail') { await rec.secs(0.3); await rec.tapRole('Tweak & try again'); await rec.secs(0.6); }
      else if (res === 'timeout') { await rec.tapRole('Back to tinkering').catch(()=>{}); await rec.secs(0.6); }
      else break;
    }
    await context.close();
  }
  await b.close();
})();
