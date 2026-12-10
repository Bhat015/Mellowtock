const { R, C, E, P, L, PL, HL, HD, face, COL, light, dark, line, mix } = require('./kit');
const I = {};
// ---------------- Kitchen drawer ----------------
I.spoon = () => R(14, 38, 170, 24, 12, COL.silver) + P('M176 40 Q194 36 200 50 Q194 64 176 60 Z', COL.silver, { nostroke: true }) + E(240, 50, 54, 40, COL.silver) + E(244, 50, 38, 26, light(COL.silver, .4), { flat: true, extra: 'fill-opacity=".7"', nostroke: true }) + HL('M28 44 L168 44', 5) + HL('M218 28 Q236 20 254 24', 6);
I.fork = () => R(12, 38, 156, 24, 12, COL.steel) + [0, 1, 2, 3].map(i => R(196, 17 + i * 17.5, 92, 12, 6, COL.silver, { sw: 3.5 })).join('') + R(160, 14, 52, 72, 18, COL.silver) + HL('M26 44 L156 44', 5) + HL('M172 26 L172 72', 5, .45);
I.knife = () => P('M140 28 L318 28 Q392 32 390 54 Q388 72 352 72 L140 72 Z', COL.silver) + HL('M160 37 L322 37', 5) + R(12, 26, 144, 48, 20, COL.coral) + C(50, 50, 6, COL.cream, { flat: true }) + C(116, 50, 6, COL.cream, { flat: true }) + HL('M28 36 L134 36', 5, .5);
I.whisk = () => [-1, -.5, 0, .5, 1].map(k => PL(`M140 50 C178 ${50 - 44 * k - 10}, 294 ${50 - 46 * k}, 288 50 C294 ${50 + 46 * k}, 178 ${50 + 44 * k + 10}, 140 50`, line(COL.silver), 5.5)).join('') + [-1, -.5, 0, .5, 1].map(k => PL(`M140 50 C178 ${50 - 44 * k - 10}, 294 ${50 - 46 * k}, 288 50 C294 ${50 + 46 * k}, 178 ${50 + 44 * k + 10}, 140 50`, light(COL.silver, .25), 2.6)).join('') + R(10, 34, 124, 32, 16, COL.mint) + R(122, 36, 24, 28, 8, COL.silver) + HL('M26 42 L114 42', 5);
I.rolling_pin = () => R(8, 40, 66, 20, 10, COL.woodDark) + R(326, 40, 66, 20, 10, COL.woodDark) +
  R(60, 20, 280, 60, 26, light(COL.wood, .15)) + PL('M100 36 Q150 32 200 38', dark(COL.wood, .05), 3) + PL('M140 62 Q210 58 290 64', dark(COL.wood, .05), 3) + HL('M84 30 L318 30', 6, .5);
I.spatula = () => R(40, 136, 252, 28, 14, COL.wood) + HL('M70 142 L276 142', 4) +
  P('M18 16 Q50 6 82 16 L86 118 Q50 132 14 118 Z', COL.coral) +
  [32, 50, 68].map(x => R(x - 4, 34, 8, 64, 4, dark(COL.coral, .25), { flat: true, nostroke: true })).join('') +
  R(38, 112, 24, 40, 8, COL.coral) + HL('M24 24 Q50 16 76 24', 4);
I.ladle = () => PL('M92 146 L214 146 Q252 146 252 108 L252 46', line(COL.silver), 20) + PL('M92 146 L214 146 Q252 146 252 108 L252 46', COL.silver, 12) +
  C(252, 34, 14, COL.silver) + C(252, 34, 6, '#d6cfc4', { flat: true, nostroke: true }) +
  C(56, 146, 42, COL.silver) + E(56, 140, 28, 20, light(COL.silver, .4), { flat: true, nostroke: true, extra: 'fill-opacity=".8"' }) + HL('M108 141 L210 141', 3.5);
