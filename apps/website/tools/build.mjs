import { cp, mkdir, readFile, rm, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { site } from '../src/site.mjs';
import { effectiveDate, privacySections, termsSections } from '../src/legal.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const dist = path.join(root, 'dist');
const escape = value => String(value).replace(/[&<>"']/g, char => ({
  '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
})[char]);

function legalPage(title, introduction, sections) {
  const ids = new Set();
  for (const section of sections) {
    if (!/^[a-z][a-z0-9-]*$/.test(section.id) || ids.has(section.id)) {
      throw new Error(`Invalid or repeated legal section ID: ${section.id}`);
    }
    ids.add(section.id);
  }
  // Paragraph markup is trusted, locally authored source (including links).
  return `<section class="legal-hero container">
  <p class="eyebrow">MellowtockGames</p><h1>${escape(title)}</h1>
  <p>${escape(introduction)}</p><p class="policy-date">Effective date: ${escape(effectiveDate)}</p>
</section>
<div class="legal-layout container">
  <aside class="legal-toc"><nav aria-label="On this page"><h2>On this page</h2>
    ${sections.map(section => `<a href="#${section.id}">${escape(section.title)}</a>`).join('\n    ')}
  </nav></aside>
  <article class="legal-content">
    ${sections.map(section => `<section id="${section.id}"><h2>${escape(section.title)}</h2>
      ${section.paragraphs.map(paragraph => `<p>${paragraph}</p>`).join('\n      ')}
    </section>`).join('\n    ')}
  </article>
</div>`;
}

const pages = [
  { file: 'index.html', url: '/', source: 'home.html', bodyClass: 'home-page',
    title: 'MellowtockGames — Little games. Lovely moments.',
    description: 'An independent game publisher making curious puzzles and playful little worlds. Meet Pocket Mayhem, a biscuit-delivery physics puzzle game, and Tidy Tuck, a cosy packing puzzle.' },
  { file: 'games/pocket-mayhem.html', url: '/games/pocket-mayhem', source: 'game.html', bodyClass: 'game-page',
    title: 'Pocket Mayhem — MellowtockGames',
    description: 'Move a ramp, aim a fan, tilt a spring, and deliver a biscuit. Explore Pocket Mayhem, a physics puzzle game with 144 campaign puzzles and 30 daily puzzles. Its first public release will be ad-free with no in-app purchases.' },
  { file: 'games/tidy-tuck.html', url: '/games/tidy-tuck', source: 'tidy-tuck.html', bodyClass: 'game-page',
    title: 'Tidy Tuck — MellowtockGames',
    description: 'Drag everyday things into little boxes, tap to turn them, and tuck everything into its perfect place. Tidy Tuck is a cosy packing puzzle with 160 boxes in 8 rooms and a new box every day. Its first public release will be ad-free.' },
  { file: 'support.html', url: '/support', source: 'support.html', bodyClass: 'support-page',
    title: 'Support & contact — MellowtockGames',
    description: 'Get in touch with MellowtockGames for Pocket Mayhem and Tidy Tuck support, feedback, and privacy questions.' },
  { file: 'privacy.html', url: '/privacy', bodyClass: 'legal-page',
    title: 'Privacy policy — MellowtockGames',
    description: 'How MellowtockGames handles website visits, support email, game data and Google Play purchase checks in Pocket Mayhem billing tests.',
    content: legalPage('Privacy policy', 'How we handle information when you visit our website, use our games, contact support or test a Pocket Mayhem purchase.', privacySections) },
  { file: 'terms.html', url: '/terms', bodyClass: 'legal-page',
    title: 'Terms & conditions — MellowtockGames',
    description: 'Terms for the MellowtockGames website, Pocket Mayhem and Tidy Tuck, including development previews and Android purchase tests.',
    content: legalPage('Terms & conditions', 'The terms for visiting our website and using Pocket Mayhem and Tidy Tuck, including their development previews.', termsSections) },
  { file: '404.html', url: '/404', source: 'not-found.html', bodyClass: 'not-found-page',
    title: 'Page not found — MellowtockGames',
    description: 'This page is not here. Find your way back to MellowtockGames.', noindex: true },
];

const template = await readFile(path.join(root, 'src/layout.html'), 'utf8');
const origin = new URL(site.origin);
if (origin.protocol !== 'https:' || origin.pathname !== '/' || origin.search || origin.hash) {
  throw new Error('site.origin must be an HTTPS origin without a path, query, or fragment.');
}
if (!site.verification || !site.email) throw new Error('Site verification and contact email are required.');

await rm(dist, { recursive: true, force: true });
await mkdir(dist, { recursive: true });
await cp(path.join(root, 'public'), dist, { recursive: true });
for (const page of pages) {
  const values = {
    title: escape(page.title), description: escape(page.description),
    bodyClass: escape(page.bodyClass), verification: escape(site.verification),
    canonical: escape(new URL(page.url, origin).href),
    content: page.content ?? await readFile(path.join(root, 'src', page.source), 'utf8'),
  };
  let html = template.replace(/\{\{([a-zA-Z]+)\}\}/g, (_, key) => {
    if (!(key in values)) throw new Error(`Unknown layout placeholder: ${key}`);
    return values[key];
  });
  if (/\{\{[^}]+\}\}/.test(html)) throw new Error(`Unresolved placeholder in ${page.file}`);
  if (page.noindex) html = html.replace('</head>', '  <meta name="robots" content="noindex, follow">\n</head>');
  const target = path.join(dist, page.file);
  await mkdir(path.dirname(target), { recursive: true });
  await writeFile(target, html);
}

const sitemap = `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
${pages.filter(page => !page.noindex).map(page => `  <url><loc>${escape(new URL(page.url, origin).href)}</loc></url>`).join('\n')}
</urlset>\n`;
await writeFile(path.join(dist, 'sitemap.xml'), sitemap);
await writeFile(path.join(dist, 'robots.txt'), `User-agent: *\nAllow: /\n\nSitemap: ${new URL('/sitemap.xml', origin).href}\n`);
console.log(`Built ${pages.length} pages and public assets in ${path.relative(root, dist)}/`);
