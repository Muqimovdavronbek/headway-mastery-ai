const MEDIA_CACHE = 'headway-media-v2';

export function registerOfflineServiceWorker(): void {
  if (typeof window === 'undefined' || !('serviceWorker' in navigator)) return;
  window.addEventListener('load', () => {
    navigator.serviceWorker.register('./sw.js').catch(() => {
      // Silent fallback on unsupported contexts (e.g. file://)
    });
  });
}

export async function getOfflineCachedCount(): Promise<number> {
  if (typeof window === 'undefined' || !('caches' in window)) return 0;
  try {
    const cache = await caches.open(MEDIA_CACHE);
    const keys = await cache.keys();
    return keys.length;
  } catch {
    return 0;
  }
}

export async function precacheMediaUrls(
  urls: string[],
  onProgress?: (done: number, total: number, failed: number) => void,
  signal?: AbortSignal,
): Promise<{ done: number; failed: number }> {
  if (typeof window === 'undefined' || !('caches' in window)) {
    return { done: 0, failed: urls.length };
  }
  const cache = await caches.open(MEDIA_CACHE);
  let done = 0;
  let failed = 0;
  const total = urls.length;

  for (const rawUrl of urls) {
    if (signal?.aborted) break;
    const absUrl = new URL(rawUrl, window.location.href).href;
    const req = new Request(absUrl, { method: 'GET' });
    try {
      const existing = await cache.match(req);
      if (!existing) {
        const res = await fetch(req, { signal });
        if (res.ok && res.status === 200) {
          await cache.put(req, res);
        } else {
          failed++;
        }
      }
      done++;
    } catch {
      failed++;
      done++;
    }
    onProgress?.(done, total, failed);
  }
  return { done, failed };
}
