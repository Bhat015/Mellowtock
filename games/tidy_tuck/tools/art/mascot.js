const { C, E, P, PL, HL, HD, light, dark, line, mix } = require('./kit');
const FUR = '#D8B48E', BELLY = '#F6E6CF', EAR = '#F2A8A8', INK = '#3a2b25', TAIL = '#C79E77';
function head(cx, cy, s = 1, mood = 'happy') {
  const k = (v) => v * s;
  let eyes;
  if (mood === 'sleep') eyes = PL(`M${cx - k(34)} ${cy + k(4)} q${k(12)} ${k(10)} ${k(24)} 0`, INK, k(6)) + PL(`M${cx + k(10)} ${cy + k(4)} q${k(12)} ${k(10)} ${k(24)} 0`, INK, k(6));
  else if (mood === 'joy') eyes = PL(`M${cx - k(34)} ${cy + k(8)} q${k(12)} ${k(-14)} ${k(24)} 0`, INK, k(6)) + PL(`M${cx + k(10)} ${cy + k(8)} q${k(12)} ${k(-14)} ${k(24)} 0`, INK, k(6));
  else eyes = `<ellipse cx="${cx - k(22)}" cy="${cy + k(2)}" rx="${k(11)}" ry="${k(13)}" fill="${INK}"/><ellipse cx="${cx + k(22)}" cy="${cy + k(2)}" rx="${k(11)}" ry="${k(13)}" fill="${INK}"/>` +
    `<circle cx="${cx - k(18)}" cy="${cy - k(4)}" r="${k(4.5)}" fill="#fff"/><circle cx="${cx + k(26)}" cy="${cy - k(4)}" r="${k(4.5)}" fill="#fff"/>`;
  return C(cx - k(58), cy - k(52), k(40), FUR) + C(cx - k(58), cy - k(52), k(24), EAR, { flat: true, nostroke: true }) +
    C(cx + k(58), cy - k(52), k(40), FUR) + C(cx + k(58), cy - k(52), k(24), EAR, { flat: true, nostroke: true }) +
    E(cx, cy + k(6), k(78), k(68), FUR) + E(cx, cy + k(30), k(46), k(34), BELLY, { flat: true, nostroke: true }) + eyes +
    E(cx, cy + k(26), k(8), k(6), '#E97C86', { flat: true, nostroke: true }) +
    PL(`M${cx - k(10)} ${cy + k(36)} q${k(10)} ${k(9)} ${k(20)} 0`, INK, k(4.5)) +
    `<ellipse cx="${cx - k(46)}" cy="${cy + k(30)}" rx="${k(13)}" ry="${k(8)}" fill="#ff8f8f" fill-opacity=".45"/><ellipse cx="${cx + k(46)}" cy="${cy + k(30)}" rx="${k(13)}" ry="${k(8)}" fill="#ff8f8f" fill-opacity=".45"/>` +
    PL(`M${cx - k(30)} ${cy + k(30)} l${k(-34)} ${k(-6)} M${cx - k(30)} ${cy + k(38)} l${k(-32)} ${k(6)} M${cx + k(30)} ${cy + k(30)} l${k(34)} ${k(-6)} M${cx + k(30)} ${cy + k(38)} l${k(32)} ${k(6)}`, dark(FUR, .35), k(2.5)) +
    HL(`M${cx - k(50)} ${cy - k(30)} q${k(14)} ${k(-24)} ${k(44)} ${k(-30)}`, k(8), .35);
}
const M = {};
// Peeking over the box edge: head + paws, flat bottom
M.tuck_peek = () => head(200, 210, 1.35) + E(130, 318, 34, 22, FUR) + E(270, 318, 34, 22, FUR) + PL('M118 312 l0 12 M132 310 l0 14 M146 312 l0 12 M258 312 l0 12 M272 310 l0 14 M286 312 l0 12', dark(FUR, .3), 3);
M.tuck_head = () => head(200, 210, 1.35);
M.tuck_paws = () => E(130, 318, 34, 22, FUR) + E(270, 318, 34, 22, FUR) + PL('M118 312 l0 12 M132 310 l0 14 M146 312 l0 12 M258 312 l0 12 M272 310 l0 14 M286 312 l0 12', dark(FUR, .3), 3);
// Curled up asleep with a Z
M.tuck_sleep = () => PL('M300 300 Q380 300 370 220 Q360 170 320 180', dark(TAIL, .2), 44) + PL('M300 300 Q380 300 370 220 Q360 170 320 180', TAIL, 34) +
  E(200, 290, 150, 88, FUR) + E(200, 312, 96, 52, BELLY, { flat: true, nostroke: true }) + head(170, 228, 1.0, 'sleep') +
  E(250, 330, 30, 18, FUR) + PL('M300 110 l30 0 l-30 34 l30 0', '#7F8FB3', 8) + PL('M346 64 l20 0 l-20 24 l20 0', '#7F8FB3', 6);
// Cheering with arms up
M.tuck_cheer = () => PL('M282 330 Q366 330 356 250 Q346 200 306 210', dark(TAIL, .2), 40) + PL('M282 330 Q366 330 356 250 Q346 200 306 210', TAIL, 30) +
  PL('M138 250 L82 172', dark(FUR, .25), 40) + PL('M138 250 L82 172', FUR, 30) + PL('M262 250 L318 172', dark(FUR, .25), 40) + PL('M262 250 L318 172', FUR, 30) +
  E(200, 300, 92, 82, FUR) + E(200, 316, 58, 56, BELLY, { flat: true, nostroke: true }) + head(200, 172, 1.05, 'joy') +
  E(160, 376, 30, 16, FUR) + E(240, 376, 30, 16, FUR) +
  [[60, 120, '#F0BE4E'], [340, 110, '#EE7E66'], [96, 70, '#78B4DE'], [306, 60, '#7FD0B4']].map(([x, y, c]) => P(`M${x} ${y - 14} L${x + 5} ${y - 4} L${x + 15} ${y} L${x + 5} ${y + 4} L${x} ${y + 14} L${x - 5} ${y + 4} L${x - 15} ${y} L${x - 5} ${y - 4} Z`, c, { sw: 3 })).join('');
// Pointing to the side (hints)
M.tuck_point = () => PL('M120 330 Q40 330 50 250 Q60 200 100 210', dark(TAIL, .2), 40) + PL('M120 330 Q40 330 50 250 Q60 200 100 210', TAIL, 30) +
  E(190, 300, 92, 82, FUR) + E(190, 316, 58, 56, BELLY, { flat: true, nostroke: true }) +
  PL('M250 270 L350 236', dark(FUR, .25), 38) + PL('M250 270 L350 236', FUR, 28) + C(360, 232, 20, FUR) +
  head(190, 172, 1.05, 'happy') + E(150, 376, 30, 16, FUR) + E(230, 376, 30, 16, FUR);
module.exports = M;
