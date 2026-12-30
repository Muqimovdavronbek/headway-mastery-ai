import React, { useEffect, useMemo, useRef, useState } from 'react';
import {
  BookOpen,
  CheckCircle2,
  ClipboardCheck,
  Download,
  ExternalLink,
  FileText,
  Film,
  Headphones,
  Play,
  Plus,
  Search,
  Sparkles,
  Volume2,
  WifiOff,
} from 'lucide-react';
import { useApp } from '../context/AppContext';
import { getBookMeta } from '../data/curriculum';
import {
  AUDIO_TRACKS,
  BOOK_PDFS,
  MEDIA_CATALOG,
  OFFICIAL_WORDLIST,
  PORTFOLIO_ITEMS,
  READING_PDFS,
  READINGS,
  UNIT_VIDEOS,
} from '../data/headway5e';
import {
  PLAYLISTS,
  getPlaylistEmbedUrl,
  getPlaylistUrl,
} from '../data/playlists';
import {
  getOfflineCachedCount,
  precacheMediaUrls,
} from '../services/pwaOfflineService';
import { voiceService } from '../services/voiceService';
import type { HeadwayMediaItem, ResourcePlaylist } from '../types';
import { InlineMediaPlayer } from './InlineMediaPlayer';
import { NativeDialog } from './NativeDialog';
import { ReadingPassageCard } from './ReadingPassageCard';

interface PlaylistsDialogProps {
  open: boolean;
  onClose: () => void;
}

type LibraryTab =
  | 'books'
  | 'videos'
  | 'audio'
  | 'readings'
  | 'wordlist'
  | 'portfolio'
  | 'playlists';

const RATING_LABELS = [
  { val: 1, label: '1', hint: 'Qiyin' },
  { val: 2, label: '2', hint: 'Yordam bilan' },
  { val: 3, label: '3', hint: 'Yaxshi' },
  { val: 4, label: '4', hint: 'Bemalol' },
];

