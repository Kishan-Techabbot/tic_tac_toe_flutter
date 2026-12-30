// Dev-only: redraws the design template's artwork as Dart constants in lib/art/. Nothing here ships with the app.
// Usage: node tool/generate_art.mjs ["../../design/Tic Tac Toe"]
import { readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import vm from 'node:vm';

const src = resolve(process.argv[2] || '../../design/Tic Tac Toe');
const read = (p) => readFileSync(join(src, 'js', p + '.js'), 'utf8');
const box = { window: { TTT: { Screens: {} } }, Math, console }; box.TTT = box.window.TTT; vm.createContext(box);
for (const f of ['config/game-config', 'config/theme-config', 'art/icons', 'art/pieces', 'art/avatars', 'art/scenes', 'art/win-shows', 'ui/components', 'ui/screens/collection-screens']) vm.runInContext(read(f), box);
const T = box.TTT, WORLDS = ['jungle', 'desert', 'beach', 'emoji', 'santa', 'devil'];

/* ---------- markup -> tree ---------- */
function parse(markup) {
  const root = { tag: '#', a: {}, kids: [] }; let at = root;
  for (const m of markup.matchAll(/<(\/?)(\w+)((?:\s+[\w:-]+(?:="[^"]*")?)*)\s*(\/?)>/g)) {
    if (m[1]) { at = at.up; continue; }
    const a = {}; for (const x of m[3].matchAll(/([\w:-]+)(?:="([^"]*)")?/g)) a[x[1]] = x[2] ?? '';
    for (const d of (a.style || '').split(';')) { const i = d.indexOf(':'); if (i > 0) a[d.slice(0, i).trim()] = d.slice(i + 1).trim(); }
    const el = { tag: m[2], a, kids: [], up: at, cls: (a.class || '').split(/\s+/) };
    at.kids.push(el); if (!m[4]) at = el;
  }
  return root;
}
/** Outermost drawings, in document order. */
const drawings = (html) => { const out = []; const walk = (e) => e.kids.forEach((k) => (k.tag === 'svg' ? out.push(k) : walk(k))); walk(parse(html)); return out; };

/* ---------- values ---------- */
const num = (v) => { const s = String(+(+v).toFixed(3)); return s === '-0' ? '0' : s; };
const nums = (s) => (s.match(/[-+]?(?:\d+\.?\d*|\.\d+)(?:e[-+]?\d+)?/g) || []).map(Number);
const colour = (c) => { let h = c.slice(1); if (h.length < 5) h = [...h].map((x) => x + x).join(''); return `0x${h.length === 8 ? h.slice(6) : 'ff'}${h.slice(0, 6)}`; };
const mul = (m, n) => [m[0] * n[0] + m[2] * n[1], m[1] * n[0] + m[3] * n[1], m[0] * n[2] + m[2] * n[3], m[1] * n[2] + m[3] * n[3], m[0] * n[4] + m[2] * n[5] + m[4], m[1] * n[4] + m[3] * n[5] + m[5]];
function matrix(t) {
  let m = [1, 0, 0, 1, 0, 0];
  for (const [, op, args] of t.matchAll(/(\w+)\(([^)]*)\)/g)) {
    const v = nums(args), a = (v[0] * Math.PI) / 180;
    if (op === 'translate') m = mul(m, [1, 0, 0, 1, v[0], v[1] || 0]);
    else if (op === 'scale') m = mul(m, [v[0], 0, 0, v[1] ?? v[0], 0, 0]);
    else if (op === 'matrix') m = mul(m, v);
    else if (op === 'rotate') { const [c, s, x, y] = [Math.cos(a), Math.sin(a), v[1] || 0, v[2] || 0]; m = mul(m, [c, s, -s, c, x - c * x + s * y, y - s * x - c * y]); }
    else throw new Error(op);
  }
  return m;
}
const oval = (cx, cy, rx, ry) => `M${num(cx + rx)} ${num(cy)}A${num(rx)} ${num(ry)} 0 1 1 ${num(cx - rx)} ${num(cy)}A${num(rx)} ${num(ry)} 0 1 1 ${num(cx + rx)} ${num(cy)}Z`;
function outline({ tag, a }) {
  const n = (k) => +(a[k] || 0);
  if (tag === 'path') return a.d.replace(/\s+/g, ' ').replace(/(\.\d*?[1-9])0+(?=\D|$)/g, '$1');
  if (tag === 'circle') return oval(n('cx'), n('cy'), n('r'), n('r'));
  if (tag === 'ellipse') return oval(n('cx'), n('cy'), n('rx'), n('ry'));
  if (tag === 'rect') {
    const [x, y, w, h] = ['x', 'y', 'width', 'height'].map(n), r = Math.min(n('rx'), w / 2, h / 2);
    if (!r) return `M${x} ${y}H${x + w}V${y + h}H${x}Z`;
    const c = (px, py) => `A${r} ${r} 0 0 1 ${num(px)} ${num(py)}`;
    return `M${num(x + r)} ${y}H${num(x + w - r)}${c(x + w, y + r)}V${num(y + h - r)}${c(x + w - r, y + h)}H${num(x + r)}${c(x, y + h - r)}V${num(y + r)}${c(x + r, y)}Z`;
  }
  throw new Error(tag);
}

/* ---------- inks ---------- */
const camel = (id) => id.replace(/-(\w)/g, (_, c) => c.toUpperCase()), inks = [];
(function walk(e) {
  e.kids.forEach(walk);
  if (!/Gradient$/.test(e.tag)) return;
  const user = e.a.gradientUnits === 'userSpaceOnUse', g = (k, d) => num(e.a[k] ?? d);
  const stops = `[${e.kids.map((s) => colour(s.a['stop-color'])).join(', ')}], [${e.kids.map((s) => num(s.a.offset || 0)).join(', ')}]`;
  inks.push(`const ${camel(e.a.id)} = ${e.tag[0] === 'l' ? `Ink.linear(${g('x1', 0)}, ${g('y1', 0)}, ${g('x2', 1)}, ${g('y2', 0)}, ${stops}` : `Ink.radial(${g('cx', .5)}, ${g('cy', .5)}, ${g('r', .5)}, ${stops}`}${user ? '' : ', relative: true'});`);
})(parse(T.Pieces.defs));
const ink = (v) => (v === 'none' ? null : v.startsWith('url(') ? camel(v.slice(5, -1)) : `Ink(${colour(v)})`);

/* ---------- tree -> Dart ---------- */
const PARTS = { 'i-f': 'iconBody', 'i-l': 'iconLine', 'i-d': 'iconCut', 'i-hole': 'iconHole', 'stroke-2': 'late', pop: 'pop', 'strike-line': 'strike', blink: 'blink', boat: 'boat' };
const PLAIN = { fill: '#000', stroke: 'none', 'stroke-width': '1', 'stroke-linecap': 'butt', 'stroke-linejoin': 'miter' }, KEYS = Object.keys(PLAIN);
function part({ cls, a }) {
  if (cls.includes('draw')) return 'data-static' in a ? 'pattern' : 'draw';
  if (cls.includes('logo-ring')) return `ring${nums(a.style)[0]}`;
  if (cls.includes('bulb')) return cls.includes('k1') ? 'bulbB' : 'bulbA';
  return PARTS[cls.find((c) => PARTS[c])];
}
function node(el, from) {
  if (el.a['fill-opacity'] || el.a['stroke-opacity']) throw new Error('unsupported opacity');
  const own = { ...from }; if (el.tag === 'svg' && el.cls.includes('piece')) Object.assign(own, { fill: 'none', 'stroke-linecap': 'round', 'stroke-linejoin': 'round' });
  KEYS.forEach((k) => { if (el.a[k]) own[k] = el.a[k]; });
  const opt = []; const p = part(el); if (p) opt.push(`part: Part.${p}`);
  let m = el.a.transform ? matrix(el.a.transform) : null;
  if (el.tag === 'svg') { const v = nums(el.a.viewBox), k = +el.a.width / v[2]; m = [k, 0, 0, k, +el.a.x, +el.a.y]; }
  if (m) opt.push(`matrix: [${m.map(num).join(', ')}]`);
  if (el.a.opacity && +el.a.opacity !== 1) opt.push(`opacity: ${num(el.a.opacity)}`);
  if (el.kids.length || el.tag === 'g' || el.tag === 'svg') {
    const kids = el.kids.map((k) => node(k, own)).filter(Boolean);
    if (!opt.length) return kids.join(',\n');
    return kids.length ? `Group([\n${kids.join(',\n')},\n], ${opt.join(', ')})` : '';
  }
  const icon = p && p.startsWith('icon'), f = icon ? null : ink(own.fill), s = icon ? null : ink(own.stroke);
  if (!icon && !f && !s) return '';
  if (f) opt.push(`fill: ${f}`);
  if (s) {
    opt.push(`stroke: ${s}`, `width: ${num(own['stroke-width'])}`);
    if (own['stroke-linecap'] === 'round') opt.push('roundCap: true'); if (own['stroke-linejoin'] === 'round') opt.push('roundJoin: true');
    if (el.a['stroke-dasharray']) opt.push(`dash: [${nums(el.a['stroke-dasharray']).map(num).join(', ')}]`);
    if (el.a['stroke-dashoffset']) opt.push(`dashOffset: ${num(el.a['stroke-dashoffset'])}`);
    if (el.a.pathLength) opt.push('unit: true'); if (el.a['vector-effect']) opt.push('hairline: true');
  }
  return `Shape('${outline(el)}'${opt.length ? ', ' + opt.join(', ') : ''})`;
}
function art(svg) {
  const v = nums(svg.a.viewBox), par = svg.a.preserveAspectRatio || 'xMidYMid meet', opt = [];
  if (v[0] || v[1]) opt.push(`x: ${v[0]}, y: ${v[1]}`);
  if (par === 'none') opt.push('fit: ArtFit.stretch');
  else { if (par.endsWith('slice')) opt.push('fit: ArtFit.cover'); const at = (s) => (par.includes(s + 'Min') ? 0 : par.includes(s + 'Max') ? 1 : .5); if (at('x') !== .5) opt.push(`alignX: ${at('x')}`); if (at('Y') !== .5) opt.push(`alignY: ${at('Y')}`); }
  const base = { ...PLAIN }; if (svg.cls.includes('piece')) Object.assign(base, { fill: 'none', 'stroke-linecap': 'round', 'stroke-linejoin': 'round' });
  return `Art(${v[2]}, ${v[3]}, [\n${svg.kids.map((k) => node(k, base)).filter(Boolean).join(',\n')},\n]${opt.length ? ', ' + opt.join(', ') : ''})`;
}
const one = (markup) => art(drawings(markup)[0]), head = (extra = '') => `// Artwork constants drawn by tool/generate_art.mjs. Do not edit by hand.\nimport '../${extra}vector.dart';\n`;

writeFileSync('lib/art/worlds/inks.dart', `${head()}\n${inks.join('\n')}\n`);
const names = [...read('art/icons').matchAll(/^    (\w+): (?:f|l)\(/gm)].map((m) => m[1]);
writeFileSync('lib/art/worlds/icons.dart', `${head()}\nenum Glyph { ${names.join(', ')} }\n\nconst glyphArt = <Glyph, Art>{\n${names.map((n) => `Glyph.${n}: ${one(T.icon(n))},`).join('\n')}\n};\n`);
const minis = drawings(T.Screens.themes({ themes: { all: () => WORLDS.map((id) => T.ThemeConfig[id]) }, theme: { id: '' } }).render()).filter((s) => s.cls.includes('mini-board'));
WORLDS.forEach((w, k) => {
  const list = (html) => `[\n${drawings(html).map(art).join(',\n')},\n]`;
  writeFileSync(`lib/art/worlds/${w}_art.dart`, `${head()}import 'inks.dart';\nimport 'world_art.dart';\n\nconst ${w}Art = WorldArt(\nx: ${one(T.Pieces.piece(w, 'X'))},\no: ${one(T.Pieces.piece(w, 'O'))},\nlogo: ${one(T.Pieces.logoIcon(w))},\nstrike: [${drawings(T.Pieces.strike(w, [0, 1, 2]))[0].kids.map((l) => `(${num(l.a['stroke-width'])}, ${colour(l.a.stroke)}, ${num(l.a.opacity)})`).join(', ')}],\nmini: ${art(minis[k])},\nfaces: {\n${['a1', 'a2', 'a3', 'a4', 'easy', 'medium', 'hard'].map((a) => `'${a}': ${one(T.Avatars.svg(w, a))},`).join('\n')}\n},\ndeco: ${list(T.Scenes.boardDeco(w))},\nscene: ${list(T.Scenes.html(w))},\nshow: ${list(T.WinShows.html(w))},\n);\n`);
});
const sprite = (w, k) => { const all = [...readFileSync(join(src, 'css/themes', w + '.css'), 'utf8').matchAll(/url\("data:image\/svg\+xml,([^"]+)"\)/g)].map((m) => decodeURIComponent(m[1]).replaceAll("'", '"')).filter((m) => !m.includes('<filter')); return one(all[k]); };
const SPRITES = { leafSprout: ['jungle', 0], cactusFlower: ['desert', 0], sandRipples: ['desert', 1], starfish: ['beach', 0], waterRipples: ['beach', 1], popcornBox: ['emoji', 0] };
writeFileSync('lib/art/worlds/sprites.dart', `${head()}\n${Object.entries(SPRITES).map(([n, [w, k]]) => `const ${n} = ${sprite(w, k)};`).join('\n\n')}\n`);
console.log('drew', names.length, 'icons and', WORLDS.length, 'worlds');
