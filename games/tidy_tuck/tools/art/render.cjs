// Render every item to a transparent PNG sprite and build a contact sheet.
const { chromium } = require('/opt/npm-tools/node_modules/playwright');
const fs = require('fs'), path = require('path');
const SHAPES = JSON.parse(fs.readFileSync(__dirname + '/shapes.json'));
const PX = +(process.env.PX || 168);
async function main() {
  const mods = (process.argv[2] || 'items_a').split(',');
  const items = Object.assign({}, ...mods.map(m => require('./' + m)));
  const only = process.argv[3] ? process.argv[3].split(',') : null;
  const b = await chromium.launch({ executablePath: '/usr/bin/google-chrome', headless: true });
  const p = await b.newPage({ viewport: { width: 1200, height: 900 }, deviceScaleFactor: 1 });
  await p.setContent('<html><body style="margin:0;background:transparent"><div id="o"></div></body></html>');
  const ids = Object.keys(items).filter(id => !only || only.includes(id));
  for (const id of ids) {
    const rows = SHAPES[id]; if (!rows) { console.log('no shape for', id); continue; }
    const w = rows[0].length, h = rows.length;
    const inner = items[id]();
    const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="${w * PX}" height="${h * PX}" viewBox="0 0 ${w * 100} ${h * 100}">
      <defs><filter id="sh" x="-10%" y="-10%" width="120%" height="130%"><feDropShadow dx="0" dy="3" stdDeviation="2.6" flood-color="#3a2b25" flood-opacity=".28"/></filter></defs>
      <g filter="url(#sh)">${inner}</g></svg>`;
    fs.writeFileSync(path.join(__dirname, 'out', id + '.svg'), svg);
    await p.evaluate(s => { document.getElementById('o').innerHTML = s; }, svg);
    await p.locator('#o svg').screenshot({ path: path.join(__dirname, 'out', id + '.png'), omitBackground: true });
  }
  // contact sheet on felt with footprints
  const cells = 64;
  let html = `<html><body style="margin:0;background:#efe6d6;font:12px sans-serif"><div style="display:flex;flex-wrap:wrap;gap:14px;padding:14px;width:1170px">`;
  for (const id of ids) {
    const rows = SHAPES[id]; const w = rows[0].length, h = rows.length;
    let pads = '';
    rows.forEach((r, y) => [...r].forEach((ch, x) => { if (ch === '#') pads += `<div style="position:absolute;left:${x * cells + 2}px;top:${y * cells + 2}px;width:${cells - 4}px;height:${cells - 4}px;border-radius:12px;background:rgba(255,255,255,.35)"></div>`; }));
    html += `<div style="background:#b8ccb0;padding:8px;border-radius:12px"><div style="position:relative;width:${w * cells}px;height:${h * cells}px;background-image:linear-gradient(#a8bf9f 1px,transparent 1px),linear-gradient(90deg,#a8bf9f 1px,transparent 1px);background-size:${cells}px ${cells}px">${pads}<img src="file://${__dirname}/out/${id}.png" style="position:absolute;left:0;top:0;width:${w * cells}px;height:${h * cells}px"></div><div>${id}</div></div>`;
  }
  html += '</div></body></html>';
  fs.writeFileSync(__dirname + '/sheet.html', html);
  await p.setViewportSize({ width: 1200, height: 900 });
  await p.goto('file://' + __dirname + '/sheet.html');
  await p.waitForTimeout(300);
  await p.screenshot({ path: __dirname + '/sheet_' + mods.join('_') + '.png', fullPage: true });
  await b.close();
}
main();
