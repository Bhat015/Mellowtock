import assert from 'node:assert/strict';
import { readFile, readdir } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { site } from '../src/site.mjs';
import { createPreviewServer, resolveFile } from './serve.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../dist');
const requiredPages = ['index.html', 'games/pocket-mayhem.html', 'games/tidy-tuck.html', 'support.html', 'privacy.html', 'terms.html', '404.html'];
const failures = [];
const check = (condition, message) => { if (!condition) failures.push(message); };
const decode = text => text.replace(/&amp;/g, '&').replace(/&quot;/g, '"').replace(/&#39;/g, "'").replace(/&lt;/g, '<').replace(/&gt;/g, '>');
const attributes = tag => Object.fromEntries([...tag.matchAll(/([\w:-]+)\s*=\s*(["'])(.*?)\2/gs)].map(match => [match[1].toLowerCase(), decode(match[3])]));
const cleanPath = file => file === 'index.html' ? '/' : `/${file.replace(/\.html$/, '')}`;

async function walk(directory) {
  const result = [];
  for (const entry of await readdir(directory, { withFileTypes: true })) {
    const target = path.join(directory, entry.name);
    if (entry.isDirectory()) result.push(...await walk(target));
    else if (entry.isFile()) result.push(target);
  }
  return result;
}

let files;
try { files = await walk(root); }
catch { throw new Error('No built site found. Run npm run build before npm run check.'); }
const html = new Map();
const identifiers = new Map();
for (const file of files.filter(file => file.endsWith('.html'))) {
  const relative = path.relative(root, file).split(path.sep).join('/');
  const text = await readFile(file, 'utf8');
  html.set(file, text);
  const ids = [...text.matchAll(/\bid\s*=\s*(["'])(.*?)\1/g)].map(match => decode(match[2]));
  identifiers.set(file, new Set(ids));
  check(ids.length === new Set(ids).size, `${relative}: duplicate HTML IDs`);
  check(!/\{\{[^}]+\}\}/.test(text), `${relative}: unresolved placeholder`);
  const head = text.match(/<head\b[^>]*>([\s\S]*?)<\/head>/i)?.[1] ?? '';
  check(head.length > 0, `${relative}: missing head`);
  const metas = [...head.matchAll(/<meta\b[^>]*>/gi)].map(match => attributes(match[0]));
  const verification = metas.filter(meta => meta.name === 'google-site-verification');
  check(verification.length === 1 && verification[0].content === site.verification, `${relative}: verification must match site.verification exactly once in head`);
  const canonical = [...head.matchAll(/<link\b[^>]*>/gi)].map(match => attributes(match[0])).filter(link => link.rel === 'canonical');
  check(canonical.length === 1 && canonical[0].href === new URL(cleanPath(relative), site.origin).href, `${relative}: incorrect clean canonical URL`);
  check(metas.some(meta => meta.name === 'description' && meta.content?.length > 20), `${relative}: missing description`);
  check((text.match(/<h1\b/gi) ?? []).length === 1, `${relative}: expected one h1`);
  check(text.includes(`mailto:${site.email}`), `${relative}: configured support email missing`);
  if (relative === '404.html') check(metas.some(meta => meta.name === 'robots' && meta.content.includes('noindex')), '404.html must be noindex');
}
for (const file of requiredPages) check(html.has(path.join(root, file)), `Required page missing: ${file}`);

let internalReferences = 0;
async function checkReference(reference, fromFile, basePath) {
  if (!reference || reference.startsWith('data:')) return;
  if (reference.startsWith('mailto:')) {
    check(decodeURIComponent(reference.slice(7).split('?')[0]) === site.email, `${path.relative(root, fromFile)}: unexpected contact email ${reference}`);
    return;
  }
  let url;
  try { url = new URL(reference, new URL(basePath, site.origin)); }
  catch { failures.push(`${path.relative(root, fromFile)}: invalid URL ${reference}`); return; }
  if (url.origin !== new URL(site.origin).origin) {
    check(['http:', 'https:'].includes(url.protocol), `${path.relative(root, fromFile)}: unexpected URL scheme ${reference}`);
    return;
  }
  internalReferences++;
  const target = await resolveFile(root, url.pathname);
  if (!target) { failures.push(`${path.relative(root, fromFile)}: missing internal target ${reference}`); return; }
  if (url.hash && identifiers.has(target.file)) {
    let id;
    try { id = decodeURIComponent(url.hash.slice(1)); } catch { id = url.hash.slice(1); }
    check(identifiers.get(target.file).has(id), `${path.relative(root, fromFile)}: missing anchor ${reference}`);
  }
}

for (const [file, text] of html) {
  const relative = path.relative(root, file).split(path.sep).join('/');
  for (const match of text.matchAll(/<[a-z][^>]*>/gi)) {
    const attrs = attributes(match[0]);
    for (const name of ['href', 'src', 'poster']) if (attrs[name]) await checkReference(attrs[name], file, cleanPath(relative));
    if (attrs.srcset) for (const source of attrs.srcset.split(',')) await checkReference(source.trim().split(/\s+/)[0], file, cleanPath(relative));
  }
}
for (const file of files.filter(file => file.endsWith('.css'))) {
  const text = await readFile(file, 'utf8');
  check(!/\{\{[^}]+\}\}/.test(text), `${path.relative(root, file)}: unresolved placeholder`);
  for (const match of text.matchAll(/url\(\s*(["']?)([^)'"\s]+)\1\s*\)/g)) {
    await checkReference(match[2], file, `/${path.relative(root, file).split(path.sep).join('/')}`);
  }
}

const sitemap = await readFile(path.join(root, 'sitemap.xml'), 'utf8').catch(() => '');
const locations = [...sitemap.matchAll(/<loc>(.*?)<\/loc>/g)].map(match => decode(match[1]));
const expectedLocations = requiredPages.filter(file => file !== '404.html').map(file => new URL(cleanPath(file), site.origin).href);
check(locations.length === expectedLocations.length && expectedLocations.every(url => locations.includes(url)), 'Sitemap must contain exactly the five public canonical URLs');
const robots = await readFile(path.join(root, 'robots.txt'), 'utf8').catch(() => '');
check(robots.includes(`Sitemap: ${new URL('/sitemap.xml', site.origin).href}`), 'robots.txt sitemap URL missing');

if (failures.length) {
  console.error(failures.map(message => `- ${message}`).join('\n'));
  process.exitCode = 1;
} else {
  // Exercise the real preview server on an ephemeral loopback port.
  const server = createPreviewServer({ root });
  await new Promise((resolve, reject) => { server.once('error', reject); server.listen(0, '127.0.0.1', resolve); });
  const origin = `http://127.0.0.1:${server.address().port}`;
  const request = (url, options = {}) => fetch(`${origin}${url}`, { ...options, signal: AbortSignal.timeout(5000) });
  try {
    for (const file of requiredPages) {
      const response = await request(cleanPath(file));
      assert.equal(response.status, file === '404.html' ? 404 : 200, file);
      assert.match(response.headers.get('content-type'), /^text\/html/);
      assert.match(await response.text(), /google-site-verification/);
    }
    for (const url of ['/privacy/', '/games/pocket-mayhem.html']) {
      const response = await request(url);
      assert.equal(response.status, 200, url);
      await response.arrayBuffer();
    }
    const missing = await request('/a-page-that-does-not-exist');
    assert.equal(missing.status, 404);
    assert.match(await missing.text(), /A little detour/);
    const head = await request('/assets/gameplay.mp4', { method: 'HEAD' });
    assert.equal(head.status, 200);
    assert.equal(head.headers.get('content-type'), 'video/mp4');
    assert.equal((await head.arrayBuffer()).byteLength, 0);
    const range = await request('/assets/gameplay.mp4', { headers: { Range: 'bytes=0-99' } });
    assert.equal(range.status, 206);
    assert.match(range.headers.get('content-range'), /^bytes 0-99\/\d+$/);
    assert.equal((await range.arrayBuffer()).byteLength, 100);
    const invalidRange = await request('/assets/gameplay.mp4', { headers: { Range: 'bytes=999999999-' } });
    assert.equal(invalidRange.status, 416);
    await invalidRange.arrayBuffer();
    const tidyHead = await request('/assets/tidy-tuck-gameplay.mp4', { method: 'HEAD' });
    assert.equal(tidyHead.status, 200);
    assert.equal(tidyHead.headers.get('content-type'), 'video/mp4');
    await tidyHead.arrayBuffer();
    const font = await request('/assets/fonts/Fredoka.ttf', { method: 'HEAD' });
    assert.equal(font.headers.get('content-type'), 'font/ttf');
    console.log(`Checked ${html.size} pages, ${internalReferences} internal references, verification/contact metadata, sitemap, and real HTTP clean routes/404/HEAD/video ranges.`);
  } finally {
    server.closeAllConnections();
    await new Promise(resolve => server.close(resolve));
  }
}
