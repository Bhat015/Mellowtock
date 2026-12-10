const { chromium } = require('/opt/npm-tools/node_modules/playwright');
const fs = require('fs'), path = require('path');
const WEB = '/home/claude/pm/web';
const URL0 = 'http://127.0.0.1:8765/';
async function launch() {
  return chromium.launch({ executablePath: '/usr/bin/google-chrome', headless: true,
    args: ['--no-first-run','--disable-gpu','--use-gl=swiftshader','--enable-unsafe-swiftshader','--autoplay-policy=no-user-gesture-required'] });
}
async function newPage(browser, { width=411, height=731, dpr=1080/411, init=null } = {}) {
  const context = await browser.newContext({ viewport: { width, height }, deviceScaleFactor: dpr,
    hasTouch: true, isMobile: true, serviceWorkers: 'block' });
  await context.route(/gstatic\.com\/flutter-canvaskit\//, async (route) => {
    const u = new URL(route.request().url());
    const rel = u.pathname.split('/').slice(3).join('/');
    const file = path.join(WEB, 'canvaskit', rel);
    if (fs.existsSync(file)) {
      const ct = file.endsWith('.wasm') ? 'application/wasm' : 'text/javascript';
      return route.fulfill({ status: 200, contentType: ct, body: fs.readFileSync(file) });
    }
    console.log('missing', rel); return route.abort();
  });
  await context.route(/fonts\.gstatic\.com|fonts\.googleapis\.com/, r => {
    const u = r.request().url();
    const f = /roboto/i.test(u) ? '/usr/share/fonts/truetype/google-fonts/ofl/roboto/Roboto[wdth,wght].ttf' : '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf';
    return r.fulfill({ status: 200, contentType: 'font/ttf', body: fs.readFileSync(f), headers: { 'access-control-allow-origin': '*' } });
  });
  if (init) await context.addInitScript(init.fn, init.arg);
  const page = await context.newPage();
  page.on('pageerror', e => console.log('PAGEERROR', e.message));
  page.on('console', m => { if (m.type()==='error') console.log('CONSOLE', m.text()); });
  return { context, page };
}
module.exports = { launch, newPage, URL0 };
