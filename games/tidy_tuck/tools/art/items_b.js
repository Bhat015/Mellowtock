const { R, C, E, P, L, PL, HL, HD, face, COL, light, dark, line, mix } = require('./kit');
const I = {};
const thick = (d, c, w) => PL(d, line(c), w + 8) + PL(d, c, w) ;
// ---------------- Lunchbox ----------------
I.sandwich = () => R(12, 12, 176, 176, 34, '#D9A86C') + R(28, 28, 144, 144, 22, '#F7E6BF') +
  P('M28 150 Q50 136 70 152 Q92 136 114 152 Q136 136 158 152 L172 160 L172 172 L28 172 Z', COL.green, { sw: 3 }) +
  P('M120 28 L172 28 L172 84 Z', COL.yellow, { sw: 3 }) + face(96, 98, 1.25) + HL('M30 22 L150 22', 6, .45);
I.juice_box = () => PL('M60 40 L60 18 L74 8', line(COL.pink), 11) + PL('M60 40 L60 18 L74 8', COL.pink, 6) +
  R(14, 36, 72, 152, 10, COL.green) + P('M14 50 L50 36 L86 50 Z', light(COL.green, .25), { sw: 3 }) +
  C(50, 116, 24, COL.white, { sw: 3 }) + C(50, 116, 14, COL.orange, { sw: 3 }) + P('M50 102 q6 -8 12 -4 q-6 4 -12 4', COL.leaf, { sw: 2 }) + HL('M24 60 L24 170', 5);
I.bottle = () => R(32, 8, 36, 26, 7, COL.coral) + R(38, 30, 24, 20, 6, light(COL.sky, .4)) +
  R(16, 46, 68, 244, 24, COL.sky, { extra: 'fill-opacity=".9"' }) + R(22, 130, 56, 152, 18, light(COL.sky, .25), { flat: true, nostroke: true, extra: 'fill-opacity=".6"' }) +
  R(16, 100, 68, 50, 0, COL.white, { sw: 3 }) + L(28, 118, 72, 118, COL.sky, 4) + L(28, 132, 60, 132, COL.sky, 4) + HL('M28 60 L28 92', 6) + HL('M28 164 L28 270', 6, .45);
I.apple = () => P('M50 26 Q72 12 86 34 Q98 60 80 82 Q66 98 50 90 Q34 98 20 82 Q2 60 14 34 Q28 12 50 26 Z', COL.red, { radial: true }) +
  PL('M50 28 Q50 16 56 8', COL.brown, 5) + P('M56 16 Q70 4 82 12 Q72 24 56 16 Z', COL.leaf, { sw: 3 }) + face(50, 56, 1.05, { ink: '#3a2020' }) + HL('M22 42 Q24 28 36 24', 6, .5);
I.banana = () => thick('M34 148 Q160 190 246 122 Q266 100 264 44', COL.yellow, 50) + PL('M44 160 Q160 192 250 128', dark(COL.yellow, .12), 6) +
  R(254, 18, 20, 28, 6, COL.brown) + C(34, 148, 7, COL.brown, { flat: true, sw: 2 }) + HL('M60 132 Q140 158 220 116', 7, .5);
I.carrot = () => P('M70 20 Q90 18 286 46 Q296 50 286 56 Q90 84 70 80 Q56 50 70 20 Z', COL.orange) +
  [110, 150, 190, 230].map(x => PL(`M${x} ${30 + (x - 110) * .1} q6 6 0 14`, dark(COL.orange, .18), 3)).join('') +
  P('M70 40 Q30 10 10 24 Q40 34 70 46 Z', COL.leaf, { sw: 3 }) + P('M70 50 Q20 50 8 66 Q40 66 70 58 Z', COL.green, { sw: 3 }) + P('M72 58 Q40 82 22 92 Q50 92 74 66 Z', COL.leaf, { sw: 3 }) + HL('M90 32 L200 40', 6, .45);
I.cupcake = () => P('M22 56 L78 56 L70 92 L30 92 Z', COL.sky) + [34, 44, 54, 64].map(x => L(x, 60, x - 2 + (x > 50 ? 4 : 0), 90, dark(COL.sky, .2), 2.5)).join('') +
  P('M16 58 Q12 40 30 36 Q32 20 50 22 Q68 20 70 36 Q88 40 84 58 Z', COL.pink) + C(52, 16, 9, COL.red, { sw: 3 }) + face(50, 46, .85) + HL('M26 44 Q30 32 42 30', 5, .5);
