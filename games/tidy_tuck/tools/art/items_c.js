const { R, C, E, P, L, PL, HL, HD, face, COL, light, dark, line, mix } = require('./kit');
const I = {};
const thick = (d, c, w) => PL(d, line(c), w + 8) + PL(d, c, w);
// ---------------- Toolbox ----------------
I.hammer = () => R(122, 70, 56, 218, 20, COL.wood) + [120, 160, 200, 240].map(y => L(130, y, 170, y + 4, dark(COL.wood, .12), 3)).join('') +
  P('M70 18 L272 18 Q288 18 288 34 L288 66 Q288 80 272 80 L70 80 Q40 64 14 76 Q20 50 14 22 Q40 34 70 18 Z', COL.steel) + R(118, 14, 64, 72, 8, dark(COL.steel, .05)) + HL('M80 28 L268 28', 6, .55) + HL('M136 92 L136 270', 6, .4);
I.wrench = () => R(64, 128, 226, 44, 22, COL.sky) + R(110, 140, 120, 20, 10, dark(COL.sky, .1), { flat: true, nostroke: true }) +
  P('M52 18 Q96 18 100 64 Q104 108 72 132 L96 150 L60 170 Q12 150 10 94 Q8 40 30 26 L38 70 L72 70 Z', COL.sky) + HL('M120 136 L270 136', 5, .5);
I.screwdriver = () => R(150, 42, 210, 16, 5, COL.silver) + P('M356 40 L390 44 L390 56 L356 60 Z', COL.silver, { sw: 3 }) +
  R(12, 22, 150, 56, 24, COL.coral) + [40, 70, 100, 130].map(x => R(x, 30, 12, 40, 6, dark(COL.coral, .15), { flat: true, nostroke: true })).join('') + HL('M26 30 L140 30', 5, .5) + HL('M160 46 L350 46', 3, .7);
I.magnet = () => thick('M50 22 L50 120 Q50 164 96 164 L204 164 Q250 164 250 120 L250 22', COL.red, 56) +
  R(18, 8, 64, 42, 8, COL.silver) + R(218, 8, 64, 42, 8, COL.silver) + HL('M36 60 L36 122 Q38 146 66 150', 7, .45);
I.nut = () => P('M50 10 L84 30 L84 70 L50 90 L16 70 L16 30 Z', COL.steel) + C(50, 50, 16, '#d6cfc4', { flat: true, sw: 4 }) + HL('M24 34 L48 20', 5, .6);
I.bolt = () => R(62, 36, 126, 28, 8, COL.silver) + Array.from({ length: 10 }, (_, i) => L(74 + i * 11, 38, 80 + i * 11, 62, dark(COL.silver, .3), 2.5)).join('') +
  P('M14 22 L54 16 L70 30 L70 70 L54 84 L14 78 Z', COL.steel) + HL('M22 30 L48 26', 4, .6);
I.saw = () => P('M92 108 L392 120 L392 160 Q380 178 360 180 L92 180 Z', COL.silver) +
  P(Array.from({ length: 19 }, (_, i) => `${i === 0 ? 'M' : 'L'}${96 + i * 15.5} 180 L${104 + i * 15.5} 192`).join(' ') + ' L390 180 Z', COL.silver, { sw: 2.5 }) +
  P('M14 30 Q14 12 34 12 L82 12 Q104 12 104 34 L104 176 Q104 190 90 190 L30 190 Q14 190 14 172 Z', COL.wood) + R(36, 36, 44, 96, 18, '#e9dcc8', { flat: true, sw: 4 }) + HL('M110 124 L370 132', 4, .6);
