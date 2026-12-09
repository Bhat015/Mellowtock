// Render store graphics from the shipped key art and local fonts.
// This is a designed feature graphic, not a gameplay screenshot.
const { chromium } = require('playwright');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '../..');
const output = path.join(root, 'docs/store');
const data = (file, mime) => `data:${mime};base64,${fs.readFileSync(path.join(root, file)).toString('base64')}`;
(async () => {
  fs.mkdirSync(output, { recursive: true });
  const browser = await chromium.launch({executablePath: process.env.POCKET_MAYHEM_BROWSER || '/Applications/Brave Browser.app/Contents/MacOS/Brave Browser', headless: true});
  try {
    const page = await browser.newPage({ viewport: { width: 1024, height: 500 }, deviceScaleFactor: 1 });
    await page.setContent(`<!doctype html><html lang="en"><head><style>
    @font-face{font-family:Fredoka;src:url('${data('assets/fonts/Fredoka.ttf','font/ttf')}')}@font-face{font-family:DM;src:url('${data('assets/fonts/DMSans.ttf','font/ttf')}')}
    *{box-sizing:border-box}body{margin:0;width:1024px;height:500px;overflow:hidden;background:#fff8ec;color:#263f39;font-family:DM}
    .art{position:absolute;width:680px;height:500px;right:-35px;top:0;object-fit:cover;object-position:right center;mask-image:linear-gradient(to right,transparent,black 27%)}
    main{position:relative;padding:54px 0 0 52px;width:480px}.brand{font-size:14px;font-weight:750;letter-spacing:3px;color:#477b6d}
    h1{font:600 65px/.99 Fredoka;margin:33px 0 18px;letter-spacing:-1px}p{font:500 22px/1.4 DM;width:340px;margin:0;color:#52746a}.studio{position:absolute;left:52px;bottom:38px;font-size:12px;letter-spacing:2px;font-weight:700;color:#477b6d}
    </style></head><body><img class="art" alt="Biscuit workshop key art" src="${data('assets/images/workshop_hero.png','image/png')}"><main><div class="brand">POCKET MAYHEM</div><h1>Little ideas.<br>Big reactions.</h1><p>Tiny contraptions.<br>Ridiculous little victories.</p></main><div class="studio">MELLOWTOCK GAMES</div></body></html>`);
    await page.evaluate(() => document.fonts.ready);
    await page.screenshot({ path: path.join(output, 'feature-graphic.png') });
    await page.setViewportSize({ width: 512, height: 512 });
    await page.setContent(`<html><body style="margin:0"><img width="512" height="512" src="${data('assets/images/app_icon.png','image/png')}" alt="Pocket Mayhem mascot"></body></html>`);
    const iconData = await page.evaluate(async () => {
      const image = document.querySelector('img');
      await image.decode();
      const canvas = document.createElement('canvas');
      canvas.width = canvas.height = 512;
      canvas.getContext('2d').drawImage(image, 0, 0, 512, 512);
      return canvas.toDataURL('image/png').split(',')[1];
    });
    fs.writeFileSync(path.join(output, 'icon-512.png'), Buffer.from(iconData, 'base64'));
    console.log('Rendered 1024×500 feature graphic and 512×512 icon in docs/store.');
  } finally { await browser.close(); }
})().catch(error => { console.error(error); process.exitCode = 1; });
