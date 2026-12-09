const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

(async () => {
  const browser = await chromium.launch({
    executablePath: process.env.POCKET_MAYHEM_BROWSER ||
      '/Applications/Brave Browser.app/Contents/MacOS/Brave Browser',
    headless: true,
    args: ['--disable-gpu', '--no-first-run', '--disable-features=BraveRewards'],
  });
  const page = await browser.newPage({viewport:{width:390,height:844},deviceScaleFactor:2});
  const errors=[];
  page.on('pageerror', e=>errors.push(e.message));
  const out=path.resolve(__dirname,'../../artifacts/screenshots');
  fs.mkdirSync(out,{recursive:true});
  await page.goto(process.env.POCKET_MAYHEM_PREVIEW_URL || 'http://127.0.0.1:8765',
    {waitUntil:'networkidle'});
  await page.waitForTimeout(3000);
  await page.screenshot({path:path.join(out,'home-mobile.png')});
  await page.locator('flt-semantics-placeholder').evaluateAll(nodes=>nodes.forEach(n=>n.click()));
  await page.waitForTimeout(500);
  console.log('Semantics:',(await page.locator('body').innerText()).slice(0,2000));
  const play=page.getByRole('button',{name:/Let.s make a little mayhem/});
  await play.first().click();
  await page.waitForTimeout(700);
  await page.screenshot({path:path.join(out,'puzzle-mobile.png')});
  console.log('Game semantics:',(await page.locator('body').innerText()).slice(0,2000));
  const launch=page.getByRole('button',{name:'Let it roll'});
  await launch.click();
  await page.getByText('Delightfully delivered!', {exact:true}).waitFor();
  await page.waitForTimeout(500);
  await page.screenshot({path:path.join(out,'delivery-mobile.png')});
  console.log(JSON.stringify({errors,screenshots:out}));
  await browser.close();
  if (errors.length) throw new Error('Browser errors: '+errors.join('; '));
})().catch(error=>{console.error(error);process.exit(1);});