I.level = () => R(8, 24, 484, 52, 12, COL.leaf) + [[60, 'h'], [250, 'h'], [430, 'h']].map(([x]) => R(x - 34, 36, 68, 28, 12, '#DDEFA0', { sw: 3 }) + E(x + 4, 50, 9, 7, '#f7fbe3', { flat: true, nostroke: true }) + L(x - 12, 38, x - 12, 62, dark(COL.leaf, .3), 2) + L(x + 20, 38, x + 20, 62, dark(COL.leaf, .3), 2)).join('') + HL('M20 32 L480 32', 4, .45);
I.paint_brush = () => P('M12 46 Q12 36 30 36 L168 40 L168 60 L30 64 Q12 64 12 54 Z', COL.wood) + R(164, 34, 44, 32, 6, COL.silver) +
  P('M206 32 L262 30 Q292 40 292 50 Q292 60 262 70 L206 68 Z', COL.beige) + P('M250 31 Q292 40 292 50 Q292 60 250 69 Q262 50 250 31 Z', COL.coral, { sw: 3 }) + HL('M26 42 L150 44', 4, .5);
I.tape_box = () => R(12, 16, 176, 170, 40, COL.yellow) + C(96, 100, 52, dark(COL.yellow, .08), { flat: true, sw: 4 }) + C(96, 100, 14, COL.silver, { sw: 3 }) +
  R(160, 132, 34, 30, 6, COL.silver, { sw: 3 }) + R(24, 24, 40, 18, 9, COL.black, { sw: 2 }) + HL('M30 56 Q40 32 64 28', 6, .5);
// ---------------- Suitcase ----------------
function sock(c, accent) {
  return P('M16 14 L94 14 L94 104 L244 104 Q290 104 290 146 Q290 188 246 188 L56 188 Q14 188 14 146 Z', c) +
    R(16, 14, 78, 22, 6, accent, { sw: 3 }) + L(18, 46, 92, 46, light(c, .4), 5) + L(18, 60, 92, 60, light(c, .4), 5) +
    P('M246 104 Q290 104 290 146 Q290 188 246 188 Q236 146 246 104 Z', accent, { sw: 3 }) + P('M14 146 Q14 188 56 188 L64 140 Q30 140 14 146 Z', accent, { sw: 3 }) + HL('M30 120 Q30 108 44 104', 5, .4);
}
I.sock_left = () => sock(COL.coral, COL.mustard);
I.sock_right = () => `<g transform="translate(300 0) scale(-1 1)">${sock(COL.coral, COL.mustard)}</g>`;
I.shirt = () => R(14, 14, 272, 172, 18, COL.sky) + P('M150 14 L106 14 L130 64 Z', COL.white, { sw: 3 }) + P('M150 14 L194 14 L170 64 Z', COL.white, { sw: 3 }) +
  L(150, 40, 150, 186, dark(COL.sky, .15), 3) + [80, 116, 152].map(y => C(150, y, 5, COL.white, { sw: 2 })).join('') + R(196, 90, 50, 44, 6, light(COL.sky, .15), { sw: 3 }) + HL('M28 26 L92 26', 5, .5);
I.jeans = () => P('M14 18 L286 18 L286 186 Q286 190 282 190 L202 190 Q198 190 198 186 L194 92 L106 92 L102 186 Q102 190 98 190 L18 190 Q14 190 14 186 Z', COL.denim) +
  R(14, 18, 272, 26, 6, dark(COL.denim, .08)) + C(150, 31, 6, COL.gold, { sw: 2 }) + PL('M150 44 L150 86', dark(COL.denim, .25), 3) +
  PL('M40 56 Q60 74 86 60', mix(COL.denim, '#F0C060', .7), 2.5) + PL('M214 60 Q240 74 260 56', mix(COL.denim, '#F0C060', .7), 2.5) + PL('M58 110 L58 186 M242 110 L242 186', dark(COL.denim, .18), 2.5) + HL('M26 54 L26 170', 5, .4);
I.sunglasses = () => L(80, 46, 120, 46, COL.black, 7) + R(10, 24, 76, 56, 22, '#3B3F4A', { extra: `stroke="${COL.purple}" stroke-width="6"` }) + R(114, 24, 76, 56, 22, '#3B3F4A', { extra: `stroke="${COL.purple}" stroke-width="6"` }) +
  HL('M24 38 L44 32', 6, .55) + HL('M128 38 L148 32', 6, .55);