export const PlaylistsDialog: React.FC<PlaylistsDialogProps> = ({
  open,
  onClose,
}) => {
  const { progress, vocab, addCustomWord, ratePortfolioItem, showToast } =
    useApp();

  const [activeTab, setActiveTab] = useState<LibraryTab>('books');
  const [bookFilter, setBookFilter] = useState<number>(0);
  const [unitFilter, setUnitFilter] = useState<number>(0);
  const [audioSource, setAudioSource] = useState<'all' | 'beg_sb' | 'beg_wb' | 'elem_wb'>('all');
  const [wlSearch, setWlSearch] = useState('');
  const [playlistBookFilter, setPlaylistBookFilter] = useState<number>(-1);
  const [activeMedia, setActiveMedia] = useState<HeadwayMediaItem | null>(null);
  const [previewItem, setPreviewItem] = useState<ResourcePlaylist | null>(null);
  const [cachedCount, setCachedCount] = useState<number>(0);
  const [cachingState, setCachingState] = useState<{
    running: boolean;
    done: number;
    total: number;
    failed: number;
  }>({ running: false, done: 0, total: 0, failed: 0 });
  const abortRef = useRef<AbortController | null>(null);

  useEffect(() => {
    if (open) {
      getOfflineCachedCount().then(setCachedCount);
    }
  }, [open]);

  const handlePrecache = async (items: HeadwayMediaItem[], label: string) => {
    if (cachingState.running) return;
    const ctrl = new AbortController();
    abortRef.current = ctrl;
    const urls = items.map((m) => `./${m.relativePath}`);
    setCachingState({ running: true, done: 0, total: urls.length, failed: 0 });
    const res = await precacheMediaUrls(
      urls,
      (done, total, failed) =>
        setCachingState({ running: true, done, total, failed }),
      ctrl.signal,
    );
    abortRef.current = null;
    setCachingState({ running: false, done: res.done, total: urls.length, failed: res.failed });
    const totalCached = await getOfflineCachedCount();
    setCachedCount(totalCached);
    showToast(
      `${label}: ${res.done - res.failed}/${urls.length} ta fayl oflayn keshga saqlandi ⚡`,
      'emerald',
    );
  };

  const existingVocabWords = useMemo(
    () => new Set(vocab.map((c) => c.word.toLowerCase())),
    [vocab],
  );

  const filteredBooks = useMemo(
    () =>
      bookFilter === 0
        ? BOOK_PDFS
        : BOOK_PDFS.filter((r) => r.book === bookFilter),
    [bookFilter],
  );

  const filteredVideos = useMemo(
    () =>
      unitFilter === 0
        ? UNIT_VIDEOS
        : UNIT_VIDEOS.filter((v) => v.unit === unitFilter),
    [unitFilter],
  );

  const filteredAudios = useMemo(
    () =>
      AUDIO_TRACKS.filter((a) => {
        if (audioSource === 'beg_sb' && !(a.book === 1 && a.kind === 'sb_audio'))
          return false;
        if (audioSource === 'beg_wb' && !(a.book === 1 && a.kind === 'wb_audio'))
          return false;
        if (audioSource === 'elem_wb' && !(a.book === 2 && a.kind === 'wb_audio'))
          return false;
        if (unitFilter > 0 && a.unit !== unitFilter) return false;
        return true;
      }),
    [audioSource, unitFilter],
  );

  const filteredReadings = useMemo(
    () =>
      bookFilter === 0
        ? READINGS
        : READINGS.filter((r) => r.book === bookFilter),
    [bookFilter],
  );

  const filteredWordlist = useMemo(() => {
    const q = wlSearch.trim().toLowerCase();
    return OFFICIAL_WORDLIST.filter((w) => {
      if (unitFilter > 0 && w.unit !== unitFilter) return false;
      if (!q) return true;
      return (
        w.word.toLowerCase().includes(q) ||
        w.exampleEn.toLowerCase().includes(q)
      );
    }).slice(0, 120);
  }, [unitFilter, wlSearch]);

  const filteredPortfolio = useMemo(
    () =>
      PORTFOLIO_ITEMS.filter((p) => {
        if (bookFilter > 0 && p.book !== bookFilter) return false;
        if (unitFilter > 0 && p.unit !== unitFilter) return false;
        return true;
      }),
    [bookFilter, unitFilter],
  );

  const filteredPlaylists = useMemo(
    () =>
      PLAYLISTS.filter((p) =>
        playlistBookFilter === -1 ? true : p.book === playlistBookFilter,
      ),
    [playlistBookFilter],
  );

  const portfolioRatings = progress.portfolioRatings ?? {};
  const ratedPortfolioCount = Object.keys(portfolioRatings).length;
  const completedReadingsCount = (progress.completedReadingIds ?? []).length;

  return (
    <NativeDialog
      open={open}
      onClose={() => {
        setPreviewItem(null);
        setActiveMedia(null);
        onClose();
      }}
      title="Headway 5th Edition — Ichki Darsliklar, Video & Audio Kutubxonasi"
      subtitle="Barcha 405 ta arxivdan chiqarilgan fayl (28 PDF, 28 MP4 video, 349 MP3 audio) bevosita platforma ichida!"
      maxWidthClass="w-[min(96vw,68rem)]"
    >
      {/* PWA Offline Cache Bar for zero-internet village study */}
      <div className="mb-4 flex flex-wrap items-center justify-between gap-2 rounded-2xl border border-emerald-500/30 bg-emerald-500/10 px-4 py-2.5 text-xs">
        <div className="flex items-center gap-2">
          <WifiOff className="h-4 w-4 shrink-0 text-emerald-500" />
          <div>
            <p className="font-extrabold text-emerald-700 dark:text-emerald-300">
              100% Oflayn Rejim (PWA) — {cachedCount} ta fayl brauzerda saqlangan
            </p>
            {cachingState.running && (
              <p className="text-[11px] text-slate-600 dark:text-slate-300">
                Saqlanmoqda: {cachingState.done}/{cachingState.total} fayl...
              </p>
            )}
          </div>
        </div>
        <div className="flex flex-wrap items-center gap-1.5">
          {cachingState.running ? (
            <button
              type="button"
              onClick={() => abortRef.current?.abort()}
              className="rounded-lg bg-rose-500/20 px-2.5 py-1 text-[11px] font-bold text-rose-400 hover:bg-rose-500/30"
            >
              To‘xtatish
            </button>
          ) : (
            <>
              <button
                type="button"
                onClick={() =>
                  handlePrecache([...BOOK_PDFS, ...READING_PDFS], 'PDF Kitoblar')
                }
                className="inline-flex items-center gap-1 rounded-lg bg-emerald-500 px-2.5 py-1 text-[11px] font-extrabold text-slate-950 hover:bg-emerald-400"
              >
                <Download className="h-3.5 w-3.5" />
                PDF’larni saqlash
              </button>
              <button
                type="button"
                onClick={() => handlePrecache(MEDIA_CATALOG, 'Barcha 405 fayl')}
                className="inline-flex items-center gap-1 rounded-lg bg-slate-800 px-2.5 py-1 text-[11px] font-bold text-white hover:bg-slate-700"
              >
                <Download className="h-3.5 w-3.5" />
                Hammasini oflayn saqlash
              </button>
            </>
          )}
        </div>
      </div>

      {/* Inline Active Media Player (Video / Audio / PDF right inside the dialog!) */}
      {activeMedia && (
        <div className="mb-4">
          <InlineMediaPlayer
            item={activeMedia}
            onClose={() => setActiveMedia(null)}
          />
        </div>
      )}

      {/* Top Navigation Tabs */}
      <div className="mb-4 flex flex-wrap gap-1.5 rounded-2xl bg-slate-100 p-1.5 dark:bg-slate-800">
        {[
          { id: 'books' as const, label: `PDF Kitoblar (${BOOK_PDFS.length + READING_PDFS.length})` },
          { id: 'videos' as const, label: `Videolar (${UNIT_VIDEOS.length})` },
          { id: 'audio' as const, label: `Audio CD (${AUDIO_TRACKS.length})` },
          { id: 'readings' as const, label: `O‘qish (${completedReadingsCount}/${READINGS.length})` },
          { id: 'wordlist' as const, label: `Wordlist (${OFFICIAL_WORDLIST.length})` },
          { id: 'portfolio' as const, label: `Portfel (${ratedPortfolioCount}/${PORTFOLIO_ITEMS.length})` },
          { id: 'playlists' as const, label: `YouTube (${PLAYLISTS.length})` },
        ].map((tab) => (
          <button
            key={tab.id}
            type="button"
            onClick={() => setActiveTab(tab.id)}
            className={`whitespace-nowrap rounded-xl px-3 py-2 text-xs font-extrabold transition ${
              activeTab === tab.id
                ? 'bg-emerald-500 text-slate-950 shadow-xs'
                : 'text-slate-600 hover:bg-slate-200/70 dark:text-slate-300 dark:hover:bg-slate-700/70'
            }`}
          >
            {tab.label}
          </button>
        ))}
      </div>

      {/* TAB 1: PDF BOOKS (7) + DYSLEXIC READING PDFs (21) */}
      {activeTab === 'books' && (
        <div className="space-y-5">
          <div className="flex flex-wrap gap-2">
            {[
              { val: 0, label: `Barcha kitoblar (${BOOK_PDFS.length})` },
              { val: 1, label: '1-kitob • Beginner (A1)' },
              { val: 2, label: '2-kitob • Elementary (A2)' },
            ].map((chip) => (
              <button
                key={chip.val}
                type="button"
                onClick={() => setBookFilter(chip.val)}
                className={`rounded-xl px-3 py-1.5 text-xs font-bold transition ${
                  bookFilter === chip.val
                    ? 'bg-emerald-500 text-slate-950'
                    : 'border border-slate-200 bg-slate-100 text-slate-700 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300'
                }`}
              >
                {chip.label}
              </button>
            ))}
          </div>

          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            {filteredBooks.map((pdf) => (
              <div
                key={pdf.id}
                className="flex flex-col justify-between gap-3 rounded-2xl border border-slate-200 bg-slate-50 p-4 transition hover:border-emerald-500/50 dark:border-slate-800 dark:bg-slate-800/60"
              >
                <div>
                  <div className="flex items-center justify-between gap-2">
                    <span className="inline-flex items-center gap-1 rounded-lg border border-emerald-500/30 bg-emerald-500/15 px-2 py-0.5 text-[11px] font-bold text-emerald-500">
                      <FileText className="h-3 w-3" />
                      Ichki PDF Darslik
                    </span>
                    <span className="text-[11px] font-bold text-slate-400">
                      {pdf.sizeLabel}
                    </span>
                  </div>
                  <h3 className="mt-2 text-sm font-extrabold text-slate-900 dark:text-white">
                    {pdf.titleUz}
                  </h3>
                  <p className="mt-0.5 text-xs text-slate-600 dark:text-slate-400">
                    {pdf.subtitleUz}
                  </p>
                </div>
                <div className="flex items-center gap-2">
                  <button
                    type="button"
                    onClick={() => setActiveMedia(pdf)}
                    className="inline-flex flex-1 items-center justify-center gap-1.5 rounded-xl bg-emerald-500 px-3 py-2 text-xs font-extrabold text-slate-950 transition hover:bg-emerald-400"
                  >
                    <BookOpen className="h-3.5 w-3.5" />
                    Shu yerda o‘qish
                  </button>
                  <a
                    href={`./${pdf.relativePath}`}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex items-center justify-center rounded-xl border border-slate-300 px-3 py-2 text-xs font-bold text-slate-700 hover:bg-slate-200 dark:border-slate-700 dark:text-slate-200 dark:hover:bg-slate-700"
                  >
                    <ExternalLink className="h-3.5 w-3.5" />
                  </a>
                </div>
              </div>
            ))}
          </div>

          {bookFilter !== 2 && (
            <div className="space-y-2.5">
              <h3 className="text-xs font-extrabold uppercase tracking-wider text-slate-400">
                Dyslexic-Friendly Reading PDFs (21 ta — Unit 2–14)
              </h3>
              <div className="grid grid-cols-1 gap-2 sm:grid-cols-3">
                {READING_PDFS.map((rpdf) => (
                  <button
                    key={rpdf.id}
                    type="button"
                    onClick={() => setActiveMedia(rpdf)}
                    className="flex items-center justify-between gap-2 rounded-xl border border-slate-200 bg-slate-50 px-3 py-2.5 text-left transition hover:border-emerald-500/50 dark:border-slate-800 dark:bg-slate-800/60"
                  >
                    <div className="min-w-0">
                      <p className="truncate text-xs font-extrabold text-slate-900 dark:text-white">
                        {rpdf.titleUz}
                      </p>
                      <p className="text-[10px] text-slate-400">{rpdf.sizeLabel}</p>
                    </div>
                    <FileText className="h-4 w-4 shrink-0 text-emerald-500" />
                  </button>
                ))}
              </div>
            </div>
          )}
        </div>
      )}

      {/* TAB 2: 28 EXTRACTED BEGINNER MP4 VIDEOS */}
      {activeTab === 'videos' && (
        <div className="space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <p className="text-xs font-bold text-slate-600 dark:text-slate-300">
              Headway 5e Beginner Student&apos;s Book — barcha 28 ta rasmiy MP4 video (Unit 1–14)
            </p>
            <select
              value={unitFilter}
              onChange={(e) => setUnitFilter(Number(e.target.value))}
              className="rounded-xl border border-slate-200 bg-slate-100 px-3 py-1.5 text-xs font-bold dark:border-slate-700 dark:bg-slate-800"
            >
              <option value={0}>Barcha Unitlar (1–14)</option>
              {Array.from({ length: 14 }, (_, i) => i + 1).map((u) => (
                <option key={u} value={u}>
                  Unit {u}
                </option>
              ))}
            </select>
          </div>

          <div className="grid grid-cols-1 gap-2.5 sm:grid-cols-2">
            {filteredVideos.map((vid) => (
              <button
                key={vid.id}
                type="button"
                onClick={() => setActiveMedia(vid)}
                className={`flex items-center justify-between gap-3 rounded-2xl border p-3.5 text-left transition ${
                  activeMedia?.id === vid.id
                    ? 'border-emerald-500 bg-emerald-500/15'
                    : 'border-slate-200 bg-slate-50 hover:border-violet-500/50 dark:border-slate-800 dark:bg-slate-800/60'
                }`}
              >
                <div className="flex min-w-0 items-center gap-3">
                  <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-violet-500/15 text-violet-500">
                    <Film className="h-5 w-5" />
                  </div>
                  <div className="min-w-0">
                    <p className="truncate text-xs font-extrabold text-slate-900 dark:text-white">
                      {vid.titleUz}
                    </p>
                    <p className="text-[11px] text-slate-500 dark:text-slate-400">
                      {vid.subtitleUz} • {vid.sizeLabel}
                    </p>
                  </div>
                </div>
                <Play className="h-4 w-4 shrink-0 fill-current text-violet-500" />
              </button>
            ))}
          </div>
        </div>
      )}

      {/* TAB 3: 349 EXTRACTED MP3 AUDIO CD TRACKS */}
      {activeTab === 'audio' && (
        <div className="space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div className="flex flex-wrap gap-1.5">
              {[
                { id: 'all' as const, label: `Barchasi (${AUDIO_TRACKS.length})` },
                { id: 'beg_sb' as const, label: 'Beginner SB (192)' },
                { id: 'beg_wb' as const, label: 'Beginner WB (93)' },
                { id: 'elem_wb' as const, label: 'Elementary WB (64)' },
              ].map((src) => (
                <button
                  key={src.id}
                  type="button"
                  onClick={() => {
                    setAudioSource(src.id);
                    setUnitFilter(0);
                  }}
                  className={`rounded-xl px-3 py-1.5 text-xs font-bold transition ${
                    audioSource === src.id
                      ? 'bg-sky-500 text-slate-950'
                      : 'border border-slate-200 bg-slate-100 text-slate-700 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300'
                  }`}
                >
                  {src.label}
                </button>
              ))}
            </div>
            <select
              value={unitFilter}
              onChange={(e) => setUnitFilter(Number(e.target.value))}
              className="rounded-xl border border-slate-200 bg-slate-100 px-3 py-1.5 text-xs font-bold dark:border-slate-700 dark:bg-slate-800"
            >
              <option value={0}>Barcha Unitlar</option>
              {Array.from(
                { length: audioSource === 'elem_wb' ? 12 : 14 },
                (_, i) => i + 1,
              ).map((u) => (
                <option key={u} value={u}>
                  Unit {u}
                </option>
              ))}
            </select>
          </div>

          <div className="grid grid-cols-1 gap-2 sm:grid-cols-2 lg:grid-cols-3">
            {filteredAudios.map((track) => (
              <button
                key={track.id}
                type="button"
                onClick={() => setActiveMedia(track)}
                className={`flex items-center justify-between gap-2 rounded-xl border px-3 py-2.5 text-left transition ${
                  activeMedia?.id === track.id
                    ? 'border-emerald-500 bg-emerald-500/15'
                    : 'border-slate-200 bg-slate-50 hover:border-sky-500/50 dark:border-slate-800 dark:bg-slate-800/60'
                }`}
              >
                <div className="flex min-w-0 items-center gap-2.5">
                  <Headphones className="h-4 w-4 shrink-0 text-sky-500" />
                  <div className="min-w-0">
                    <p className="truncate text-xs font-extrabold text-slate-900 dark:text-white">
                      {track.titleUz}
                    </p>
                    <p className="truncate text-[10px] text-slate-400">
                      {track.subtitleUz} • {track.sizeLabel}
                    </p>
                  </div>
                </div>
                <Play className="h-3.5 w-3.5 shrink-0 fill-current text-sky-500" />
              </button>
            ))}
          </div>
        </div>
      )}

      {/* TAB 4: 33 READING PASSAGES + QUIZZES */}
      {activeTab === 'readings' && (
        <div className="space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div className="flex flex-wrap gap-2">
              {[
                { val: 0, label: `Barchasi (${READINGS.length})` },
                { val: 1, label: '1-kitob • Beginner (21)' },
                { val: 2, label: '2-kitob • Elementary (12)' },
              ].map((chip) => (
                <button
                  key={chip.val}
                  type="button"
                  onClick={() => setBookFilter(chip.val)}
                  className={`rounded-xl px-3 py-1.5 text-xs font-bold transition ${
                    bookFilter === chip.val
                      ? 'bg-emerald-500 text-slate-950'
                      : 'border border-slate-200 bg-slate-100 text-slate-700 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300'
                  }`}
                >
                  {chip.label}
                </button>
              ))}
            </div>
            <span className="inline-flex items-center gap-1.5 rounded-xl bg-emerald-500/15 px-3 py-1 text-xs font-extrabold text-emerald-500">
              <BookOpen className="h-3.5 w-3.5" />
              {completedReadingsCount}/{READINGS.length} yakunlandi
            </span>
          </div>

          <div className="space-y-4">
            {filteredReadings.map((passage) => (
              <ReadingPassageCard key={passage.id} passage={passage} compact />
            ))}
          </div>
        </div>
      )}

      {/* TAB 5: OFFICIAL BEGINNER WORDLIST (950 WORDS) */}
      {activeTab === 'wordlist' && (
        <div className="space-y-4">
          <div className="flex flex-col gap-2 sm:flex-row">
            <div className="relative flex-1">
              <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
              <input
                type="text"
                value={wlSearch}
                onChange={(e) => setWlSearch(e.target.value)}
                placeholder="950 ta Headway Beginner so‘zidan qidirish..."
                className="w-full rounded-xl border border-slate-200 bg-slate-50 py-2 pl-9 pr-3 text-xs font-medium outline-none focus:border-emerald-500 dark:border-slate-700 dark:bg-slate-800"
              />
            </div>
            <select
              value={unitFilter}
              onChange={(e) => setUnitFilter(Number(e.target.value))}
              className="rounded-xl border border-slate-200 bg-slate-50 px-3 py-2 text-xs font-bold outline-none focus:border-emerald-500 dark:border-slate-700 dark:bg-slate-800"
            >
              <option value={0}>Barcha Unitlar (1–14)</option>
              {Array.from({ length: 14 }, (_, i) => i + 1).map((u) => (
                <option key={u} value={u}>
                  Unit {u}
                </option>
              ))}
            </select>
          </div>

          <div className="grid grid-cols-1 gap-2 sm:grid-cols-2">
            {filteredWordlist.map((entry) => {
              const inDeck = existingVocabWords.has(entry.word.toLowerCase());
              return (
                <div
                  key={entry.id}
                  className="flex items-start justify-between gap-2 rounded-2xl border border-slate-200 bg-slate-50 p-3 dark:border-slate-800 dark:bg-slate-800/60"
                >
                  <div className="min-w-0">
                    <div className="flex flex-wrap items-center gap-1.5">
                      <span className="text-sm font-extrabold text-slate-900 dark:text-white">
                        {entry.word}
                      </span>
                      <span className="rounded bg-indigo-500/15 px-1.5 py-0.5 text-[10px] font-bold text-indigo-500">
                        {entry.pos}
                      </span>
                      <span className="rounded bg-emerald-500/15 px-1.5 py-0.5 text-[10px] font-bold text-emerald-600 dark:text-emerald-400">
                        U{entry.unit}
                      </span>
                    </div>
                    {entry.phonetic && (
                      <p className="mt-0.5 font-mono text-[11px] text-slate-400">
                        {entry.phonetic}
                      </p>
                    )}
                    <p className="mt-1 text-xs text-slate-600 dark:text-slate-300">
                      {entry.exampleEn}
                    </p>
                  </div>
                  <div className="flex shrink-0 items-center gap-1">
                    <button
                      type="button"
                      onClick={() =>
                        voiceService.speak(entry.word, progress.ttsAccent)
                      }
                      aria-label="Talaffuzni tinglash"
                      className="flex h-8 w-8 items-center justify-center rounded-xl bg-emerald-500/15 text-emerald-500 hover:bg-emerald-500 hover:text-slate-950"
                    >
                      <Volume2 className="h-3.5 w-3.5" />
                    </button>
                    <button
                      type="button"
                      disabled={inDeck}
                      onClick={() => {
                        addCustomWord({
                          word: entry.word,
                          translationUz: `Headway Beg U${entry.unit} (${entry.pos})`,
                          exampleEn: entry.exampleEn,
                          exampleUz: `Unit ${entry.unit} rasmiy namunaviy gap`,
                          book: 1,
                          topicId: entry.unit,
                          partOfSpeech: entry.pos,
                          phonetic: entry.phonetic,
                        });
                        showToast(
                          `"${entry.word}" SM-2 lug'atiga qo'shildi! +10 XP`,
                          'emerald',
                        );
                      }}
                      className={`flex h-8 w-8 items-center justify-center rounded-xl transition ${
                        inDeck
                          ? 'bg-emerald-500/20 text-emerald-500'
                          : 'bg-indigo-500/15 text-indigo-500 hover:bg-indigo-500 hover:text-white'
                      }`}
                    >
                      {inDeck ? (
                        <CheckCircle2 className="h-3.5 w-3.5" />
                      ) : (
                        <Plus className="h-3.5 w-3.5" />
                      )}
                    </button>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      )}

      {/* TAB 6: LANGUAGE PORTFOLIO */}
      {activeTab === 'portfolio' && (
        <div className="space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-2 rounded-2xl border border-indigo-500/25 bg-indigo-500/10 p-3.5">
            <div className="flex items-center gap-2.5">
              <ClipboardCheck className="h-5 w-5 text-indigo-500" />
              <div>
                <p className="text-xs font-extrabold text-indigo-600 dark:text-indigo-300">
                  Headway 5e Til Portfeli (CEFR A1 & A2 — &ldquo;Men qila olaman&rdquo;)
                </p>
                <p className="text-[11px] text-slate-600 dark:text-slate-300">
                  1 (Qiyin) — 4 (Bemalol) oralig‘ida baholang (+5 XP)
                </p>
              </div>
            </div>
            <span className="rounded-xl bg-indigo-500 px-3 py-1 text-xs font-extrabold text-white">
              {ratedPortfolioCount}/{PORTFOLIO_ITEMS.length}
            </span>
          </div>

          <div className="space-y-2">
            {filteredPortfolio.slice(0, 80).map((item) => {
              const rating = portfolioRatings[item.id] ?? 0;
              return (
                <div
                  key={item.id}
                  className="flex flex-col justify-between gap-2 rounded-2xl border border-slate-200 bg-slate-50 p-3 sm:flex-row sm:items-center dark:border-slate-800 dark:bg-slate-800/60"
                >
                  <div className="min-w-0">
                    <div className="flex flex-wrap items-center gap-1.5">
                      <span className="rounded bg-emerald-500/15 px-1.5 py-0.5 text-[10px] font-extrabold text-emerald-600 dark:text-emerald-400">
                        {item.cefr} • U{item.unit}
                      </span>
                      <span className="rounded bg-indigo-500/15 px-1.5 py-0.5 text-[10px] font-bold text-indigo-500">
                        {item.skillUz}
                      </span>
                    </div>
                    <p className="mt-1 text-xs font-bold text-slate-900 dark:text-white">
                      {item.statementEn}
                    </p>
                    <p className="text-[11px] text-slate-500 dark:text-slate-400">
                      🇺🇿 {item.statementUz}
                    </p>
                  </div>
                  <div className="flex shrink-0 items-center gap-1">
                    {RATING_LABELS.map((r) => (
                      <button
                        key={r.val}
                        type="button"
                        title={r.hint}
                        onClick={() => ratePortfolioItem(item.id, r.val)}
                        className={`h-8 w-8 rounded-xl text-xs font-extrabold transition ${
                          rating === r.val
                            ? r.val >= 3
                              ? 'bg-emerald-500 text-slate-950'
                              : 'bg-amber-400 text-slate-950'
                            : 'border border-slate-200 bg-white text-slate-500 hover:border-emerald-500 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-400'
                        }`}
                      >
                        {r.label}
                      </button>
                    ))}
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      )}

      {/* TAB 7: YOUTUBE PLAYLISTS */}
      {activeTab === 'playlists' && (
        <div>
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

          <div className="mb-4 flex flex-wrap gap-2">
            {[
              { value: -1, label: `Barchasi (${PLAYLISTS.length})` },
              { value: 1, label: '1-kitob' },
              { value: 2, label: '2-kitob' },
              { value: 3, label: '3-kitob' },
              { value: 4, label: '4-kitob' },
              { value: 5, label: '5-kitob' },
              { value: 6, label: '6-kitob' },
              { value: 0, label: 'Bonus' },
            ].map((chip) => {
              const active = playlistBookFilter === chip.value;
              return (
                <button
                  key={chip.value}
                  type="button"
                  onClick={() => setPlaylistBookFilter(chip.value)}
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

          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            {filteredPlaylists.map((item) => {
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
        </div>
      )}
    </NativeDialog>
  );
};