I.grapes = () => [[52, 46], [36, 76], [68, 76], [52, 104], [36, 132], [72, 132], [104, 136], [140, 130], [170, 140], [56, 164], [96, 166], [136, 164], [166, 172]]
  .map(([x, y]) => C(x, y, 22, COL.purple)).join('') + [[46, 40], [30, 70], [62, 70], [98, 130], [134, 124]].map(([x, y]) => HD(x, y, 5, .55)).join('') +
  PL('M52 26 Q56 12 66 8', COL.brown, 5) + P('M58 18 Q80 6 92 18 Q76 28 58 18 Z', COL.leaf, { sw: 3 });
I.cheese = () => P('M14 18 L286 18 L156 190 Q150 196 144 190 Z', COL.yellow) + P('M14 18 L286 18 L268 42 L32 42 Z', dark(COL.yellow, .06), { sw: 3 }) +
  [[90, 70, 12], [170, 64, 9], [140, 112, 11], [208, 54, 6], [116, 150, 6]].map(([x, y, r]) => C(x, y, r, dark(COL.yellow, .2), { flat: true, sw: 2.5 })).join('') + HL('M40 28 L250 28', 5, .5);
I.chocolate = () => R(14, 16, 272, 168, 14, COL.choc) + Array.from({ length: 8 }, (_, i) => R(30 + (i % 4) * 62, 30 + Math.floor(i / 4) * 72, 52, 62, 8, light(COL.choc, .08))).join('') +
  P('M14 30 Q14 16 28 16 L130 16 L120 184 L28 184 Q14 184 14 170 Z', COL.red) + P('M118 16 L132 16 L124 184 L110 184 Z', COL.gold, { sw: 3 }) + R(36, 76, 64, 48, 10, COL.white, { sw: 3 }) + HL('M28 28 L100 28', 5, .5);
I.sushi = () => R(12, 42, 176, 48, 22, COL.white) + P('M8 40 Q10 16 40 16 L170 16 Q194 18 192 40 Q190 56 168 56 L32 56 Q8 56 8 40 Z', COL.coral) +
  [50, 90, 130, 170].map(x => PL(`M${x - 18} 22 q10 14 24 30`, light(COL.coral, .5), 4)).join('') + R(88, 12, 26, 80, 4, '#2F3A34') + HL('M24 26 L80 22', 5);
I.yogurt = () => P('M16 26 L84 26 L76 92 L24 92 Z', COL.white) + R(18, 46, 64, 28, 0, COL.sky, { flat: true, nostroke: true }) + P('M16 26 L84 26 L76 92 L24 92 Z', COL.white, { outline: true }) +
  E(50, 24, 38, 10, COL.silver) + face(50, 60, .85, { ink: '#24405a' }) + HL('M26 34 L30 80', 5, .5);
I.onigiri = () => P('M50 8 Q60 8 70 26 L92 70 Q98 90 78 92 L22 92 Q2 90 8 70 L30 26 Q40 8 50 8 Z', COL.white) + R(30, 66, 40, 28, 6, '#2F3A34') + face(50, 48, .95) + HL('M34 30 Q42 18 52 16', 5, .8);
// ---------------- Sewing tin ----------------
I.button = () => C(50, 50, 40, COL.coral) + C(50, 50, 29, light(COL.coral, .12), { flat: true, sw: 3 }) +
  [[40, 40], [60, 40], [40, 60], [60, 60]].map(([x, y]) => C(x, y, 5.5, dark(COL.coral, .45), { flat: true, nostroke: true })).join('') + HL('M24 34 Q30 20 44 16', 5, .5);
I.spool = () => R(12, 10, 76, 22, 8, COL.wood) + R(12, 168, 76, 22, 8, COL.wood) + R(22, 30, 56, 140, 6, COL.sky) +
  Array.from({ length: 9 }, (_, i) => L(24, 42 + i * 14, 76, 36 + i * 14, dark(COL.sky, .12), 2.5)).join('') + PL('M78 120 Q94 132 84 150 Q76 164 90 176', COL.sky, 4) + HL('M30 40 L30 160', 5, .5);
