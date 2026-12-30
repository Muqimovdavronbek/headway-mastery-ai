import React, { useEffect, useRef, useState } from 'react';
import {
  Download,
  ExternalLink,
  FileText,
  Film,
  Headphones,
  Loader2,
  X,
} from 'lucide-react';
import { fetchAndCacheMedia } from '../services/pwaOfflineService';
import type { HeadwayMediaItem } from '../types';

interface InlineMediaPlayerProps {
  item: HeadwayMediaItem;
  onClose?: () => void;
}

export const InlineMediaPlayer: React.FC<InlineMediaPlayerProps> = ({
  item,
  onClose,
}) => {
  const mediaRef = useRef<HTMLVideoElement | HTMLAudioElement | null>(null);
  const [rate, setRate] = useState(1.0);
  const rawUrl = `./${item.relativePath}`;
  const [resolvedUrl, setResolvedUrl] = useState<string>(rawUrl);
  const [loadingChunks, setLoadingChunks] = useState<boolean>(false);

  const isPdf = item.kind === 'book_pdf' || item.kind === 'reading_pdf';
  const isVideo = item.kind === 'video';

  useEffect(() => {
    let cancelled = false;
    let createdBlobUrl: string | null = null;
    setResolvedUrl(rawUrl);

    // Check if direct file exists; if 404 (chunked large book/video), assemble & cache offline!
    const resolve = async () => {
      try {
        const head = await fetch(rawUrl, { method: 'HEAD' });
        if (head.ok) return;
        if (head.status === 404) {
          if (!cancelled) setLoadingChunks(true);
          const fullRes = await fetchAndCacheMedia(rawUrl);
          if (!cancelled && fullRes.ok) {
            const blob = await fullRes.blob();
            createdBlobUrl = URL.createObjectURL(blob);
            setResolvedUrl(createdBlobUrl);
          }
        }
      } catch {
        // Offline or SW will handle directly from cache
      } finally {
        if (!cancelled) setLoadingChunks(false);
      }
    };
    resolve();

    return () => {
      cancelled = true;
      if (createdBlobUrl) URL.revokeObjectURL(createdBlobUrl);
    };
  }, [rawUrl]);

  const changeRate = (next: number) => {
    setRate(next);
    if (mediaRef.current) {
      mediaRef.current.playbackRate = next;
    }
  };

  return (
    <div className="overflow-hidden rounded-2xl border border-emerald-500/40 bg-slate-950 text-white shadow-xl">
      {/* Header */}
      <div className="flex flex-wrap items-center justify-between gap-2 border-b border-slate-800 px-4 py-2.5">
        <div className="flex min-w-0 items-center gap-2.5">
          {isPdf ? (
            <FileText className="h-4 w-4 shrink-0 text-emerald-400" />
          ) : isVideo ? (
            <Film className="h-4 w-4 shrink-0 text-violet-400" />
          ) : (
            <Headphones className="h-4 w-4 shrink-0 text-sky-400" />
          )}
          <div className="min-w-0">
            <p className="truncate text-xs font-extrabold sm:text-sm">
              {item.titleUz}
            </p>
            <p className="truncate text-[11px] text-slate-400">
              {item.subtitleUz} • {item.sizeLabel}
            </p>
          </div>
        </div>

        <div className="flex items-center gap-1.5">
          <a
            href={resolvedUrl}
            target="_blank"
            rel="noreferrer"
            className="inline-flex items-center gap-1 rounded-lg bg-slate-800 px-2.5 py-1 text-[11px] font-bold text-slate-200 hover:bg-slate-700"
          >
            <ExternalLink className="h-3.5 w-3.5" />
            Oyna
          </a>
          <a
            href={resolvedUrl}
            download={item.relativePath.split('/').pop()}
            className="inline-flex items-center gap-1 rounded-lg bg-emerald-500/20 px-2.5 py-1 text-[11px] font-bold text-emerald-300 hover:bg-emerald-500/30"
          >
            <Download className="h-3.5 w-3.5" />
            Yuklash
          </a>
          {onClose && (
            <button
              type="button"
              onClick={onClose}
              aria-label="Yopish"
              className="flex h-7 w-7 items-center justify-center rounded-lg bg-slate-800 text-slate-300 hover:bg-slate-700"
            >
              <X className="h-4 w-4" />
            </button>
          )}
        </div>
      </div>

      {/* Media Body */}
      {loadingChunks ? (
        <div className="flex flex-col items-center justify-center gap-2 py-16 text-xs text-slate-300">
          <Loader2 className="h-7 w-7 animate-spin text-emerald-400" />
          <p className="font-bold">Fayl yuklanib oflayn keshga saqlanmoqda...</p>
          <p className="text-[11px] text-slate-400">
            Keyingi safar internetsiz bir zumda ochiladi ⚡
          </p>
        </div>
      ) : isVideo ? (
        <div className="p-3">
          <video
            key={resolvedUrl}
            ref={(el) => {
              mediaRef.current = el;
            }}
            src={resolvedUrl}
            controls
            playsInline
            autoPlay
            className="max-h-[60vh] w-full rounded-xl bg-black"
          />
          <div className="mt-2.5 flex flex-wrap items-center justify-center gap-1.5">
            {[0.75, 1.0, 1.25, 1.5].map((r) => (
              <button
                key={r}
                type="button"
                onClick={() => changeRate(r)}
                className={`rounded-lg px-2.5 py-1 text-[11px] font-extrabold transition ${
                  rate === r
                    ? 'bg-emerald-500 text-slate-950'
                    : 'bg-slate-800 text-slate-300 hover:bg-slate-700'
                }`}
              >
                {r}x
              </button>
            ))}
          </div>
        </div>
      ) : isPdf ? (
        <div className="h-[68vh] w-full bg-slate-900">
          <iframe
            key={resolvedUrl}
            src={resolvedUrl}
            title={item.titleUz}
            className="h-full w-full"
          />
        </div>
      ) : (
        <div className="p-4">
          <audio
            key={resolvedUrl}
            ref={(el) => {
              mediaRef.current = el;
            }}
            src={resolvedUrl}
            controls
            autoPlay
            className="w-full"
          />
          <div className="mt-3 flex flex-wrap items-center justify-center gap-1.5">
            {[0.75, 1.0, 1.25, 1.5].map((r) => (
              <button
                key={r}
                type="button"
                onClick={() => changeRate(r)}
                className={`rounded-lg px-2.5 py-1 text-[11px] font-extrabold transition ${
                  rate === r
                    ? 'bg-emerald-500 text-slate-950'
                    : 'bg-slate-800 text-slate-300 hover:bg-slate-700'
                }`}
              >
                {r}x
              </button>
            ))}
          </div>
        </div>
      )}
    </div>
  );
};