I.toothbrush = () => P('M12 50 Q12 40 30 40 L190 44 Q206 46 212 50 Q206 54 190 56 L30 60 Q12 60 12 50 Z', COL.mint) +
  R(206, 36, 84, 26, 10, COL.white, { sw: 3 }) + Array.from({ length: 6 }, (_, i) => R(212 + i * 13, 14, 9, 24, 3, i % 2 ? COL.sky : COL.white, { sw: 2 })).join('') +
  P('M214 14 Q240 0 262 8 Q284 2 290 14 Q270 22 250 18 Q230 24 214 14 Z', COL.white, { sw: 2.5 }) + HL('M26 46 L120 46', 4, .55);
I.book = () => R(20, 12, 168, 176, 14, COL.rose) + R(20, 12, 30, 176, 0, dark(COL.rose, .12), { flat: true, nostroke: true }) + R(20, 12, 168, 176, 14, COL.rose, { outline: true }) +
  R(74, 50, 92, 40, 8, COL.white, { sw: 3 }) + L(88, 64, 152, 64, COL.rose, 4) + L(88, 76, 136, 76, COL.rose, 4) + P('M142 188 L142 200 L150 194 L158 200 L158 188 Z', COL.mustard, { sw: 2 }) + HL('M62 24 L170 24', 5, .45);
I.towel = () => R(34, 18, 354, 64, 22, COL.peach || '#F6B996') + [100, 160, 300].map(x => R(x, 18, 18, 64, 0, COL.white, { flat: true, nostroke: true, extra: 'fill-opacity=".8"' })).join('') +
  R(34, 18, 354, 64, 22, '#F6B996', { outline: true }) + E(34, 50, 22, 32, light('#F6B996', .1)) + PL('M34 50 m-12 0 a12 18 0 1 0 24 0 a8 12 0 1 0 -16 0', dark('#F6B996', .25), 3) + HL('M60 26 L370 26', 5, .45);
function flip(c, strap) {
  return P('M50 10 Q86 10 86 60 Q86 92 80 120 Q74 150 80 172 Q80 192 50 192 Q20 192 20 172 Q26 150 20 120 Q14 92 14 60 Q14 10 50 10 Z', c) +
    PL('M50 32 L24 90 M50 32 L76 90', line(strap), 12) + PL('M50 32 L24 90 M50 32 L76 90', strap, 7) + C(50, 32, 6, strap, { sw: 2 }) + HL('M26 40 Q30 22 42 18', 5, .45);
}
I.flipflop_left = () => flip(COL.leaf, COL.coral);
I.flipflop_right = () => `<g transform="translate(100 0) scale(-1 1)">${flip(COL.leaf, COL.coral)}</g>`;
I.cap = () => P('M118 92 L182 92 Q190 150 178 184 Q150 196 122 184 Q110 150 118 92 Z', dark(COL.mustard, .05)) +
  P('M14 92 Q14 14 150 14 Q286 14 286 92 Z', COL.mustard) + PL('M150 14 L150 92 M80 22 Q100 50 104 92 M220 22 Q200 50 196 92', dark(COL.mustard, .18), 3) + C(150, 16, 9, COL.coral, { sw: 3 }) + HL('M44 64 Q60 32 110 24', 6, .5);
// ---------------- Picnic basket ----------------
I.watermelon = () => P('M14 18 L286 18 L158 186 Q150 196 142 186 Z', COL.red) + P('M14 18 L286 18 L276 38 L24 38 Z', COL.green, { sw: 3 }) + P('M24 38 L276 38 L268 48 L32 48 Z', '#EAF4D6', { sw: 2 }) +
  [[90, 74], [150, 70], [210, 74], [120, 110], [180, 110], [150, 146]].map(([x, y]) => E(x, y, 4, 7, COL.black, { flat: true, nostroke: true })).join('') + face(150, 94, 1.3, { ink: '#4a1f1f' });
I.baguette = () => P('M28 30 Q24 14 60 16 L350 24 Q392 30 388 52 Q386 78 350 82 L60 86 Q18 88 16 64 Z', '#E2A961') +
  [90, 150, 210, 270, 330].map(x => PL(`M${x - 16} 66 Q${x} 50 ${x + 16} 34`, light('#E2A961', .45), 7)).join('') + HL('M50 26 L330 30', 5, .45);