function scissors(handle, blade) {
  return P('M146 54 L288 30 Q296 40 286 46 L156 72 Z', blade) + P('M150 76 L286 62 Q294 72 284 78 L146 88 Z', light(blade, .1)) +
    PL('M150 72 L80 56', line(handle), 22) + PL('M150 72 L80 56', handle, 14) + PL('M150 76 L150 126', line(handle), 22) + PL('M150 76 L150 126', handle, 14) +
    `<circle cx="56" cy="52" r="31" fill="none" stroke="${line(handle)}" stroke-width="24"/><circle cx="56" cy="52" r="31" fill="none" stroke="${handle}" stroke-width="15"/>` +
    `<circle cx="150" cy="152" r="31" fill="none" stroke="${line(handle)}" stroke-width="24"/><circle cx="150" cy="152" r="31" fill="none" stroke="${handle}" stroke-width="15"/>` +
    C(150, 74, 8, COL.silver, { sw: 3 }) + HL('M40 28 Q58 20 74 30', 5, .5);
}
I.sewing_scissors = () => scissors(COL.rose, COL.silver);
I.thimble = () => P('M24 90 L28 34 Q30 10 50 10 Q70 10 72 34 L76 90 Z', COL.silver) + R(20, 80, 60, 14, 6, dark(COL.silver, .05)) +
  [[40, 30], [56, 30], [36, 46], [50, 46], [64, 46], [38, 62], [52, 62], [66, 62]].map(([x, y]) => C(x, y, 3.2, dark(COL.silver, .3), { flat: true, nostroke: true })).join('') + HL('M34 22 Q38 14 46 14', 4, .7);
I.tape_measure = () => R(92, 50, 8, 32, 2, COL.white, { sw: 2.5 }) + C(48, 50, 40, COL.yellow) + C(48, 50, 22, light(COL.yellow, .3), { flat: true, sw: 3 }) + C(48, 50, 7, COL.silver, { sw: 2.5 }) +
  R(80, 64, 18, 14, 3, COL.white, { sw: 2.5 }) + HL('M22 34 Q28 20 42 16', 5, .5);
I.yarn = () => C(96, 104, 80, COL.lilac) + [-50, -25, 0, 25, 50].map(k => PL(`M${36} ${104 + k} Q96 ${60 + k} 170 ${104 + k * .6}`, dark(COL.lilac, .15), 4)).join('') +
  PL('M50 70 Q96 150 150 170', dark(COL.lilac, .15), 4) + PL('M60 160 Q120 90 172 70', dark(COL.lilac, .15), 4) +
  PL('M150 14 L40 188', line(COL.wood), 10) + PL('M150 14 L40 188', COL.wood, 5) + PL('M186 24 L80 196', line(COL.wood), 10) + PL('M186 24 L80 196', COL.wood, 5) +
  C(150, 14, 7, COL.coral, { sw: 2 }) + C(186, 24, 7, COL.coral, { sw: 2 }) + HL('M40 74 Q50 50 76 38', 7, .45);
I.pin_cushion = () => [[30, 16, COL.yellow], [50, 8, COL.sky], [70, 16, COL.purple]].map(([x, y, c]) => L(50, 50, x, y + 6, COL.silver, 2.5) + C(x, y + 6, 6, c, { sw: 2 })).join('') +
  E(50, 62, 40, 30, COL.red) + [-20, 0, 20].map(d => PL(`M${50 + d * .6} 34 Q${50 + d} 62 ${50 + d * .6} 90`, dark(COL.red, .18), 2.5)).join('') +
  P('M38 34 L50 26 L62 34 L56 38 L50 34 L44 38 Z', COL.leaf, { sw: 2.5 }) + HL('M20 56 Q24 42 36 38', 5, .5);
I.needle = () => P('M22 46 L272 48 Q290 50 272 52 L22 56 Q14 51 22 46 Z', COL.silver) + E(40, 51, 10, 3.5, '#d6cfc4', { flat: true, nostroke: true }) +
  PL('M36 50 Q60 92 110 80 Q150 70 132 46 Q116 28 92 44', line(COL.coral), 7) + PL('M36 50 Q60 92 110 80 Q150 70 132 46 Q116 28 92 44', COL.coral, 4) + HL('M60 48 L250 49', 2.5, .8);
