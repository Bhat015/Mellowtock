import { createReadStream } from 'node:fs';
import { readFile, stat } from 'node:fs/promises';
import http from 'node:http';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const defaultRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../dist');
const types = {
  '.html': 'text/html; charset=utf-8', '.css': 'text/css; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8', '.mjs': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8', '.xml': 'application/xml; charset=utf-8',
  '.txt': 'text/plain; charset=utf-8', '.md': 'text/plain; charset=utf-8',
  '.svg': 'image/svg+xml', '.png': 'image/png', '.webp': 'image/webp',
  '.gif': 'image/gif', '.ico': 'image/x-icon', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg',
  '.ttf': 'font/ttf', '.woff': 'font/woff', '.woff2': 'font/woff2', '.mp4': 'video/mp4',
};

export async function resolveFile(root, pathname) {
  let decoded;
  try { decoded = decodeURIComponent(pathname); } catch { return null; }
  if (!decoded.startsWith('/') || /[\0\\]/.test(decoded)) return null;
  const base = path.resolve(root, `.${decoded}`);
  if (base !== root && !base.startsWith(`${root}${path.sep}`)) return null;
  const candidates = decoded === '/' ? [path.join(root, 'index.html')]
    : [base, `${base}.html`, path.join(base, 'index.html')];
  for (const candidate of candidates) {
    try {
      const info = await stat(candidate);
      if (info.isFile()) return { file: candidate, size: info.size };
    } catch (error) {
      if (!['ENOENT', 'ENOTDIR'].includes(error.code)) throw error;
    }
  }
  return null;
}

export function createPreviewServer({ root = defaultRoot } = {}) {
  root = path.resolve(root);
  return http.createServer(async (request, response) => {
    response.setHeader('X-Content-Type-Options', 'nosniff');
    response.setHeader('Cache-Control', 'no-cache');
    const reply = (status, text, type = 'text/plain; charset=utf-8') => {
      const body = Buffer.from(text);
      response.writeHead(status, { 'Content-Type': type, 'Content-Length': body.length });
      response.end(request.method === 'HEAD' ? undefined : body);
    };
    try {
      if (!['GET', 'HEAD'].includes(request.method)) {
        response.setHeader('Allow', 'GET, HEAD');
        return reply(405, 'Method not allowed');
      }
      let pathname;
      try { pathname = new URL(request.url, 'http://127.0.0.1').pathname; }
      catch { return reply(400, 'Invalid request URL'); }
      const found = await resolveFile(root, pathname);
      if (!found) {
        let body = 'Page not found';
        try { body = await readFile(path.join(root, '404.html'), 'utf8'); } catch { /* Plain fallback. */ }
        return reply(404, body, body.startsWith('<!doctype') ? types['.html'] : types['.txt']);
      }
      const { file, size } = found;
      const type = types[path.extname(file).toLowerCase()] || 'application/octet-stream';
      response.setHeader('Content-Type', type);
      response.setHeader('Accept-Ranges', 'bytes');
      let start = 0;
      let end = size - 1;
      let status = path.basename(file) === '404.html' ? 404 : 200;
      if (request.headers.range) {
        const match = /^bytes=(\d*)-(\d*)$/.exec(request.headers.range);
        let valid = Boolean(match && (match[1] || match[2]) && size > 0);
        if (valid) {
          if (!match[1]) {
            const suffix = Number(match[2]);
            valid = Number.isSafeInteger(suffix) && suffix > 0;
            start = Math.max(0, size - suffix);
          } else {
            start = Number(match[1]);
            end = match[2] ? Math.min(Number(match[2]), size - 1) : size - 1;
          }
          valid &&= Number.isSafeInteger(start) && Number.isSafeInteger(end) && start <= end && start < size;
        }
        if (!valid) {
          response.setHeader('Content-Range', `bytes */${size}`);
          return reply(416, 'Requested range not satisfiable');
        }
        status = 206;
        response.setHeader('Content-Range', `bytes ${start}-${end}/${size}`);
      }
      response.writeHead(status, { 'Content-Length': Math.max(0, end - start + 1) });
      if (request.method === 'HEAD' || size === 0) return response.end();
      const stream = createReadStream(file, { start, end });
      stream.on('error', () => response.destroy());
      response.on('close', () => stream.destroy());
      stream.pipe(response);
    } catch (error) {
      console.error(error.message);
      if (!response.headersSent) reply(500, 'Preview server error');
      else response.destroy();
    }
  });
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const port = Number(process.env.PORT || 4173);
  if (!Number.isInteger(port) || port < 1 || port > 65535) throw new Error('PORT must be between 1 and 65535.');
  await stat(path.join(defaultRoot, 'index.html')).catch(() => {
    throw new Error('No built site found. Run npm run build first.');
  });
  const server = createPreviewServer();
  server.on('error', error => { console.error(error.message); process.exitCode = 1; });
  server.listen(port, '127.0.0.1', () => console.log(`Preview: http://127.0.0.1:${port}`));
  for (const signal of ['SIGINT', 'SIGTERM']) process.on(signal, () => server.close());
}
