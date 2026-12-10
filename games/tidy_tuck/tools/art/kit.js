// Tidy Tuck art kit: soft "clay sticker" objects. 1 grid square = 100 units.
let gid = 0;
const clamp = (v) => Math.max(0, Math.min(255, Math.round(v)));
function hex2rgb(h) { h = h.replace('#', ''); return [0, 2, 4].map(i => parseInt(h.substr(i, 2), 16)); }
function rgb2hex(r) { return '#' + r.map(v => clamp(v).toString(16).padStart(2, '0')).join(''); }
function mix(a, b, t) { const A = hex2rgb(a), B = hex2rgb(b); return rgb2hex(A.map((v, i) => v + (B[i] - v) * t)); }
const light = (c, t = .22) => mix(c, '#ffffff', t);
const dark = (c, t = .18) => mix(c, '#2a2320', t);
const line = (c) => mix(c, '#3a2b25', .55);
const SW = 4.5;
function g(c, t1 = .18, t2 = .12, dir = 'v') {
  const id = 'g' + (gid++);
  const [x2, y2] = dir === 'v' ? [0, 1] : [1, 0];
  return { id, def: `<linearGradient id="${id}" x1="0" y1="0" x2="${x2}" y2="${y2}"><stop offset="0" stop-color="${light(c, t1)}"/><stop offset="1" stop-color="${dark(c, t2)}"/></linearGradient>` };
}
function rg(c) {
  const id = 'g' + (gid++);
  return { id, def: `<radialGradient id="${id}" cx=".38" cy=".32" r=".75"><stop offset="0" stop-color="${light(c, .35)}"/><stop offset=".6" stop-color="${c}"/><stop offset="1" stop-color="${dark(c, .14)}"/></radialGradient>` };
}
const S = (c, w = SW) => `stroke="${line(c)}" stroke-width="${w}" stroke-linejoin="round" stroke-linecap="round"`;
function R(x, y, w, h, r, c, o = {}) { if (o.outline) return `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="none" ${S(c, o.sw)}/>`; const G = o.flat ? null : (o.radial ? rg(c) : g(c, .18, .12, o.dir)); return (G ? `<defs>${G.def}</defs>` : '') + `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${G ? `url(#${G.id})` : c}" ${o.nostroke ? '' : S(c, o.sw)} ${o.extra || ''}/>`; }
function C(cx, cy, r, c, o = {}) { const G = o.flat ? null : rg(c); return (G ? `<defs>${G.def}</defs>` : '') + `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${G ? `url(#${G.id})` : c}" ${o.nostroke ? '' : S(c, o.sw)} ${o.extra || ''}/>`; }
function E(cx, cy, rx, ry, c, o = {}) { const G = o.flat ? null : (o.lin ? g(c) : rg(c)); return (G ? `<defs>${G.def}</defs>` : '') + `<ellipse cx="${cx}" cy="${cy}" rx="${rx}" ry="${ry}" fill="${G ? `url(#${G.id})` : c}" ${o.nostroke ? '' : S(c, o.sw)} ${o.extra || ''}/>`; }
function P(d, c, o = {}) { const G = o.flat ? null : (o.radial ? rg(c) : g(c, .18, .12, o.dir)); return (G ? `<defs>${G.def}</defs>` : '') + `<path d="${d}" fill="${G ? `url(#${G.id})` : c}" ${o.nostroke ? '' : S(c, o.sw)} ${o.extra || ''}/>`; }
function L(x1, y1, x2, y2, c, w = 6, o = {}) { return `<line x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}" stroke="${c}" stroke-width="${w}" stroke-linecap="round" ${o.extra || ''}/>`; }
function PL(d, c, w = 6, o = {}) { return `<path d="${d}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" ${o.extra || ''}/>`; }
// glossy highlight stroke
const HL = (d, w = 7, op = .55) => `<path d="${d}" fill="none" stroke="#fff" stroke-opacity="${op}" stroke-width="${w}" stroke-linecap="round"/>`;
const HD = (cx, cy, r, op = .6) => `<circle cx="${cx}" cy="${cy}" r="${r}" fill="#fff" fill-opacity="${op}"/>`;
// a tiny kawaii face
function face(cx, cy, s = 1, o = {}) {
  const ink = o.ink || '#3a2b25';
  const ex = 9 * s, ey = 0;
  const eyes = o.sleepy
    ? PL(`M${cx - ex - 4 * s} ${cy} q${4 * s} ${4 * s} ${8 * s} 0`, ink, 2.6 * s) + PL(`M${cx + ex - 4 * s} ${cy} q${4 * s} ${4 * s} ${8 * s} 0`, ink, 2.6 * s)
    : `<circle cx="${cx - ex}" cy="${cy + ey}" r="${3.4 * s}" fill="${ink}"/><circle cx="${cx + ex}" cy="${cy + ey}" r="${3.4 * s}" fill="${ink}"/>` +
      `<circle cx="${cx - ex + 1.2 * s}" cy="${cy - 1.2 * s}" r="${1.1 * s}" fill="#fff"/><circle cx="${cx + ex + 1.2 * s}" cy="${cy - 1.2 * s}" r="${1.1 * s}" fill="#fff"/>`;
  const mouth = PL(`M${cx - 4 * s} ${cy + 6 * s} q${4 * s} ${4.5 * s} ${8 * s} 0`, ink, 2.4 * s);
  const blush = o.noblush ? '' : `<ellipse cx="${cx - ex - 6 * s}" cy="${cy + 5 * s}" rx="${4.5 * s}" ry="${2.8 * s}" fill="#ff8f8f" fill-opacity=".45"/><ellipse cx="${cx + ex + 6 * s}" cy="${cy + 5 * s}" rx="${4.5 * s}" ry="${2.8 * s}" fill="#ff8f8f" fill-opacity=".45"/>`;
  return eyes + mouth + blush;
}
const COL = {
  silver: '#C9D2DA', steel: '#A9B5C0', wood: '#D9A86C', woodDark: '#B07A45', cream: '#F4E7CF',
  coral: '#EE7E66', red: '#E35D55', rose: '#F2A0A6', pink: '#F6B8C4', mustard: '#F0BE4E', yellow: '#F6D55C',
  sky: '#78B4DE', blue: '#5E92D0', navy: '#3E5C8C', lilac: '#A894D6', purple: '#8E6CC7', mint: '#7FD0B4',
  green: '#7BBF6A', leaf: '#5FAE59', teal: '#4EAAA6', orange: '#F29A4A', brown: '#9C6B4E', choc: '#7A4B36',
  white: '#FBF8F2', black: '#3A3636', grey: '#9AA0A6', gold: '#E8B84E', denim: '#5B83B8', beige: '#E8D2AE',
};
module.exports = { R, C, E, P, L, PL, HL, HD, face, COL, light, dark, line, mix, SW };