I.fabric_roll = () => R(30, 16, 358, 68, 18, COL.mint) + [[70, 34], [110, 60], [150, 32], [190, 58], [230, 34], [270, 60], [310, 32], [350, 58]].map(([x, y]) => C(x, y, 7, COL.white, { flat: true, nostroke: true, extra: 'fill-opacity=".85"' })).join('') +
  E(30, 50, 22, 34, light(COL.mint, .1)) + PL('M30 50 m-12 0 a12 18 0 1 0 24 0 a8 12 0 1 0 -16 0', dark(COL.mint, .25), 3) + HL('M60 24 L370 24', 5, .45);
I.zip = () => R(14, 128, 272, 46, 10, COL.coral) + Array.from({ length: 22 }, (_, i) => R(24 + i * 12, 144, 8, 14, 2, COL.silver, { sw: 1.5 })).join('') +
  R(26, 122, 54, 58, 12, COL.silver) + P('M40 124 L36 40 Q36 18 52 18 Q68 18 66 40 L62 124 Z', COL.silver) + E(51, 50, 8, 14, '#d6cfc4', { flat: true, nostroke: true }) + HL('M44 30 L44 110', 4, .6);
// ---------------- Toy chest ----------------
I.block = () => R(12, 12, 76, 76, 12, COL.mustard) + R(22, 22, 56, 56, 8, light(COL.mustard, .25), { sw: 3 }) + PL('M36 66 L50 32 L64 66 M41 54 L59 54', COL.coral, 7) + HL('M18 18 L80 18', 4, .5);
I.domino = () => R(10, 14, 180, 72, 16, COL.white) + L(100, 22, 100, 78, dark(COL.white, .3), 4) +
  [[40, 36], [70, 64], [55, 50], [130, 34], [170, 34], [130, 66], [170, 66], [150, 50]].map(([x, y]) => C(x, y, 7, COL.black, { flat: true, nostroke: true })).join('') + HL('M22 22 L88 22', 4, .7);
I.toy_car = () => P('M18 70 L18 52 Q20 40 40 38 L64 22 Q74 16 90 16 L128 16 Q146 16 156 34 L176 40 Q190 44 190 58 L190 70 Z', COL.coral) +
  P('M70 38 L84 24 L104 24 L104 38 Z', light(COL.sky, .3), { sw: 3 }) + P('M114 38 L114 24 L130 24 Q140 26 146 38 Z', light(COL.sky, .3), { sw: 3 }) +
  C(52, 74, 16, COL.black) + C(52, 74, 6, COL.silver, { flat: true, nostroke: true }) + C(152, 74, 16, COL.black) + C(152, 74, 6, COL.silver, { flat: true, nostroke: true }) + HL('M30 48 L60 44', 5, .5);