I.thermos = () => R(22, 8, 56, 40, 12, COL.silver) + R(14, 42, 72, 150, 22, COL.coral) + R(14, 88, 72, 22, 0, COL.white, { flat: true, nostroke: true, extra: 'fill-opacity=".9"' }) +
  R(14, 42, 72, 150, 22, COL.coral, { outline: true }) + HL('M26 56 L26 170', 6, .45);
I.strawberry = () => P('M50 92 Q14 70 14 44 Q14 22 34 22 Q44 22 50 28 Q56 22 66 22 Q86 22 86 44 Q86 70 50 92 Z', COL.red) +
  [[30, 42], [50, 50], [70, 42], [40, 64], [60, 64], [50, 78]].map(([x, y]) => E(x, y, 2.4, 3.6, '#F8E27A', { flat: true, nostroke: true })).join('') +
  P('M30 22 L42 14 L50 6 L58 14 L70 22 L56 26 L50 18 L44 26 Z', COL.leaf, { sw: 2.5 }) + face(50, 46, .9) + HL('M22 40 Q24 30 32 28', 4, .5);
I.lemonade = () => PL('M66 8 L56 50', line(COL.sky), 11) + PL('M66 8 L56 50', COL.sky, 6) + R(16, 30, 68, 160, 16, '#E9F3F8', { extra: 'fill-opacity=".9"' }) +
  R(20, 70, 60, 116, 12, COL.yellow, { flat: true, nostroke: true, extra: 'fill-opacity=".9"' }) + C(36, 70, 18, '#F6E38A', { sw: 3 }) + PL('M36 52 L36 88 M18 70 L54 70 M24 58 L48 82 M48 58 L24 82', '#E6C94A', 2) +
  [[56, 110], [44, 140], [62, 160]].map(([x, y]) => C(x, y, 4, '#fff', { flat: true, nostroke: true, extra: 'fill-opacity=".7"' })).join('') + HL('M24 40 L24 176', 5, .6);
I.plate = () => C(100, 108, 86, dark(COL.white, .05)) + C(100, 100, 86, COL.white) + C(100, 100, 66, light(COL.white, .3), { flat: true, extra: `stroke="${COL.sky}" stroke-width="6"` }) +
  Array.from({ length: 12 }, (_, i) => { const a = i * Math.PI / 6; return C(100 + Math.cos(a) * 77, 100 + Math.sin(a) * 77, 4, COL.sky, { flat: true, nostroke: true }); }).join('') + HL('M40 70 Q52 38 84 28', 6, .7);
I.blanket = () => R(14, 16, 272, 168, 14, COL.white) +
  Array.from({ length: 6 }, (_, i) => R(14 + i * 45.3, 16, 22.6, 168, 0, COL.red, { flat: true, nostroke: true, extra: 'fill-opacity=".55"' })).join('') +
  Array.from({ length: 4 }, (_, i) => R(14, 16 + i * 42, 272, 21, 0, COL.red, { flat: true, nostroke: true, extra: 'fill-opacity=".55"' })).join('') +
  R(14, 16, 272, 168, 14, COL.white, { outline: true }) + PL('M14 150 Q150 136 286 150', dark(COL.red, .2), 3) + HL('M28 26 L270 26', 5, .5);
I.corn = () => P('M86 22 Q90 14 110 14 L264 20 Q292 24 292 50 Q292 76 264 80 L110 86 Q90 86 86 78 Z', COL.yellow) +
  Array.from({ length: 24 }, (_, i) => C(110 + (i % 12) * 15, 34 + Math.floor(i / 12) * 28 + ((i % 2) * 4), 6, light(COL.yellow, .2), { flat: true, extra: `stroke="${dark(COL.yellow, .2)}" stroke-width="1.6"` })).join('') +
  P('M100 20 Q50 4 10 34 Q60 40 104 46 Z', COL.leaf, { sw: 3 }) + P('M100 80 Q50 96 10 66 Q60 60 104 54 Z', COL.green, { sw: 3 }) + HL('M120 22 L250 26', 4, .5);
module.exports = I;