I.cookie = () => C(50, 52, 42, '#DDAA6B') + [[28, 34, 6.5], [66, 30, 5.5], [72, 62, 6.5], [30, 70, 5.5], [50, 82, 4.5]].map(([x, y, r]) => C(x, y, r, COL.choc, { flat: true, sw: 2 })).join('') + face(50, 54, 1.15) + HL('M22 40 Q28 22 46 16', 6, .4);
I.peeler = () => R(8, 32, 118, 36, 18, COL.green) + R(114, 16, 78, 68, 22, COL.silver, { extra: 'fill-opacity=".35"' }) + L(132, 50, 176, 50, line(COL.silver), 7) + L(132, 50, 176, 50, '#f4f7f9', 3) + HL('M22 40 L108 40', 5);
I.oven_mitt = () => R(14, 168, 74, 118, 14, COL.white) + [190, 214, 238, 262].map(y => L(22, y, 80, y, COL.rose, 7)).join('') +
  P('M22 182 L22 60 Q22 14 72 14 Q120 14 120 60 L120 92 Q130 70 156 74 Q188 80 182 116 L170 150 Q150 186 110 186 Z', COL.rose) +
  PL('M40 40 L100 100 M40 100 L100 40 M70 30 L70 170 M30 70 L110 70 M40 140 L100 140', dark(COL.rose, .08), 2.5) + HL('M34 52 Q40 26 66 24', 5) +
  C(64, 186, 7, COL.white, { flat: true, sw: 3 });
I.cutting_board = () => R(10, 16, 280, 168, 26, COL.wood) + C(262, 100, 13, dark(COL.wood, .18), { flat: true }) +
  PL('M40 60 Q120 50 220 64', dark(COL.wood, .06), 3) + PL('M40 110 Q140 100 230 116', dark(COL.wood, .06), 3) + PL('M50 150 Q120 142 200 152', dark(COL.wood, .06), 3) + HL('M34 30 L230 30', 6, .45);
I.egg = () => E(50, 54, 34, 42, COL.cream) + face(50, 58, 1.05, { sleepy: true }) + HL('M28 34 Q34 18 48 14', 6, .6);
// ---------------- Pencil case ----------------
I.pencil = () => P('M304 26 L374 50 L304 74 Z', '#F3D9B0') + P('M350 41 L392 50 L350 59 Z', COL.black, { sw: 3 }) + R(60, 26, 250, 48, 4, COL.yellow) + R(60, 42, 250, 16, 0, light(COL.yellow, .25), { flat: true, nostroke: true }) + L(60, 42, 310, 42, dark(COL.yellow, .15), 2.5) + L(60, 58, 310, 58, dark(COL.yellow, .15), 2.5) + R(36, 25, 30, 50, 4, COL.silver) + [44, 52, 60].map(x => L(x, 27, x, 73, line(COL.silver), 2.4)).join('') + R(10, 27, 32, 46, 14, COL.pink) + HL('M18 33 Q26 31 34 33', 5);
I.crayon = () => P('M218 26 L286 50 L218 74 Z', COL.coral) + R(18, 24, 208, 52, 12, COL.coral) + R(58, 24, 132, 52, 0, light(COL.coral, .35), { flat: true, nostroke: true }) + PL('M58 34 l11 -7 l11 7 l11 -7 l11 7 l11 -7 l11 7 l11 -7 l11 7 l11 -7 l11 7 l11 -7 l11 7', dark(COL.coral, .1), 3) + PL('M58 66 l11 7 l11 -7 l11 7 l11 -7 l11 7 l11 -7 l11 7 l11 -7 l11 7 l11 -7 l11 7 l11 -7', dark(COL.coral, .1), 3) + R(18, 24, 208, 52, 12, COL.coral, { outline: true }) + HL('M30 34 L52 34', 5);
I.eraser = () => R(10, 20, 94, 60, 16, COL.pink) + R(94, 20, 96, 60, 16, COL.sky) + R(94, 20, 22, 60, 0, COL.sky, { flat: true, nostroke: true }) + face(56, 50, 1.15) + HL('M24 30 L80 30', 5);
I.sharpener = () => R(12, 18, 76, 64, 14, COL.sky) + C(38, 50, 15, dark(COL.sky, .55), { flat: true, sw: 3 }) + R(62, 24, 18, 52, 5, COL.silver, { sw: 3 }) + HL('M22 28 L72 28', 5);
I.ruler = () => R(8, 24, 484, 52, 8, COL.mustard) + Array.from({ length: 49 }, (_, i) => L(20 + i * 9.6, 24, 20 + i * 9.6, 24 + (i % 5 === 0 ? 20 : 11), dark(COL.mustard, .45), 2.2)).join('') +
  [0, 1, 2, 3, 4].map(i => C(68 + i * 96, 56, 3, dark(COL.mustard, .4), { flat: true, nostroke: true })).join('') + HL('M18 68 L480 68', 3.5, .4);
