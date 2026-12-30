// Headway Mastery AI — Offline-First Service Worker (PWA)
// Caches the entire App Shell, PDFs, Audio CDs, and Videos (with HTTP 206 Range support)
// so learners in remote areas with zero internet can study 100% offline.

const SHELL_CACHE = 'headway-shell-v2';
const MEDIA_CACHE = 'headway-media-v2';

const CORE_SHELL_URLS = [
  './',
  './index.html',
  './manifest.webmanifest',
  './app_logo.png',
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(SHELL_CACHE).then((cache) => cache.addAll(CORE_SHELL_URLS)),
  );
  self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(
        keys
          .filter((k) => k !== SHELL_CACHE && k !== MEDIA_CACHE)
          .map((k) => caches.delete(k)),
      ),
    ),
  );
  self.clients.claim();
});

async function serveRangeFromCache(request, cachedResponse) {
  const rangeHeader = request.headers.get('range');
  if (!rangeHeader) return cachedResponse;

  const buf = await cachedResponse.arrayBuffer();
  const total = buf.byteLength;
  const match = /bytes=(\d+)-(\d*)/.exec(rangeHeader);
  if (!match) return cachedResponse;

  const start = Number(match[1]);
  const end = match[2] ? Math.min(Number(match[2]), total - 1) : total - 1;
  const slice = buf.slice(start, end + 1);

  return new Response(slice, {
    status: 206,
    statusText: 'Partial Content',
    headers: {
      'Content-Type':
        cachedResponse.headers.get('Content-Type') || 'application/octet-stream',
      'Content-Range': `bytes ${start}-${end}/${total}`,
      'Content-Length': String(slice.byteLength),
      'Accept-Ranges': 'bytes',
    },
  });
}

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET') return;

  const url = new URL(req.url);
  if (url.origin !== self.location.origin) return;

  // Navigation requests: network first, fallback to cached index.html offline
  if (req.mode === 'navigate') {
    event.respondWith(
      fetch(req)
        .then((res) => {
          if (res.ok) {
            const copy = res.clone();
            caches.open(SHELL_CACHE).then((c) => c.put('./index.html', copy));
          }
          return res;
        })
        .catch(() => caches.match('./index.html')),
    );
    return;
  }

  const isMedia =
    url.pathname.includes('/headway_media/') ||
    url.pathname.includes('/audio/');
  const cacheName = isMedia ? MEDIA_CACHE : SHELL_CACHE;

  event.respondWith(
    caches.open(cacheName).then(async (cache) => {
      // Match without Range header so cached full files answer partial Range requests offline
      const cacheKey = new Request(url.href, { method: 'GET' });
      const cached = await cache.match(cacheKey);
      if (cached) {
        return serveRangeFromCache(req, cached);
      }

      try {
        const netRes = await fetch(req);
        // Only cache full 200 responses (not partial 206 responses)
        if (netRes.status === 200) {
          cache.put(cacheKey, netRes.clone()).catch(() => {});
        }
        return netRes;
      } catch (err) {
        if (req.destination === 'document') {
          const fallback = await caches.match('./index.html');
          if (fallback) return fallback;
        }
        throw err;
      }
    }),
  );
});
