const { chromium } = require('/opt/npm-tools/node_modules/playwright');
const fs = require('fs');
(async () => {
  const spec = JSON.parse(fs.readFileSync(process.argv[2]));
  const b = await chromium.launch({ executablePath: '/usr/bin/google-chrome', headless: true });
  const p = await b.newPage({ viewport: { width: 1080, height: 1920 }, deviceScaleFactor: 1 });
  for (const [name, html, opts] of spec) {
    const full = opts && opts.full;
    fs.writeFileSync('/home/claude/pm/edit/_tmp.html', `<!DOCTYPE html><html><head><meta charset="utf-8"><link rel="stylesheet" href="ov.css"></head><body>${full ? html : `<div id="o">${html}</div>`}</body></html>`);
    await p.goto('file:///home/claude/pm/edit/_tmp.html');
    await p.evaluate(() => document.fonts.ready); await p.waitForTimeout(80);
    if (full) await p.screenshot({ path: `ov/${name}.png`, omitBackground: !!opts.transparent });
    else await p.locator('#o').screenshot({ path: `ov/${name}.png`, omitBackground: true });
  }
  await b.close();
})();