function duck(cx, cy, s, flip) {
  const t = flip ? `transform="translate(${2 * cx} 0) scale(-1 1)"` : '';
  return `<g ${t}>` + P(`M${cx - 44 * s} ${cy + 8 * s} Q${cx - 40 * s} ${cy + 46 * s} ${cx + 8 * s} ${cy + 46 * s} Q${cx + 50 * s} ${cy + 46 * s} ${cx + 52 * s} ${cy + 6 * s} Q${cx + 62 * s} ${cy - 16 * s} ${cx + 44 * s} ${cy - 12 * s} Q${cx + 20 * s} ${cy - 2 * s} ${cx - 6 * s} ${cy - 2 * s} Z`, COL.yellow) +
    C(cx - 22 * s, cy - 22 * s, 26 * s, COL.yellow) + P(`M${cx - 46 * s} ${cy - 22 * s} Q${cx - 66 * s} ${cy - 20 * s} ${cx - 60 * s} ${cy - 10 * s} Q${cx - 52 * s} ${cy - 6 * s} ${cx - 42 * s} ${cy - 12 * s} Z`, COL.orange, { sw: 3 * s }) +
    `<circle cx="${cx - 26 * s}" cy="${cy - 28 * s}" r="${4 * s}" fill="#3a2b25"/><circle cx="${cx - 24.8 * s}" cy="${cy - 29.4 * s}" r="${1.3 * s}" fill="#fff"/>` +
    `<ellipse cx="${cx - 12 * s}" cy="${cy - 16 * s}" rx="${5 * s}" ry="${3 * s}" fill="#ff8f8f" fill-opacity=".5"/>` + PL(`M${cx + 4 * s} ${cy + 14 * s} Q${cx + 20 * s} ${cy + 30 * s} ${cx + 36 * s} ${cy + 12 * s}`, dark(COL.yellow, .2), 3 * s) + `</g>`;
}
I.duck = () => duck(112, 105, 1.6, false);
I.duckling = () => duck(52, 58, .76, false);
I.train = () => R(14, 26, 150, 54, 12, COL.sky) + R(28, 36, 50, 26, 6, light(COL.sky, .4), { sw: 3 }) + R(92, 36, 50, 26, 6, light(COL.sky, .4), { sw: 3 }) + L(164, 64, 196, 64, COL.grey, 6) +
  R(196, 20, 128, 60, 12, COL.red) + R(296, 10, 30, 20, 4, COL.black) + R(330, 36, 58, 44, 10, COL.red) + P('M376 20 L392 20 L388 36 L380 36 Z', COL.black, { sw: 3 }) + R(214, 30, 40, 30, 6, light(COL.sky, .4), { sw: 3 }) +
  [44, 130, 226, 290, 360].map(x => C(x, 82, 12, COL.black) + C(x, 82, 4, COL.silver, { flat: true, nostroke: true })).join('') + HL('M30 32 L150 32', 4, .5);
I.rocket = () => P('M24 186 Q40 140 110 134 L110 186 Z', COL.coral) + P('M276 186 Q260 140 190 134 L190 186 Z', COL.coral) +
  P('M150 10 Q196 50 196 120 L196 186 L104 186 L104 120 Q104 50 150 10 Z', COL.white) + P('M150 10 Q176 30 186 54 L114 54 Q124 30 150 10 Z', COL.red, { sw: 3 }) +
  C(150, 100, 22, COL.sky, { sw: 4 }) + HD(143, 93, 6, .7) + HL('M120 70 L120 170', 6, .5);
I.teddy = () => C(42, 36, 22, COL.brown) + C(158, 36, 22, COL.brown) + C(42, 36, 11, COL.beige, { flat: true, nostroke: true }) + C(158, 36, 11, COL.beige, { flat: true, nostroke: true }) +
  R(116, 180, 70, 108, 30, COL.brown) + E(150, 262, 24, 18, COL.beige, { flat: true, sw: 3 }) +
  E(100, 150, 84, 64, COL.brown) + E(100, 160, 46, 36, COL.beige, { flat: true, nostroke: true }) +
  C(100, 76, 66, COL.brown) + E(100, 98, 28, 20, COL.beige, { flat: true, sw: 3 }) + E(100, 90, 9, 6, COL.black, { flat: true, nostroke: true }) + face(100, 72, 1.4, { noblush: false }) + HL('M56 50 Q64 24 92 16', 7, .35);
I.caterpillar = () => [[52, 152], [116, 156], [156, 110], [196, 56], [256, 52]].map(([x, y], i) => C(x, y, 40, i % 2 ? COL.leaf : COL.green)).join('') +
  [[52, 152], [116, 156], [156, 110], [196, 56]].map(([x, y]) => C(x, y + 36, 6, COL.brown, { flat: true, nostroke: true })).join('') +
  face(256, 54, 1.4) + PL('M244 18 L236 2', COL.brown, 4) + PL('M268 18 L276 2', COL.brown, 4) + C(236, 4, 4, COL.coral, { flat: true, nostroke: true }) + C(276, 4, 4, COL.coral, { flat: true, nostroke: true });
I.yoyo = () => C(50, 54, 38, COL.red) + C(50, 54, 22, light(COL.red, .3), { flat: true, sw: 3 }) + C(50, 54, 7, COL.white, { sw: 2.5 }) + PL('M50 54 Q70 30 62 8', COL.grey, 3) + HL('M24 40 Q30 24 44 20', 5, .5);
module.exports = I;
