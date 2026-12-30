const MEDIA_CACHE = 'headway-media-v3';

export function registerOfflineServiceWorker(): void {
  if (typeof window === 'undefined' || !('serviceWorker' in navigator)) return;
  window.addEventListener('load', () => {
    navigator.serviceWorker.register('./sw.js').catch(() => {
      // Silent fallback on unsupported contexts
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

/**
 * Fetches a media URL, transparently reassembling `.chunks.json` + `.p00..pNN`
 * parts if the asset was chunked for fast delivery, and stores it in Cache Storage
 * so subsequent plays work 100% offline.
 */
export async function fetchAndCacheMedia(
  rawUrl: string,
  signal?: AbortSignal,
): Promise<Response> {
  const absUrl = new URL(rawUrl, window.location.href).href;
  const cacheKey = new Request(absUrl, { method: 'GET' });
  const cache =
    typeof window !== 'undefined' && 'caches' in window
      ? await caches.open(MEDIA_CACHE)
      : null;

  if (cache) {
    const cached = await cache.match(cacheKey);
    if (cached) return cached;
  }

  const direct = await fetch(absUrl, { signal });
  if (direct.ok && direct.status === 200) {
    if (cache) await cache.put(cacheKey, direct.clone()).catch(() => {});
    return direct;
  }

  if (direct.status === 404) {
    const mRes = await fetch(`${absUrl}.chunks.json`, { signal });
    if (mRes.ok) {
      const meta = (await mRes.json()) as {
        parts?: string[];
        contentType?: string;
      };
      const parts = meta.parts ?? [];
      if (parts.length > 0) {
        const bufs: Uint8Array[] = [];
        let total = 0;
        for (const p of parts) {
          const pUrl = new URL(p, absUrl).href;
          const pRes = await fetch(pUrl, { signal });
          if (!pRes.ok) throw new Error(`Chunk ${p} failed: ${pRes.status}`);
          const ab = await pRes.arrayBuffer();
          bufs.push(new Uint8Array(ab));
          total += ab.byteLength;
        }
        const combined = new Uint8Array(total);
        let offset = 0;
        for (const b of bufs) {
          combined.set(b, offset);
          offset += b.byteLength;
        }
        const contentType =
          meta.contentType ||
          (absUrl.endsWith('.pdf')
            ? 'application/pdf'
            : absUrl.endsWith('.mp4')
              ? 'video/mp4'
              : 'application/octet-stream');
        const fullRes = new Response(combined, {
          status: 200,
          headers: {
            'Content-Type': contentType,
            'Content-Length': String(total),
            'Accept-Ranges': 'bytes',
          },
        });
        if (cache) await cache.put(cacheKey, fullRes.clone()).catch(() => {});
        return fullRes;
      }
    }
  }
  return direct;
}

export async function precacheMediaUrls(
  urls: string[],
  onProgress?: (done: number, total: number, failed: number) => void,
  signal?: AbortSignal,
): Promise<{ done: number; failed: number }> {
  if (typeof window === 'undefined' || !('caches' in window)) {
    return { done: 0, failed: urls.length };
  }
  let done = 0;
  let failed = 0;
  const total = urls.length;

  for (const rawUrl of urls) {
    if (signal?.aborted) break;
    try {
      const res = await fetchAndCacheMedia(rawUrl, signal);
      if (!res.ok) failed++;
    } catch {
      failed++;
    }
    done++;
    onProgress?.(done, total, failed);
  }
  return { done, failed };
}