I.set_square = () => P('M14 14 L14 286 L286 286 Z', COL.mint, { extra: 'fill-opacity=".85"' }) + P('M52 120 L52 248 L180 248 Z', '#e8efe9', { flat: true }) +
  Array.from({ length: 12 }, (_, i) => L(14, 40 + i * 21, 26 + (i % 2) * 8, 40 + i * 21, dark(COL.mint, .45), 2)).join('') +
  Array.from({ length: 12 }, (_, i) => L(40 + i * 21, 286, 40 + i * 21, 274 - (i % 2) * 8, dark(COL.mint, .45), 2)).join('') + HL('M28 40 L28 200', 4.5, .5);
I.sticky_notes = () => `<g transform="rotate(-7 100 100)">${R(22, 26, 156, 156, 8, COL.pink)}</g><g transform="rotate(4 100 100)">${R(24, 22, 152, 152, 8, COL.mint)}</g>` +
  P('M28 18 L172 18 L176 150 Q170 176 140 180 L28 180 Z', COL.yellow) + P('M176 150 Q160 160 140 180 Q146 156 176 150 Z', dark(COL.yellow, .12), { sw: 3 }) +
  [60, 88, 116].map(y => L(48, y, 150, y, dark(COL.yellow, .22), 3)).join('') + HL('M38 28 L120 28', 4.5);
I.glue_stick = () => R(12, 22, 198, 56, 20, COL.lilac) + R(52, 32, 116, 36, 8, COL.white, { sw: 3 }) + L(66, 44, 152, 44, COL.lilac, 4) + L(66, 56, 132, 56, COL.lilac, 4) + R(198, 18, 90, 64, 20, COL.white) + [220, 238, 256, 274].map(x => L(x, 26, x, 74, dark(COL.white, .15), 3)).join('') + HL('M26 30 L48 30', 5);
I.marker = () => R(14, 26, 198, 48, 20, COL.white) + R(68, 26, 62, 48, 0, COL.teal, { flat: true, nostroke: true }) + R(14, 26, 198, 48, 20, COL.white, { outline: true }) + R(194, 20, 94, 60, 22, COL.teal) + R(220, 10, 62, 12, 6, dark(COL.teal, .05), { sw: 3 }) + HL('M28 34 L60 34', 5) + HL('M208 30 L270 30', 5, .45);
I.scissors = () => P('M146 54 L288 36 Q294 44 286 48 L156 70 Z', COL.silver) + P('M150 74 L286 64 Q292 72 284 76 L146 84 Z', light(COL.silver, .1)) +
  PL('M150 70 L80 56', line(COL.sky), 18) + PL('M150 70 L80 56', COL.sky, 11) + PL('M150 74 L150 126', line(COL.sky), 18) + PL('M150 74 L150 126', COL.sky, 11) +
  `<circle cx="56" cy="52" r="30" fill="none" stroke="${line(COL.sky)}" stroke-width="20"/><circle cx="56" cy="52" r="30" fill="none" stroke="${COL.sky}" stroke-width="12"/>` +
  `<circle cx="150" cy="152" r="30" fill="none" stroke="${line(COL.sky)}" stroke-width="20"/><circle cx="150" cy="152" r="30" fill="none" stroke="${COL.sky}" stroke-width="12"/>` +
  C(150, 72, 7, COL.silver, { sw: 3 }) + HL('M44 28 Q60 24 72 32', 4, .5);
I.notebook = () => R(26, 14, 262, 172, 16, COL.lilac) + R(26, 14, 40, 172, 0, dark(COL.lilac, .12), { flat: true, nostroke: true, extra: 'fill-opacity=".5"' }) +
  R(26, 14, 262, 172, 16, COL.lilac, { outline: true }) +
  Array.from({ length: 7 }, (_, i) => `<ellipse cx="26" cy="${30 + i * 23}" rx="14" ry="6" fill="none" stroke="${COL.silver}" stroke-width="5"/>`).join('') +
  R(110, 56, 130, 52, 8, COL.white, { sw: 3 }) + L(126, 74, 222, 74, COL.lilac, 3.5) + L(126, 90, 196, 90, COL.lilac, 3.5) + L(256, 14, 256, 186, COL.coral, 7) + HL('M78 26 L240 26', 5, .4);
I.paper_clip = () => PL('M24 72 L166 72 Q190 72 190 50 Q190 28 166 28 L44 28 Q28 28 28 42 Q28 56 44 56 L148 56', line(COL.silver), 13) + PL('M24 72 L166 72 Q190 72 190 50 Q190 28 166 28 L44 28 Q28 28 28 42 Q28 56 44 56 L148 56', light(COL.silver, .3), 7);
module.exports = I;
