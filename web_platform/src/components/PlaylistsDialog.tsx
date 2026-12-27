import React, { useState } from 'react';
import { ExternalLink, Headphones, Play, Sparkles } from 'lucide-react';
import { getBookMeta } from '../data/curriculum';
import {
  PLAYLISTS,
  getPlaylistEmbedUrl,
  getPlaylistUrl,
} from '../data/playlists';
import type { ResourcePlaylist } from '../types';
import { NativeDialog } from './NativeDialog';

interface PlaylistsDialogProps {
  open: boolean;
  onClose: () => void;
}

export const PlaylistsDialog: React.FC<PlaylistsDialogProps> = ({
  open,
  onClose,
}) => {
  const [filterBook, setFilterBook] = useState<number>(-1); // -1 = all, 0 = bonus, 1..6 = book
  const [previewItem, setPreviewItem] = useState<ResourcePlaylist | null>(null);

  const filtered = PLAYLISTS.filter((p) => {
    if (filterBook === -1) return true;
    return p.book === filterBook;
  });

  return (
    <NativeDialog
      open={open}
      onClose={() => {
        setPreviewItem(null);
        onClose();
      }}
      title="Kitoblar va Playlistlar (Kutubxona)"
      subtitle="Headway 1–6 Student's Book, Workbook, Audio, Speaking va 4000 So'z to'plamlari"
      maxWidthClass="w-[min(95vw,56rem)]"
    >
      {/* Inline Video Preview */}
      {previewItem && (
        <div className="mb-5 overflow-hidden rounded-2xl border border-emerald-500/35 bg-slate-950">
          <div className="flex items-center justify-between gap-3 border-b border-slate-800 px-4 py-2.5 text-white">
            <div className="min-w-0">
              <p className="truncate text-sm font-bold">{previewItem.titleUz}</p>
              <p className="truncate text-xs text-slate-400">
                {previewItem.categoryUz}
              </p>
            </div>
            <div className="flex items-center gap-2">
              <a
                href={getPlaylistUrl(previewItem)}
                target="_blank"
                rel="noreferrer"
                className="inline-flex items-center gap-1 rounded-lg bg-emerald-500/20 px-2.5 py-1 text-xs font-bold text-emerald-300 transition hover:bg-emerald-500/30"
              >
                YouTube <ExternalLink className="h-3.5 w-3.5" />
              </a>
              <button
                type="button"
                onClick={() => setPreviewItem(null)}
                className="rounded-lg bg-slate-800 px-2.5 py-1 text-xs font-semibold text-slate-300 hover:bg-slate-700"
              >
                Yopish
              </button>
            </div>
          </div>
          <div className="aspect-video w-full">
            <iframe
              src={getPlaylistEmbedUrl(previewItem)}
              title={previewItem.titleUz}
              className="h-full w-full"
              allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
              allowFullScreen
            />
          </div>
        </div>
      )}

      {/* Filter Pills */}
      <div className="mb-4 flex flex-wrap gap-2">
        {[
          { value: -1, label: `Barchasi (${PLAYLISTS.length})` },
          { value: 1, label: '1-kitob' },
          { value: 2, label: '2-kitob' },
          { value: 3, label: '3-kitob' },
          { value: 4, label: '4-kitob' },
          { value: 5, label: '5-kitob' },
          { value: 6, label: '6-kitob' },
          { value: 0, label: 'Bonus (Speaking/Vocab)' },
        ].map((chip) => {
          const active = filterBook === chip.value;
          return (
            <button
              key={chip.value}
              type="button"
              onClick={() => setFilterBook(chip.value)}
              className={`rounded-xl px-3 py-1.5 text-xs font-bold transition ${
                active
                  ? 'bg-emerald-500 text-slate-950 shadow-sm'
                  : 'border border-slate-200 bg-slate-100 text-slate-700 hover:bg-slate-200 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300 dark:hover:bg-slate-700'
              }`}
            >
              {chip.label}
            </button>
          );
        })}
      </div>

      {/* Playlists Grid */}
      <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
        {filtered.map((item) => {
          const meta = item.book > 0 ? getBookMeta(item.book) : null;
          return (
            <div
              key={item.id}
              className="flex flex-col justify-between gap-3 rounded-2xl border border-slate-200 bg-slate-50 p-4 transition hover:border-emerald-500/50 dark:border-slate-800 dark:bg-slate-800/60"
            >
              <div>
                <div className="flex items-center justify-between gap-2">
                  <span
                    className={`inline-flex items-center gap-1 rounded-lg border px-2 py-0.5 text-[11px] font-bold ${
                      meta
                        ? meta.badgeClass
                        : 'border-amber-500/30 bg-amber-500/15 text-amber-500 dark:text-amber-300'
                    }`}
                  >
                    {meta ? (
                      <Headphones className="h-3 w-3" />
                    ) : (
                      <Sparkles className="h-3 w-3" />
                    )}
                    {item.categoryUz}
                  </span>
                  <span className="text-[11px] font-semibold text-slate-400">
                    {item.book > 0 ? `${item.book}-kitob` : 'Bonus'}
                  </span>
                </div>
                <h3 className="mt-2 text-sm font-extrabold text-slate-900 dark:text-white">
                  {item.titleUz}
                </h3>
                <p className="mt-1 text-xs text-slate-600 dark:text-slate-400">
                  {item.descriptionUz}
                </p>
              </div>
              <div className="flex items-center gap-2 pt-1">
                <button
                  type="button"
                  onClick={() => setPreviewItem(item)}
                  className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-xl bg-emerald-500 px-3 py-2 text-xs font-bold text-slate-950 transition hover:bg-emerald-400"
                >
                  <Play className="h-3.5 w-3.5 fill-current" />
                  Shu yerda ko‘rish
                </button>
                <a
                  href={getPlaylistUrl(item)}
                  target="_blank"
                  rel="noreferrer"
                  className="inline-flex items-center justify-center gap-1 rounded-xl border border-slate-300 px-3 py-2 text-xs font-bold text-slate-700 transition hover:bg-slate-200 dark:border-slate-700 dark:text-slate-200 dark:hover:bg-slate-700"
                >
                  <ExternalLink className="h-3.5 w-3.5" />
                </a>
              </div>
            </div>
          );
        })}
      </div>
    </NativeDialog>
  );
};
