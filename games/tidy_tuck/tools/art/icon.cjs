const { chromium } = require('/opt/npm-tools/node_modules/playwright');
const fs = require('fs');
const A = require('./items_a'), B = require('./items_b'), Cc = require('./items_c'), M = require('./mascot');
const { light, dark } = require('./kit');
function scene() {
  // 1024 square artboard, content centred
  const wood = '#D49A5E';
  return `
  <defs>
    <linearGradient id="wf" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${light(wood, .12)}"/><stop offset="1" stop-color="${dark(wood, .12)}"/></linearGradient>
    <filter id="ds" x="-20%" y="-20%" width="140%" height="150%"><feDropShadow dx="0" dy="10" stdDeviation="10" flood-color="#5a3a20" flood-opacity=".28"/></filter>
  </defs>
  <g filter="url(#ds)">
    <rect x="236" y="500" width="552" height="96" rx="26" fill="${dark(wood, .35)}"/>
    <g transform="translate(190 330) rotate(-62 200 50) scale(.95)">${A.pencil()}</g>
    <g transform="translate(600 400) rotate(-40 150 50) scale(.95)">${A.spoon()}</g>
    <g transform="translate(690 466) scale(1.1)">${A.cookie()}</g>
    <g transform="translate(512 560) scale(1.28) translate(-512 -560) translate(312 268)">${M.tuck_head()}</g>
    <rect x="200" y="560" width="624" height="260" rx="46" fill="url(#wf)" stroke="${dark(wood, .5)}" stroke-width="10"/>
    <path d="M226 650 L798 650 M226 740 L798 740" stroke="${dark(wood, .2)}" stroke-width="8" stroke-linecap="round"/>
    <rect x="200" y="560" width="624" height="34" rx="17" fill="${light(wood, .3)}" stroke="${dark(wood, .5)}" stroke-width="10"/>
    <rect x="420" y="662" width="184" height="84" rx="16" fill="#FBF6EC" stroke="${dark(wood, .5)}" stroke-width="8"/>
    <path d="M512 728 C 470 698, 476 674, 498 674 C 508 674, 512 682, 512 686 C 512 682, 516 674, 526 674 C 548 674, 554 698, 512 728 Z" fill="#EE7E66" stroke="#8f3f33" stroke-width="5"/>
    <path d="M236 586 L788 586" stroke="#fff" stroke-opacity=".45" stroke-width="8" stroke-linecap="round"/>
    <g transform="translate(512 560) scale(1.28) translate(-512 -560) translate(312 254)">${M.tuck_paws()}</g>
  </g>`;
}
async function main() {
  const b = await chromium.launch({ executablePath: '/usr/bin/google-chrome', headless: true });
  const p = await b.newPage({ viewport: { width: 1024, height: 1024 } });
  const bg = `<radialGradient id="bg" cx=".5" cy=".38" r=".75"><stop offset="0" stop-color="#FBD993"/><stop offset="1" stop-color="#EFA563"/></radialGradient>`;
  const full = `<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024"><defs>${bg}</defs><rect width="1024" height="1024" fill="url(#bg)"/>
    <circle cx="150" cy="170" r="10" fill="#fff" fill-opacity=".5"/><circle cx="880" cy="230" r="14" fill="#fff" fill-opacity=".45"/><circle cx="840" cy="900" r="9" fill="#fff" fill-opacity=".4"/>
    <g transform="translate(512 512) scale(1.08) translate(-512 -560)">${scene()}</g></svg>`;
  // Adaptive foreground: content inside the central 66% safe zone
  const fg = `<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024"><g transform="translate(512 512) scale(.80) translate(-512 -560)">${scene()}</g></svg>`;
  const bgOnly = `<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024"><defs>${bg}</defs><rect width="1024" height="1024" fill="url(#bg)"/></svg>`;
  for (const [name, svg, omit] of [['icon_full', full, false], ['icon_foreground', fg, true], ['icon_background', bgOnly, false]]) {
    await p.setContent(`<html><body style="margin:0;background:transparent">${svg}</body></html>`);
    await p.locator('svg').screenshot({ path: `out/${name}.png`, omitBackground: omit });
  }
  await b.close();
}
main();
